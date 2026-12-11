
/*==============================================================================
 PROJET      : Analyse des ventes — pipeline Talend (ETL) + MySQL
 CONTEXTE    : Données de ventes chargées dans MySQL via Talend Open Studio,
               puis analysées en SQL pour piloter la performance commerciale.
 SGBD        : MySQL 8.0+ 

 TABLES UTILISÉES

   ventes   (vente_id,date,client_id,produit_id,quantite,prix_unitaire,remise,mode_paiement)
   produits ( produit_id,nom,categorie,marque,prix,cout,stock)
   clients  (client_id,nom,ville,region,age,genre,date_inscription,profession,revenu)
   date     (Date, Annee, Mois)

 RÈGLES DE CALCUL
   Chiffre d'affaires (CA) = quantite * prix_unitaire * (1 - remise / 100)
   Profit                  = (prix_unitaire * (1 - remise / 100) - cout) * quantite

 SOMMAIRE
   1. Performances commerciales   (CA total, annuel, mensuel)
   2. Produits                    (top ventes, CA par catégorie, rentabilité)
   3. Clients                     (top clients, régions, professions)
   4. Comportements d'achat       (modes de paiement, remises)
   5. Rentabilité                 (profit global, profit par catégorie)
==============================================================================
*/


/* ==========================================================================
   1. ANALYSE DES PERFORMANCES COMMERCIALES
   ========================================================================== */

/* Chiffre d'affaires total */

SELECT
    ROUND(SUM(quantite * prix_unitaire * (1 - remise / 100)), 2) AS chiffre_affaires_total
FROM ventes;


/* Chiffre d'affaires par année et croissance annuelle (CTE + LAG) */

WITH ca_annuel AS (
    SELECT
        d.Annee,
        SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100)) AS ca
    FROM ventes v
    JOIN `date` d
        ON v.date = d.Date
    GROUP BY d.Annee
)
SELECT
    Annee,
    ROUND(ca, 2) AS chiffre_affaires,
    ROUND(
        (ca - LAG(ca) OVER (ORDER BY Annee))
        / LAG(ca) OVER (ORDER BY Annee) * 100,
        2
    ) AS croissance_pct
FROM ca_annuel
ORDER BY Annee;


/* Évolution mensuelle du chiffre d'affaires (CTE) */

WITH ventes_mensuelles AS (
    SELECT
        d.Annee,
        d.Mois,
        SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100)) AS chiffre_affaires
    FROM ventes v
    JOIN `date` d
        ON v.date = d.Date
    GROUP BY d.Annee, d.Mois
)
SELECT Annee, Mois,
    ROUND(chiffre_affaires, 2) AS chiffre_affaires
FROM ventes_mensuelles
ORDER BY Annee, Mois;


/* ==========================================================================
   2. ANALYSE DES PRODUITS
   ========================================================================== */

/*  Top 10 des produits les plus vendus */

SELECT p.nom, p.categorie,
    SUM(v.quantite) AS quantite_vendue
FROM ventes v
JOIN produits p
    ON v.produit_id = p.produit_id
GROUP BY p.produit_id, p.nom, p.categorie
ORDER BY quantite_vendue DESC
LIMIT 10;


/* Chiffre d'affaires par catégorie */

SELECT p.categorie,
    ROUND(SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100)), 2) AS chiffre_affaires
FROM ventes v
JOIN produits p
    ON v.produit_id = p.produit_id
GROUP BY p.categorie
ORDER BY chiffre_affaires DESC;


/* Classement des produits les plus rentables */

SELECT p.nom,
    ROUND(
        SUM((v.prix_unitaire * (1 - v.remise / 100) - p.cout) * v.quantite),
        2
    ) AS profit
FROM ventes v
JOIN produits p
    ON v.produit_id = p.produit_id
GROUP BY p.produit_id, p.nom
ORDER BY profit DESC;


/* ==========================================================================
   3. ANALYSE DES CLIENTS
   ========================================================================== */

/*  Top 10 des clients par CA et part dans le CA total (CTE) */

WITH ca_client AS (
    SELECT c.client_id, c.nom, c.region,
        SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100)) AS ca
    FROM ventes v
    JOIN clients c
        ON v.client_id = c.client_id
    GROUP BY c.client_id, c.nom, c.region
),
total AS (
    SELECT SUM(ca) AS ca_total
    FROM ca_client
)
SELECT
    cc.nom,
    cc.region,
    ROUND(cc.ca, 2)                       AS chiffre_affaires,
    ROUND(cc.ca / t.ca_total * 100, 2)    AS part_ca_pct
FROM ca_client cc
CROSS JOIN total t
ORDER BY cc.ca DESC
LIMIT 10;


/*  Répartition du chiffre d'affaires par région */

SELECT c.region,
    ROUND(SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100)), 2) AS chiffre_affaires
FROM ventes v
JOIN clients c
    ON v.client_id = c.client_id
GROUP BY c.region
ORDER BY chiffre_affaires DESC;


/*  Chiffre d'affaires par profession */

SELECT c.profession,
    ROUND(SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100)), 2) AS chiffre_affaires
FROM ventes v
JOIN clients c
    ON v.client_id = c.client_id
GROUP BY c.profession
ORDER BY chiffre_affaires DESC;


/* ==========================================================================
   4. ANALYSE DES COMPORTEMENTS D'ACHAT
   ========================================================================== */

/* Répartition des ventes par mode de paiement */

SELECT
    mode_paiement,
    COUNT(*) AS nombre_transactions,
    ROUND(SUM(quantite * prix_unitaire * (1 - remise / 100)), 2) AS chiffre_affaires
FROM ventes
GROUP BY mode_paiement
ORDER BY chiffre_affaires DESC;


/*  Impact des remises sur les ventes (CTE) */

WITH ventes_calculees AS (
    SELECT
        remise,
        quantite * prix_unitaire * (1 - remise / 100) AS ca_ligne
    FROM ventes
)
SELECT
    remise,
    COUNT(*)                  AS nombre_ventes,
    ROUND(SUM(ca_ligne), 2)   AS chiffre_affaires,
    ROUND(AVG(ca_ligne), 2)   AS panier_moyen
FROM ventes_calculees
GROUP BY remise
ORDER BY remise;


/* ==========================================================================
   5. ANALYSE DE LA RENTABILITÉ
   ========================================================================== */

/*  Profit global réalisé */

SELECT
    ROUND(
        SUM((v.prix_unitaire * (1 - v.remise / 100) - p.cout) * v.quantite),
        2
    ) AS profit_total
FROM ventes v
JOIN produits p
    ON v.produit_id = p.produit_id;


/* Profit et taux de marge par catégorie (CTE) */

WITH profit_categorie AS (
    SELECT
        p.categorie,
        SUM(v.quantite * v.prix_unitaire * (1 - v.remise / 100))                  AS ca,
        SUM((v.prix_unitaire * (1 - v.remise / 100) - p.cout) * v.quantite)       AS profit
    FROM ventes v
    JOIN produits p
        ON v.produit_id = p.produit_id
    GROUP BY p.categorie
)
SELECT
    categorie,
    ROUND(ca, 2)                  AS chiffre_affaires,
    ROUND(profit, 2)              AS profit,
    ROUND(profit / ca * 100, 2)   AS taux_marge_pct
FROM profit_categorie
ORDER BY profit DESC;
