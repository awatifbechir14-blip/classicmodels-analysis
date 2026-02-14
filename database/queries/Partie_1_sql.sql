-- ========================================
-- PARTIE 1 - ANALYSE EXPLORATOIRE DE LA BASE DE DONNÉES
-- ========================================
USE classicmodels;

SHOW TABLES; -- Permet d'afficher les tables 

/*Nombre de clients*/ 
SELECT COUNT(*) AS nombre_clients -- Compte le nombre de clients extrait de la table des consommateurs " customers"
FROM customers; 

/*Nombre d'employés*/
SELECT COUNT(*) AS nombre_employés
FROM employees;

/* Nombre de bureaux*/
SELECT COUNT(*) AS nombre_bureaux
FROM offices; 

/* Nombre de commandes*/
SELECT COUNT(*) AS nombre_commandes
FROM orders; 

/* Nombre de produits*/
SELECT COUNT(*) AS nombre_produits
FROM productlines;

/*Nombre de gammes*/
 SELECT COUNT(*) AS nombre_gammes
FROM products;  

/* Repartition geographique des cliens par pays*/
SELECT 
country AS pays,
COUNT(*) AS nombre_clients
FROM customers
GROUP BY country; 

/* Nombre de commande par statut*/
SELECT
status as Statut,
COUNT(*) as Nombre_de_commande 
FROM orders 
GROUP BY status; 

/*Montant total des ventes et panier moyen */
SELECT 
-- Chiffre d'affaires total = somme de (quantité × prix) pour toutes les lignes
ROUND(SUM(quantityOrdered * priceEach), 2) as montant_total_ventes,
ROUND(AVG(quantityOrdered *priceEach), 2) as panier_moyen
FROM orders 
JOIN orderdetails ON orders.orderNumber = orderdetails.orderNumber -- récupérer le détail des produits vendus avec join
WHERE orders.status = 'Shipped'; -- prise en compte des commandes livrés uniquement

/*les 10 produits les plus vendus*/
SELECT 
productName, 
-- Quantité totale vendue = somme de toutes les quantités commandées
SUM(quantityOrdered) AS total_quantite_vendue
FROM products 
JOIN orderdetails ON products.productCode = orderdetails.productCode -- récupérer les quantités vendues de orderdetails
GROUP BY  productName -- grouper par nom de produits
ORDER BY total_quantite_vendue DESC
LIMIT 10; 

/* Les 5 meilleurs clients par chiffre d'affaire*/
SELECT 
customers.customerNumber,
customers.customerName,
ROUND(SUM(quantityOrdered *priceEach), 2) AS chiffre_affaires
FROM customers 
JOIN orders ON customers.customerNumber = orders.customerNumber -- Faire le lien entre les clients et les commandes qu'ils ont passé
JOIN orderdetails  ON orders.orderNumber = orderdetails.orderNumber -- Faire le lien entre les commandes et les details des commandes (produits, quantités, prix)
WHERE orders.status = 'Shipped' -- les commandes déjà livrés 
GROUP BY customers.customerNumber, customers.customerName -- Grouper les chffres d'affaire par Numero et Nom des clients permet d'afficher 
ORDER BY chiffre_affaires DESC -- affichage du chiffre d'affaire par odre décroissant
LIMIT 5; -- limiter l'affichage aux cinqs plus grands chiffres d'affaires 

/* Employé ayant réalisé le plus gros chiffre d'affaires*/
SELECT 
employeeNumber,
lastName,
ROUND(SUM(quantityOrdered *priceEach), 2) AS total_ventes -- Un employé génère du chiifre d'affaire via les clients qu'il gère
FROM employees 
JOIN customers ON employeeNumber = salesRepEmployeeNumber -- permet le numero d'un employé aux clients qu'il gère 
JOIN orders  ON customers.customerNumber = orders.customerNumber -- Relier les clients à leurs commandes
JOIN orderdetails  ON orders.orderNumber = orderdetails.orderNumber -- Relier les commandes aux détails de chaque commande
GROUP BY employeeNumber, lastName -- Afficher le chiffre d'affaire de chaque employé en l'identifiant par son numero et son nom
ORDER BY total_ventes DESC -- DESC permet d'afficher le total de ventes par ordre decroissant
LIMIT 1; -- puis cette ligne permet de limiter à un seul affichage, donc ici prendre le plus grand

/*  la gamme de produits la plus rentable */
SELECT 
productLine, 
-- Taux de rentabilité = (Total des marges / Total des coûts) × 100
-- Marge par ligne = (priceEach - buyPrice) × quantityOrdered
-- Coût par ligne = buyPrice × quantityOrdered
ROUND(
        (SUM(quantityOrdered * (priceEach - buyPrice)) / 
         SUM(quantityOrdered * buyPrice)) * 100, 
        2
    ) AS Taux_rentabilite
FROM products 
JOIN orderdetails ON products.productCode = orderdetails.productCode -- pour récupérer les quantités vendues et les prix de vente de chaque produit
GROUP BY products.productLine -- afficher le taux de marge de chaque gamme de produits 
ORDER BY Taux_rentabilite DESC -- afficher le taux de rentabilité par ordre décroissant
LIMIT 1; -- permet de limiter l'affichage à un seul 
