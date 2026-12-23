part of 'lesson.dart';

const readingLessons = [
  Lesson("reading-cafe-v1", "A café order", "A customer changes an order. 二つ（ふたつ）means two items; 一つ（ひとつ）means one.", [
    Exercise("客：お茶を二つください。店員：はい。客：すみません、一つは水にしてください。\n\nWhat was the first order?", ["Two teas", "Two waters", "One tea"], 0, "お茶を二つ requests two teas."),
    Exercise("客：お茶を二つください。店員：はい。客：すみません、一つは水にしてください。\n\nWhat should the server bring now?", ["Only water", "One tea and one water", "Two teas and water"], 1, "One of the two teas changes to water."),
  ], section: "Reading and dialogue"),
  Lesson("reading-notice-v1", "A library notice", "図書館（としょかん）means library. から and まで mark the start and end.", [
    Exercise("図書館：土曜日は午前十時から午後四時までです。日曜日は休みです。\n\nWhen can you visit?", ["Sunday at noon", "Saturday at nine", "Saturday at eleven"], 2, "Saturday opening hours are 10 a.m. to 4 p.m."),
    Exercise("図書館：土曜日は午前十時から午後四時までです。日曜日は休みです。\n\nA friend plans to visit on Sunday. What should you tell them?", ["It is closed.", "It opens at four.", "It closes at ten."], 0, "休み means the library is closed that day."),
  ], section: "Reading and dialogue"),
  Lesson("reading-menu-v1", "Lunch menu", "おにぎり is a rice ball. 百円 is 100 yen; 無料（むりょう）means free.", [
    Exercise("昼のメニュー：おにぎり 二百円、お茶 百円、水は無料です。\n\nOne rice ball and tea cost how much?", ["200 yen", "300 yen", "100 yen"], 1, "二百円 plus 百円 is 300 yen."),
    Exercise("昼のメニュー：おにぎり 二百円、お茶 百円、水は無料です。\n\nWhich lunch costs 200 yen?", ["Tea and water", "Two rice balls", "One rice ball and water"], 2, "Water is free, so only the rice ball costs money."),
  ], section: "Reading and dialogue"),
  Lesson("reading-train-v1", "Platform change", "番線（ばんせん）means platform or track number. Match each departure to its platform.", [
    Exercise("駅のお知らせ：午前九時の電車は三番線から出ます。九時半の電車は二番線から出ます。\n\nWhich train leaves from platform two?", ["9:30 a.m.", "9 a.m.", "3 a.m."], 0, "九時半の電車 is paired with 二番線."),
    Exercise("駅のお知らせ：午前九時の電車は三番線から出ます。九時半の電車は二番線から出ます。\n\nYour ticket is for 9 a.m. Where should you go?", ["Platform two", "Platform three", "Platform nine"], 1, "九時の電車 leaves from 三番線."),
  ], section: "Reading and dialogue"),
  Lesson("reading-message-v1", "A meeting changes", "どうですか suggests an alternative. 時間は同じです means the time stays the same.", [
    Exercise("ユキ：金曜日の午後六時に東口で会いましょう。アリ：西口はどうですか。ユキ：はい、時間は同じです。\n\nWhere will they meet?", ["East exit", "South exit", "West exit"], 2, "Ali proposes 西口 and Yuki agrees."),
    Exercise("ユキ：金曜日の午後六時に東口で会いましょう。アリ：西口はどうですか。ユキ：はい、時間は同じです。\n\nWhich reminder includes the final time and place?", ["Friday 6 p.m., west exit", "Friday 6 a.m., west exit", "Friday 6 p.m., east exit"], 0, "The exit changes but 金曜日の午後六時 stays unchanged."),
  ], section: "Reading and dialogue"),
];
