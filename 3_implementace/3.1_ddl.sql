-- =====================================================================
-- Zápočtový projekt: Informační systém multikina CineMax
-- Finální sloučený DDL skript pro Oracle Database 19c
--
-- Skript odpovídá scénáři (1.1), podnikovým pravidlům (SP1–SP12,
-- PP1–PP10) a integritním omezením (IO1–IO20). U každého
-- implementovaného IO je v komentáři uvedeno jeho číslo, IO, která
-- skript neimplementuje, jsou vyjmenována na konci.
-- Primární klíče se plní sekvencí jako výchozí hodnotou sloupce
-- (DEFAULT s_<tabulka>.NEXTVAL). Všechny identifikátory mají nejvýše
-- 30 znaků.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Případné odstranění dřívější verze (odkomentujte jen při opakování)
-- ---------------------------------------------------------------------
-- DROP TABLE prodeje CASCADE CONSTRAINTS;
-- DROP TABLE zasoby CASCADE CONSTRAINTS;
-- DROP TABLE sklady CASCADE CONSTRAINTS;
-- DROP TABLE polozky CASCADE CONSTRAINTS;
-- DROP TABLE vstupenky CASCADE CONSTRAINTS;
-- DROP TABLE rezervace_sedadla CASCADE CONSTRAINTS;
-- DROP TABLE rezervace CASCADE CONSTRAINTS;
-- DROP TABLE pronajmy CASCADE CONSTRAINTS;
-- DROP TABLE projekce CASCADE CONSTRAINTS;
-- DROP TABLE obsazeni_salu CASCADE CONSTRAINTS;
-- DROP TABLE festivaly CASCADE CONSTRAINTS;
-- DROP TABLE zakaznici CASCADE CONSTRAINTS;
-- DROP TABLE ceny CASCADE CONSTRAINTS;
-- DROP TABLE sedadla CASCADE CONSTRAINTS;
-- DROP TABLE saly_technologie CASCADE CONSTRAINTS;
-- DROP TABLE saly CASCADE CONSTRAINTS;
-- DROP TABLE filmy_zanry CASCADE CONSTRAINTS;
-- DROP TABLE filmy CASCADE CONSTRAINTS;
-- DROP TABLE tarify CASCADE CONSTRAINTS;
-- DROP TABLE technologie CASCADE CONSTRAINTS;
-- DROP TABLE jazykove_verze CASCADE CONSTRAINTS;
-- DROP TABLE zanry CASCADE CONSTRAINTS;
-- DROP TABLE distributori CASCADE CONSTRAINTS;
-- (sekvence se odstraňují příkazem DROP SEQUENCE s_nazev_tabulky)

-- =====================================================================
-- 0. Sekvence pro plnění primárních klíčů
-- =====================================================================
CREATE SEQUENCE s_distributori   START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_zanry          START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_jazykove_verze START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_technologie    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_tarify         START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_filmy          START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_saly           START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_ceny           START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_zakaznici      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_festivaly      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_obsazeni_salu  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_rezervace      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_vstupenky      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_polozky        START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_sklady         START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE s_prodeje        START WITH 1 INCREMENT BY 1 NOCACHE;

-- =====================================================================
-- 1. Číselníky
-- =====================================================================
CREATE TABLE distributori (
    distributor_id  NUMBER DEFAULT s_distributori.NEXTVAL NOT NULL,
    nazev           VARCHAR2(100) NOT NULL,
    ico             CHAR(8)       NOT NULL,
    CONSTRAINT pk_distributori PRIMARY KEY (distributor_id),
    CONSTRAINT uq_distributori_nazev UNIQUE (nazev),
    CONSTRAINT uq_distributori_ico UNIQUE (ico),
    -- IO15: IČO má právě 8 číslic
    CONSTRAINT ck_distributori_ico CHECK (REGEXP_LIKE(ico, '^[0-9]{8}$'))
);

CREATE TABLE zanry (
    zanr_id  NUMBER DEFAULT s_zanry.NEXTVAL NOT NULL,
    nazev    VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_zanry PRIMARY KEY (zanr_id),
    CONSTRAINT uq_zanry_nazev UNIQUE (nazev)
);

CREATE TABLE jazykove_verze (
    jazykova_verze_id  NUMBER DEFAULT s_jazykove_verze.NEXTVAL NOT NULL,
    kod                VARCHAR2(10)  NOT NULL,
    nazev              VARCHAR2(100) NOT NULL,
    CONSTRAINT pk_jazykove_verze PRIMARY KEY (jazykova_verze_id),
    CONSTRAINT uq_jazykove_verze_kod UNIQUE (kod)
);

CREATE TABLE technologie (
    technologie_id  NUMBER DEFAULT s_technologie.NEXTVAL NOT NULL,
    nazev           VARCHAR2(50)  NOT NULL,
    popis           VARCHAR2(200),
    CONSTRAINT pk_technologie PRIMARY KEY (technologie_id),
    CONSTRAINT uq_technologie_nazev UNIQUE (nazev)
);

