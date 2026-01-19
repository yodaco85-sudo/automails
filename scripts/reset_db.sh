#!/bin/bash
# Script Bash pour réinitialiser la base de données SQLite
# Usage: ./reset_db.sh

DB_PATH="$HOME/.n8n/automails_processed.db"

echo "🗄️  Reset de la base de données AutoMails"
echo ""

# Vérifier si SQLite est installé
if ! command -v sqlite3 &> /dev/null; then
    echo "❌ SQLite n'est pas installé"
    echo "Installer avec: sudo apt install sqlite3 (Linux) ou brew install sqlite3 (Mac)"
    exit 1
fi

# Vérifier si la base existe
if [ ! -f "$DB_PATH" ]; then
    echo "⚠️  La base de données n'existe pas encore"
    echo "Création de la base..."

    # Créer le dossier si nécessaire
    mkdir -p "$(dirname "$DB_PATH")"

    # Créer la base et la table
    sqlite3 "$DB_PATH" "CREATE TABLE IF NOT EXISTS processed_emails(gmail_id TEXT PRIMARY KEY, processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);"

    if [ $? -eq 0 ]; then
        echo "✅ Base de données créée avec succès!"
        echo "Chemin: $DB_PATH"
    else
        echo "❌ Erreur lors de la création de la base"
        exit 1
    fi
else
    # La base existe, demander confirmation avant suppression
    echo "⚠️  La base de données existe déjà: $DB_PATH"
    echo ""

    # Afficher le nombre de lignes avant suppression
    count=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM processed_emails;")
    echo "Nombre d'emails enregistrés: $count"
    echo ""

    read -p "Voulez-vous SUPPRIMER toutes les données? (yes/no): " confirmation

    if [ "$confirmation" = "yes" ]; then
        echo "Suppression des données..."
        sqlite3 "$DB_PATH" "DELETE FROM processed_emails;"

        if [ $? -eq 0 ]; then
            echo "✅ Base de données vidée avec succès!"

            # Vacuum pour réduire la taille du fichier
            echo "Optimisation de la base..."
            sqlite3 "$DB_PATH" "VACUUM;"

            echo "✅ Terminé!"
        else
            echo "❌ Erreur lors de la suppression"
            exit 1
        fi
    else
        echo "❌ Opération annulée"
    fi
fi

echo ""
echo "📊 État actuel de la base:"
finalCount=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM processed_emails;")
echo "Emails enregistrés: $finalCount"
