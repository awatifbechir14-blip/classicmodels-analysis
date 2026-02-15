-- --------------------------------------------------------------
-- PARTIE 2- 2/2 : Procédures, Fonction et Triggers
-- --------------------------------------------------------------
-- --------------------------------------------------------------

USE classicmodels


-- 6.   Procédure stockée :calcul commission employé
-- ==============================================
DELIMITER // -- permet de delimiter la procedure 
CREATE PROCEDURE Calcule_Commission(IN num_employee INT) -- créer une procédure appelé calcule-commision qui prend en entrée un parametre num-omployee qui est un entier 
BEGIN -- debut 
SELECT 
employees.employeeNumber,
employees.firstName,
ROUND(SUM(quantityOrdered * priceEach) * 0.05, 2) AS commission -- on prend une comission de 5% sur le chiffre d'affaire 
FROM employees 
JOIN customers ON employees.employeeNumber = customers.salesRepEmployeeNumber -- relier les clients à l'employé qui les gère
JOIN orders  ON customers.customerNumber = orders.customerNumber -- relier chaque client à sa commande
JOIN orderdetails ON orders.orderNumber = orderdetails.orderNumber -- trouver les details de chaque commande
WHERE employees.employeeNumber = num_employee AND orders.status = 'Shipped' -- selectionner seulement l'employé dont on cherche la comission et les ventes qu'il a réalisé et livré 
GROUP BY employees.employeeNumber; -- grouper numero d'employé 
END //

DELIMITER ;
CALL CalculerCommission(1370); -- exemple de clacul de comission

-- 7.   Procédure stockée : Gestion de stock
-- ==============================================
DELIMITER //
CREATE PROCEDURE Gestion_Stockage (IN seuil_stock_minimal INT) -- creation de la procédure 
BEGIN
SELECT productCode, productName, quantityInStock
FROM products
WHERE quantityInStock < seuil_stock_minimal -- les produits dont la quantité est inférieur au seuil fixé
ORDER BY quantityInStock ; 
END //
DELIMITER ;

CALL Gestion_stockage (1000); -- exemple avec seuil egale à 1000 

-- 7. Fonction (customer lifetime value)
-- ======================================
DELIMITER //
CREATE FUNCTION CLV(numero_client INT) -- creation de la fonction
RETURNS DECIMAL(10,2) -- le decimal peut contenir jusqu'à 10 chiffres et deux après la virgule
DETERMINISTIC
BEGIN -- debut de la fonction
DECLARE total_val DECIMAL(10,2); -- declaration d'une variable locale 
SELECT SUM(amount) -- somme des paiement 
INTO total_val -- stocker le resultat de la somme dans cette variable 
FROM payments 
WHERE customerNumber = numero_client; -- selection d'un client avec son numero
RETURN IFNULL(total_val, 0); -- retourner la valeur de la somme de paiement si cela existe, si non retourne 0
END //
DELIMITER ;

-- Test pour un client précis (exemple) 
SELECT CLV(103); -- affiche tous les paiments que le client à affectué à l'entreprise 


-- ========================================
-- Les 3 TRIGGERS 
-- ========================================


-- TRIGGER 1 : AUDIT DES COMMANDES
-- ========================================

CREATE TABLE audit_orders ( -- Création  de la table d'audit 
id INT AUTO_INCREMENT PRIMARY KEY, -- Chaque ligne d'audit reçoit un numéro unique automatiquement.
orderNumber INT, -- le numero de commande 
ancien_statut VARCHAR(15),
nouveau_statut VARCHAR(15),
date_modification DATETIME); 

-- Creation du Tigger 
DELIMITER //
CREATE TRIGGER Commandes_audi -- creation d'un  trigger appélé Commandes_audi
AFTER UPDATE ON orders -- permet de dire que le declenchement se fait après la modification d'une commande existante
FOR EACH ROW
BEGIN
    INSERT INTO audit_orders (orderNumber, ancien_statut, nouveau_statut, date_modification) -- définit les colonnes cibles de ma table d'audit
    VALUES (NEW.orderNumber, OLD.status, NEW.status, NOW()); -- fournit les données correspondantes à chaque colonnes de la table ci-dessus
END //
DELIMITER ;

-- TRIGGER 2 : VALIDATION DU STOCK
-- ========================================
DELIMITER //

CREATE TRIGGER Verification_Stock
BEFORE INSERT ON orderdetails -- Avant d'ajouter la ligne de commande
FOR EACH ROW
BEGIN
    -- vérifie le stock du produit concerné
IF (SELECT quantityInStock FROM products WHERE productCode = NEW.productCode) < NEW.quantityOrdered THEN -- si la quantité en stock est inferieur à la quantité demandé de la nouvelle commande
        -- Si pas assez de stock on bloque la commande un message d'erreur
SIGNAL SQLSTATE '45000' 
SET MESSAGE_TEXT = ' Stock insuffisant pour valider cette ligne.';
    END IF;
END //

DELIMITER ;

-- TRIGGER 3 : Statut client
-- ========================================
-- Ajouter la colonne à la table customers
ALTER TABLE customers ADD COLUMN stat_client  VARCHAR(20) DEFAULT 'Normal';

DELIMITER //

CREATE TRIGGER statut_client_paiement -- creation du tigger
AFTER INSERT ON payments -- l'execution se lance après l'ajout d'un paiement
FOR EACH ROW
BEGIN -- debut 
    DECLARE total_paiement DECIMAL(10,2); -- creation d'une variable qui stock le total des paiement
    
    SELECT SUM(amount) INTO total_paiement -- Calculer la somme de tous les paiements et la mettre dans total_paye
    FROM payments 
    WHERE customerNumber = NEW.customerNumber; -- encaissement d'un nouveau paiement d'un client
    
    IF total_paiement > 50000 THEN -- Si le total dépasse 50000

        UPDATE customers -- modifier table customers pour mettre statut VIP pour ce client en particulier 
        SET stat_client = 'VIP'
        WHERE customerNumber = NEW.customerNumber;
    END IF;
END //

DELIMITER ;


-- TEST TRIGGER 1 : AUDIT DES COMMANDES
-- ========================================
UPDATE orders SET status = 'Disputed' WHERE orderNumber = 10100; -- modification de statut
SELECT * FROM audit_orders; -- verification de la creation 

-- TEST TRIGGER 2:  VALIDATION DU STOCK
-- ========================================
SELECT customerNumber, customerName, statut_client FROM customers WHERE customerNumber = 103;
INSERT INTO orderdetails (orderNumber, productCode, quantityOrdered, priceEach, orderLineNumber)
VALUES (10100, 'S10_1678', 10000, 95.70, 10);


-- TEST TRIGGER 3: Statut client
-- ========================================
SELECT customerNumber, customerName, stat_client FROM customers WHERE customerNumber = 103;
INSERT INTO payments (customerNumber, checkNumber, paymentDate, amount)
VALUES (103, 'TEST999', NOW(), 60000.00);


