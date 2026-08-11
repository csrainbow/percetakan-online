#!/bin/bash
set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'

echo -e "${CYAN}================================================${NC}"
echo -e "${CYAN}  Percetakan Ikky Share - One Click Install${NC}"
echo -e "${CYAN}================================================${NC}"

# --- Config ---
REPO="csrainbow/percetakan-online"
INSTALL_DIR="${1:-/root/percetakan-online}"
PORT="${2:-8000}"
PHP_BIN=$(command -v php || true)

if [ -z "$PHP_BIN" ]; then
    echo -e "${YELLOW}🐘 PHP not found — installing...${NC}"
    apt update -qq && apt install -y -qq php8.3 php8.3-sqlite3 php8.3-curl php8.3-mbstring php8.3-xml curl unzip
    PHP_BIN=$(command -v php)
fi

# Check deps
for cmd in git curl "$PHP_BIN"; do
    if ! command -v "$cmd" &>/dev/null; then echo -e "${RED}❌ $cmd not found${NC}"; exit 1; fi
done

echo -e "${GREEN}✅ PHP $($PHP_BIN -v 2>&1 | head -1)${NC}"

# --- Clone / Pull ---
if [ -d "$INSTALL_DIR" ]; then
    echo -e "${YELLOW}📁 Directory exists — pulling updates...${NC}"
    cd "$INSTALL_DIR" && git pull
else
    echo -e "${GREEN}📦 Cloning repository...${NC}"
    git clone --depth 1 "https://github.com/$REPO.git" "$INSTALL_DIR"
    cd "$INSTALL_DIR"
fi

# --- Permissions ---
mkdir -p "$INSTALL_DIR/uploads/proofs" "$INSTALL_DIR/uploads/designs" "$INSTALL_DIR/logs"
chmod -R 755 "$INSTALL_DIR"

# --- Check DB & Init ---
DB="$INSTALL_DIR/database.sqlite"
if [ ! -f "$DB" ]; then
    echo -e "${YELLOW}🗄️  Initializing database...${NC}"
    $PHP_BIN "$INSTALL_DIR/init.php"
    echo -e "${GREEN}✅ Database created${NC}"
fi

# --- Service ---
SERVICE_NAME="percetakan-online"
SERVICE_FILE="/etc/systemd/system/$SERVICE_NAME.service"

if [ ! -f "$SERVICE_FILE" ]; then
    echo -e "${YELLOW}⚙️  Creating systemd service...${NC}"
    cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=Percetakan Ikky Share Online Store
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$INSTALL_DIR
ExecStart=$PHP_BIN -S 0.0.0.0:$PORT -t $INSTALL_DIR
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    systemctl enable "$SERVICE_NAME"
fi

systemctl restart "$SERVICE_NAME"

# --- Info ---
IP=$(curl -s ifconfig.me || hostname -I | awk '{print $1}')
echo ""
echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}  ✅ Instalasi Selesai!${NC}"
echo -e "${GREEN}================================================${NC}"
echo -e "  ${CYAN}Akses:${NC}   http://$IP:$PORT"
echo -e "  ${CYAN}Admin:${NC}   http://$IP:$PORT/admin/login.php"
echo -e ""
echo -e "  ${YELLOW}⚠️  Login default:${NC}"
echo -e "     Username: ${CYAN}admin${NC}"
echo -e "     Password: ${CYAN}admin123${NC}"
echo -e ""
echo -e "  ${YELLOW}🔑 Segera ganti password setelah login!${NC}"
echo -e "${GREEN}================================================${NC}"
