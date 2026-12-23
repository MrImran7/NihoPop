"""Generate the Android host and apply shared build configuration."""
import pathlib
import re
import shutil
import subprocess
import tempfile


def configure_gradle(android):
    """Apply the Kotlin workaround once, including to an existing host."""
    properties = android / "gradle.properties"
    original = properties.read_bytes().decode("utf-8") if properties.exists() else ""
    newline = "\r\n" if "\r\n" in original else "\n"
    result = []
    found = False
    for line in original.splitlines(keepends=True):
        if re.match(r"^[ \t]*kotlin\.incremental(?:[ \t]*[=:]|[ \t]+|$)", line):
            if not found:
                result.append("kotlin.incremental=false" + newline)
                found = True
        else:
            result.append(line)
    updated = "".join(result)
    if not found:
        if updated and not updated.endswith(("\n", "\r")):
            updated += newline
        updated += "kotlin.incremental=false" + newline
    if updated != original:
        properties.write_bytes(updated.encode("utf-8"))


def configure_speech(android):
    """Declare Android TTS discovery without rewriting custom native files."""
    manifest = android / "app/src/main/AndroidManifest.xml"
    if not manifest.exists():
        return
    original = manifest.read_text(encoding="utf-8")
    action = "android.intent.action.TTS_SERVICE"
    if action in original:
        return
    intent = '<intent><action android:name="' + action + '" /></intent>'
    if "</queries>" in original:
        updated = original.replace("</queries>", intent + "\n    </queries>", 1)
    elif "</manifest>" in original:
        updated = original.replace("</manifest>",
                                   "<queries>" + intent + "</queries>\n</manifest>", 1)
    else:
        raise ValueError("Android manifest must have a closing manifest tag")
    manifest.write_text(updated, encoding="utf-8")


def configure_icon(android):
    manifest = android / "app/src/main/AndroidManifest.xml"
    if not manifest.exists():
        return
    original = manifest.read_text(encoding="utf-8")
    old = 'android:icon="@mipmap/ic_launcher"'
    if old not in original:
        return
    icon = android / "app/src/main/res/drawable/nihopop_launcher.xml"
    icon.parent.mkdir(parents=True, exist_ok=True)
    icon.write_text("""<vector xmlns:android="http://schemas.android.com/apk/res/android"
 android:width="48dp" android:height="48dp" android:viewportWidth="48" android:viewportHeight="48">
 <path android:fillColor="#6350B7" android:pathData="M0,0h48v48h-48z"/>
 <path android:fillColor="#FFFFFF" android:pathData="M11,8h26v27h-12l-8,6v-6h-6z"/>
 <path android:fillColor="#6350B7" android:pathData="M17,13h14v17h-14z"/>
 <path android:fillColor="#FFFFFF" android:pathData="M20,16h8v4h-8z M20,23h8v4h-8z"/>
</vector>
""", encoding="utf-8")
    manifest.write_text(original.replace(old, 'android:icon="@drawable/nihopop_launcher"', 1),
                        encoding="utf-8")


def bootstrap(root):
    android = root / "android"
    if android.exists():
        print("Android host already exists; preserving it and applying build configuration.")
    else:
        with tempfile.TemporaryDirectory() as temporary:
            target = pathlib.Path(temporary) / "nihopop"
            flutter_cmd = shutil.which("flutter") or "flutter"
            subprocess.run([
                flutter_cmd, "create", "--platforms=android", "--org=io.github.mrimran7",
                "--project-name=nihopop", "--no-pub", str(target)
            ], check=True)
            shutil.copytree(target / "android", android)
            manifest = android / "app/src/main/AndroidManifest.xml"
            manifest.write_text(
                manifest.read_text(encoding="utf-8").replace(
                    'android:label="nihopop"', 'android:label="NihoPop"'),
                encoding="utf-8",
            )
        print("Android host created.")
    configure_gradle(android)
    configure_speech(android)
    configure_icon(android)
    print("Android build configuration ready. Run flutter pub get.")


if __name__ == "__main__":
    bootstrap(pathlib.Path(__file__).resolve().parents[1])
