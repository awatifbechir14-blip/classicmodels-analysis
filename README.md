# classicmodels-analysis
# Projet ClassicModels - Analyse de Base de Données Classicmodels
Master 1 BIDABI
Auteurs : BECHIR YOUSSOUF Awatif et MAHFOOZ Nabiha 
Date : Février 2026
Base de données : mysqlsampledatabase

L'objectif du projet est d'analyser la base de données ClassicModels en utilisant :
Des requêtes SQL avancées
Des procédures stockées, fonctions et triggers
Des visualisations Python
Des analyses avancées en Jupyter Notebook

# Partie 1 : ANALYSE EXPLORATOIRE DE LA BASE DE DONNÉES
Partie sql : Fichier : database/queries/Partie_1_sql.sql et database/schema/Diagramme_EER.mwb
Partie python : Fichier : src/analysis/visualizations_partie1.py
Graphiques: 
visualizations/1_ventes.png
visualizations/3_clients.png
visualizations/3_clients.png
visualizations/5_gammes.png

# Partie 2: REQUÊTES SQL AVANCÉES
Fichier : database/queries/partie2_1_sql.sql et database/queries/partie2_2_sql.sql

# PARTIE 3 : VISUALISATIONS PYTHON
Fichier python: src/analysis/visualization.py
Graphiques : 
visualizations/produits_stock_faible.csv
visualizations/repartition_ca_clients.png
visualizations/stocks_faibles_top20.png
visualizations/top_10_produits.png
visualizations/ventes_par_gamme.png
visualizations/ventes_par_mois.png
visualizations/ventes_par_pays.png
visualizations/ventes_par_trimestre.png

# PARTIE 4 : ANALYSES PYTHON AVANCÉES
Suite à une erreur de saisi et une difficulté de relier efficacement Vscode et Github, deux dossiers Notebook ont été crée et plusieurs fichiers avec des noms similaires ont été crée, cependant les bons fichiers sont ceux dont nous allons mettre le chemin ci-dessous. Nous nous excusons pour ce problème et vous remercions pour votre comprehension. 
Fichier notebook python: 
notebook/1_AnalyseRFM.ipynb
notebook/2AnalyseCorrelation.ipynb
notebook/3Analyse_Temporelle.ipynb
notebook/4Analyse_Panier_Produits.ipynb
notebook/5_Performance_Employes.ipynb

# Installation et Configuration
1. Installation MySQL
   Télécharger MySQL Installer sur le site officiel : https://dev.mysql.com/downloads/installer/
   Lancer l'installateur et choisir "MySQL Server" + "MySQL Workbench"
   Pendant l'installation :
                           Choisir "Developer Default"
                           Définir un mot de passe pour l'utilisateur root
                           Terminer l'installation et lancer MySQL Workbench

2. Charger la base de données ClassicModels
Ouvrir MySQL Workbench
Se connecter à votre serveur MySQL
Menu File puis  Open SQL Script
Sélectionner  mysqlsampledatabase.sql
Cliquer sur l'éclair pour exécuter

3. Installer Python et les dépendances
   Telecharger python: https://www.python.org/downloads/
   Installer les dépendances: pip install -r

# Connexion MySQL avec Python
Fichier:  
src/database/connection.py
src/database/db.py
src/database/db_connection.py

# importation 
import pandas as pd          # Lire les données SQL
import matplotlib.pyplot as plt  
import sys 
import os      
import numpy as np              
import seaborn as sns   
from database.connection import create_connection, close_connection

# Rapport du projet 
docs/Projet  Sql python Rapport.pdf




