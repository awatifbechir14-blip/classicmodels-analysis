import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import sys
import os

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from database.connection import create_connection, close_connection

output_dir = '../visualizations'
os.makedirs(output_dir, exist_ok=True)


def graphique_1():
    """Graphique 1 : Montant total des ventes et panier moyen"""
    
    conn = create_connection()
    
    query = """
    SELECT 
        COUNT(DISTINCT orders.orderNumber) as nombre_commandes,
        ROUND(SUM(quantityOrdered * priceEach), 2) as montant_total_ventes,
        ROUND(AVG(quantityOrdered * priceEach), 2) as panier_moyen
    FROM orders 
    JOIN orderdetails ON orders.orderNumber = orderdetails.orderNumber
    WHERE orders.status = 'Shipped';
    """
    
    df = pd.read_sql(query, conn)
    close_connection(conn)
    
    # Créer le graphique
    fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(15, 5))
    
    # 3 barres
    ax1.bar(['Commandes'], [df['nombre_commandes'][0]], color='steelblue')
    ax2.bar(['Total Ventes'], [df['montant_total_ventes'][0]], color='green')
    ax3.bar(['Panier Moyen'], [df['panier_moyen'][0]], color='coral')
    
    # Titres
    ax1.set_title('Nombre de Commandes')
    ax2.set_title('Montant Total (€)')
    ax3.set_title('Panier Moyen (€)')
    
    # Sauvegarder
    plt.tight_layout()
    plt.savefig(f'{output_dir}/1_ventes.png', dpi=300, bbox_inches='tight')
    plt.close()
    



def graphique_3():
    conn = create_connection()
    query = """
    SELECT c.customerName, ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS ca
    FROM customers c
    JOIN orders o ON c.customerNumber = o.customerNumber
    JOIN orderdetails od ON o.orderNumber = od.orderNumber
    WHERE o.status = 'Shipped'
    GROUP BY c.customerName
    ORDER BY ca DESC
    LIMIT 5;
    """
    df = pd.read_sql(query, conn)
    close_connection(conn)
    
    plt.figure(figsize=(10, 6))
    plt.bar(df['customerName'].str[:20], df['ca'])
    plt.ylabel('CA (€)')
    plt.title('Top 5 Clients')
    plt.xticks(rotation=45, ha='right')
    plt.savefig(f'{output_dir}/3_clients.png', dpi=300, bbox_inches='tight')
    plt.close()
    print("3_clients.png")


def graphique_4():
    conn = create_connection()
    query = """
    SELECT CONCAT(e.firstName, ' ', e.lastName) AS employe,
           ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS ca
    FROM employees e
    JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
    JOIN orders o ON c.customerNumber = o.customerNumber
    JOIN orderdetails od ON o.orderNumber = od.orderNumber
    WHERE o.status = 'Shipped'
    GROUP BY employe
    ORDER BY ca DESC
    LIMIT 10;
    """
    df = pd.read_sql(query, conn)
    close_connection(conn)
    
    plt.figure(figsize=(10, 6))
    plt.barh(df['employe'], df['ca'])
    plt.xlabel('CA (€)')
    plt.title('Top 10 Employés')
    plt.gca().invert_yaxis()
    plt.savefig(f'{output_dir}/4_employes.png', dpi=300, bbox_inches='tight')
    plt.close()
    print("4_employes.png")


def graphique_5():
    conn = create_connection()
    query = """
    SELECT pl.productLine, ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS ca
    FROM productlines pl
    JOIN products p ON pl.productLine = p.productLine
    JOIN orderdetails od ON p.productCode = od.productCode
    GROUP BY pl.productLine
    ORDER BY ca DESC;
    """
    df = pd.read_sql(query, conn)
    close_connection(conn)
    
    plt.figure(figsize=(10, 6))
    plt.bar(df['productLine'], df['ca'])
    plt.ylabel('CA (€)')
    plt.title('CA par Gamme')
    plt.xticks(rotation=45, ha='right')
    plt.savefig(f'{output_dir}/5_gammes.png', dpi=300, bbox_inches='tight')
    plt.close()
    print("5_gammes.png")


if __name__ == "__main__":
    graphique_1()
    graphique_3()
    graphique_4()
    graphique_5()
