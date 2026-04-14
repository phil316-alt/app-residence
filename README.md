# Cuisine Résidence - Flask local

## 1. Installer les dépendances
```bash
pip install -r requirements.txt
```

## 2. Créer la base PostgreSQL
Crée une base nommée `cuisine_residence`, puis exécute :
- `01_schema_database_updated.sql`
- `02_seed_test_data.sql`

## 3. Configurer la connexion
Modifie les variables d'environnement ou adapte `.env.example` :

- DB_HOST
- DB_PORT
- DB_NAME
- DB_USER
- DB_PASSWORD

Sous Windows PowerShell :
```powershell
$env:DB_HOST="localhost"
$env:DB_PORT="5432"
$env:DB_NAME="cuisine_residence"
$env:DB_USER="postgres"
$env:DB_PASSWORD="postgres"
```

Sous macOS / Linux :
```bash
export DB_HOST=localhost
export DB_PORT=5432
export DB_NAME=cuisine_residence
export DB_USER=postgres
export DB_PASSWORD=postgres
```

## 4. Lancer l'application
```bash
python app.py
```

## 5. Ouvrir dans le navigateur
Sur ton ordinateur :
```txt
http://127.0.0.1:5000
```

Sur une tablette ou un autre appareil du même réseau :
```txt
http://TON-IP-LOCALE:5000
```

Exemple :
```txt
http://192.168.1.25:5000
```

## 6. Pages disponibles
- `/`
- `/meal-slots/m1111111-1111-1111-1111-111111111111/choices`
- `/meal-slots/m1111111-1111-1111-1111-111111111111/non-responders`
- `/meal-slots/m1111111-1111-1111-1111-111111111111/production`

## 7. Ce que cette V1 fait
- voir les repas aujourd'hui / demain
- voir les choix des résidents
- modifier un choix manuellement
- voir les non-répondants
- appliquer un choix auto
- voir la production finale
- voir les ingrédients

## 8. Ce que tu pourras ajouter ensuite
- login par rôle
- impression PDF
- page service d'aujourd'hui
- vraies alertes humaines
- meilleure gestion des textures et régimes
