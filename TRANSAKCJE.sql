begin;
delete from filmy;
rollback;
select * from filmy; 

begin;
insert into filmy (id_filmu, tytul, rok_produkcji, cena) values (11, 'KOMORNIK', 2005, 10.5);
savepoint P1;
delete from filmy;
savepoint P2;
delete from KOPIE;
rollback to P1;
commit;
select * from FILMY, KOPIE;
rollback;

begin;
insert into filmy (id_filmu, tytul, rok_produkcji, cena) values (11, 'KOMORNIK', 2005, 10.5);
commit;
select * from filmy;

begin;
update FILMY set rok_produkcji= 2000 where tytul= 'RONIN';
update FILMY set cena= 15 where tytul= 'RONIN';
COMMIT;
SELECT * FROM FILMY WHERE TYTUL= 'WESELE';

