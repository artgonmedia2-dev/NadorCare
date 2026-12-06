#!/bin/sh
# Sauvegarde quotidienne d'Azul Santé : la base PostgreSQL et les fichiers privés (déjà chiffrés
# par l'application). L'archive est chiffrée avant de quitter le serveur : elle contient des
# données de santé (loi 09-08).
#
# À lancer par cron sur le serveur, par exemple à 3 h :
#   0 3 * * *  BACKUP_PASSPHRASE_FILE=/etc/azulsante/backup.key /opt/azulsante/docker/backup/backup.sh
#
# Variables :
#   PGHOST, PGPORT, PGUSER, PGPASSWORD, PGDATABASE   connexion à la base
#   FILES_DIR                dossier des fichiers privés (storage/app de l'API)
#   BACKUP_DIR               où écrire les archives (défaut : /var/backups/azulsante)
#   BACKUP_PASSPHRASE_FILE   fichier contenant la phrase secrète, lisible par root seulement
#   BACKUP_KEEP_DAYS         jours de conservation sur le serveur (défaut : 14)
#   BACKUP_REMOTE            destination hors du serveur, au format rclone (facultatif)
set -eu

BACKUP_DIR="${BACKUP_DIR:-/var/backups/azulsante}"
KEEP="${BACKUP_KEEP_DAYS:-14}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

: "${BACKUP_PASSPHRASE_FILE:?BACKUP_PASSPHRASE_FILE est obligatoire : une sauvegarde en clair est interdite}"
[ -r "$BACKUP_PASSPHRASE_FILE" ] || { echo "Phrase secrète illisible : $BACKUP_PASSPHRASE_FILE" >&2; exit 1; }

mkdir -p "$BACKUP_DIR"

# Format « custom » : compressé, restaurable table par table avec pg_restore.
pg_dump --format=custom --no-owner --file="$WORK/base.dump"

if [ -n "${FILES_DIR:-}" ] && [ -d "$FILES_DIR" ]; then
    tar -C "$FILES_DIR" -cf "$WORK/fichiers.tar" .
fi

ARCHIVE="$BACKUP_DIR/azulsante-$STAMP.tar.gpg"
tar -C "$WORK" -cf - . \
    | gpg --batch --yes --symmetric --cipher-algo AES256 --passphrase-file "$BACKUP_PASSPHRASE_FILE" -o "$ARCHIVE"

# Une sauvegarde vide ou tronquée ne doit pas passer pour une réussite.
[ -s "$ARCHIVE" ] || { echo "Archive vide : $ARCHIVE" >&2; exit 1; }

if [ -n "${BACKUP_REMOTE:-}" ]; then
    rclone copy "$ARCHIVE" "$BACKUP_REMOTE"
fi

find "$BACKUP_DIR" -name 'azulsante-*.tar.gpg' -mtime +"$KEEP" -delete

echo "Sauvegarde écrite : $ARCHIVE"
