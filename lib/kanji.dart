part of 'lesson.dart';

const kanjiSection = 'Kanji basics';
const kanjiLessons = [
  Lesson('kanji-numbers-1-v1', 'Kanji: one to five',
    '一 = one, 二 = two, 三 = three, 四 = four, 五 = five. Add 月 after a number to name a month. Read the whole word:\n\n一月（いちがつ）— January\n二月（にがつ）— February\n三月（さんがつ）— March\n四月（しがつ）— April\n五月（ごがつ）— May', [
    Exercise('Which number does 一 mean?', ['three', 'one', 'five'], 1, '一 means one.'),
    Exercise('Choose the kanji for two.', ['二', '四', '六'], 0, '二 means two.'),
    Exercise('Which number does 三 mean?', ['five', 'seven', 'three'], 2, '三 means three.'),
    Exercise('Choose the kanji for four.', ['六', '四', '八'], 1, '四 means four.'),
    Exercise('Which number does 五 mean?', ['seven', 'nine', 'five'], 2, '五 means five.'),
    Exercise('How do you read 一月 (January)?', ['にがつ', 'ごがつ', 'いちがつ'], 2, '一月 is いちがつ, January.'),
    Exercise('How do you read 二月 (February)?', ['にがつ', 'さんがつ', 'ろくがつ'], 0, '二月 is にがつ, February.'),
    Exercise('How do you read 三月 (March)?', ['しがつ', 'さんがつ', 'しちがつ'], 1, '三月 is さんがつ, March.'),
    Exercise('How do you read 四月 (April)?', ['ごがつ', 'はちがつ', 'しがつ'], 2, '四月 is しがつ, April.'),
    Exercise('How do you read 五月 (May)?', ['ごがつ', 'ろくがつ', 'くがつ'], 0, '五月 is ごがつ, May.'),
  ], section: kanjiSection),
  Lesson('kanji-numbers-2-v1', 'Kanji: six to ten',
    '六 = six, 七 = seven, 八 = eight, 九 = nine, 十 = ten. Add 月 after a number to name a month. Read the whole word:\n\n六月（ろくがつ）— June\n七月（しちがつ）— July\n八月（はちがつ）— August\n九月（くがつ）— September\n十月（じゅうがつ）— October', [
    Exercise('Choose the kanji for six.', ['八', '六', '十'], 1, '六 means six.'),
    Exercise('Which number does 七 mean?', ['seven', 'nine', 'one'], 0, '七 means seven.'),
    Exercise('Choose the kanji for eight.', ['十', '二', '八'], 2, '八 means eight.'),
    Exercise('Which number does 九 mean?', ['one', 'nine', 'three'], 1, '九 means nine.'),
    Exercise('Choose the kanji for ten.', ['二', '四', '十'], 2, '十 means ten.'),
    Exercise('How do you read 六月 (June)?', ['しちがつ', 'ろくがつ', 'じゅうがつ'], 1, '六月 is ろくがつ, June.'),
    Exercise('How do you read 七月 (July)?', ['はちがつ', 'いちがつ', 'しちがつ'], 2, '七月 is しちがつ, July.'),
    Exercise('How do you read 八月 (August)?', ['はちがつ', 'くがつ', 'にがつ'], 0, '八月 is はちがつ, August.'),
    Exercise('How do you read 九月 (September)?', ['じゅうがつ', 'くがつ', 'さんがつ'], 1, '九月 is くがつ, September.'),
    Exercise('How do you read 十月 (October)?', ['いちがつ', 'しがつ', 'じゅうがつ'], 2, '十月 is じゅうがつ, October.'),
  ], section: kanjiSection),
  Lesson('kanji-number-words-v1', 'Kanji: people and prices',
    'A number can sound different depending on what you count. 一人（ひとり）is one person; 二人（ふたり）is two people. For three people, say 三人（さんにん）. On price tags, 円（えん）means yen. 十円 is ten yen; 十二円 is twelve yen because 十二 is ten plus two.', [
    Exercise('How do you read 一人 (one person)?', ['いちにん', 'ひとり', 'ふたり'], 1, 'For one person, use the whole word ひとり.'),
    Exercise('Which word means two people?', ['三人', '一人', '二人'], 2, '二人 is read ふたり.'),
    Exercise('Read 三人 (three people).', ['さんにん', 'みっつ', 'さんえん'], 0, 'For three people, 人 is read にん.'),
    Exercise('A price tag says 十二円. How much is it?', ['20 yen', '12 yen', '2 yen'], 1, '十二 is ten plus two; 円 means yen.'),
    Exercise('Choose the price tag for ten yen.', ['十月', '十人', '十円'], 2, '十円（じゅうえん）is ten yen.'),
  ], section: kanjiSection),
];
