# 2.2 Relační model – popis transformace

Relační model byl vygenerován z logického modelu (ERD) v Oracle SQL Developer Data Modeleru (Engineer to Relational Model). Ručně byly upraveny pouze názvy tabulek do množného čísla, názvy omezení a výchozí hodnoty primárních klíčů ze sekvencí.

## Pojmenování
- Tabulky jsou v množném čísle (`filmy`, `saly`, `vstupenky`, `rezervace`, `technologie` …).
- Primární klíče mají jednotný tvar `<entita>_id` a typ `NUMBER`, plní se sekvencí `s_<tabulka>`.
- Omezení: `pk_`, `fk_`, `uq_`, `ck_`, indexy `ix_`, triggery `t_`.

## Mapování vztahů
- **1:N** – cizí klíč na straně N (např. `filmy.distributor_id`, `obsazeni_salu.sal_id`, `projekce.film_id`).
- **M:N bez atributů** – vazební tabulky se složeným PK z PFK: `filmy_zanry`, `saly_technologie`, `rezervace_sedadla`.
- **M:N s atributy** – `zasoby` (položka × sklad) nese atributy `mnozstvi` a `datum_inventury`, protože zásoba je vlastností dvojice položka–sklad, ne položky ani skladu samotného. PK je složený (`polozka_id`, `sklad_id`).
- **Ceník** (`ceny`) je dekompozicí ternárního vztahu tarif × technologie × typ dne v čase; nese `castka`, `platnost_od`, `platnost_do`, a má vlastní umělý klíč, protože stejná kombinace se v čase opakuje (unikátní je kombinace s `platnost_od`).

## Slabá entita
`sedadla` – sedadlo existuje jen v sále, PK je složený (`sal_id`, `rada`, `cislo`), kde `sal_id` je zároveň cizí klíč (identifikující vztah). Tabulky `vstupenky` a `rezervace_sedadla` na sedadlo odkazují složeným cizím klíčem.

## Supertyp a subtypy
Supertyp `OBSAZENI_SALU` se subtypy `PROJEKCE` a `PRONAJEM` je mapován jako **samostatné tabulky pro supertyp i každý subtyp** (Table per child / „TableForEachSubtype“):
- `obsazeni_salu` obsahuje společné atributy (sál, začátek, konec) a diskriminátor `typ` (P/R),
- `projekce` a `pronajmy` mají PK `obsazeni_id`, který je zároveň cizím klíčem do supertypu.

Důvod: na společnou tabulku lze navázat jedinou kontrolu časových překryvů v sále (IO9), přitom subtypy mají zcela odlišné povinné atributy a vazby (projekce → film, technologie, jazyk, festival; pronájem → zákazník), takže jedna sloučená tabulka by obsahovala mnoho NULL hodnot a nešlo by vynutit NOT NULL. Rezervace a vstupenky odkazují přímo na tabulku `projekce`, takže je nelze omylem navázat na pronájem.
