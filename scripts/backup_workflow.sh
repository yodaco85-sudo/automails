#!/bin/bash
# Script Bash pour sauvegarder les workflows n8n
# Usage: ./backup_workflow.sh

BACKUP_DIR="./backups"
timestamp=$(date '+%Y%m%d_%H%M%S')

echo "💾 Backup des workflows n8n AutoMails"
echo ""

# Créer le dossier de backup s'il n'existe pas
if [ ! -d "$BACKUP_DIR" ]; then
    echo "Création du dossier de backup..."
    mkdir -p "$BACKUP_DIR"
fi

echo "⚠️  IMPORTANT: Ce script nécessite que vous exportiez manuellement le workflow depuis n8n"
echo ""
echo "Étapes pour exporter depuis n8n:"
echo "  1. Ouvrir n8n dans votre navigateur"
echo "  2. Ouvrir le workflow 'AutoMails Daily Report'"
echo "  3. Cliquer sur le menu (3 points) en haut à droite"
echo "  4. Sélectionner 'Download'"
echo "  5. Sauvegarder le fichier JSON"
echo ""

# Demander si l'utilisateur a déjà exporté le fichier
read -p "Avez-vous déjà exporté le workflow? (yes/no): " hasExported

if [ "$hasExported" = "yes" ]; then
    echo ""
    echo "Veuillez déplacer le fichier exporté vers le dossier de backup:"
    echo "  $BACKUP_DIR/automails-daily-report_$timestamp.json"
    echo ""

    # Chercher le fichier dans les téléchargements
    downloadsPath="$HOME/Downloads"
    workflowFile=$(find "$downloadsPath" -name "*AutoMails*" -type f -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-)

    if [ -n "$workflowFile" ]; then
        echo "Fichier trouvé dans les Téléchargements:"
        echo "  $workflowFile"
        echo ""

        read -p "Voulez-vous copier ce fichier dans le dossier de backup? (yes/no): " copyFile

        if [ "$copyFile" = "yes" ]; then
            destFile="$BACKUP_DIR/automails-daily-report_$timestamp.json"
            cp "$workflowFile" "$destFile"

            if [ $? -eq 0 ]; then
                echo "✅ Backup créé avec succès!"
                echo "Fichier: $destFile"
            else
                echo "❌ Erreur lors de la copie"
                exit 1
            fi
        fi
    else
        echo "Aucun fichier workflow trouvé dans les Téléchargements"
    fi
else
    echo "Veuillez d'abord exporter le workflow depuis n8n"
    exit 0
fi

echo ""
echo "📂 Backups disponibles:"
if ls "$BACKUP_DIR"/*.json &> /dev/null; then
    for backup in "$BACKUP_DIR"/*.json; do
        size=$(du -h "$backup" | cut -f1)
        echo "  - $(basename "$backup") ($size)"
    done
else
    echo "  Aucun backup trouvé"
fi

echo ""
echo "💡 Conseil: Créez un backup après chaque modification importante du workflow"
