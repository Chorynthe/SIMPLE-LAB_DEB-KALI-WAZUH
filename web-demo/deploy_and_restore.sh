#!/usr/bin/env bash
# Script à exécuter sur la VM Debian cible (en root / sudo)
# Déploie ou restaure le site vitrine de démonstration dans /var/www/html

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/html_demo_baseline"

if [ "${1:-}" = "--restore" ]; then
  if [ ! -d "$BACKUP_DIR" ]; then
    echo "[!] Aucune baseline trouvée dans $BACKUP_DIR. Lancez d'abord sans --restore."
    exit 1
  fi
  rm -rf "${WEB_ROOT:?}"/*
  cp -a "$BACKUP_DIR"/. "$WEB_ROOT"/
  chown -R www-data:www-data "$WEB_ROOT"
  echo "[✓] Site vitrine restauré depuis $BACKUP_DIR"
  exit 0
fi

# Sauvegarde unique de l'ancien contenu /var/www/html si pas encore faite
if [ ! -d "/var/www/html_original_backup" ]; then
  mkdir -p /var/www/html_original_backup
  cp -a "$WEB_ROOT"/. /var/www/html_original_backup/ 2>/dev/null || true
fi

# Déploiement du site vitrine + sauvegarde de sa baseline propre
rm -rf "${BACKUP_DIR:?}"
mkdir -p "$BACKUP_DIR/admin" "$BACKUP_DIR/uploads"
cp -a "$SCRIPT_DIR/index.html" "$SCRIPT_DIR/robots.txt" "$BACKUP_DIR/"
cp -a "$SCRIPT_DIR/admin/index.php" "$BACKUP_DIR/admin/"

rm -rf "${WEB_ROOT:?}"/*
cp -a "$BACKUP_DIR"/. "$WEB_ROOT"/
chown -R www-data:www-data "$WEB_ROOT"
chmod -R 755 "$WEB_ROOT"

echo "[✓] Site vitrine déployé dans $WEB_ROOT (avec /admin/index.php et /uploads/)"
echo "    Pour restaurer après un exercice : sudo $0 --restore"
