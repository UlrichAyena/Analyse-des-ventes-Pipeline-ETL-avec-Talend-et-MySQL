# 📊 Analyse des ventes – Pipeline ETL avec Talend et MySQL

Projet  autour de **l'intégration et du traitement des données** : des fichiers Excel de ventes sont chargés dans une base **MySQL** via un flux **ETL Talend Open Studio**, puis exploités en **SQL** pour analyser la performance commerciale.

---

## 🎯 Objectifs

- Concevoir le **modèle de données** (schéma conceptuel) et créer les tables dans MySQL.
- Construire un **pipeline ETL** avec Talend pour intégrer les fichiers sources (extraction, transformation, chargement).
- Écrire des **requêtes SQL analytiques** pour suivre les ventes, la rentabilité, les clients et leurs comportements d'achat.

---

## 🛠️ Technologies utilisées

| Outil | Rôle |
|---|---|
| **Talend Open Studio** | Intégration et transformation des données (ETL) |
| **MySQL 8.0+** | Stockage des données et analyse SQL |
| **Excel (.xlsx)** | Fichiers sources |
| **SQL** | CTE, fonctions de fenêtrage (`LAG`), jointures, agrégations |

---

## 🔄 Déroulement du projet

### 1. Conception du schéma de la base de données

Le **schéma conceptuel** décrit les 4 tables et leurs relations : la table de faits `ventes` est reliée aux dimensions `clients`, `produits` et `date`.

![Schéma conceptuel de la base de données](Schema%20conceptuel.png)

### 2. Création des tables dans MySQL

Avant toute intégration, les tables sont créées dans MySQL (base de données, tables, clés primaires et clés étrangères) afin que Talend dispose d'une structure cible prête à recevoir les données.

| Table | Colonnes |
|---|---|
| `ventes` | `vente_id`, `date`, `client_id`, `produit_id`, `quantite`, `prix_unitaire`, `remise`, `mode_paiement` |
| `produits` | `produit_id`, `nom`, `categorie`, `marque`, `prix`, `cout`, `stock` |
| `clients` | `client_id`, `nom`, `ville`, `region`, `age`, `genre`, `date_inscription`, `profession`, `revenu` |
| `date` | `Date`, `Annee`, `Mois` |

### 3. Intégration des données avec Talend (ETL)

Un job Talend a été réalisé pour **chacune des 4 sources** (`clients`, `date`, `produits`, `ventes`) :

1. **Extract** : lecture des fichiers Excel.
2. **Transform** : nettoyage et mise en conformité des données (typage, formats, etc.).
3. **Load** : chargement dans les tables MySQL correspondantes.

**Flux clients**

![Traitement clients](Traitement%20clients.png)

**Flux date**

![Traitement date](Traitement%20date.png)

**Flux produits**

![Traitement produits](Traitement%20produits.png)

**Flux ventes**

![Traitement ventes](Traitement%20ventes.png)

### 4. Analyse des données en SQL

Les requêtes du fichier `Requêtes_SQL_Analyse des ventes.sql` exploitent les données intégrées pour calculer des indicateurs de performance.

---

## 🧮 Règles de calcul

```
Chiffre d'affaires (CA) = quantite × prix_unitaire × (1 − remise / 100)
Profit                  = (prix_unitaire × (1 − remise / 100) − cout) × quantite
Taux de marge           = profit / CA × 100
```

---

## 🔍 Analyses réalisées

### 1. Performances commerciales
- Chiffre d'affaires total
- Chiffre d'affaires par année et **croissance annuelle** (CTE + `LAG`)
- Évolution mensuelle du chiffre d'affaires

### 2. Produits
- Top 10 des produits les plus vendus
- Chiffre d'affaires par catégorie
- Classement des produits les plus rentables

### 3. Clients
- Top 10 des clients par CA et leur **part dans le CA total**
- Répartition du CA par région
- Chiffre d'affaires par profession

### 4. Comportements d'achat
- Répartition des ventes par mode de paiement
- Impact des remises sur les ventes (nombre de ventes, CA, panier moyen)

### 5. Rentabilité
- Profit global réalisé
- Profit et taux de marge par catégorie

---

## 🚀 Reproduire le projet

1. Créer la base de données et les tables dans **MySQL 8.0+** (selon le schéma conceptuel).
2. Ouvrir **Talend Open Studio** et recréer/importer les jobs de chargement pour `clients`, `date`, `produits` et `ventes`, en pointant vers les fichiers `.xlsx` et la connexion MySQL.
3. Exécuter les jobs dans l'ordre : dimensions (`clients`, `date`, `produits`) puis table de faits (`ventes`).
4. Exécuter les requêtes du fichier `Requêtes_SQL_Analyse des ventes.sql`.

> 💡 Les tables de dimensions sont à charger avant `ventes` pour respecter les contraintes de clés étrangères.

---

## 💡 Compétences mises en œuvre

- Modélisation de données (schéma conceptuel)
- Conception de pipelines ETL (Talend)
- Création et administration de tables MySQL
- SQL avancé : CTE, fonctions de fenêtrage, agrégations, jointures
- Analyse de la performance commerciale et de la rentabilité

---

## 👤 Auteur

**AYENA Mahougnon** — Data Analyst / Data Scientist

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/mahougnon-ayena/)
[![GitHub](https://img.shields.io/badge/GitHub-100000?style=flat&logo=github&logoColor=white)](https://github.com/UlrichAyena)
