"""Common children's names, recorded ahead so the tutor can call a child by name and the
name itself never leaves the phone. One per line: file name, Arabic, other spellings.
Add a name here, then run tutor.export and tutor.record."""

from __future__ import annotations

import re

from .lines import _MARKS

_LIST = """
muhammad|مُحَمَّد|mohammed mohammad mohamed muhammed mohamad
ahmad|أَحْمَد|ahmed
mahmoud|مَحْمُود|mahmood mahmud
abdullah|عَبْدُ اللَّه|abdallah abdulla
abdulrahman|عَبْدُ الرَّحْمَن|abdurrahman abdelrahman abdul-rahman
abdulaziz|عَبْدُ الْعَزِيز|abdelaziz
abdulmalik|عَبْدُ الْمَلِك|abdelmalek
abdulkarim|عَبْدُ الْكَرِيم|abdelkarim
ali|عَلِي|
omar|عُمَر|umar omer
othman|عُثْمَان|osman uthman usman
hassan|حَسَن|hasan
hussein|حُسَيْن|husain hussain husayn
ibrahim|إِبْرَاهِيم|ebrahim
ismail|إِسْمَاعِيل|ismael
ishaq|إِسْحَاق|ishak
yaqoub|يَعْقُوب|yaqub yacoub
yusuf|يُوسُف|yousef youssef yousuf joseph
musa|مُوسَى|mousa moussa
isa|عِيسَى|eisa issa
yahya|يَحْيَى|yehia
zakaria|زَكَرِيَّا|zakariya
yunus|يُونُس|younes younis yunus
dawud|دَاوُد|dawood daoud
sulaiman|سُلَيْمَان|suleiman sulayman soliman
ayyub|أَيُّوب|ayoub ayub
adam|آدَم|
nuh|نُوح|nooh
idris|إِدْرِيس|idrees
hud|هُود|hood
salih|صَالِح|saleh
shuaib|شُعَيْب|shoaib
haroun|هَارُون|harun haroon
ilyas|إِلْيَاس|elias elyas
khalid|خَالِد|khaled
saad|سَعْد|
saud|سُعُود|saoud
said|سَعِيد|saeed saied
sultan|سُلْطَان|
salman|سَلْمَان|
fahd|فَهْد|fahad
faisal|فَيْصَل|faysal
turki|تُرْكِي|
nasser|نَاصِر|nasir naser
bandar|بَنْدَر|
majid|مَاجِد|majed
mazen|مَازِن|mazin
rakan|رَاكَان|
rayan|رَيَّان|ryan rayyan
ziyad|زِيَاد|ziad zeyad
zaid|زَيْد|zayd zayed
tariq|طَارِق|tarek tareq
talal|طَلَال|
hamza|حَمْزَة|hamzah
hamad|حَمَد|
hamid|حَامِد|hamed
hudhaifa|حُذَيْفَة|huzaifa hudhayfah huthaifa
anas|أَنَس|
bilal|بِلَال|belal
bader|بَدْر|badr
bassam|بَسَّام|
bara|الْبَرَاء|albara baraa
jaber|جَابِر|jabir
jamal|جَمَال|gamal
iyad|إِيَاد|eyad
imran|عِمْرَان|emran
ammar|عَمَّار|
amr|عَمْرو|amro
ameen|أَمِين|amin
amir|أَمِير|ameer
usama|أُسَامَة|osama
usaid|أُسَيْد|
muadh|مُعَاذ|moaz muaz moath muath
musab|مُصْعَب|mosab musaab
muawiya|مُعَاوِيَة|muawiyah
mustafa|مُصْطَفَى|mostafa
malik|مَالِك|malek
marwan|مَرْوَان|
mishari|مِشَارِي|meshari
mohannad|مُهَنَّد|muhannad
nawaf|نَوَّاف|
nayef|نَايِف|naif
walid|وَلِيد|waleed
yasser|يَاسِر|yasir
yazan|يَزَن|yazen
yazid|يَزِيد|yazeed
rashid|رَاشِد|rashed
raed|رَائِد|
sami|سَامِي|
samir|سَمِير|sameer
suhaib|صُهَيْب|sohaib
abdulhadi|عَبْدُ الْهَادِي|
adel|عَادِل|adil
fares|فَارِس|faris
karim|كَرِيم|kareem
layth|لَيْث|laith
hisham|هِشَام|hesham
wael|وَائِل|
maryam|مَرْيَم|mariam maryem meryem
fatima|فَاطِمَة|fatimah fatma
aisha|عَائِشَة|aesha ayesha aysha
khadija|خَدِيجَة|khadijah
zainab|زَيْنَب|zaynab zeinab
ruqayya|رُقَيَّة|ruqayyah ruqaya
umkulthum|أُمّ كُلْثُوم|
hafsa|حَفْصَة|hafsah
asma|أَسْمَاء|asmaa
sumayya|سُمَيَّة|sumaya sumayyah
safiya|صَفِيَّة|safiyyah safia
juwayriya|جُوَيْرِيَة|
hajar|هَاجَر|hagar
sara|سَارَة|sarah
asiya|آسِيَة|asya
bushra|بُشْرَى|
iman|إِيمَان|eman
amal|أَمَل|
amani|أَمَانِي|
amina|آمِنَة|aminah
arwa|أَرْوَى|
aya|آيَة|ayah
alaa|آلَاء|ala
basma|بَسْمَة|
bayan|بَيَان|
tala|تَالَا|
jana|جَنَى|
janna|جَنَّة|jannah
judi|جُودِي|joody
joud|جُود|jude
hala|هَالَة|
haneen|حَنِين|hanin
hour|حُور|hoor
halima|حَلِيمَة|haleema
khawla|خَوْلَة|
dana|دَانَة|
duaa|دُعَاء|doaa
dima|دِيمَة|deema
rana|رَنَا|
rahaf|رَهَف|
rahma|رَحْمَة|rahmah
rawan|رَوَان|
reem|رِيم|rim
rima|رِيمَا|reema
razan|رَزَان|
zahra|زَهْرَة|
salma|سَلْمَى|
salwa|سَلْوَى|
samar|سَمَر|
sama|سَمَا|
sidra|سِدْرَة|
sham|شَام|
shahd|شَهْد|shahad
shaimaa|شَيْمَاء|shaima
taiba|طَيِّبَة|tayba
abeer|عَبِير|abir
afnan|أَفْنَان|
ghada|غَادَة|
ghala|غَلَا|
farah|فَرَح|
lama|لَمَى|
layan|لَيَان|
layla|لَيْلَى|laila leila
lina|لِينَا|leena
lujain|لُجَيْن|loujain
lulwa|لُؤْلُؤَة|
manal|مَنَال|
malak|مَلَك|
mona|مُنَى|muna
mawadda|مَوَدَّة|
nada|نَدَى|
nour|نُور|noor nur
noura|نُورَة|nora norah
hana|هَنَاء|hanaa
hind|هِنْد|
huda|هُدَى|hoda
haya|هَيَا|
wijdan|وِجْدَان|
ward|وَرْد|
yasmin|يَاسْمِين|yasmine yasmeen jasmine
yara|يَارَا|
"""


def spelling(name: str) -> str:
    """One form for the ways a family may type the same name. The app does the same
    (TutorLines.spelling), and a test compares the two through names.json."""
    name = _MARKS.sub("", name).lower().translate(str.maketrans("أإآٱىة", "اااايه"))
    return re.sub(r"[\s\-']", "", name)


# file name -> the name with its vowel marks
NAMES: dict[str, str] = {}
# every spelling -> file name
SPELLINGS: dict[str, str] = {}
for _row in _LIST.strip().splitlines():
    _id, _ar, _others = _row.split("|")
    if _id in NAMES:
        raise ValueError(f"twice: {_id}")
    NAMES[_id] = _ar
    for _s in (_id, _ar, *_others.split()):
        if SPELLINGS.setdefault(spelling(_s), _id) != _id:
            raise ValueError(f"{_s} is both {_id} and {SPELLINGS[spelling(_s)]}")
