-- ================================================================
-- PARTIE 2 - 1/2  REQUÊTES SQL AVANCÉES
-- ================================================================
USE classicmodels;

-- 1.Analyse des ventes avec WINDOW FUNCTIONS
-- ==============================================
SELECT 
orders.orderNumber,
customerName,
ROUND(SUM(quantityOrdered * priceEach), 2) AS montant_vente,
    
-- RANG : Classement de montants des ventes par ordre décroissant grâce à RANK(), OVER et DESC 
RANK() OVER (ORDER BY SUM(quantityOrdered *priceEach) DESC) AS rang_montant_vente,
    
-- MOYENNE MOBILE : Moyenne du montant des 5 dernières ventes avec AVG OVER ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
    ROUND(AVG(SUM(quantityOrdered * priceEach)) OVER (ORDER BY orderDate ROWS BETWEEN 4 PRECEDING AND CURRENT ROW), 2) AS moyenne_montant_5ventes,
    -- POURCENTAGE : Part du montant de chaque vente dans le total
    ROUND(SUM(quantityOrdered * priceEach) * 100.0 / 
          SUM(SUM(quantityOrdered * priceEach)) OVER (), 2) AS pourcentage_du_total

FROM orders
JOIN orderdetails  ON orders.orderNumber = orderdetails.orderNumber -- permet de recuper la quantité et le prix de chaque produit d'une commande du tableau orderdetails
JOIN customers ON orders.customerNumber = customers.customerNumber -- recuperer le nom de chaque client dont on a le numero
WHERE orders.status = 'Shipped' -- prise en compte des commandes livrés uniquement
GROUP BY orders.orderNumber, customers.customerName  -- grouper toutes les informations sur le rang, moyenne et pourcentage en fonction de chaque client avec son nom et son numero
ORDER BY orders.orderDate DESC; -- Affichage des resultat par ordre chronologique du plus récent au moins récent

-- 2. Hiérarchie organisationnelle avec CTE RÉCURSIF
-- ==============================================

WITH RECURSIVE hierarchie AS ( -- création d'un table temporaire qui se consulte elle-même
-- Tout d'abord on identifie le chef)
SELECT 
employeeNumber, 
firstName, 
lastName, 
jobTitle,
reportsTo, 
1 AS niveau-- Permet de mettre le chef au niveau 1
FROM employees 
WHERE reportsTo IS NULL -- Le chef n'a pas de superieur, cette manière permet d'identifier le chef 
UNION ALL -- Elle permet de concaténer les enregistrements de tous ces requêtes
-- Ensuite on identife les subordonnées 
SELECT 
employees.employeeNumber, 
employees.firstName, 
employees.lastName, 
employees.jobTitle,
employees.reportsTo, 
hierarchie.niveau + 1 -- permet de classer les subordonnées par niveau en partant du chef
FROM employees 
JOIN hierarchie  ON employees.reportsTo = hierarchie.employeeNumber -- fait le lien entre les employés et leur chef
)
SELECT 
niveau,
lastName,
firstName,
jobTitle
FROM hierarchie 
ORDER BY niveau; -- permet de classer par niveau


-- 3.  Segmentation clients VIP avec JOINTURES MULTIPLES
-- ==============================================

SELECT 
customers.customerName,
offices.city AS bureau,
COUNT(DISTINCT orders.orderNumber) AS Nombre_commandes, -- compte le nombre de commande distinct 
ROUND(SUM(quantityOrdered * priceEach), 2) AS Montant_vente, 
employees.firstName as Nom_employé, 
    CASE -- test des cas avec CASE WHEN et THEN
        WHEN COUNT(DISTINCT orders.orderNumber) >= 10 AND SUM(quantityOrdered * priceEach) >= 100000 THEN 'Client_VIP'
        WHEN COUNT(DISTINCT orders.orderNumber) >= 5 AND SUM(quantityOrdered * priceEach) >= 50000 THEN 'Client_Régulier'
        ELSE 'client_Normal'
    END AS Segmentation_client

FROM customers 
JOIN orders  ON customers.customerNumber = orders.customerNumber -- permet de relier les clients à leur commande
JOIN orderdetails  ON orders.orderNumber = orderdetails.orderNumber
LEFT JOIN payments ON customers.customerNumber = payments.customerNumber -- relie les clients à leurs paiements.
JOIN employees  ON customers.salesRepEmployeeNumber = employees.employeeNumber -- relies chaque client au vendeurqui s'occupe de lui
JOIN offices  ON employees.officeCode = offices.officeCode -- permet d'avoir le bureau de chaque vendeur
WHERE orders.status = 'Shipped'
GROUP BY customers.customerName, employees.firstName, offices.city
ORDER BY  Montant_vente DESC; -- afficher en premier les montants de ventes les plus élevés

-- 4.  Analyse temporelle avec SOUS-REQUÊTES CORRÉLÉS
-- ==============================================
SELECT 
orders.orderDate, 
orders.customerNumber, 

-- Statut_client : NOUVEAU (1ère commande) ou RETENTION (client qui revient)
CASE 
 WHEN (SELECT COUNT(*) FROM orders o2 
WHERE o2.customerNumber = orders.customerNumber AND o2.orderDate < orders.orderDate AND o2.status = 'Shipped') = 0 
 THEN 'NOUVEAU_CLIENT' 
 ELSE 'RETENTION' 
 END AS statut_client  -- verifier la condition pour le meme consommmateur identifié par son numero si il a deja commander auparavant en comparant la quete et la sous-requete
    
FROM orders 
WHERE orders.status = 'Shipped'
ORDER BY orders.orderDate ; 

-- 5.  Rapport PIVOT ventes par gamme et trimestre
-- ==============================================

SELECT 
productlines.productLine AS gamme,
-- Premier trimestre
ROUND(SUM(CASE WHEN MONTH(orders.orderDate) BETWEEN 1 AND 3 THEN quantityOrdered * priceEach ELSE 0 END), 2) AS T1,
    
-- Deuxième trimestre
ROUND(SUM(CASE WHEN MONTH(orders.orderDate) BETWEEN 4 AND 6 THEN quantityOrdered * priceEach ELSE 0 END), 2) AS T2,

-- Troisième trimestre
ROUND(SUM(CASE WHEN MONTH(orders.orderDate) BETWEEN 7 AND 9 THEN quantityOrdered * priceEach ELSE 0 END), 2) AS T3,

-- Quatrième trimestre
ROUND(SUM(CASE WHEN MONTH(orders.orderDate) BETWEEN 10 AND 12 THEN quantityOrdered * priceEach ELSE 0 END), 2) AS T4

FROM productlines
JOIN products  ON productlines.productLine = products.productLine
JOIN orderdetails  ON products.productCode = orderdetails.productCode
JOIN orders  ON orderdetails.orderNumber = orders.orderNumber
WHERE orders.status = 'Shipped'
GROUP BY productlines.productLine;

