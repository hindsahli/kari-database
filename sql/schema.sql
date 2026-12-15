create database kari ;

use kari ;

CREATE TABLE clients (
    id_client VARCHAR(10) PRIMARY KEY,
    nom VARCHAR(30),
    prenom VARCHAR(30),
    telephone VARCHAR(13),
    email VARCHAR(30),
    ville VARCHAR(30),
    date_optention DATE
);

INSERT INTO clients VALUES
("C01", "El Amrani", "Karim", "612345601", "karim.elamrani@exemple.ma", "Nador", "2015-06-12"),
("C02", "Benali", "Sara", "623456702", "sara.benali@exemple.ma", "Nador", "2019-03-04"),
("C03", "Ouazzani", "Mehdi", "634567803", "mehdi.ouazzani@exemple.ma", "Selouane", "2012-11-20"),
("C04", "Haddou", "Nadia", "645678904", "nadia.haddou@exemple.ma", "Nador", "2020-09-15"),
("C05", "Martin", "Julien", "656789005", "julien.martin@exemple.fr", "Lyon", "2010-01-08"),
("C06", "Ait Brahim", "Youssra", "667890106", "youssra.aitbrahim@exemple.ma", "Zaio", "2018-07-30"),
("C07", "Tahiri", "Omar", "678901207", "omar.tahiri@exemple.ma", "Nador", "2016-05-22"),
("C08", "Rahmouni", "Imane", "689012308", "imane.rahmouni@exemple.ma", "Al Hoceima", "2021-02-11"),
("C09", "Garcia", "Lucia", "690123409", "lucia.garcia@exemple.es", "Malaga", "2014-10-03"),
("C10", "Bouzid", "Anas", "601234510", "anas.bouzid@exemple.ma", "Nador", "2022-12-01"),
("C03b", "OUAZZANI", "mehdi", "06 34 56 78 03", "mehdi.ouazzani@exemple.ma", "Selouane", "2012-11-20");