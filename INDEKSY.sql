CREATE TABLE PIASEK (
    ID_ZIARENKA SERIAL PRIMARY KEY,
    MASA_ZIARENKA REAL,
    KOLOR_ZIARENKA VARCHAR(10)
);
/*
PRIMARY KEY- GŁÓWNY KLUCZ
SERIAL → automatycznie nadaje kolejne wartości (1, 2, 3, …).
REAL → typ liczbowy zmiennoprzecinkowy (do masy).
VARCHAR(10) → tekst o maks. długości 10 znaków (na kolor). 
CROSS JOIN w SQL tworzy iloczyn kartezjański dwóch tabel.
Każdy wiersz z pierwszej tabeli łączy się z każdym wierszem z drugiej tabeli.
Jeśli tabela A ma m wierszy, a tabela B ma n wierszy, wynik CROSS JOIN będzie miał m × n wierszy.*/

INSERT INTO PIASEK (MASA_ZIARENKA, KOLOR_ZIARENKA) VALUES 
(0.020, 'żółty'),
(0.025, 'szary'),
(0.030, 'zielony'),
(0.040, 'niebieski');

ROLLBACK;
COMMIT;
SELECT * FROM PIASEK;
SELECT COUNT(*) FROM PIASEK;

INSERT INTO PIASEK (MASA_ZIARENKA, KOLOR_ZIARENKA)
SELECT a.MASA_ZIARENKA, b.KOLOR_ZIARENKA
FROM (SELECT * FROM PIASEK LIMIT 4) a
CROSS JOIN (SELECT * FROM PIASEK LIMIT 4) b
CROSS JOIN (SELECT * FROM PIASEK LIMIT 256) c
CROSS JOIN (SELECT * FROM PIASEK LIMIT 256) d;

SELECT KOLOR_ZIARENKA FROM PIASEK WHERE ID_ZIARENKA = '123456';
--4.295
SELECT COUNT (*) FROM PIASEK WHERE ID_ZIARENKA BETWEEN '500000' AND' 500005';
--3.325
SELECT COUNT (*) FROM PIASEK WHERE MASA_ZIARENKA = '0.025';
--1.764

CREATE INDEX PIASEK_IND ON PIASEK(ID_ZIARENKA);
-- AD 7. 1.219 Wniosek: indeks doskonale przyspiesza zapytania po pojedynczym ID.
-- AD 8. 4.100 Tutaj czas mogł się pogorszyć po dodaniu indeksu, Index Scan wymaga kilku odczytów stron danych; dla tak małego zakresu Sequential Scan był szybszy
-- AD 7. Indeks przyspiesza pojedyncze wyszukiwanie,
-- AD 8. Indeks nie zawsze przyspiesza COUNT(*) dla małych zakresów, bo operacja odczytu wielu stron z dysku (random I/O) może być wolniejsza niż prosty Sequential Scan.
-- AD 9.  3.097 Brak indeksu na kolumnie "MASA_ZIARENKA", Zapytanie po "MASA_ZIARENKA" nie może użyć indeksu na "ID_ZIARENKA", więc baza i tak skanuje całą tabelę.
-- AD 9. Jeśli wcześniej zapytanie było krótsze w cache (dane w RAM), a teraz zostało wykonane po operacjach powielania danych lub po innych zapytaniach, PostgreSQL może wymagać odczytu danych z dysku.
-- AD 9. Dodatkowo plan wykonania może być mniej optymalny po dodaniu indeksu na inną kolumnę, ponieważ PostgreSQL czasami próbuje użyć indeksów, nawet jeśli nie są efektywne.

DROP INDEX PIASEK_IND;
