# Krari — Base de données de location de voitures

**Brief 12 · Sprint 4 · Prénom Nom · 17/12/2026**

## 1. Présentation

Kari est une agence de location de voitures située à Nador. Ce projet consiste à concevoir une base de données relationnelle permettant de gérer les clients, les véhicules, les réservations, les paiements et les entretiens. L'objectif est de garantir la cohérence des données, de conserver l'historique des locations et de répondre aux questions métier à l'aide de requêtes SQL.

## 2. Installation

**SGBD choisi :** MySQL

Pour créer la base de données et les tables :

```bash
mysql -u root -p < schema.sql
```

Pour insérer les données :

```bash
mysql -u root -p kari < seed.sql
```

Pour exécuter les requêtes :

```bash
mysql -u root -p kari < queries.sql
```

## 3. Modélisation

### Entités et attributs

| Entité      | Attributs principaux                                                                                            | Clé primaire    |
| ----------- | --------------------------------------------------------------------------------------------------------------- | --------------- |
| clients     | id_client, nom, prenom, telephone, email, ville, date_permis                                                    | id_client       |
| vehicules   | immatriculation, marque, modele, annee, carburant, couleur, prix_jour_centimes, kilometrage                     | immatriculation |
| reservation | id_reservation, id_client, immatriculation, date_debut, date_fin, prix_par_jour, caution, statut, date_creation | id_reservation  |
| paiement    | id_paiement, id_reservation, date_paiement, montant, mode                                                       | id_paiement     |
| entretien   | id_entretien, immatriculation, le_type, date_prevue, date_realisee, cout_centimes                               | id_entretien    |

### Relations et cardinalités

| Relation                | Cardinalité | Clé étrangère               |
| ----------------------- | ----------- | --------------------------- |
| clients → reservation   | 1:N         | reservation.id_client       |
| vehicules → reservation | 1:N         | reservation.immatriculation |
| reservation → paiement  | 1:N         | paiement.id_reservation     |
| vehicules → entretien   | 1:N         | entretien.immatriculation   |

Une réservation concerne un seul client et un seul véhicule. Un client peut effectuer plusieurs réservations et un véhicule peut être associé à plusieurs réservations au fil du temps.

### ERD

![ERD](docs/erd.png)

## 4. Choix de modélisation (au moins 3, justifiés)

1. **Choix : Utilisation de la table pivot `reservation`.**

   **Pourquoi :** Un client peut louer plusieurs véhicules et un véhicule peut être loué par plusieurs clients au fil du temps. La relation entre clients et véhicules est donc de type N:N. La table `reservation` permet de gérer cette relation et de stocker les informations propres à chaque location : dates, prix par jour, caution et statut.

2. **Choix : Utilisation des clés étrangères.**

   **Pourquoi :** Les clés étrangères garantissent la cohérence des relations entre les tables. Une réservation doit obligatoirement être associée à un client et à un véhicule existants. Un paiement doit être associé à une réservation existante et un entretien doit être associé à un véhicule existant.

3. **Choix : Utilisation de contraintes CHECK.**

   **Pourquoi :** Les contraintes CHECK permettent de respecter les règles de gestion et d'empêcher l'insertion de valeurs incorrectes. Par exemple, la date de fin d'une réservation doit être postérieure à sa date de début, la caution doit être comprise entre 0 et 500000 centimes et le prix par jour doit être compris entre 20000 et 80000 centimes.

4. **Choix : ON DELETE RESTRICT pour les véhicules.**

   **Pourquoi :** La suppression d'un véhicule qui possède des réservations est refusée. Cela permet de conserver l'historique des locations et d'éviter de perdre les informations liées aux anciennes réservations.

5. **Choix : ON DELETE CASCADE pour les paiements.**

   **Pourquoi :** Un paiement dépend directement d'une réservation. Si une réservation est supprimée, ses paiements sont également supprimés, car ils n'ont plus de sens sans leur réservation.

## 5. Contraintes d'intégrité

| Table       | Contrainte             | Type     | Règle de gestion                                                          |
| ----------- | ---------------------- | -------- | ------------------------------------------------------------------------- |
| clients     | id_client              | PK       | Identifiant unique du client                                              |
| clients     | nom, prenom, telephone | NOT NULL | Informations obligatoires                                                 |
| clients     | telephone              | UNIQUE   | Un téléphone identifie un seul client                                     |
| clients     | email                  | UNIQUE   | Un e-mail ne peut pas être partagé entre plusieurs clients                |
| vehicules   | immatriculation        | PK       | Une immatriculation est unique                                            |
| vehicules   | prix_jour_centimes     | CHECK    | Prix compris entre 20000 et 80000 centimes                                |
| reservation | id_reservation         | PK       | Identifiant unique de la réservation                                      |
| reservation | id_client              | FK       | Référence un client existant                                              |
| reservation | immatriculation        | FK       | Référence un véhicule existant                                            |
| reservation | id_client, date_debut  | UNIQUE   | Un client ne peut pas avoir deux réservations qui commencent le même jour |
| reservation | statut                 | DEFAULT  | Valeur par défaut : en_attente                                            |
| reservation | date_fin               | CHECK    | Date de fin postérieure à la date de début                                |
| reservation | caution                | CHECK    | Caution comprise entre 0 et 500000 centimes                               |
| reservation | prix_par_jour          | CHECK    | Prix compris entre 20000 et 80000 centimes                                |
| reservation | statut                 | CHECK    | Valeur parmi les statuts autorisés                                        |
| paiement    | id_paiement            | PK       | Identifiant unique du paiement                                            |
| paiement    | id_reservation         | FK       | Référence une réservation existante                                       |
| paiement    | montant                | CHECK    | Montant strictement positif                                               |
| paiement    | mode                   | CHECK    | Mode parmi especes, carte et virement                                     |
| entretien   | id_entretien           | PK       | Identifiant unique de l'entretien                                         |
| entretien   | immatriculation        | FK       | Référence un véhicule existant                                            |
| entretien   | cout_centimes          | CHECK    | Coût positif ou nul                                                       |

