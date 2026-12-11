#!/usr/bin/env python3
"""Pomocný generátor DML skriptu 3_implementace/3.2_dml.sql.

Generuje deterministická (seed) testovací data tak, aby splňovala všechna
integritní omezení z DDL skriptu a pokrývala případy pro dotazy D1–D30.
Spuštění: python3 generuj_dml.py > ../../3_implementace/3.2_dml.sql
"""
import random
from datetime import datetime, timedelta, date

random.seed(47)
out = []
w = out.append


def q(s):
    return "NULL" if s is None else "'" + str(s).replace("'", "''") + "'"


def d(x):
    return f"DATE '{x:%Y-%m-%d}'" if x else "NULL"


def dt(x):
    return f"TO_DATE('{x:%Y-%m-%d %H:%M}', 'YYYY-MM-DD HH24:MI')"


def sec(t):
    w("\n-- ---------------------------------------------------------------------")
    w(f"-- {t}")
    w("-- ---------------------------------------------------------------------")


w("""-- =====================================================================
-- Zápočtový projekt: Informační systém multikina CineMax
-- DML skript pro naplnění tabulek daty (Oracle Database 19c)
--
-- Předpoklady: ve schématu je spuštěn DDL skript 3.1_ddl.sql a tabulky
-- jsou prázdné. Skript spouštějte v SQL Developeru jako skript (F5).
--
-- Hodnoty primárních klíčů se nevyplňují, doplní je výchozí hodnota
-- sloupce ze sekvence s_<tabulka>. Cizí klíče se dohledávají poddotazem
-- podle unikátních hodnot (název, e-mail, sál + začátek), u supertypu
-- obsazení sálu a u rezervace se klíč získá pomocí CURRVAL.
-- Cenu vstupenky a cenu prodeje občerstvení doplňují triggery (PP6, PP8).
-- Číselníky mají alespoň 10 záznamů, ostatní tabulky alespoň 20.
-- Data jsou vygenerována skriptem prilohy/ostatni/generuj_dml.py.
-- =====================================================================
SET DEFINE OFF
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI';""")

# ------------------------------------------------------------------ číselníky
sec("1. Číselníky")
distributori = [("Falcon", "25661442"), ("Bontonfilm", "60193425"), ("CinemArt", "41190807"),
                ("Forum Film Czech", "26762757"), ("Aerofilms", "26133555"),
                ("Warner Bros. Czech", "27101495"), ("Vertical Entertainment", "28197453"),
                ("Hollywood Classic", "61499552"), ("Film Europe", "27391876"),
                ("Artcam Films", "45307377"), ("Pilot Film", "24816451"), ("Bioscop", "26739747")]
for n, i in distributori:
    w(f"INSERT INTO distributori (nazev, ico) VALUES ({q(n)}, {q(i)});")
zanry = ["Drama", "Komedie", "Akční", "Animovaný", "Horor", "Sci-fi", "Dokumentární",
         "Romantický", "Thriller", "Fantasy", "Krimi", "Muzikál"]
for z in zanry:
    w(f"INSERT INTO zanry (nazev) VALUES ({q(z)});")
jazyky = [("CZ", "Český dabing"), ("OT-CZ", "Originální znění s českými titulky"),
          ("OT-EN", "Originální znění s anglickými titulky"), ("SK", "Slovenský dabing"),
          ("OT", "Originální znění bez titulků"), ("CZ-SDH", "Český dabing s titulky pro neslyšící"),
          ("EN", "Anglický dabing"), ("OT-SK", "Originální znění se slovenskými titulky"),
          ("CZ-AD", "Český dabing s audiopopisem"), ("DE-CZ", "Německé znění s českými titulky")]
for k, n in jazyky:
    w(f"INSERT INTO jazykove_verze (kod, nazev) VALUES ({q(k)}, {q(n)});")
