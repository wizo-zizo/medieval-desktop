"""Packs the three Bibles into data/biblia.db: the Clementine Vulgate, the Douay-Rheims (Challoner) and Figueiredo's Portuguese, all by the Vulgate's numbering.
usage: bible-pack.py VulgClementine.csv DRC.csv figueiredo.csv   (the first two from github.com/scrollmapper/bible_databases, the third from github.com/revinsoftware/biblia-figueiredo)"""
import collections, csv, json, lzma, os, re, sqlite3, sys
HERE = os.path.dirname(os.path.abspath(__file__)); BOOKS = json.load(open(f"{HERE}/../data/biblia-books.json")); OUT = f"{HERE}/../data/biblia.db"
csv.field_size_limit(10**7)
SM = "Genesis|Exodus|Leviticus|Numbers|Deuteronomy|Joshua|Judges|Ruth|I Samuel|II Samuel|I Kings|II Kings|I Chronicles|II Chronicles|Ezra|Nehemiah|Tobit|Judith|Esther|Job|Psalms|Proverbs|Ecclesiastes|Song of Solomon|Wisdom|Sirach|Isaiah|Jeremiah|Lamentations|Baruch|Ezekiel|Daniel|Hosea|Joel|Amos|Obadiah|Jonah|Micah|Nahum|Habakkuk|Zephaniah|Haggai|Zechariah|Malachi|I Maccabees|II Maccabees|Matthew|Mark|Luke|John|Acts|Romans|I Corinthians|II Corinthians|Galatians|Ephesians|Philippians|Colossians|I Thessalonians|II Thessalonians|I Timothy|II Timothy|Titus|Philemon|Hebrews|James|I Peter|II Peter|I John|II John|III John|Jude|Revelation of John".split("|")
def read(p, names):
    t = collections.defaultdict(lambda: collections.defaultdict(dict))
    with open(p, encoding="utf-8-sig") as f:
        r = csv.reader(f); h = next(r); i = [next(k for k, x in enumerate(h) if x.lower() in w) for w in (("book", "livro"), ("chapter", "cap"), ("verse", "v"), ("text", "texto"))]
        for l in r:
            if l[i[0]] in names: t[names[l[i[0]]]][int(l[i[1]])][int(l[i[2]])] = re.sub(r"\s+", " ", l[i[3]]).strip()
    return t
code = [b[0] for b in BOOKS]; assert len(code) == 73 == len(SM)
T = {"la": read(sys.argv[1], dict(zip(SM, code))), "en": read(sys.argv[2], dict(zip(SM, code))), "pt": read(sys.argv[3], {c: c for c in code})}
if os.path.exists(OUT): os.remove(OUT)
db = sqlite3.connect(OUT, isolation_level=None); db.execute("PRAGMA page_size=1024"); db.execute("CREATE TABLE book(code TEXT, lang TEXT, body BLOB, PRIMARY KEY(code, lang)) WITHOUT ROWID")
odd = collections.Counter()
for c in code:
    for l in T:
        ch = T[l][c]; n = max(T["la"][c]); chap = [[ch[k].get(v, "") for v in range(1, max([*ch[k], *T["la"][c].get(k, {0: 0})]) + 1)] if k in ch else [] for k in range(1, n + 1)]
        miss = [(k + 1, v + 1) for k, x in enumerate(chap) for v, s in enumerate(x) if not s]; odd[l] += len(miss)
        if set(ch) - set(range(1, n + 1)): print(l, c, "extra chapters", sorted(set(ch) - set(range(1, n + 1))))
        if len(miss) > 3 or any(not x for x in chap): print(l, c, len(miss), "empty", miss[:8], [k + 1 for k, x in enumerate(chap) if not x])
        db.execute("INSERT INTO book VALUES(?,?,?)", (c, l, lzma.compress(json.dumps(chap, ensure_ascii=False, separators=(",", ":")).encode(), format=lzma.FORMAT_ALONE, preset=9)))
db.execute("VACUUM"); db.close(); print({l: sum(len(v) for b in T[l].values() for v in b.values()) for l in T}, "empty", dict(odd), os.path.getsize(OUT) // 1024, "K")
