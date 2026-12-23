part of 'lesson.dart';

const scenarioLessons = [
  Lesson("scenario-intro-v1", "Introducing yourself", "はじめまして greets someone for the first time. わたしはアリです introduces Ali. よろしくお願いします politely closes an introduction.", [
    Exercise("Meet someone for the first time.", ["はじめまして", "おやすみなさい", "また明日"], 0, "はじめまして is a first-meeting greeting."),
    Exercise("アリです。Who is speaking?", ["Mari", "Ali", "A teacher named Yuki"], 1, "です follows the name Ali."),
    Exercise("Finish your introduction politely.", ["いただきます", "ただいま", "よろしくお願いします"], 2, "Use よろしくお願いします after giving your name."),
  ], section: "Scenario checkpoints"),
  Lesson("scenario-family-v1", "Introducing family", "母（はは）means my mother and 父（ちち）means my father when speaking to others. これは母の本です means this is my mother's book.", [
    Exercise("Introduce your own father.", ["母です。", "父です。", "友達です。"], 1, "父 refers to your own father."),
    Exercise("Whose bag is 母のかばん?", ["My mother's", "My father's", "My friend's"], 0, "の marks the owner."),
    Exercise("Read 父と母.", ["Mother and friend", "Father alone", "Father and mother"], 2, "と joins the two family members."),
  ], section: "Scenario checkpoints"),
  Lesson("scenario-food-v1", "Ordering and shopping", "Use ～をください to request something. いくらですか asks the price. 水（みず）is water and お茶（おちゃ）is tea.", [
    Exercise("Order tea politely.", ["お茶ですか。", "お茶をください。", "お茶はいくらですか。"], 1, "をください requests the item."),
    Exercise("What does これはいくらですか ask?", ["The time", "The location", "The price"], 2, "いくら asks how much."),
    Exercise("水をください。 What should the server bring?", ["Water", "Tea", "Rice"], 0, "水 means water."),
  ], section: "Scenario checkpoints"),
  Lesson("scenario-travel-v1", "Finding the station", "駅はどこですか asks where the station is. 北口 is the north exit. 右（みぎ）is right and 左（ひだり）is left.", [
    Exercise("Ask where the station is.", ["駅はどこですか。", "駅はいくらですか。", "駅は何時ですか。"], 0, "どこ asks for a place."),
    Exercise("北口は左です。 Which way?", ["Right", "Left", "South"], 1, "左 means left."),
    Exercise("Choose north exit.", ["出口", "南口", "北口"], 2, "北 is north."),
  ], section: "Scenario checkpoints"),
  Lesson("scenario-plans-v1", "Making appointments", "Use に after the meeting time and で after the meeting place: 三時に駅で会いましょう.", [
    Exercise("Choose the meeting place in 四時に学校で会いましょう。", ["Four o’clock", "School", "Station"], 1, "学校で marks school as the place."),
    Exercise("Choose 2:30 p.m.", ["午前二時半", "午後三時", "午後二時半"], 2, "午後 is p.m.; 半 means half past."),
    Exercise("Invite someone to meet.", ["会いましょう。", "会いませんでした。", "会いました。"], 0, "ましょう proposes a joint action."),
  ], section: "Scenario checkpoints"),
  Lesson("scenario-routine-v1", "Describing your routine", "毎朝（まいあさ）means every morning. 七時に起きます means I get up at seven. 夜（よる）means evening or night.", [
    Exercise("毎朝七時に起きます。 When?", ["Every evening", "Every morning at seven", "Only on Sunday"], 1, "毎朝 describes a repeated morning action."),
    Exercise("Choose the object in 夜、本を読みます。", ["Night", "School", "Book"], 2, "本を marks the book being read."),
    Exercise("Say you did not read yesterday.", ["昨日は読みませんでした。", "昨日は読みました。", "明日読みます。"], 0, "ませんでした is past negative."),
  ], section: "Scenario checkpoints"),
  Lesson("scenario-requests-v1", "Asking for help", "もう一度（もういちど）means once more. ゆっくり means slowly. ～てください politely asks someone to do something.", [
    Exercise("Ask someone to say it again.", ["待ってください。", "もう一度言ってください。", "水をください。"], 1, "もう一度言ってください requests repetition."),
    Exercise("ゆっくり話してください。 What should change?", ["The language", "The topic", "The speed"], 2, "ゆっくり means slowly."),
    Exercise("Ask someone to wait.", ["待ってください。", "見てください。", "来てください。"], 0, "待って comes from 待つ, to wait."),
  ], section: "Scenario checkpoints"),
];