tech = [("2D", "Klasická digitální projekce"), ("3D", "Stereoskopická projekce s brýlemi"),
        ("IMAX", "Velkoformátová projekce IMAX"), ("4DX", "Pohyblivá sedadla a efekty"),
        ("Dolby Atmos", "Prostorový zvuk Dolby Atmos"), ("IMAX 3D", "Velkoformátová 3D projekce"),
        ("ScreenX", "Panoramatická projekce na boční stěny"),
        ("Dolby Cinema", "Laserová projekce Dolby Vision a zvuk Atmos"),
        ("HFR", "Projekce s vysokou snímkovou frekvencí"), ("Laser 8K", "Laserová projekce v rozlišení 8K")]
for n, p in tech:
    w(f"INSERT INTO technologie (nazev, popis) VALUES ({q(n)}, {q(p)});")
tarify = [("Dospělý", "Základní vstupné"), ("Student", "Studenti do 26 let s průkazem"),
          ("Senior", "Osoby nad 65 let"), ("Dítě", "Děti do 15 let"),
          ("ZTP", "Držitelé průkazu ZTP a ZTP/P"), ("Rodinný", "Dva dospělí a dvě děti"),
          ("Skupina", "Skupiny nad 10 osob"), ("Člen klubu", "Členové věrnostního programu"),
          ("Noční", "Projekce po 22. hodině"), ("Zaměstnanec", "Zaměstnanci kina")]
for n, p in tarify:
    w(f"INSERT INTO tarify (nazev, popis) VALUES ({q(n)}, {q(p)});")

# ------------------------------------------------------------------ filmy
sec("2. Filmy a jejich žánry")
# nazev, orig, rok, delka, pristupnost, od, do, distributor, zanry
F = [
    ("Duna: Část třetí", "Dune: Part Three", 2026, 165, 12, date(2026, 9, 1), date(2026, 11, 30), "Warner Bros. Czech", ["Sci-fi", "Akční"]),
    ("Poslední léto", None, 2026, 105, 12, date(2026, 9, 1), date(2026, 11, 30), "Falcon", ["Drama", "Romantický"]),
    ("Vnitřní hlas 3", "Inner Voice 3", 2026, 98, 0, date(2026, 9, 1), date(2026, 11, 30), "Forum Film Czech", ["Animovaný", "Komedie"]),
    ("Lví srdce", "Lionheart", 2026, 92, 0, date(2026, 9, 10), date(2026, 11, 30), "Falcon", ["Animovaný", "Fantasy"]),
    ("Noční směna", "Night Shift", 2025, 112, 18, date(2026, 9, 1), date(2026, 11, 30), "Vertical Entertainment", ["Horor", "Thriller"]),
    ("Pražský případ", None, 2026, 118, 15, date(2026, 9, 1), date(2026, 11, 30), "Bontonfilm", ["Krimi", "Thriller"]),
    ("Tichý přístav", None, 2026, 101, 12, date(2026, 9, 1), date(2026, 11, 30), "Falcon", ["Drama"]),
    ("Hvězdná brána", "Stargate Reborn", 2026, 142, 12, date(2026, 9, 15), date(2026, 11, 30), "CinemArt", ["Sci-fi", "Fantasy"]),
    ("Rychlá jízda 12", "Fast Ride 12", 2026, 138, 12, date(2026, 9, 1), date(2026, 11, 30), "CinemArt", ["Akční"]),
    ("Babička na cestách", None, 2026, 96, 0, date(2026, 9, 1), date(2026, 11, 30), "Bontonfilm", ["Komedie"]),
    ("Paměť oceánu", "Ocean Memory", 2025, 88, 0, date(2026, 9, 1), date(2026, 11, 30), "Aerofilms", ["Dokumentární"]),
    ("Zlatý věk", None, 2026, 124, 12, date(2026, 10, 1), date(2026, 11, 30), "Falcon", ["Drama", "Muzikál"]),
    ("Stín nad městem", "Shadow over the City", 2026, 115, 15, date(2026, 9, 1), date(2026, 11, 30), "Forum Film Czech", ["Krimi", "Akční"]),
    ("Pařížské noci", "Nuits de Paris", 2025, 109, 15, date(2026, 9, 1), date(2026, 11, 30), "Artcam Films", ["Romantický", "Drama"]),
    ("Kosmická odysea", "Cosmic Odyssey", 2026, 151, 12, date(2026, 9, 1), date(2026, 11, 30), "Warner Bros. Czech", ["Sci-fi"]),
    ("Klára a drak", None, 2026, 90, 0, date(2026, 9, 1), date(2026, 11, 30), "Bontonfilm", ["Fantasy", "Komedie"]),
    ("Hlasy z ticha", "Voices from Silence", 2025, 94, 12, date(2026, 9, 1), date(2026, 11, 30), "Film Europe", ["Dokumentární", "Drama"]),
    ("Poslední výstřel", "Last Shot", 2026, 127, 15, date(2026, 9, 1), date(2026, 11, 30), "Hollywood Classic", ["Akční", "Thriller"]),
    ("Cesta domů", None, 2026, 107, 0, date(2026, 9, 1), date(2026, 11, 30), "Pilot Film", ["Drama"]),
    ("Smích a slzy", None, 2026, 99, 12, date(2026, 9, 1), date(2026, 11, 30), "Falcon", ["Komedie", "Drama"]),
    # filmy bez projekce (nasazení až od prosince) – pro negativní dotazy
    ("Zimní pohádka", None, 2026, 95, 0, date(2026, 12, 18), date(2027, 1, 31), "Bontonfilm", ["Fantasy"]),
    ("Ledová stopa", "Ice Trail", 2026, 121, 15, date(2026, 12, 25), None, "CinemArt", ["Thriller", "Krimi"]),
]
films = {}
for f in F:
    n, o, r, dl, p, od, do, dist, zz = f
    films[n] = f
    w(f"INSERT INTO filmy (nazev, originalni_nazev, rok_vydani, delka_min, pristupnost, nasazen_od, nasazen_do, distributor_id)\n"
      f"  VALUES ({q(n)}, {q(o)}, {r}, {dl}, {p}, {d(od)}, {d(do)}, (SELECT distributor_id FROM distributori WHERE nazev = {q(dist)}));")