CREATE TABLE tarify (
    tarif_id  NUMBER DEFAULT s_tarify.NEXTVAL NOT NULL,
    nazev     VARCHAR2(50) NOT NULL,
    popis     VARCHAR2(200),
    CONSTRAINT pk_tarify PRIMARY KEY (tarif_id),
    CONSTRAINT uq_tarify_nazev UNIQUE (nazev)
);

-- =====================================================================
-- 2. Filmy a žánry (M:N bez atributů)
-- =====================================================================
CREATE TABLE filmy (
    film_id           NUMBER DEFAULT s_filmy.NEXTVAL NOT NULL,
    nazev             VARCHAR2(150) NOT NULL,
    originalni_nazev  VARCHAR2(150),
    rok_vydani        NUMBER(4)     NOT NULL,
    delka_min         NUMBER(3)     NOT NULL,
    pristupnost       NUMBER(2)     DEFAULT 0 NOT NULL,
    nasazen_od        DATE          NOT NULL,
    nasazen_do        DATE,
    distributor_id    NUMBER        NOT NULL,
    CONSTRAINT pk_filmy PRIMARY KEY (film_id),
    CONSTRAINT fk_filmy_distributori FOREIGN KEY (distributor_id)
        REFERENCES distributori (distributor_id),
    -- IO1: rozsah roku vydání a délky filmu
    CONSTRAINT ck_filmy_rok CHECK (rok_vydani BETWEEN 1895 AND 2100),
    CONSTRAINT ck_filmy_delka CHECK (delka_min BETWEEN 1 AND 400),
    -- IO2: přístupnost jen z povolených věkových hranic
    CONSTRAINT ck_filmy_pristupnost CHECK (pristupnost IN (0, 12, 15, 18)),
    -- IO3: konec nasazení nesmí předcházet začátku
    CONSTRAINT ck_filmy_nasazeni CHECK (nasazen_do IS NULL OR nasazen_do >= nasazen_od),
    CONSTRAINT uq_filmy_nazev_rok UNIQUE (nazev, rok_vydani)
);
COMMENT ON TABLE filmy IS 'Filmy v nabídce kina včetně období nasazení';

CREATE TABLE filmy_zanry (
    film_id  NUMBER NOT NULL,
    zanr_id  NUMBER NOT NULL,
    CONSTRAINT pk_filmy_zanry PRIMARY KEY (film_id, zanr_id),
    CONSTRAINT fk_filmy_zanry_filmy FOREIGN KEY (film_id)
        REFERENCES filmy (film_id) ON DELETE CASCADE,
    CONSTRAINT fk_filmy_zanry_zanry FOREIGN KEY (zanr_id)
        REFERENCES zanry (zanr_id)
);
COMMENT ON TABLE filmy_zanry IS 'Zařazení filmů do žánrů (M:N bez atributů)';

-- =====================================================================
-- 3. Sály, podporované technologie (M:N) a sedadla (slabá entita)
-- =====================================================================
CREATE TABLE saly (
    sal_id          NUMBER DEFAULT s_saly.NEXTVAL NOT NULL,
    nazev           VARCHAR2(50) NOT NULL,
    patro           NUMBER(1)    NOT NULL,
    datum_otevreni  DATE         NOT NULL,
    CONSTRAINT pk_saly PRIMARY KEY (sal_id),
    CONSTRAINT uq_saly_nazev UNIQUE (nazev),
    CONSTRAINT ck_saly_patro CHECK (patro BETWEEN -2 AND 5)
);
COMMENT ON TABLE saly IS 'Promítací sály multikina';

CREATE TABLE saly_technologie (
    sal_id          NUMBER NOT NULL,
    technologie_id  NUMBER NOT NULL,
    CONSTRAINT pk_saly_technologie PRIMARY KEY (sal_id, technologie_id),
    CONSTRAINT fk_saly_tech_saly FOREIGN KEY (sal_id)
        REFERENCES saly (sal_id) ON DELETE CASCADE,
    CONSTRAINT fk_saly_tech_technologie FOREIGN KEY (technologie_id)
        REFERENCES technologie (technologie_id)
);
COMMENT ON TABLE saly_technologie IS 'Technologie, které sál podporuje (M:N bez atributů)';

-- SEDADLO je slabá entita: identifikuje ji sál, řada a číslo
CREATE TABLE sedadla (
    sal_id  NUMBER    NOT NULL,
    rada    NUMBER(2) NOT NULL,
    cislo   NUMBER(3) NOT NULL,
    vip     CHAR(1)   DEFAULT 'N' NOT NULL,
    CONSTRAINT pk_sedadla PRIMARY KEY (sal_id, rada, cislo),
    CONSTRAINT fk_sedadla_saly FOREIGN KEY (sal_id)
        REFERENCES saly (sal_id) ON DELETE CASCADE,
    -- IO4: řada a číslo sedadla jsou kladná čísla, VIP je A/N
    CONSTRAINT ck_sedadla_poloha CHECK (rada > 0 AND cislo > 0),
    CONSTRAINT ck_sedadla_vip CHECK (vip IN ('A', 'N'))
);
COMMENT ON TABLE sedadla IS 'Sedadla v sálech, slabá entita (PK převzatý ze sálu)';

