# ERD – konceptuální model

Sem patří obrázek konceptuálního modelu exportovaný z Oracle SQL Developer Data Modeleru (File → Print Diagram → To Image File), např. `erd.png`.

## Entity (20)
Číselníky: DISTRIBUTOR, ZANR, JAZYKOVA_VERZE, TECHNOLOGIE, TARIF
Ostatní: FILM, SAL, SEDADLO (slabá), OBSAZENI_SALU (supertyp) → PROJEKCE, PRONAJEM (subtypy), FESTIVAL, CENA, ZAKAZNIK, REZERVACE, VSTUPENKA, POLOZKA, SKLAD, ZASOBA (M:N s atributy), PRODEJ
M:N bez atributů (nepočítají se): FILM–ZANR, SAL–TECHNOLOGIE, REZERVACE–SEDADLO

## Vztahy (ERDish věty)
- Každý FILM musí být dodáván právě jedním DISTRIBUTOREM; každý DISTRIBUTOR může dodávat jeden nebo více FILMŮ.
- Každý FILM musí patřit do jednoho nebo více ŽÁNRŮ; každý ŽÁNR může zahrnovat jeden nebo více FILMŮ.
- Každý SÁL musí podporovat jednu nebo více TECHNOLOGIÍ; každá TECHNOLOGIE může být podporována jedním nebo více SÁLY.
- Každé SEDADLO musí být umístěno v právě jednom SÁLE; každý SÁL musí obsahovat jedno nebo více SEDADEL. (identifikující)
- Každé OBSAZENÍ SÁLU musí probíhat v právě jednom SÁLE; každý SÁL může být obsazen jedním nebo více OBSAZENÍMI.
- Každá PROJEKCE musí promítat právě jeden FILM; každý FILM může být promítán na jedné nebo více PROJEKCÍCH.
- Každá PROJEKCE musí probíhat v právě jedné TECHNOLOGII; každá TECHNOLOGIE může být použita na jedné nebo více PROJEKCÍCH.
- Každá PROJEKCE musí být v právě jedné JAZYKOVÉ VERZI; každá JAZYKOVÁ VERZE může být použita na jedné nebo více PROJEKCÍCH.
- Každá PROJEKCE může být součástí právě jednoho FESTIVALU; každý FESTIVAL může zahrnovat jednu nebo více PROJEKCÍ.
- Každý PRONÁJEM musí být objednán právě jedním ZÁKAZNÍKEM; každý ZÁKAZNÍK může objednat jeden nebo více PRONÁJMŮ.
- Každá CENA musí platit pro právě jeden TARIF; každý TARIF může mít jednu nebo více CEN.
- Každá CENA musí platit pro právě jednu TECHNOLOGII; každá TECHNOLOGIE může mít jednu nebo více CEN.
- Každá REZERVACE musí být vytvořena právě jedním ZÁKAZNÍKEM; každý ZÁKAZNÍK může vytvořit jednu nebo více REZERVACÍ.
- Každá REZERVACE musí být na právě jednu PROJEKCI; každá PROJEKCE může mít jednu nebo více REZERVACÍ.
- Každá REZERVACE musí obsahovat jedno nebo více SEDADEL; každé SEDADLO může být v jedné nebo více REZERVACÍCH.
- Každá VSTUPENKA musí být na právě jednu PROJEKCI / právě jedno SEDADLO / právě jeden TARIF; každá PROJEKCE / SEDADLO / TARIF může mít jednu nebo více VSTUPENEK.
- Každá VSTUPENKA může vzniknout z právě jedné REZERVACE; každá REZERVACE může vést k jedné nebo více VSTUPENKÁM.
- Každá VSTUPENKA může být koupena právě jedním ZÁKAZNÍKEM; každý ZÁKAZNÍK může koupit jednu nebo více VSTUPENEK.
- Každá ZÁSOBA musí být zásobou právě jedné POLOŽKY v právě jednom SKLADU; každá POLOŽKA / každý SKLAD může mít jednu nebo více ZÁSOB.
- Každý PRODEJ musí být výdejem z právě jedné ZÁSOBY; každá ZÁSOBA může být vydána v jednom nebo více PRODEJÍCH.
- Každý PRODEJ může být uskutečněn právě jedním ZÁKAZNÍKEM; každý ZÁKAZNÍK může uskutečnit jeden nebo více PRODEJŮ.