for f in F:
    for z in f[8]:
        w(f"INSERT INTO filmy_zanry (film_id, zanr_id) VALUES ((SELECT film_id FROM filmy WHERE nazev = {q(f[0])}), (SELECT zanr_id FROM zanry WHERE nazev = {q(z)}));")

# ------------------------------------------------------------------ sály
sec("3. Sály, jejich technologie a sedadla")
saly = []
for i in range(1, 17):
    saly.append((f"Sál {i}", 1 if i <= 8 else 2, date(2015, 3, 1) if i <= 12 else date(2021, 9, 1)))
saly += [("IMAX", 0, date(2018, 6, 1)), ("4DX", 0, date(2019, 11, 15)),
         ("VIP Lounge", 3, date(2022, 2, 1)), ("Kinokavárna", 3, date(2023, 5, 1))]
sal_tech = {}
for n, p, o in saly:
    w(f"INSERT INTO saly (nazev, patro, datum_otevreni) VALUES ({q(n)}, {p}, {d(o)});")
for n, _, _ in saly:
    if n == "IMAX":
        t = ["2D", "3D", "IMAX", "IMAX 3D", "Dolby Atmos"]
    elif n == "4DX":
        t = ["2D", "3D", "4DX"]
    elif n in ("Sál 1", "Sál 2"):
        t = ["2D", "3D", "Dolby Atmos", "Dolby Cinema"]
    elif n in ("Sál 3", "Sál 4", "Sál 5"):
        t = ["2D", "3D"]
    else:
        t = ["2D"]
    sal_tech[n] = t
    for x in t:
        w(f"INSERT INTO saly_technologie (sal_id, technologie_id) VALUES ((SELECT sal_id FROM saly WHERE nazev = {q(n)}), (SELECT technologie_id FROM technologie WHERE nazev = {q(x)}));")