-- =====================================================================
-- 4. Ceník (agenda vyvíjející se v čase)
-- =====================================================================
CREATE TABLE ceny (
    cena_id         NUMBER DEFAULT s_ceny.NEXTVAL NOT NULL,
    tarif_id        NUMBER       NOT NULL,
    technologie_id  NUMBER       NOT NULL,
    typ_dne         CHAR(1)      NOT NULL,
    castka          NUMBER(7,2)  NOT NULL,
    platnost_od     DATE         NOT NULL,
    platnost_do     DATE,
    CONSTRAINT pk_ceny PRIMARY KEY (cena_id),
    CONSTRAINT fk_ceny_tarify FOREIGN KEY (tarif_id)
        REFERENCES tarify (tarif_id),
    CONSTRAINT fk_ceny_technologie FOREIGN KEY (technologie_id)
        REFERENCES technologie (technologie_id),
    -- IO5: typ dne P = pracovní den, V = víkend; částka kladná
    CONSTRAINT ck_ceny_typ_dne CHECK (typ_dne IN ('P', 'V')),
    CONSTRAINT ck_ceny_castka CHECK (castka > 0),
    -- IO6 (první část): platnost do nesmí předcházet platnosti od
    CONSTRAINT ck_ceny_platnost CHECK (platnost_do IS NULL OR platnost_do >= platnost_od),
    CONSTRAINT uq_ceny UNIQUE (tarif_id, technologie_id, typ_dne, platnost_od)
);
COMMENT ON TABLE ceny IS 'Historie cen vstupenek podle tarifu, technologie a typu dne';

-- =====================================================================
-- 5. Zákazníci a festivaly
-- =====================================================================
CREATE TABLE zakaznici (
    zakaznik_id       NUMBER DEFAULT s_zakaznici.NEXTVAL NOT NULL,
    jmeno             VARCHAR2(50)  NOT NULL,
    prijmeni          VARCHAR2(50)  NOT NULL,
    email             VARCHAR2(100) NOT NULL,
    telefon           VARCHAR2(20),
    cislo_karty       VARCHAR2(10),
    datum_registrace  DATE,
    CONSTRAINT pk_zakaznici PRIMARY KEY (zakaznik_id),
    -- IO16: e-mail a číslo věrnostní karty jsou unikátní
    CONSTRAINT uq_zakaznici_email UNIQUE (email),
    CONSTRAINT uq_zakaznici_karta UNIQUE (cislo_karty),
    CONSTRAINT ck_zakaznici_email CHECK (email LIKE '_%@_%._%'),
    -- IO7: člen věrnostního programu má číslo karty i datum registrace,
    -- ostatní zákazníci nemají ani jedno (vzájemná vázanost)
    CONSTRAINT ck_zakaznici_clen CHECK (
        (cislo_karty IS NULL AND datum_registrace IS NULL)
        OR (cislo_karty IS NOT NULL AND datum_registrace IS NOT NULL))
);
COMMENT ON TABLE zakaznici IS 'Zákazníci kina, členové věrnostního programu mají kartu';

CREATE TABLE festivaly (
    festival_id  NUMBER DEFAULT s_festivaly.NEXTVAL NOT NULL,
    nazev        VARCHAR2(100) NOT NULL,
    rocnik       NUMBER(3)     NOT NULL,
    datum_od     DATE          NOT NULL,
    datum_do     DATE          NOT NULL,
    CONSTRAINT pk_festivaly PRIMARY KEY (festival_id),
    CONSTRAINT uq_festivaly UNIQUE (nazev, rocnik),
    -- IO8: ročník je kladný a festival končí nejdříve v den začátku
    CONSTRAINT ck_festivaly_rocnik CHECK (rocnik > 0),
    CONSTRAINT ck_festivaly_datum CHECK (datum_do >= datum_od)
);
COMMENT ON TABLE festivaly IS 'Filmové festivaly, jejichž projekce kino hostí';

-- =====================================================================
-- 6. Obsazení sálu: supertyp OBSAZENI_SALU, subtypy PROJEKCE a PRONAJEM
--    (mapováno jako samostatné tabulky; PK subtypu je zároveň FK)
-- =====================================================================
CREATE TABLE obsazeni_salu (
    obsazeni_id  NUMBER DEFAULT s_obsazeni_salu.NEXTVAL NOT NULL,
    sal_id       NUMBER  NOT NULL,
    zacatek      DATE    NOT NULL,
    konec        DATE    NOT NULL,
    typ          CHAR(1) NOT NULL,
    CONSTRAINT pk_obsazeni_salu PRIMARY KEY (obsazeni_id),
    CONSTRAINT fk_obsazeni_salu_saly FOREIGN KEY (sal_id)
        REFERENCES saly (sal_id),
    -- IO9 (první část): konec obsazení je po začátku
    CONSTRAINT ck_obsazeni_cas CHECK (konec > zacatek),
    -- diskriminátor podtypu: P = projekce, R = pronájem
    CONSTRAINT ck_obsazeni_typ CHECK (typ IN ('P', 'R')),
    CONSTRAINT uq_obsazeni_sal_zacatek UNIQUE (sal_id, zacatek)
);
COMMENT ON TABLE obsazeni_salu IS 'Supertyp: časové obsazení sálu projekcí nebo pronájmem';