**Suppression d'un véhicule référencé :**

La suppression est refusée grâce à `ON DELETE RESTRICT`. Cette règle permet de préserver les réservations passées et leur historique.

**Suppression d'une réservation :**

La suppression d'une réservation entraîne la suppression de ses paiements grâce à `ON DELETE CASCADE`.

## 6. Nettoyage des données brutes

Les fichiers CSV fournis contiennent des données brutes qui doivent être vérifiées avant leur insertion dans la base.

| Fichier               | Anomalie repérée                      | Décision    | Justification |
| --------------------- | ------------------------------------- | ----------- | ------------- |
| clients_brut.csv      | À compléter après vérification du CSV | À compléter | À justifier   |
| vehicules_brut.csv    | À compléter après vérification du CSV | À compléter | À justifier   |
| reservations_brut.csv | À compléter après vérification du CSV | À compléter | À justifier   |
| paiements_brut.csv    | À compléter après vérification du CSV | À compléter | À justifier   |
| entretiens_brut.csv   | À compléter après vérification du CSV | À compléter | À justifier   |

Les réservations utilisent le téléphone du client et l'immatriculation du véhicule dans les données brutes. Lors de l'insertion, le téléphone permet de retrouver `id_client` et l'immatriculation permet de retrouver le véhicule correspondant.

Les identifiants des tables sont ensuite utilisés pour établir les relations avec les clés étrangères.

Tout attribut CSV qui ne correspond pas clairement à une entité doit être documenté ou écarté avec une justification.

## 7. Jeu d'essai

Les données insérées dans `seed.sql` respectent les volumes minimaux demandés.

| Table       | Nombre de lignes | Minimum demandé |
| ----------- | ---------------: | --------------: |
| clients     |               10 |               8 |
| vehicules   |                6 |               6 |
| reservation |               23 |              20 |
| paiement    |               17 |              12 |
| entretien   |               10 |               8 |

**Tests d'erreur provoqués :**

- Insertion d'une immatriculation en double → la contrainte PRIMARY KEY doit refuser l'insertion.
- Suppression d'un véhicule référencé par une réservation → `ON DELETE RESTRICT` doit refuser la suppression.

_Ajouter les messages d'erreur obtenus et les captures d'écran après avoir effectué les tests._

## 8. Requêtes métier

## 8. Requêtes métier

| N°  | Question métier                                         | Notions SQL utilisées                    |
| --- | ------------------------------------------------------- | ---------------------------------------- |
| 1   | Véhicules disponibles aujourd'hui                       | NOT EXISTS, sous-requête, WHERE, CURDATE |
| 2   | Réservations d'un client avec modèle et immatriculation | INNER JOIN, ON, WHERE                    |
| 3   | Chiffre d'affaires par mois                             | SUM, WHERE, MONTH, YEAR, CURDATE         |
| 4   | Clients sans réservation                                | LEFT JOIN, ON, IS NULL                   |
| 5   | Véhicules dont le prix journalier dépasse la moyenne    | AVG, sous-requête, WHERE                 |
| 6   | Réservations par statut                                 | COUNT, GROUP BY                          |
| 7   | Clients ayant plus de 2 réservations                    | COUNT, GROUP BY, HAVING                  |
| 8   | Total encaissé par marque de véhicule                   | INNER JOIN, SUM, GROUP BY                |

## 9. Difficultés rencontrées

_À compléter avec les problèmes réellement rencontrés pendant le développement._

Exemples :

- Comprendre les relations entre les tables et les cardinalités.
- Choisir les bonnes contraintes de clés étrangères.
- Comprendre le fonctionnement de `ON DELETE RESTRICT` et `ON DELETE CASCADE`.
- Corriger les erreurs de syntaxe SQL et les erreurs de noms de colonnes.
- Utiliser les jointures et les fonctions d'agrégation.

## 10. Captures

## 📸 Captures d'écran

### 1. ERD de la base de données
![ERD de la base de données](docs/screenshots/erd-diagram.png)

### 2. Résultats des requêtes SQL
![Résultat de la requête 1](docs/screenshots/query1.png)

![Résultat de la requête 2](docs/screenshots/query2.png)

![Résultats des requêtes 3 à 6](docs/screenshots/query3-6.png)

![Résultats des requêtes 7 et 8](docs/screenshots/query7-8.png)

### 3. Insertion d'une immatriculation en double refusée
![Erreur insertion immatriculation en double](docs/screenshots/repeat-error.png)

### 4. Suppression d'un véhicule référencé refusée
![Erreur suppression véhicule référencé](docs/screenshots/delete-error.png)