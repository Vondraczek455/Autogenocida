-- =====================================================================
-- Zápočtový projekt: Informační systém multikina CineMax
-- Výčet SQL dotazů D1–D30 (Oracle Database 19c)
--
-- Formát: Označení dotazu: "Zápis dotazu v přirozeném jazyce", kategorie
-- Předpoklad: spuštěné skripty 3.1_ddl.sql a 3.2_dml.sql.
-- Dotazy D28–D30 mění data, změny se na konci vracejí příkazem ROLLBACK.
-- =====================================================================
SET DEFINE OFF

-- D1: "Jména a e-maily zákazníků, kteří si koupili vstupenku na film distributora Falcon.", D1
SELECT DISTINCT z.jmeno, z.prijmeni, z.email
FROM zakaznici z
JOIN vstupenky v    ON v.zakaznik_id = z.zakaznik_id
JOIN projekce p     ON p.obsazeni_id = v.obsazeni_id
JOIN filmy f        ON f.film_id = p.film_id
JOIN distributori d ON d.distributor_id = f.distributor_id
WHERE d.nazev = 'Falcon'
ORDER BY z.prijmeni, z.jmeno;

-- D2: "Filmy, které dosud nemají naplánovanou žádnou projekci.", D2
SELECT f.nazev, f.nasazen_od, f.nasazen_do
FROM filmy f
WHERE NOT EXISTS (SELECT 1 FROM projekce p WHERE p.film_id = f.film_id)
ORDER BY f.nazev;

-- D3: "Zákazníci, kteří si kupovali vstupenky pouze na filmy distributora Falcon (a na filmy žádného jiného distributora).", D3
SELECT z.jmeno, z.prijmeni, z.email
FROM zakaznici z
WHERE z.zakaznik_id IN (
    SELECT v.zakaznik_id
    FROM vstupenky v
    JOIN projekce p     ON p.obsazeni_id = v.obsazeni_id
    JOIN filmy f        ON f.film_id = p.film_id
    JOIN distributori d ON d.distributor_id = f.distributor_id
    WHERE d.nazev = 'Falcon'
    MINUS
    SELECT v.zakaznik_id
    FROM vstupenky v
    JOIN projekce p     ON p.obsazeni_id = v.obsazeni_id
    JOIN filmy f        ON f.film_id = p.film_id
    JOIN distributori d ON d.distributor_id = f.distributor_id
    WHERE d.nazev <> 'Falcon');

-- D4: "Zákazníci, kteří si koupili vstupenku na všechny animované filmy.", D4
SELECT z.jmeno, z.prijmeni
FROM zakaznici z
WHERE NOT EXISTS (
    SELECT 1
    FROM filmy f
    JOIN filmy_zanry fz ON fz.film_id = f.film_id
    JOIN zanry g        ON g.zanr_id = fz.zanr_id
    WHERE g.nazev = 'Animovaný'
      AND NOT EXISTS (
          SELECT 1
          FROM vstupenky v
          JOIN projekce p ON p.obsazeni_id = v.obsazeni_id
          WHERE v.zakaznik_id = z.zakaznik_id
            AND p.film_id = f.film_id));

-- D5: "Program projekcí v říjnu 2026: začátek, název filmu a jazyková verze.", D5
SELECT o.zacatek, f.nazev AS film, j.nazev AS jazykova_verze
FROM projekce p
JOIN obsazeni_salu o  USING (obsazeni_id)
JOIN filmy f          USING (film_id)
JOIN jazykove_verze j USING (jazykova_verze_id)
WHERE o.zacatek >= DATE '2026-10-01' AND o.zacatek < DATE '2026-11-01'
ORDER BY o.zacatek;