ROWS, SEATS = 6, 10
w(f"""-- sedadla se generují pro všechny sály: {ROWS} řad po {SEATS} místech, poslední řada je VIP
INSERT INTO sedadla (sal_id, rada, cislo, vip)
SELECT s.sal_id, r.rada, c.cislo, CASE WHEN r.rada = {ROWS} THEN 'A' ELSE 'N' END
FROM saly s
CROSS JOIN (SELECT LEVEL AS rada FROM dual CONNECT BY LEVEL <= {ROWS}) r
CROSS JOIN (SELECT LEVEL AS cislo FROM dual CONNECT BY LEVEL <= {SEATS}) c;""")

# ------------------------------------------------------------------ ceník
sec("4. Ceník – historie cen (do 30. 9. 2026 a od 1. 10. 2026)")
base = {"2D": 160, "3D": 200, "IMAX": 260, "4DX": 290, "Dolby Atmos": 190, "IMAX 3D": 290}
koef = {"Dospělý": 1.0, "Student": 0.8, "Senior": 0.7, "Dítě": 0.65, "Člen klubu": 0.85}
cenik = {}
for t, b in base.items():
    for tf, k in koef.items():
        for typ, prip in (("P", 0), ("V", 20)):
            stara = round(b * k + prip)
            nova = stara + 10
            cenik[(t, tf, typ, 0)] = stara
            cenik[(t, tf, typ, 1)] = nova
            for c, od, do in ((stara, date(2026, 1, 1), date(2026, 9, 30)), (nova, date(2026, 10, 1), None)):
                w(f"INSERT INTO ceny (tarif_id, technologie_id, typ_dne, castka, platnost_od, platnost_do) VALUES "
                  f"((SELECT tarif_id FROM tarify WHERE nazev = {q(tf)}), (SELECT technologie_id FROM technologie WHERE nazev = {q(t)}), "
                  f"{q(typ)}, {c}, {d(od)}, {d(do)});")

# ------------------------------------------------------------------ zákazníci
sec("5. Zákazníci a festivaly")
Z = [("Jan", "Novák"), ("Jana", "Dvořáková"), ("Petr", "Svoboda"), ("Lucie", "Černá"),
     ("Tomáš", "Procházka"), ("Eva", "Kučerová"), ("Martin", "Veselý"), ("Kateřina", "Horáková"),
     ("Jakub", "Němec"), ("Tereza", "Marková"), ("Lukáš", "Pokorný"), ("Veronika", "Pospíšilová"),
     ("Ondřej", "Hájek"), ("Barbora", "Jelínková"), ("David", "Král"), ("Michaela", "Růžičková"),
     ("Filip", "Beneš"), ("Klára", "Fialová"), ("Vojtěch", "Sedláček"), ("Anna", "Doležalová"),
     ("Pavel", "Zeman"), ("Markéta", "Kolářová"), ("Adam", "Navrátil"), ("Simona", "Čermáková"),
     ("Radek", "Urban")]
zak = []
import unicodedata


def ascii_(s):
    return unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()


for i, (j, p) in enumerate(Z, 1):
    email = f"{ascii_(j)}.{ascii_(p)}@email.cz"
    tel = None if i % 6 == 0 else f"+420 6{random.randint(0, 99):02d} {random.randint(100, 999)} {random.randint(100, 999)}"
    clen = i % 3 != 0
    karta = f"CM{10000 + i}" if clen else None
    reg = date(2023, 1, 1) + timedelta(days=random.randint(0, 1200)) if clen else None
    zak.append(email)
    w(f"INSERT INTO zakaznici (jmeno, prijmeni, email, telefon, cislo_karty, datum_registrace) VALUES "
      f"({q(j)}, {q(p)}, {q(email)}, {q(tel)}, {q(karta)}, {d(reg)});")

