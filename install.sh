nstall.sh – “1 comando e esquece”

(rodar como root ou usuário com docker no grupo)


#!/usr/bin/env bash
set -e

echo "=== BACC-STRIP-MINER – INSTALADOR ZERO-TO-HERO ==="

# 1) Dependências sistema
if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y git curl ca-certificates
    # Docker oficial (repo)
    curl -fsSL https://get.docker.com | bash -s -- -y
    sudo usermod -aG docker $USER
    # Docker Compose V2 (plugin)
    sudo apt-get install -y docker-compose-plugin
elif command -v yum >/dev/null 2>&1; then
    sudo yum install -y git docker
    sudo systemctl enable --now docker
    sudo usermod -aG docker $USER
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
else
    echo ">>> Instale manual Docker + Docker Compose e rode novamente."
    exit 1
fi

# 2) Pasta do projeto
INSTALL_DIR="$HOME/bacc-bot"
rm -rf "$INSTALL_DIR"
git clone https://github.com/seuuser/bacc-bot.git "$INSTALL_DIR"
cd "$INSTALL_DIR"

# 3) Aplica patches (ML online + Telegram)
git apply patch/*.patch

# 4) Arquivo .env interativo (só preenche se não existir)
if [[ ! -f .env ]]; then
    cp .env.example .env
    echo ">>> EDITANDO .env – preencha os valores e salve (:wq no nanoEco)"
    nano .env
fi

# 5) Build & Up
docker compose build --no-cache
docker compose up -d

# 6) Health-check rápido
sleep 5
if curl -s http://localhost:8000/health | grep -q 'ok'; then
    echo ">>> BOT NO AR – WebSocket ws://localhost:8000/ws"
else
    echo ">>> Health falhou – veja logs:"
    docker logs bacc-bot-bot-1 --tail 50
fi

# 7) Instruções finais
echo ""
echo "PRONTO! Acompanhe:"
echo "  docker logs -f bacc-bot-bot-1"
echo "  wscat -c ws://localhost:8000/ws"
echo "  Telegram: adicione o bot ao canal e aguarde sinais."
echo ""
echo "Para parar:  docker compose down"
echo "Para limpar: docker compose down -v"