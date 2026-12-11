# 5 Závěr

## Použité zdroje

Při práci jsem vycházel hlavně z pokynů k zápočtovému projektu a z ukázkového projektu ProfiTaxi na Moodlu, dále z přednášek a cvičení předmětu. Syntaxi triggerů a některých funkcí jsem dohledával v dokumentaci Oracle (SQL Language Reference, PL/SQL Language Reference) a v příručce k SQL Developer Data Modeleru. Pro číselníky jsem se inspiroval programy a ceníky českých multikin (tarify, technologie, jazykové verze), distributory jsem vzal ze seznamu Unie filmových distributorů a jejich IČO z registru ARES.

## Použité nástroje

Model jsem kreslil v Oracle SQL Developer Data Modeleru, protože je pro projekt povinný a umí z ERD vygenerovat relační model, DDL i datový slovník. Skripty jsem spouštěl a ladil v Oracle SQL Developeru nad školním schématem, průběžně jsem si je zkoušel i na lokální databázi Oracle Free v Dockeru, abych mohl schéma kdykoli smazat a spustit vše znovu od začátku. Testovacích dat je hodně a jsou mezi sebou provázaná (projekce, rezervace, vstupenky), proto jsem si na jejich vygenerování napsal krátký skript v Pythonu (`prilohy/ostatni/generuj_dml.py`). S návrhem a psaním skriptů mi pomáhal AI asistent Claude, výsledky jsem ověřoval spuštěním na databázi. Práci jsem verzoval v Gitu.

## Zhodnocení databáze

Za nejlepší část návrhu považuju evidenci sedadel. Vstupenka se prodává na konkrétní sedadlo na konkrétní projekci a databáze nedovolí prodat stejné místo dvakrát, ani ho dvakrát rezervovat. Dobře se osvědčil i supertyp obsazení sálu, díky kterému stačí jedna kontrola na to, aby se v sále nepřekrývaly projekce s pronájmy. Ceník má historii, takže se dá zpětně zjistit, kolik stálo vstupné v určitém období, a trigger při prodeji sám doplní cenu podle ceníku platného v den projekce. Protože rezervace, prodej a kontrola vstupenky jsou oddělené, jde spočítat, kolik rezervací si lidé nevyzvednou a kolik diváků opravdu přišlo.

Návrh má i slabší místa. Databáze nehlídá, že každé obsazení sálu má svůj podtyp, to musí zajistit aplikace v jedné transakci. Ceny občerstvení nemají historii jako vstupné. Věrnostní program eviduje jen členství, chybí body a odměny, a v databázi nejsou ani zaměstnanci (pokladní, uvaděči). Kontrola vstupenky je jen sloupec u vstupenky, takže nejde zapsat opakovaný vstup, třeba po přestávce.

## Budoucí využití

Databáze by mohla být základem rezervačního a pokladního systému kina: webové rezervace, pokladna, čtečky vstupenek u sálů a pokladna na baru. Vedení by z ní mohlo brát přehledy o obsazenosti sálů, nejúspěšnějších filmech, výnosech jednotlivých technologií a tržbách z občerstvení a podle nich plánovat program a nákup zásob.