-- D6: "Pronájmy sálů v listopadu 2026 s názvem sálu, zákazníkem a účelem.", D6
SELECT s.nazev AS sal, o.zacatek, o.konec, z.prijmeni, pr.ucel, pr.pocet_osob, pr.cena
FROM pronajmy pr
JOIN obsazeni_salu o ON o.obsazeni_id = pr.obsazeni_id
JOIN saly s          ON s.sal_id = o.sal_id
JOIN zakaznici z     ON z.zakaznik_id = pr.zakaznik_id
WHERE o.zacatek >= DATE '2026-11-01' AND o.zacatek < DATE '2026-12-01'
ORDER BY o.zacatek;

-- D7: "Množství položek na zásobě ve skladu Bar přízemí.", D7
SELECT nazev AS sklad, polozka_id, mnozstvi, datum_inventury
FROM sklady NATURAL JOIN zasoby
WHERE nazev = 'Bar přízemí'
ORDER BY polozka_id;

-- D8: "Všechny kombinace tarifů a technologií, které podporuje sál IMAX (podklad pro kontrolu úplnosti ceníku).", D8
SELECT t.nazev AS tarif, te.nazev AS technologie
FROM tarify t
CROSS JOIN technologie te
WHERE te.technologie_id IN (SELECT st.technologie_id
                            FROM saly_technologie st JOIN saly s ON s.sal_id = st.sal_id
                            WHERE s.nazev = 'IMAX')
  AND t.nazev IN ('Dospělý', 'Student', 'Senior')
ORDER BY t.nazev, te.nazev;

-- D9: "Všechny filmy s počtem naplánovaných projekcí, včetně filmů bez projekce.", D9
SELECT f.nazev, COUNT(p.obsazeni_id) AS pocet_projekci
FROM filmy f
LEFT OUTER JOIN projekce p ON p.film_id = f.film_id
GROUP BY f.nazev
ORDER BY pocet_projekci DESC, f.nazev;

-- D10: "Všechny technologie a sály, které je podporují, včetně technologií, které nepodporuje žádný sál.", D10
SELECT te.nazev AS technologie, s.nazev AS sal
FROM saly s
JOIN saly_technologie st ON st.sal_id = s.sal_id
RIGHT OUTER JOIN technologie te ON te.technologie_id = st.technologie_id
ORDER BY te.nazev, s.nazev;

-- D11: "Párování rezervací a vstupenek: rezervace bez vydané vstupenky i vstupenky prodané bez rezervace na projekce dne 9. 10. 2026.", D11
SELECT r.rezervace_id, v.vstupenka_id,
       CASE WHEN v.vstupenka_id IS NULL THEN 'nevyzvednutá rezervace'
            WHEN r.rezervace_id IS NULL THEN 'prodej bez rezervace'
            ELSE 'vyzvednutá rezervace' END AS stav
FROM (SELECT r.* FROM rezervace r JOIN obsazeni_salu o ON o.obsazeni_id = r.obsazeni_id
      WHERE TRUNC(o.zacatek) = DATE '2026-10-09') r
FULL OUTER JOIN
     (SELECT v.* FROM vstupenky v JOIN obsazeni_salu o ON o.obsazeni_id = v.obsazeni_id
      WHERE TRUNC(o.zacatek) = DATE '2026-10-09') v
  ON v.rezervace_id = r.rezervace_id
ORDER BY stav, r.rezervace_id, v.vstupenka_id;

-- D12: "Filmy, které jsou delší než průměrná délka všech filmů.", D12
SELECT nazev, delka_min
FROM filmy
WHERE delka_min > (SELECT AVG(delka_min) FROM filmy)
ORDER BY delka_min DESC;

-- D13: "Tržby z občerstvení na jednoho návštěvníka (zkontrolovanou vstupenku) v jednotlivých promítacích dnech.", D13
SELECT n.den, n.navstevnici, NVL(o.trzba, 0) AS trzba_obcerstveni,
       ROUND(NVL(o.trzba, 0) / n.navstevnici, 2) AS trzba_na_navstevnika
