-- Testy integritních omezení: každý příkaz musí skončit chybou.
-- Spouštět po 3.1_ddl.sql a 3.2_dml.sql; na konci ROLLBACK.
SET DEFINE OFF
-- IO2: nepovolená přístupnost
UPDATE filmy SET pristupnost = 13 WHERE nazev = 'Lví srdce';
-- IO7: člen bez data registrace
INSERT INTO zakaznici (jmeno, prijmeni, email, cislo_karty) VALUES ('Test', 'Testový', 'test@test.cz', 'CM99999');
-- IO9: překryv obsazení sálu
INSERT INTO obsazeni_salu (sal_id, zacatek, konec, typ)
SELECT sal_id, TO_DATE('2026-10-10 13:30','YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-10 15:00','YYYY-MM-DD HH24:MI'), 'R'
FROM saly WHERE nazev = 'Sál 3';
-- IO11: druhá vstupenka na stejné sedadlo stejné projekce
INSERT INTO vstupenky (obsazeni_id, sal_id, rada, cislo, tarif_id, cas_prodeje)
SELECT obsazeni_id, sal_id, rada, cislo, tarif_id, cas_prodeje FROM vstupenky WHERE ROWNUM = 1;
-- IO14: projekce v technologii, kterou sál nepodporuje (Sál 6 má jen 2D)
INSERT INTO obsazeni_salu (sal_id, zacatek, konec, typ)
SELECT sal_id, TO_DATE('2026-11-01 10:00','YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-01 12:30','YYYY-MM-DD HH24:MI'), 'P'
FROM saly WHERE nazev = 'Sál 6';
INSERT INTO projekce (obsazeni_id, film_id, technologie_id, jazykova_verze_id)
VALUES (s_obsazeni_salu.CURRVAL, (SELECT film_id FROM filmy WHERE nazev = 'Cesta domů'),
        (SELECT technologie_id FROM technologie WHERE nazev = 'IMAX'),
        (SELECT jazykova_verze_id FROM jazykove_verze WHERE kod = 'CZ'));
-- IO17: prodej většího množství, než je na skladě
INSERT INTO prodeje (polozka_id, sklad_id, mnozstvi, cas)
SELECT polozka_id, sklad_id, mnozstvi + 1, SYSDATE FROM zasoby WHERE ROWNUM = 1;
-- IO6: překrývající se platnost ceny
INSERT INTO ceny (tarif_id, technologie_id, typ_dne, castka, platnost_od)
SELECT tarif_id, technologie_id, typ_dne, 999, DATE '2026-10-15' FROM ceny WHERE ROWNUM = 1;
ROLLBACK;
