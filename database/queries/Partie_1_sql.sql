-- ========================================
-- PARTIE 1 - ANALYSE EXPLORATOIRE DE LA BASE DE DONNÉES
-- ========================================
USE classicmodels;

SHOW TABLES;

/*Nombre de clients*/ 
SELECT COUNT(*) AS nombre_clients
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
ROUND(SUM(quantityOrdered * priceEach), 2) as montant_total_ventes,
ROUND(AVG(quantityOrdered *priceEach), 2) as panier_moyen
FROM orders 
JOIN orderdetails ON orders.orderNumber = orderdetails.orderNumber
WHERE orders.status = 'Shipped';

/*les 10 produits les plus vendus*/
SELECT 
productName, 
SUM(quantityOrdered) AS total_quantite_vendue
FROM products 
JOIN orderdetails ON products.productCode = orderdetails.productCode
GROUP BY  productName
ORDER BY total_quantite_vendue DESC
LIMIT 10;

/* Les 5 meilleurs clients par chiffre d'affaire*/
SELECT 
customers.customerNumber,
customers.customerName,
ROUND(SUM(quantityOrdered *priceEach), 2) AS chiffre_affaires
FROM customers 
JOIN orders ON customers.customerNumber = orders.customerNumber
JOIN orderdetails  ON orders.orderNumber = orderdetails.orderNumber
/* les commandes déjà livrés */
WHERE orders.status = 'Shipped' 
GROUP BY customers.customerNumber, customers.customerName
ORDER BY chiffre_affaires DESC
LIMIT 5;

/* Employé ayant réalisé le plus gros chiffre d'affaires*/
SELECT 
employeeNumber,
lastName,
ROUND(SUM(quantityOrdered *priceEach), 2) AS total_ventes
FROM employees 
JOIN customers ON employeeNumber = salesRepEmployeeNumber
JOIN orders  ON customers.customerNumber = orders.customerNumber
JOIN orderdetails  ON orders.orderNumber = orderdetails.orderNumber
GROUP BY employeeNumber, lastName
ORDER BY total_ventes DESC
LIMIT 1;

/*  la gamme de produits la plus rentable */
SELECT 
productLine, 
ROUND(
        (SUM(quantityOrdered * (priceEach - buyPrice)) / 
         SUM(quantityOrdered * buyPrice)) * 100, 
        2
    ) AS Taux_rentabilite
FROM products 
JOIN orderdetails ON products.productCode = orderdetails.productCode
GROUP BY products.productLine
ORDER BY Taux_rentabilite DESC
LIMIT 1;