FROM (SELECT TRUNC(cas_kontroly) AS den, COUNT(*) AS navstevnici
      FROM vstupenky WHERE cas_kontroly IS NOT NULL
      GROUP BY TRUNC(cas_kontroly)) n
LEFT JOIN (SELECT TRUNC(cas) AS den, SUM(cena_celkem) AS trzba
           FROM prodeje GROUP BY TRUNC(cas)) o ON o.den = n.den
ORDER BY n.den;

-- D14: "Pro každý sál počet sedadel, počet podporovaných technologií a počet projekcí.", D14
SELECT s.nazev,
       (SELECT COUNT(*) FROM sedadla se WHERE se.sal_id = s.sal_id) AS pocet_sedadel,
       (SELECT COUNT(*) FROM saly_technologie st WHERE st.sal_id = s.sal_id) AS pocet_technologii,
       (SELECT COUNT(*) FROM obsazeni_salu o WHERE o.sal_id = s.sal_id AND o.typ = 'P') AS pocet_projekci
FROM saly s
ORDER BY pocet_projekci DESC, s.nazev;

-- D15: "Zákazníci, kteří mají alespoň jednu nevyzvednutou rezervaci (k rezervaci nebyla vydána vstupenka).", D15
SELECT z.jmeno, z.prijmeni, z.telefon
FROM zakaznici z
WHERE EXISTS (
    SELECT 1 FROM rezervace r
    WHERE r.zakaznik_id = z.zakaznik_id
      AND NOT EXISTS (SELECT 1 FROM vstupenky v WHERE v.rezervace_id = r.rezervace_id))
ORDER BY z.prijmeni;

-- D16: "E-maily zákazníků, kteří si v říjnu 2026 pronajali sál nebo vytvořili rezervaci (seznam pro rozeslání dotazníku).", D16
SELECT z.email
FROM zakaznici z JOIN pronajmy p ON p.zakaznik_id = z.zakaznik_id
JOIN obsazeni_salu o ON o.obsazeni_id = p.obsazeni_id
WHERE o.zacatek >= DATE '2026-10-01' AND o.zacatek < DATE '2026-11-01'
UNION
SELECT z.email
FROM zakaznici z JOIN rezervace r ON r.zakaznik_id = z.zakaznik_id
WHERE r.cas_vytvoreni >= DATE '2026-10-01' AND r.cas_vytvoreni < DATE '2026-11-01'
ORDER BY 1;

-- D17: "Členové věrnostního programu, kteří si nikdy (jako identifikovaný zákazník) nekoupili občerstvení.", D17
SELECT zakaznik_id, jmeno, prijmeni FROM zakaznici WHERE cislo_karty IS NOT NULL
MINUS
SELECT z.zakaznik_id, z.jmeno, z.prijmeni
FROM zakaznici z JOIN prodeje p ON p.zakaznik_id = z.zakaznik_id;

-- D18: "Zákazníci, kteří si koupili vstupenku i občerstvení.", D18
SELECT z.jmeno, z.prijmeni FROM zakaznici z JOIN vstupenky v ON v.zakaznik_id = z.zakaznik_id
INTERSECT
SELECT z.jmeno, z.prijmeni FROM zakaznici z JOIN prodeje p ON p.zakaznik_id = z.zakaznik_id;

-- D19: "Seznam členů věrnostního programu: iniciály, příjmení velkými písmeny, doména e-mailu a číslo karty bez prefixu doplněné nulami na 8 znaků.", D19
SELECT SUBSTR(jmeno, 1, 1) || '. ' || UPPER(prijmeni) AS clen,
       SUBSTR(email, INSTR(email, '@') + 1) AS domena,
       LPAD(REPLACE(cislo_karty, 'CM'), 8, '0') AS karta,
       LENGTH(prijmeni) AS delka_prijmeni
FROM zakaznici
WHERE cislo_karty IS NOT NULL
ORDER BY prijmeni;

