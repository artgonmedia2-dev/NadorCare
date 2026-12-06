#!/bin/sh
# Démarrage d'un conteneur de production : la configuration vient des variables d'environnement
# (jamais d'un fichier .env dans l'image), donc les caches se construisent ici, pas à la
# construction de l'image.
set -e

php artisan package:discover --ansi
php artisan filament:assets
php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan event:cache

# Les migrations ne partent que si on le demande (un seul conteneur doit s'en charger).
if [ "${RUN_MIGRATIONS:-0}" = "1" ]; then
    php artisan migrate --force
fi

exec "$@"