CREATE TABLE projekce (
    obsazeni_id        NUMBER NOT NULL,
    film_id            NUMBER NOT NULL,
    technologie_id     NUMBER NOT NULL,
    jazykova_verze_id  NUMBER NOT NULL,
    festival_id        NUMBER,
    CONSTRAINT pk_projekce PRIMARY KEY (obsazeni_id),
    CONSTRAINT fk_projekce_obsazeni FOREIGN KEY (obsazeni_id)
        REFERENCES obsazeni_salu (obsazeni_id) ON DELETE CASCADE,
    CONSTRAINT fk_projekce_filmy FOREIGN KEY (film_id)
        REFERENCES filmy (film_id),
    CONSTRAINT fk_projekce_technologie FOREIGN KEY (technologie_id)
        REFERENCES technologie (technologie_id),
    CONSTRAINT fk_projekce_jazykove_verze FOREIGN KEY (jazykova_verze_id)
        REFERENCES jazykove_verze (jazykova_verze_id),
    CONSTRAINT fk_projekce_festivaly FOREIGN KEY (festival_id)
        REFERENCES festivaly (festival_id)
);
COMMENT ON TABLE projekce IS 'Subtyp obsazení sálu: promítání filmu';

CREATE TABLE pronajmy (
    obsazeni_id  NUMBER       NOT NULL,
    zakaznik_id  NUMBER       NOT NULL,
    ucel         VARCHAR2(200) NOT NULL,
    pocet_osob   NUMBER(4)    NOT NULL,
    cena         NUMBER(9,2)  NOT NULL,
    CONSTRAINT pk_pronajmy PRIMARY KEY (obsazeni_id),
    CONSTRAINT fk_pronajmy_obsazeni FOREIGN KEY (obsazeni_id)
        REFERENCES obsazeni_salu (obsazeni_id) ON DELETE CASCADE,
    CONSTRAINT fk_pronajmy_zakaznici FOREIGN KEY (zakaznik_id)
        REFERENCES zakaznici (zakaznik_id),
    -- IO10 (první část): počet osob a cena pronájmu jsou kladné
    CONSTRAINT ck_pronajmy_osoby CHECK (pocet_osob > 0),
    CONSTRAINT ck_pronajmy_cena CHECK (cena > 0)
);
COMMENT ON TABLE pronajmy IS 'Subtyp obsazení sálu: soukromý pronájem';

-- =====================================================================
-- 7. Rezervace, rezervovaná sedadla (M:N bez atributů) a vstupenky
-- =====================================================================
CREATE TABLE rezervace (
    rezervace_id   NUMBER DEFAULT s_rezervace.NEXTVAL NOT NULL,
    zakaznik_id    NUMBER NOT NULL,
    obsazeni_id    NUMBER NOT NULL,
    cas_vytvoreni  DATE   NOT NULL,
    platna_do      DATE   NOT NULL,
    CONSTRAINT pk_rezervace PRIMARY KEY (rezervace_id),
    CONSTRAINT fk_rezervace_zakaznici FOREIGN KEY (zakaznik_id)
        REFERENCES zakaznici (zakaznik_id),
    CONSTRAINT fk_rezervace_projekce FOREIGN KEY (obsazeni_id)
        REFERENCES projekce (obsazeni_id),
    -- IO12 (první část): rezervace platí až po svém vytvoření
    CONSTRAINT ck_rezervace_platnost CHECK (platna_do > cas_vytvoreni)
);
COMMENT ON TABLE rezervace IS 'Rezervace míst na projekci zákazníkem';

CREATE TABLE rezervace_sedadla (
    rezervace_id  NUMBER    NOT NULL,
    sal_id        NUMBER    NOT NULL,
    rada          NUMBER(2) NOT NULL,
    cislo         NUMBER(3) NOT NULL,
    CONSTRAINT pk_rezervace_sedadla PRIMARY KEY (rezervace_id, sal_id, rada, cislo),
    CONSTRAINT fk_rez_sed_rezervace FOREIGN KEY (rezervace_id)
        REFERENCES rezervace (rezervace_id) ON DELETE CASCADE,
    CONSTRAINT fk_rez_sed_sedadla FOREIGN KEY (sal_id, rada, cislo)
        REFERENCES sedadla (sal_id, rada, cislo)
);
COMMENT ON TABLE rezervace_sedadla IS 'Sedadla zahrnutá v rezervaci (M:N bez atributů)';