-- D20: "Ceník občerstvení: cena bez DPH 12 % zaokrouhlená na haléře, cena zaokrouhlená nahoru na desetikoruny a zbytek po dělení cenou malého popcornu.", D20
SELECT nazev, cena,
       ROUND(cena / 1.12, 2) AS cena_bez_dph,
       CEIL(cena / 10) * 10 AS cena_zaokrouhlena,
       MOD(cena, 89) AS zbytek
FROM polozky
WHERE cena >= 100
ORDER BY cena DESC;

-- D21: "Členové věrnostního programu s počtem celých měsíců členství k 1. 12. 2026, dnem v týdnu registrace a datem nejbližšího výročí.", D21
SELECT jmeno, prijmeni, datum_registrace,
       TRUNC(MONTHS_BETWEEN(DATE '2026-12-01', datum_registrace)) AS mesicu_clenem,
       TO_CHAR(datum_registrace, 'Day', 'NLS_DATE_LANGUAGE=CZECH') AS den_registrace,
       ADD_MONTHS(datum_registrace,
                  12 * CEIL(MONTHS_BETWEEN(DATE '2026-12-01', datum_registrace) / 12)) AS vyroci
FROM zakaznici
WHERE datum_registrace IS NOT NULL
ORDER BY datum_registrace;

-- D22: "Souhrn rezervací: celkový počet rezervací, počet vyzvednutých a podíl nevyzvednutých rezervací v procentech.", D22
SELECT COUNT(DISTINCT r.rezervace_id) AS rezervaci,
       COUNT(DISTINCT v.rezervace_id) AS vyzvednutych,
       ROUND(100 * (COUNT(DISTINCT r.rezervace_id) - COUNT(DISTINCT v.rezervace_id))
             / COUNT(DISTINCT r.rezervace_id), 1) AS podil_nevyzvednutych_pct,
       MIN(r.cas_vytvoreni) AS prvni_rezervace,
       MAX(r.cas_vytvoreni) AS posledni_rezervace
FROM rezervace r
LEFT JOIN vstupenky v ON v.rezervace_id = r.rezervace_id;

-- D23: "Nejúspěšnější filmy: filmy s alespoň 5 prodanými vstupenkami, s návštěvností (zkontrolované vstupenky) a výnosem.", D23
SELECT f.nazev,
       COUNT(*) AS prodano,
       COUNT(v.cas_kontroly) AS navstevnost,
       SUM(v.cena) AS vynos
FROM filmy f
JOIN projekce p  ON p.film_id = f.film_id
JOIN vstupenky v ON v.obsazeni_id = p.obsazeni_id
GROUP BY f.nazev
HAVING COUNT(*) >= 5
ORDER BY vynos DESC;

-- D24: "Sály, ve kterých neproběhla žádná projekce.", D24
-- a) NOT IN
SELECT s.nazev FROM saly s
WHERE s.sal_id NOT IN (SELECT o.sal_id FROM obsazeni_salu o JOIN projekce p ON p.obsazeni_id = o.obsazeni_id)
ORDER BY s.nazev;
-- b) NOT EXISTS
SELECT s.nazev FROM saly s
WHERE NOT EXISTS (SELECT 1 FROM obsazeni_salu o JOIN projekce p ON p.obsazeni_id = o.obsazeni_id
                  WHERE o.sal_id = s.sal_id)
ORDER BY s.nazev;
-- c) LEFT JOIN s podmínkou IS NULL
SELECT s.nazev FROM saly s
LEFT JOIN (SELECT o.sal_id FROM obsazeni_salu o JOIN projekce p ON p.obsazeni_id = o.obsazeni_id) x
       ON x.sal_id = s.sal_id
WHERE x.sal_id IS NULL
ORDER BY s.nazev;