FEST = [("Febiofest", 33, date(2026, 3, 19), date(2026, 3, 26)),
        ("Febiofest", 34, date(2027, 3, 18), date(2027, 3, 25)),
        ("Jeden svět", 28, date(2026, 3, 5), date(2026, 3, 13)),
        ("Anifilm", 17, date(2026, 5, 5), date(2026, 5, 10)),
        ("Fresh Film Fest", 22, date(2026, 8, 20), date(2026, 8, 25)),
        ("Mezipatra", 27, date(2026, 11, 5), date(2026, 11, 14)),
        ("Ji.hlava", 30, date(2026, 10, 20), date(2026, 10, 25)),
        ("Finále Plzeň", 59, date(2026, 4, 24), date(2026, 4, 30)),
        ("Dny evropského filmu", 33, date(2026, 4, 9), date(2026, 4, 19)),
        ("Festival francouzského filmu", 29, date(2026, 11, 19), date(2026, 11, 25)),
        ("Pardubický filmový podzim", 5, date(2026, 10, 8), date(2026, 10, 11)),
        ("Pardubický filmový podzim", 4, date(2025, 10, 9), date(2025, 10, 12)),
        ("Noc hororů", 12, date(2026, 10, 30), date(2026, 10, 31)),
        ("Noc hororů", 11, date(2025, 10, 31), date(2025, 11, 1)),
        ("Týden vědy na plátně", 8, date(2026, 11, 2), date(2026, 11, 8)),
        ("Kino na hranici", 28, date(2026, 4, 27), date(2026, 5, 3)),
        ("Be2Can", 14, date(2026, 9, 10), date(2026, 9, 20)),
        ("LFŠ Uherské Hradiště", 52, date(2026, 7, 24), date(2026, 8, 2)),
        ("Zlín Film Festival", 66, date(2026, 5, 29), date(2026, 6, 4)),
        ("Animánie", 9, date(2026, 11, 20), date(2026, 11, 22))]
for n, r, od, do in FEST:
    w(f"INSERT INTO festivaly (nazev, rocnik, datum_od, datum_do) VALUES ({q(n)}, {r}, {d(od)}, {d(do)});")


def fest_for(day, film):
    cand = [(n, r) for n, r, od, do in FEST if od <= day <= do]
    return cand[0] if cand else None


# ------------------------------------------------------------------ obsazení
sec("6. Obsazení sálů – projekce (subtyp PROJEKCE)")
days = [date(2026, 9, 18), date(2026, 9, 19), date(2026, 10, 9), date(2026, 10, 10),
        date(2026, 10, 21), date(2026, 10, 31), date(2026, 11, 6), date(2026, 11, 14),
        date(2026, 11, 20), date(2026, 11, 21)]
proj_halls = ["Sál 1", "Sál 2", "Sál 3", "Sál 4", "Sál 6", "IMAX", "4DX"]
slots = [(13, 0), (16, 30), (20, 0)]
lang_for = ["CZ", "OT-CZ", "CZ", "OT-CZ", "CZ-SDH", "SK", "OT-EN"]
playable = [n for n in films if films[n][5] < date(2026, 12, 1)]
P = []  # (sal, start, end, film, tech, lang, fest)
must = [  # ručně zvolené projekce pro dotazy D3/D4
    ("Sál 3", datetime(2026, 10, 10, 13, 0), "Vnitřní hlas 3", "3D", "CZ"),
    ("Sál 4", datetime(2026, 11, 21, 13, 0), "Lví srdce", "2D", "CZ"),
    ("Sál 6", datetime(2026, 10, 9, 16, 30), "Poslední léto", "2D", "CZ"),
    ("Sál 6", datetime(2026, 11, 14, 20, 0), "Tichý přístav", "2D", "CZ"),
    ("IMAX", datetime(2026, 9, 19, 16, 30), "Duna: Část třetí", "IMAX", "OT-CZ"),
    ("4DX", datetime(2026, 10, 31, 20, 0), "Noční směna", "4DX", "OT-CZ"),
    ("Sál 1", datetime(2026, 11, 20, 20, 0), "Pařížské noci", "2D", "OT-CZ"),
]
used = set()
for s, st, f, t, l in must:
    used.add((s, st))
    P.append((s, st, f, t, l))
