# 5 Závěr

## Použité zdroje
- Pokyny k zápočtovému projektu KIT/BDAS1 a ukázkový projekt ProfiTaxi (Moodle UPCE).
- Přednášky a cvičení předmětu Databázové systémy 1 (Moodle UPCE).
- Oracle Database SQL Language Reference a PL/SQL Language Reference (docs.oracle.com).
- Oracle SQL Developer Data Modeler User's Guide.
- Programy a ceníky českých multikin – inspirace pro tarify, technologie a jazykové verze; seznam distributorů Unie filmových distributorů, IČO z registru ARES.

## Použité nástroje
- **Oracle SQL Developer Data Modeler** – povinný nástroj pro konceptuální (ERD, Barkerova notace) a relační model, generování DDL a datového slovníku.
- **Oracle SQL Developer** – nasazení skriptů do školního schématu, ladění dotazů a triggerů.
- **Oracle Database** (školní schéma; pro průběžné testování lokálně Oracle Database Free v kontejneru Docker) – ověření, že DDL, DML i dotazy proběhnou na čistém schématu.
- **Python** – pomocný skript `prilohy/ostatni/generuj_dml.py` pro generování konzistentních testovacích dat (desítky provázaných projekcí, rezervací a vstupenek by se ručně psaly obtížně a s chybami).
- **Git** – verzování práce v předpřipraveném repozitáři.
- **Claude (AI asistent)** – pomoc s návrhem struktury, psaním skriptů a dokumentace; výstupy byly kontrolovány spuštěním na databázi.

## Zhodnocení databáze
**Silné stránky:**
- Prodejní jednotkou je konkrétní sedadlo na konkrétní projekci; dvojí prodej je vyloučen omezením UNIQUE a dvojí rezervace triggerem.
- Supertyp obsazení sálu umožňuje jedinou kontrolou hlídat kolize projekcí i pronájmů v sále.
- Ceník je veden s historií platností, cena vstupenky se při prodeji doplní automaticky z platného ceníku a zároveň se uchovává skutečně zaplacená částka.
- Rezervace, prodej a kontrola vstupenky jsou evidovány samostatně, takže lze měřit podíl nevyzvednutých rezervací i skutečnou návštěvnost.
- Prodej občerstvení automaticky snižuje zásobu a databáze nedovolí prodat víc, než je na skladě.

**Slabé stránky a možná rozšíření:**
- Úplnost supertypu (obsazení bez subtypu) databáze nevynucuje, spoléhá se na transakci v aplikaci.
- Ceny položek občerstvení nemají historii (na rozdíl od vstupného); vhodné rozšíření je ceník položek s platností.
- Věrnostní program eviduje jen členství, nikoli body a odměny; chybí evidence zaměstnanců (pokladní, uvaděč).
- Kontrola vstupenky je atribut vstupenky, nelze tedy evidovat opakovaný vstup (např. po přestávce).

## Budoucí využití
Databáze může sloužit jako jádro pokladního a rezervačního systému kina (webová rezervace, pokladna, čtečky vstupenek u sálů, barový pokladní systém) a jako zdroj pro manažerské přehledy – obsazenost sálů podle časů, nejúspěšnější filmy, výnosnost technologií, tržby z občerstvení na návštěvníka a plánování programu a zásob.
