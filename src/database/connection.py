
import mysql.connector
from mysql.connector import Error

def create_connection():
    try:
        connection = mysql.connector.connect(
            host='localhost',
            user='root',
            password='Awatifbechir2003$',
            database='classicmodels'
        )
        
        if connection.is_connected():
            print("Connexion à MySQL réussie !")
            return connection
            
    except Error as e:
        print(f" Erreur de connexion à MySQL : {e}")
        return None

def close_connection(connection):
    if connection and connection.is_connected():
        connection.close()
        print("Connexion MySQL fermée")
        