i = 0
while len(P) < 42:
    day = days[i % len(days)]
    hall = proj_halls[(i * 3 + i // len(days)) % len(proj_halls)]
    h, m = slots[(i // 2) % 3]
    i += 1
    st = datetime(day.year, day.month, day.day, h, m)
    if (hall, st) in used:
        continue
    cand = [n for n in playable if films[n][5] <= day and (films[n][6] is None or day <= films[n][6])
            and n not in ("Vnitřní hlas 3", "Lví srdce")]
    f = random.choice(cand)
    ts = [x for x in sal_tech[hall] if x in base]
    t = random.choice(ts)
    used.add((hall, st))
    P.append((hall, st, f, t, random.choice(lang_for)))
proj = []
for hall, st, f, t, l in P:
    end = st + timedelta(minutes=films[f][3] + 20)
    fe = fest_for(st.date(), f)
    proj.append((hall, st, end, f, t, l, fe))
    w(f"INSERT INTO obsazeni_salu (sal_id, zacatek, konec, typ) VALUES ((SELECT sal_id FROM saly WHERE nazev = {q(hall)}), {dt(st)}, {dt(end)}, 'P');")
    fs = (f"(SELECT festival_id FROM festivaly WHERE nazev = {q(fe[0])} AND rocnik = {fe[1]})" if fe else "NULL")
    w(f"INSERT INTO projekce (obsazeni_id, film_id, technologie_id, jazykova_verze_id, festival_id) VALUES (s_obsazeni_salu.CURRVAL, "
      f"(SELECT film_id FROM filmy WHERE nazev = {q(f)}), (SELECT technologie_id FROM technologie WHERE nazev = {q(t)}), "
      f"(SELECT jazykova_verze_id FROM jazykove_verze WHERE kod = {q(l)}), {fs});")

sec("7. Obsazení sálů – pronájmy (subtyp PRONAJEM)")
ucely = ["Firemní promítání pro zaměstnance", "Narozeninová oslava", "Školní projekce", "Prezentace produktu",
         "Soukromá premiéra", "Teambuilding", "Svatební promítání", "Konference", "Herní turnaj na plátně",
         "Vánoční večírek"]
pron_halls = ["Sál 9", "Sál 10", "Sál 12", "Sál 15", "VIP Lounge", "Kinokavárna", "Sál 1", "Sál 2"]
for k in range(22):
    hall = pron_halls[k % len(pron_halls)]
    day = date(2026, 9, 5) + timedelta(days=4 * k)
    st = datetime(day.year, day.month, day.day, 9, 0)
    end = st + timedelta(hours=random.choice([2, 3, 4]))
    osoby = random.randint(10, 120)
    cena = osoby * 150 + 3000
    em = zak[(k * 7) % 22 + 2]
    w(f"INSERT INTO obsazeni_salu (sal_id, zacatek, konec, typ) VALUES ((SELECT sal_id FROM saly WHERE nazev = {q(hall)}), {dt(st)}, {dt(end)}, 'R');")
    w(f"INSERT INTO pronajmy (obsazeni_id, zakaznik_id, ucel, pocet_osob, cena) VALUES (s_obsazeni_salu.CURRVAL, "
      f"(SELECT zakaznik_id FROM zakaznici WHERE email = {q(em)}), {q(ucely[k % len(ucely)])}, {osoby}, {cena});")

# ------------------------------------------------------------------ rezervace a vstupenky
sec("8. Rezervace, rezervovaná sedadla a vstupenky")


def pref(hall, st):
    return (f"(SELECT obsazeni_id FROM obsazeni_salu WHERE sal_id = (SELECT sal_id FROM saly WHERE nazev = {q(hall)}) "
            f"AND zacatek = {dt(st)})")


def zref(em):
    return "NULL" if em is None else f"(SELECT zakaznik_id FROM zakaznici WHERE email = {q(em)})"


taken = {}


def free_seat(pi):
    s = taken.setdefault(pi, set())
    while True:
        r, c = random.randint(1, ROWS), random.randint(1, SEATS)
        if (r, c) not in s:
            s.add((r, c))
            return r, c


def ticket(pi, em, tarif, rez=False, kontrola=True):
    hall, st, end = proj[pi][0], proj[pi][1], proj[pi][2]
    r, c = seat_cache.pop() if rez else free_seat(pi)
    prodej = st - timedelta(minutes=45 if rez else random.choice([20, 90, 60 * 24, 60 * 72]))
    kon = st - timedelta(minutes=random.choice([5, 10, 15])) if kontrola else None
    w(f"INSERT INTO vstupenky (obsazeni_id, sal_id, rada, cislo, tarif_id, rezervace_id, zakaznik_id, cas_prodeje, cas_kontroly) VALUES ("
      f"{pref(hall, st)}, (SELECT sal_id FROM saly WHERE nazev = {q(hall)}), {r}, {c}, "
      f"(SELECT tarif_id FROM tarify WHERE nazev = {q(tarif)}), {'s_rezervace.CURRVAL' if rez else 'NULL'}, {zref(em)}, "
      f"{dt(prodej)}, {dt(kon) if kon else 'NULL'});")


seat_cache = []
# rezervace: 32, z toho 21 vyzvednutých (vede k vstupence)
rez_cust = [e for e in zak[2:22]]
for k in range(32):
    pi = (k * 5 + 3) % len(proj)
    if proj[pi][3] in ("Vnitřní hlas 3", "Lví srdce") or proj[pi][4] not in base:
        pi = (pi + 1) % len(proj)
    hall, st = proj[pi][0], proj[pi][1]
    em = rez_cust[k % len(rez_cust)]
    vytv = st - timedelta(days=random.randint(1, 6), hours=random.randint(0, 5))
    plat = st - timedelta(minutes=30)
    w(f"INSERT INTO rezervace (zakaznik_id, obsazeni_id, cas_vytvoreni, platna_do) VALUES ({zref(em)}, {pref(hall, st)}, {dt(vytv)}, {dt(plat)});")
    n = 1 if k % 3 else 2
    seats = [free_seat(pi) for _ in range(n)]
    for r, c in seats:
        w(f"INSERT INTO rezervace_sedadla (rezervace_id, sal_id, rada, cislo) VALUES (s_rezervace.CURRVAL, (SELECT sal_id FROM saly WHERE nazev = {q(hall)}), {r}, {c});")
    if k % 3 != 2:  # vyzvednutá rezervace
        for r, c in seats:
            seat_cache.append((r, c))
            ticket(pi, em, random.choice(["Dospělý", "Student", "Člen klubu"]), rez=True, kontrola=(k % 7 != 0))

# speciální zákazníci pro D3 a D4
idx = {(p[0], p[1]): i for i, p in enumerate(proj)}
novak, dvorakova = zak[0], zak[1]
for hall, st in [("Sál 6", datetime(2026, 10, 9, 16, 30)), ("Sál 6", datetime(2026, 11, 14, 20, 0))]:
    ticket(idx[(hall, st)], novak, "Dospělý")
for hall, st in [("Sál 3", datetime(2026, 10, 10, 13, 0)), ("Sál 4", datetime(2026, 11, 21, 13, 0)),
                 ("IMAX", datetime(2026, 9, 19, 16, 30))]:
    ticket(idx[(hall, st)], dvorakova, "Dospělý")
ticket(idx[("Sál 3", datetime(2026, 10, 10, 13, 0))], zak[4], "Dítě")
ticket(idx[("4DX", datetime(2026, 10, 31, 20, 0))], zak[5], "Student")
ticket(idx[("Sál 1", datetime(2026, 11, 20, 20, 0))], zak[6], "Senior")
# běžný prodej na pokladně
for k in range(70):
    pi = (k * 7 + 1) % len(proj)
    if proj[pi][4] not in base:
        continue
    em = None if k % 2 else zak[2 + (k % 20)]
    tarif = ["Dospělý", "Student", "Senior", "Dítě", "Člen klubu"][k % 5]
    if films[proj[pi][3]][4] >= 15 and tarif == "Dítě":
        tarif = "Dospělý"
    ticket(pi, em, tarif, kontrola=(k % 6 != 0))

# ------------------------------------------------------------------ občerstvení
sec("9. Občerstvení – položky, sklady, zásoby a prodeje")
POL = [("Popcorn malý", "porce", 89), ("Popcorn střední", "porce", 119), ("Popcorn velký", "porce", 149),
       ("Popcorn karamelový", "porce", 139), ("Nachos se sýrovou omáčkou", "porce", 129),
       ("Coca-Cola 0,5 l", "ks", 69), ("Coca-Cola 0,75 l", "ks", 85), ("Fanta 0,5 l", "ks", 69),
       ("Neperlivá voda 0,5 l", "ks", 45), ("Pivo Pardál 0,5 l", "ks", 79), ("Hot dog", "ks", 99),
       ("M&M's 90 g", "ks", 75), ("Haribo 100 g", "ks", 59), ("Ledová káva", "ks", 89),
       ("Espresso", "ks", 55), ("Prosecco 0,2 l", "ks", 129), ("Zmrzlina Magnum", "ks", 79),
       ("Combo menu Duo", "menu", 329), ("Combo menu Rodina", "menu", 549), ("Bramborové lupínky", "ks", 65)]
for n, j, c in POL:
    w(f"INSERT INTO polozky (nazev, jednotka, cena) VALUES ({q(n)}, {q(j)}, {c});")
SKL = [("Hlavní sklad", "Suterén, místnost S01"), ("Bar přízemí", "Vstupní hala"), ("Bar 1. patro", "Foyer 1. patro"),
       ("Kiosek IMAX", "Před sálem IMAX"), ("Kiosek 4DX", "Před sálem 4DX"), ("VIP bar", "VIP Lounge, 3. patro"),
       ("Kavárna", "Kinokavárna, 3. patro"), ("Chladírna", "Suterén, místnost S03"),
       ("Sklad nápojů", "Suterén, místnost S02"), ("Mobilní stánek A", "Vstupní hala, levé křídlo"),
       ("Mobilní stánek B", "Foyer 2. patro"), ("Sklad obalů", "Suterén, místnost S04"),
       ("Výdejní okno", "Parkoviště, drive-in"), ("Festivalový stánek", "Foyer 1. patro u sálu 1"),
       ("Automat 1", "Vstupní hala u pokladen"), ("Automat 2", "Foyer 2. patro"),
       ("Bar 2. patro", "Foyer 2. patro"), ("Rezervní sklad", "Suterén, místnost S05"),
       ("Kiosek Sál 6", "Před sálem 6"), ("Sezónní stánek", "Terasa, 3. patro")]
for n, u in SKL:
    w(f"INSERT INTO sklady (nazev, umisteni) VALUES ({q(n)}, {q(u)});")
zas = []
for i, (n, _, _) in enumerate(POL):
    for s in (SKL[0][0], SKL[1 + i % 6][0]):
        zas.append((n, s))
        w(f"INSERT INTO zasoby (polozka_id, sklad_id, mnozstvi, datum_inventury) VALUES ((SELECT polozka_id FROM polozky WHERE nazev = {q(n)}), "
          f"(SELECT sklad_id FROM sklady WHERE nazev = {q(s)}), {random.choice([300, 400, 500])}, DATE '2026-09-01');")
prod_days = sorted({p[1].date() for p in proj})
for k in range(48):
    n, s = zas[(k * 3 + 1) % len(zas)]
    if n == "Bramborové lupínky":  # položka, která se zatím neprodala
        n, s = zas[0]
    day = prod_days[k % len(prod_days)]
    cas = datetime(day.year, day.month, day.day, random.choice([12, 15, 16, 19]), random.randint(0, 59))
    em = zak[2 + k % 20] if k % 4 == 0 else None
    w(f"INSERT INTO prodeje (polozka_id, sklad_id, zakaznik_id, mnozstvi, cas) VALUES ((SELECT polozka_id FROM polozky WHERE nazev = {q(n)}), "
      f"(SELECT sklad_id FROM sklady WHERE nazev = {q(s)}), {zref(em)}, {random.choice([1, 1, 2, 3])}, {dt(cas)});")

w("\nCOMMIT;")
print("\n".join(out))