CREATE TABLE vstupenky (
    vstupenka_id  NUMBER DEFAULT s_vstupenky.NEXTVAL NOT NULL,
    obsazeni_id   NUMBER      NOT NULL,
    sal_id        NUMBER      NOT NULL,
    rada          NUMBER(2)   NOT NULL,
    cislo         NUMBER(3)   NOT NULL,
    tarif_id      NUMBER      NOT NULL,
    rezervace_id  NUMBER,
    zakaznik_id   NUMBER,
    cena          NUMBER(7,2) NOT NULL,
    cas_prodeje   DATE        NOT NULL,
    cas_kontroly  DATE,
    CONSTRAINT pk_vstupenky PRIMARY KEY (vstupenka_id),
    CONSTRAINT fk_vstupenky_projekce FOREIGN KEY (obsazeni_id)
        REFERENCES projekce (obsazeni_id),
    CONSTRAINT fk_vstupenky_sedadla FOREIGN KEY (sal_id, rada, cislo)
        REFERENCES sedadla (sal_id, rada, cislo),
    CONSTRAINT fk_vstupenky_tarify FOREIGN KEY (tarif_id)
        REFERENCES tarify (tarif_id),
    CONSTRAINT fk_vstupenky_rezervace FOREIGN KEY (rezervace_id)
        REFERENCES rezervace (rezervace_id),
    CONSTRAINT fk_vstupenky_zakaznici FOREIGN KEY (zakaznik_id)
        REFERENCES zakaznici (zakaznik_id),
    -- IO11: na jednu projekci lze sedadlo prodat jen jednou
    CONSTRAINT uq_vstupenky_misto UNIQUE (obsazeni_id, sal_id, rada, cislo),
    CONSTRAINT ck_vstupenky_cena CHECK (cena >= 0),
    -- IO13 (první část): kontrola vstupenky nemůže předcházet prodeji
    CONSTRAINT ck_vstupenky_kontrola CHECK (cas_kontroly IS NULL OR cas_kontroly >= cas_prodeje)
);
COMMENT ON TABLE vstupenky IS 'Prodané vstupenky včetně záznamu o kontrole při vstupu';

-- =====================================================================
-- 8. Občerstvení: položky, sklady, zásoby (M:N s atributy), prodeje
-- =====================================================================
CREATE TABLE polozky (
    polozka_id  NUMBER DEFAULT s_polozky.NEXTVAL NOT NULL,
    nazev       VARCHAR2(100) NOT NULL,
    jednotka    VARCHAR2(20)  NOT NULL,
    cena        NUMBER(7,2)   NOT NULL,
    CONSTRAINT pk_polozky PRIMARY KEY (polozka_id),
    CONSTRAINT uq_polozky_nazev UNIQUE (nazev),
    CONSTRAINT ck_polozky_cena CHECK (cena > 0)
);
COMMENT ON TABLE polozky IS 'Položky občerstvení prodávané na baru';

CREATE TABLE sklady (
    sklad_id  NUMBER DEFAULT s_sklady.NEXTVAL NOT NULL,
    nazev     VARCHAR2(100) NOT NULL,
    umisteni  VARCHAR2(200) NOT NULL,
    CONSTRAINT pk_sklady PRIMARY KEY (sklad_id),
    CONSTRAINT uq_sklady_nazev UNIQUE (nazev)
);
COMMENT ON TABLE sklady IS 'Sklady a výdejní místa občerstvení';

CREATE TABLE zasoby (
    polozka_id       NUMBER       NOT NULL,
    sklad_id         NUMBER       NOT NULL,
    mnozstvi         NUMBER(8,2)  NOT NULL,
    datum_inventury  DATE         NOT NULL,
    CONSTRAINT pk_zasoby PRIMARY KEY (polozka_id, sklad_id),
    CONSTRAINT fk_zasoby_polozky FOREIGN KEY (polozka_id)
        REFERENCES polozky (polozka_id),
    CONSTRAINT fk_zasoby_sklady FOREIGN KEY (sklad_id)
        REFERENCES sklady (sklad_id),
    -- IO17: zásoba nesmí klesnout pod nulu
    CONSTRAINT ck_zasoby_mnozstvi CHECK (mnozstvi >= 0)
);
COMMENT ON TABLE zasoby IS 'Zásoba položky ve skladu (M:N s atributy)';

