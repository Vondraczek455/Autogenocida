# Informační systém multikina CineMax

| | |
|---|---|
| **Název projektu** | Informační systém multikina (téma č. 47) |
| **Jméno a příjmení** | Vojtěch Vondráček |
| **Kód studenta** | ST72591 |
| **Předmět** | KIT/BDAS1 – Databázové systémy 1 |
| **Akademický rok** | 2026/2027 |

## Kontrolní tabulka výstupů

| Hotovo | Kapitola | Soubor |
|:---:|---|---|
| [x] | 1.1 Scénář (250–350 slov, entity tučně, atributy kurzívou) | `1_analyza/1.1_scenar.md` |
| [x] | 1.1.1 Podniková pravidla SP a PP | `1_analyza/1.1.1_podnikova_pravidla.md` |
| [x] | 1.1.2 Integritní omezení IO | `1_analyza/1.1.2_integritni_omezeni.md` |
| [ ] | 2.1 ERD z Data Modeleru (obrázek) | `2_navrh/ERD/` |
| [x] | 2.1.1 Diskuze smyček | `2_navrh/2.1.1_diskuze_smycek.md` |
| [ ] | 2.2 Relační model z Data Modeleru (obrázek) | `2_navrh/relacni_model/` |
| [x] | 2.2 Popis transformace | `2_navrh/relacni_model/popis_transformace.md` |
| [x] | 3.1 Finální sloučený DDL skript | `3_implementace/3.1_ddl.sql` |
| [x] | 3.1 Doprovodný popis | `3_implementace/3.1_popis.md` |
| [ ] | 3.1 Datový slovník a fyzický model z Data Modeleru | `3_implementace/datovy_slovnik/` |
| [x] | 3.2 DML skript (min. 20 / 10 záznamů) | `3_implementace/3.2_dml.sql` |
| [x] | 4 Dotazy D1–D30 | `4_dotazy/dotazy.sql` |
| [x] | 5 Závěr | `5_zaver/zaver.md` |
| [ ] | Soubor .dmd včetně generované složky | `prilohy/DataModeler/` |
| [x] | Ostatní přílohy (generátor dat, testy IO) | `prilohy/ostatni/` |

## Spuštění
1. `3_implementace/3.1_ddl.sql` – vytvoří sekvence, tabulky, indexy a triggery.
2. `3_implementace/3.2_dml.sql` – naplní data.
3. `4_dotazy/dotazy.sql` – dotazy D1–D30 (D28–D30 se vrací `ROLLBACK`).
4. Volitelně `prilohy/ostatni/test_io.sql` – ověření, že IO odmítnou chybná data.
