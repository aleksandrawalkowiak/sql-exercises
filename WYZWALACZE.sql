--ZADANIE 1
CREATE TABLE AKTORZY_OPERACJE (
    data  DATE DEFAULT CURRENT_DATE,
    oper  VARCHAR(100) NOT NULL
);

CREATE OR REPLACE FUNCTION log_operacje_aktorzy()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO AKTORZY_OPERACJE(data, oper)
        VALUES (CURRENT_TIMESTAMP, 'INSERT do AKTORZY');
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO AKTORZY_OPERACJE(data, oper)
        VALUES (CURRENT_TIMESTAMP, 'DELETE z AKTORZY');
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trig_log_operacje_aktorzy
AFTER INSERT OR DELETE ON AKTORZY
FOR EACH ROW
EXECUTE FUNCTION log_operacje_aktorzy();


INSERT INTO AKTORZY (imie, nazwisko)
VALUES ('Jan', 'Kowalski');

DELETE FROM AKTORZY
WHERE imie = 'Jan' AND nazwisko = 'Kowalski';


SELECT * FROM AKTORZY_OPERACJE;

DROP TRIGGER trig_log_operacje_aktorzy 
ON AKTORZY;

DROP FUNCTION log_operacje_aktorzy();

ROLLBACK;
COMMIT;

--ZADANIE 2

SELECT * FROM PRACOWNICY;

CREATE OR REPLACE FUNCTION PIT(dochod REAL)
RETURNS REAL AS $$
DECLARE
    podatek REAL;
BEGIN
    IF dochod <= 85528 THEN
        podatek := dochod * 0.18 - 556.02;
        IF podatek < 0 THEN
            podatek := 0;  -- podatek nie może być ujemny
        END IF;
    ELSE
        podatek := 14839 + 0.32 * (dochod - 85528);
    END IF;

    RETURN ROUND(podatek::numeric, 2)::REAL;  -- rzutowanie z numeric z powrotem na real
END;
$$ LANGUAGE plpgsql;


select nazwisko, pensja, pit(pensja) from pracownicy;

INSERT INTO PRACOWNICY (ID_PRACOWNIKA, IMIE, NAZWISKO, MIASTO, PENSJA) VALUES ('6', 'JAN', 'KOZŁOWSKI', 'POZNAN', '85528');

INSERT INTO PRACOWNICY (ID_PRACOWNIKA, IMIE, NAZWISKO, MIASTO, PENSJA) VALUES ('7', 'MARCIN', 'NOWAK', 'WARSZAWA', '90000');

CREATE OR REPLACE FUNCTION HIRE(
    id_pracownika INT, 
    imie VARCHAR, 
    nazwisko VARCHAR, 
    miasto VARCHAR, 
    pensja REAL
)
RETURNS TEXT AS $$
BEGIN
    INSERT INTO pracownicy(id_pracownika, imie, nazwisko, miasto, pensja)
    VALUES (id_pracownika, imie, nazwisko, miasto, pensja);

    RETURN 'OK';  -- wstawienie powiodło się
EXCEPTION
    WHEN unique_violation THEN
        RETURN 'DUPLIKAT ID';  -- wyjątek UNIQUE_VIOLATION
END;
$$ LANGUAGE plpgsql;

select hire(6, 'Jan', 'Kowalski', 'Poznan', 100);
select hire(5, 'Anna', 'Nowak', 'Poznan', 200);
select hire(8, 'Anna', 'Nowak', 'Poznan', 200);

select * from pracownicy;

CREATE OR REPLACE FUNCTION DOUBLE_SALARY_FUN()
RETURNS TRIGGER AS $$
BEGIN
    -- Podwój pensję nowo wstawianego rekordu
    NEW.pensja := NEW.pensja * 2;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER DOUBLE_SALARY
BEFORE INSERT ON PRACOWNICY
FOR EACH ROW
EXECUTE FUNCTION DOUBLE_SALARY_FUN();

insert into pracownicy values(9, 'Jan', 'Kowalski', 'Poznan', 100);
select * from pracownicy where id_pracownika=9;