CREATE TABLE prodeje (
    prodej_id    NUMBER DEFAULT s_prodeje.NEXTVAL NOT NULL,
    polozka_id   NUMBER      NOT NULL,
    sklad_id     NUMBER      NOT NULL,
    zakaznik_id  NUMBER,
    mnozstvi     NUMBER(6,2) NOT NULL,
    cena_celkem  NUMBER(9,2) NOT NULL,
    cas          DATE        NOT NULL,
    CONSTRAINT pk_prodeje PRIMARY KEY (prodej_id),
    -- prodávat lze jen položku, která je ve skladu vedena (FK do zásob)
    CONSTRAINT fk_prodeje_zasoby FOREIGN KEY (polozka_id, sklad_id)
        REFERENCES zasoby (polozka_id, sklad_id),
    CONSTRAINT fk_prodeje_zakaznici FOREIGN KEY (zakaznik_id)
        REFERENCES zakaznici (zakaznik_id),
    -- IO18 (první část): prodané množství je kladné, cena nezáporná
    CONSTRAINT ck_prodeje_mnozstvi CHECK (mnozstvi > 0),
    CONSTRAINT ck_prodeje_cena CHECK (cena_celkem >= 0)
);
COMMENT ON TABLE prodeje IS 'Prodeje občerstvení';

-- =====================================================================
-- 9. Indexy nad cizími klíči a často prohledávanými sloupci
--    (sloupce na začátku PK nebo UNIQUE již index mají)
-- =====================================================================
CREATE INDEX ix_filmy_distributor      ON filmy (distributor_id);
CREATE INDEX ix_filmy_zanry_zanr       ON filmy_zanry (zanr_id);
CREATE INDEX ix_saly_tech_technologie  ON saly_technologie (technologie_id);
CREATE INDEX ix_ceny_technologie       ON ceny (technologie_id);
CREATE INDEX ix_obsazeni_zacatek       ON obsazeni_salu (zacatek);
CREATE INDEX ix_projekce_film          ON projekce (film_id);
CREATE INDEX ix_projekce_technologie   ON projekce (technologie_id);
CREATE INDEX ix_projekce_jazyk         ON projekce (jazykova_verze_id);
CREATE INDEX ix_projekce_festival      ON projekce (festival_id);
CREATE INDEX ix_pronajmy_zakaznik      ON pronajmy (zakaznik_id);
CREATE INDEX ix_rezervace_zakaznik     ON rezervace (zakaznik_id);
CREATE INDEX ix_rezervace_projekce     ON rezervace (obsazeni_id);
CREATE INDEX ix_rez_sed_sedadlo        ON rezervace_sedadla (sal_id, rada, cislo);
CREATE INDEX ix_vstupenky_sedadlo      ON vstupenky (sal_id, rada, cislo);
CREATE INDEX ix_vstupenky_tarif        ON vstupenky (tarif_id);
CREATE INDEX ix_vstupenky_rezervace    ON vstupenky (rezervace_id);
CREATE INDEX ix_vstupenky_zakaznik     ON vstupenky (zakaznik_id);
CREATE INDEX ix_zasoby_sklad           ON zasoby (sklad_id);
CREATE INDEX ix_prodeje_zasoby         ON prodeje (polozka_id, sklad_id);
CREATE INDEX ix_prodeje_zakaznik       ON prodeje (zakaznik_id);
CREATE INDEX ix_prodeje_cas            ON prodeje (cas);
CREATE INDEX ix_zakaznici_prijmeni     ON zakaznici (prijmeni);

-- =====================================================================
-- 10. Triggery pro integritní omezení, která nelze zapsat pomocí CHECK
--     Řádkové triggery čtou jen jiné tabulky, kontroly nad stejnou
--     tabulkou (překryvy) jsou v příkazových triggerech AFTER, aby
--     nevznikla chyba ORA-04091 (mutating table).
-- =====================================================================

-- IO9 (druhá část): obsazení téhož sálu se nesmí časově překrývat
CREATE OR REPLACE TRIGGER t_obsazeni_prekryv
AFTER INSERT OR UPDATE ON obsazeni_salu
DECLARE
    v_pocet NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_pocet
    FROM obsazeni_salu a
    JOIN obsazeni_salu b ON a.sal_id = b.sal_id
                        AND a.obsazeni_id < b.obsazeni_id
    WHERE a.zacatek < b.konec AND b.zacatek < a.konec;
    IF v_pocet > 0 THEN
        RAISE_APPLICATION_ERROR(-20009, 'IO9: obsazení sálu se časově překrývá.');
    END IF;
END;
/

-- IO10 (druhá část): pronájem lze zapsat jen k obsazení typu R
CREATE OR REPLACE TRIGGER t_pronajmy_kontrola
BEFORE INSERT OR UPDATE ON pronajmy
FOR EACH ROW
DECLARE
    v_typ obsazeni_salu.typ%TYPE;
BEGIN
    SELECT typ INTO v_typ FROM obsazeni_salu WHERE obsazeni_id = :NEW.obsazeni_id;
    IF v_typ <> 'R' THEN
        RAISE_APPLICATION_ERROR(-20010, 'IO10: obsazení není typu pronájem.');
    END IF;
END;
/

-- IO14, IO19, IO20: kontroly projekce vůči sálu, filmu a festivalu
CREATE OR REPLACE TRIGGER t_projekce_kontrola
BEFORE INSERT OR UPDATE ON projekce
FOR EACH ROW
DECLARE
    v_obs   obsazeni_salu%ROWTYPE;
    v_film  filmy%ROWTYPE;
    v_pocet NUMBER;
    v_od    DATE;
    v_do    DATE;