-- D25: "Srovnání výnosnosti technologií promítání od 1. 10. 2026: počet vstupenek, výnos a průměrná cena; jen technologie s výnosem nad 1 000 Kč, seřazeno podle výnosu.", D25
SELECT te.nazev AS technologie,
       COUNT(v.vstupenka_id) AS vstupenek,
       SUM(v.cena) AS vynos,
       ROUND(AVG(v.cena), 2) AS prumerna_cena
FROM technologie te
JOIN projekce p      ON p.technologie_id = te.technologie_id
JOIN obsazeni_salu o ON o.obsazeni_id = p.obsazeni_id
JOIN vstupenky v     ON v.obsazeni_id = p.obsazeni_id
WHERE o.zacatek >= DATE '2026-10-01'
GROUP BY te.nazev
HAVING SUM(v.cena) > 1000
ORDER BY vynos DESC;

-- D26: "Pohled s obsazeností projekcí: sál, začátek, film, kapacita sálu, počet prodaných vstupenek a obsazenost v procentech.", D26
CREATE OR REPLACE VIEW v_obsazenost_projekci AS
SELECT o.obsazeni_id, s.nazev AS sal, o.zacatek, f.nazev AS film,
       TO_CHAR(o.zacatek, 'HH24:MI') AS cas,
       (SELECT COUNT(*) FROM sedadla se WHERE se.sal_id = s.sal_id) AS kapacita,
       (SELECT COUNT(*) FROM vstupenky v WHERE v.obsazeni_id = o.obsazeni_id) AS prodano,
       ROUND(100 * (SELECT COUNT(*) FROM vstupenky v WHERE v.obsazeni_id = o.obsazeni_id)
             / (SELECT COUNT(*) FROM sedadla se WHERE se.sal_id = s.sal_id), 1) AS obsazenost_pct
FROM obsazeni_salu o
JOIN saly s     ON s.sal_id = o.sal_id
JOIN projekce p ON p.obsazeni_id = o.obsazeni_id
JOIN filmy f    ON f.film_id = p.film_id;

-- D27: "Průměrná obsazenost projekcí podle sálu a času začátku, jen pro projekce v listopadu 2026.", D27
SELECT sal, cas, COUNT(*) AS projekci, ROUND(AVG(obsazenost_pct), 1) AS prumerna_obsazenost_pct
FROM v_obsazenost_projekci
WHERE zacatek >= DATE '2026-11-01' AND zacatek < DATE '2026-12-01'
GROUP BY sal, cas
ORDER BY sal, cas;

-- D28: "Založ ve skladu Rezervní sklad zásobu všech položek občerstvení s nulovým množstvím.", D28
INSERT INTO zasoby (polozka_id, sklad_id, mnozstvi, datum_inventury)
SELECT p.polozka_id, s.sklad_id, 0, TRUNC(SYSDATE)
FROM polozky p
CROSS JOIN sklady s
WHERE s.nazev = 'Rezervní sklad'
  AND NOT EXISTS (SELECT 1 FROM zasoby z WHERE z.polozka_id = p.polozka_id AND z.sklad_id = s.sklad_id);

-- D29: "Zdraž o 5 % položky občerstvení, kterých se celkem prodalo alespoň 6 jednotek.", D29
UPDATE polozky
SET cena = ROUND(cena * 1.05, 0)
WHERE polozka_id IN (SELECT polozka_id FROM prodeje
                     GROUP BY polozka_id HAVING SUM(mnozstvi) >= 6);

-- D30: "Smaž tarify, na které nebyla prodána žádná vstupenka a které nemají žádnou cenu v ceníku.", D30
DELETE FROM tarify t
WHERE NOT EXISTS (SELECT 1 FROM vstupenky v WHERE v.tarif_id = t.tarif_id)
  AND NOT EXISTS (SELECT 1 FROM ceny c WHERE c.tarif_id = t.tarif_id);

-- změny z D28–D30 vracíme, data ve schématu zůstanou beze změny
ROLLBACK;
