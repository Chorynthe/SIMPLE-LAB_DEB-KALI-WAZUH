#!/usr/bin/env bash
# Script d'audit des dépendances requises sur la VM Kali pour les scénarios d'attaque

KALI_HOST="kali@192.168.122.2"
TARGET_HOST="192.168.122.4"

echo "============================================================"
echo " 🔍 AUDIT DES DÉPENDANCES OFFENSIVES SUR KALI ($KALI_HOST)"
echo "============================================================"

ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no "$KALI_HOST" bash -s "$TARGET_HOST" << 'EOF'
TARGET_IP="$1"
DEPS=("ssh" "sshpass" "nmap" "hydra" "curl" "nc" "python3" "timeout" "mkfifo")
MISSING=()

for bin in "${DEPS[@]}"; do
  if command -v "$bin" >/dev/null 2>&1; then
    printf "  [✓] %-12s -> %s\n" "$bin" "$(command -v "$bin")"
  else
    printf "  [✗] %-12s -> MANQUANT\n" "$bin"
    MISSING+=("$bin")
  fi
done

echo ""
echo "------------------------------------------------------------"
echo " 🌐 TEST DE JOIGNABILITÉ CIBLE ($TARGET_IP)"
echo "------------------------------------------------------------"
if ping -c 1 -W 1 "$TARGET_IP" >/dev/null 2>&1; then
  echo "  [✓] Ping vers $TARGET_IP : OK"
else
  echo "  [✗] Ping vers $TARGET_IP : ECHEC"
fi

if nc -z -w 2 "$TARGET_IP" 22 2>/dev/null; then
  echo "  [✓] Port 22 (SSH) ouvert sur $TARGET_IP"
else
  echo "  [✗] Port 22 (SSH) fermé/inaccessible"
fi

if nc -z -w 2 "$TARGET_IP" 80 2>/dev/null; then
  echo "  [✓] Port 80 (HTTP Apache) ouvert sur $TARGET_IP"
else
  echo "  [✗] Port 80 (HTTP Apache) fermé/inaccessible"
fi

echo ""
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "⚠️  Bilan : ${#MISSING[@]} dépendance(s) manquante(s) (${MISSING[*]})."
  echo "👉 Pour corriger : ssh $USER@192.168.122.2 'sudo apt update && sudo apt install -y ${MISSING[*]}'"
  exit 1
else
  echo "✅ Bilan : Toutes les dépendances sont installées sur Kali !"
  exit 0
fi
EOF