BEGIN
    SELECT * INTO v_obs FROM obsazeni_salu WHERE obsazeni_id = :NEW.obsazeni_id;
    IF v_obs.typ <> 'P' THEN
        RAISE_APPLICATION_ERROR(-20014, 'IO14: obsazení není typu projekce.');
    END IF;
    -- IO14: sál musí technologii projekce podporovat
    SELECT COUNT(*) INTO v_pocet FROM saly_technologie
    WHERE sal_id = v_obs.sal_id AND technologie_id = :NEW.technologie_id;
    IF v_pocet = 0 THEN
        RAISE_APPLICATION_ERROR(-20014, 'IO14: sál nepodporuje technologii projekce.');
    END IF;
    -- IO19: projekce je v době nasazení filmu a trvá alespoň délku filmu
    SELECT * INTO v_film FROM filmy WHERE film_id = :NEW.film_id;
    IF TRUNC(v_obs.zacatek) < v_film.nasazen_od
       OR (v_film.nasazen_do IS NOT NULL AND TRUNC(v_obs.zacatek) > v_film.nasazen_do) THEN
        RAISE_APPLICATION_ERROR(-20019, 'IO19: film není v termínu projekce nasazen.');
    END IF;
    IF v_obs.konec < v_obs.zacatek + v_film.delka_min / 1440 THEN
        RAISE_APPLICATION_ERROR(-20019, 'IO19: projekce je kratší než film.');
    END IF;
    -- IO20: festivalová projekce probíhá v době festivalu
    IF :NEW.festival_id IS NOT NULL THEN
        SELECT datum_od, datum_do INTO v_od, v_do FROM festivaly
        WHERE festival_id = :NEW.festival_id;
        IF TRUNC(v_obs.zacatek) NOT BETWEEN v_od AND v_do THEN
            RAISE_APPLICATION_ERROR(-20020, 'IO20: projekce je mimo termín festivalu.');
        END IF;
    END IF;
END;
/

-- IO6 (druhá část): platnosti cen pro stejný tarif, technologii a typ
-- dne se nesmí překrývat
CREATE OR REPLACE TRIGGER t_ceny_prekryv
AFTER INSERT OR UPDATE ON ceny
DECLARE
    v_pocet NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_pocet
    FROM ceny a
    JOIN ceny b ON a.tarif_id = b.tarif_id
               AND a.technologie_id = b.technologie_id
               AND a.typ_dne = b.typ_dne
               AND a.cena_id < b.cena_id
    WHERE a.platnost_od <= NVL(b.platnost_do, DATE '9999-12-31')
      AND b.platnost_od <= NVL(a.platnost_do, DATE '9999-12-31');
    IF v_pocet > 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'IO6: platnosti cen se překrývají.');
    END IF;
END;
/

-- IO12 (druhá část): rezervaci lze vytvořit jen před začátkem projekce
-- a platí nejdéle do jejího začátku
CREATE OR REPLACE TRIGGER t_rezervace_kontrola
BEFORE INSERT OR UPDATE ON rezervace
FOR EACH ROW
DECLARE
    v_zacatek DATE;
BEGIN
    SELECT zacatek INTO v_zacatek FROM obsazeni_salu
    WHERE obsazeni_id = :NEW.obsazeni_id;
    IF :NEW.cas_vytvoreni >= v_zacatek OR :NEW.platna_do > v_zacatek THEN
        RAISE_APPLICATION_ERROR(-20012, 'IO12: rezervace musí vzniknout a vypršet před začátkem projekce.');
    END IF;
END;
/

-- IO11 (rezervace): rezervované sedadlo je v sále projekce
CREATE OR REPLACE TRIGGER t_rez_sedadla_sal
BEFORE INSERT OR UPDATE ON rezervace_sedadla
FOR EACH ROW
DECLARE
    v_sal NUMBER;
BEGIN
    SELECT o.sal_id INTO v_sal
    FROM rezervace r JOIN obsazeni_salu o ON o.obsazeni_id = r.obsazeni_id
    WHERE r.rezervace_id = :NEW.rezervace_id;
    IF v_sal <> :NEW.sal_id THEN
        RAISE_APPLICATION_ERROR(-20011, 'IO11: sedadlo není v sále projekce.');
    END IF;
END;
/

-- IO11 (rezervace): totéž sedadlo nelze na jednu projekci rezervovat
-- dvakrát (čte stejnou tabulku, proto příkazový trigger)
CREATE OR REPLACE TRIGGER t_rez_sedadla_duplicita
AFTER INSERT OR UPDATE ON rezervace_sedadla
DECLARE
    v_pocet NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_pocet FROM (
        SELECT r.obsazeni_id, rs.sal_id, rs.rada, rs.cislo
        FROM rezervace_sedadla rs JOIN rezervace r ON r.rezervace_id = rs.rezervace_id
        GROUP BY r.obsazeni_id, rs.sal_id, rs.rada, rs.cislo
        HAVING COUNT(*) > 1);
    IF v_pocet > 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'IO11: sedadlo je na projekci již rezervováno.');
    END IF;
END;
/

-- IO11, IO13 a PP3: kontroly vstupenky; cena se doplní z ceníku (PP6)
CREATE OR REPLACE TRIGGER t_vstupenky_kontrola
BEFORE INSERT OR UPDATE ON vstupenky
FOR EACH ROW
DECLARE
    v_obs    obsazeni_salu%ROWTYPE;
    v_tech   NUMBER;
    v_rez    NUMBER;
    v_pocet  NUMBER;
    v_typ    CHAR(1);
BEGIN
    SELECT * INTO v_obs FROM obsazeni_salu WHERE obsazeni_id = :NEW.obsazeni_id;
    -- IO11: sedadlo vstupenky je v sále, kde se projekce koná
    IF v_obs.sal_id <> :NEW.sal_id THEN
        RAISE_APPLICATION_ERROR(-20011, 'IO11: sedadlo není v sále projekce.');
    END IF;
    -- IO13: vstupenku lze prodat nejpozději do konce projekce, kontrola
    -- vstupu probíhá nejdříve hodinu před začátkem a nejpozději do konce
    IF :NEW.cas_prodeje > v_obs.konec THEN
        RAISE_APPLICATION_ERROR(-20013, 'IO13: vstupenku nelze prodat po skončení projekce.');
    END IF;
    IF :NEW.cas_kontroly IS NOT NULL
       AND (:NEW.cas_kontroly < v_obs.zacatek - 1/24 OR :NEW.cas_kontroly > v_obs.konec) THEN
        RAISE_APPLICATION_ERROR(-20013, 'IO13: kontrola vstupenky mimo čas projekce.');
    END IF;
    -- PP3: vstupenka z rezervace musí odpovídat projekci a sedadlu rezervace
    IF :NEW.rezervace_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_pocet
        FROM rezervace r JOIN rezervace_sedadla rs ON rs.rezervace_id = r.rezervace_id
        WHERE r.rezervace_id = :NEW.rezervace_id
          AND r.obsazeni_id = :NEW.obsazeni_id
          AND rs.sal_id = :NEW.sal_id AND rs.rada = :NEW.rada AND rs.cislo = :NEW.cislo;
        IF v_pocet = 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'PP3: vstupenka neodpovídá rezervaci.');
        END IF;
    END IF;
    -- PP6: není-li cena zadána, doplní se z ceníku platného v den projekce
    IF :NEW.cena IS NULL THEN
        SELECT technologie_id INTO v_tech FROM projekce WHERE obsazeni_id = :NEW.obsazeni_id;
        v_typ := CASE WHEN TO_CHAR(v_obs.zacatek, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH')
                          IN ('SAT', 'SUN') THEN 'V' ELSE 'P' END;
        SELECT castka INTO :NEW.cena FROM ceny
        WHERE tarif_id = :NEW.tarif_id AND technologie_id = v_tech AND typ_dne = v_typ
          AND TRUNC(v_obs.zacatek) BETWEEN platnost_od AND NVL(platnost_do, DATE '9999-12-31');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20006, 'PP6: pro projekci neexistuje platná cena v ceníku.');
END;
/

-- IO18 (druhá část) a PP8: cena prodeje se doplní z ceny položky,
-- prodej sníží zásobu ve skladu (pod nulu ji nepustí CHECK IO17)
CREATE OR REPLACE TRIGGER t_prodeje_cena
BEFORE INSERT ON prodeje
FOR EACH ROW
DECLARE
    v_cena polozky.cena%TYPE;
BEGIN
    IF :NEW.cena_celkem IS NULL THEN
        SELECT cena INTO v_cena FROM polozky WHERE polozka_id = :NEW.polozka_id;
        :NEW.cena_celkem := v_cena * :NEW.mnozstvi;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER t_prodeje_zasoba
AFTER INSERT ON prodeje
FOR EACH ROW
BEGIN
    UPDATE zasoby
    SET mnozstvi = mnozstvi - :NEW.mnozstvi
    WHERE polozka_id = :NEW.polozka_id AND sklad_id = :NEW.sklad_id;
END;
/

-- =====================================================================
-- 11. Integritní omezení a pravidla, která skript neimplementuje
-- =====================================================================
-- PP4 (zrušení nevyzvednuté rezervace po vypršení platnosti) – řeší
-- plánovaná úloha v aplikaci; rezervace se nemaže, nevyzvednutí se
-- pozná podle toho, že k ní neexistuje vstupenka.
-- PP5 (sleva pro členy věrnostního programu), PP7 (věková kontrola
-- diváka u filmů s přístupností 15+ a 18+, kterou provádí uvaděč)
-- a PP9 (objednání doplnění zásob při poklesu pod minimum) jsou
-- procedurální pravidla řešená v aplikaci nebo obsluhou.
