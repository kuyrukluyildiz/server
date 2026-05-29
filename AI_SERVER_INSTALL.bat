@echo off
echo AI AUTOMATION SERVER kuruluyor...

wsl -u root -- bash -c "

apt update -y
apt upgrade -y
apt install -y curl git docker.io docker-compose

systemctl enable docker
systemctl start docker

mkdir -p /root/ai-server
cd /root/ai-server

cat <<EOF > docker-compose.yml
version: '3'

services:

  postgres:
    image: postgres
    restart: always
    environment:
      POSTGRES_USER: ai
      POSTGRES_PASSWORD: ai123
      POSTGRES_DB: ai
    ports:
      - "5432:5432"

  n8n:
    image: n8nio/n8n
    restart: always
    ports:
      - "5678:5678"
    volumes:
      - n8n_data:/home/node/.n8n

  ollama:
    image: ollama/ollama
    restart: always
    ports:
      - "11434:11434"

  openwebui:
    image: ghcr.io/open-webui/open-webui:main
    restart: always
    ports:
      - "3000:8080"

  flowise:
    image: flowiseai/flowise
    restart: always
    ports:
      - "3001:3000"

  qdrant:
    image: qdrant/qdrant
    restart: always
    ports:
      - "6333:6333"

  stable-diffusion:
    image: lscr.io/linuxserver/stable-diffusion-webui
    restart: always
    ports:
      - "7860:7860"

volumes:
  n8n_data:

EOF

docker compose up -d
docker ps

"

echo.
echo =====================================
echo AI SERVER KURULDU
echo =====================================
echo.
echo n8n PANEL:
echo http://localhost:5678
echo.
echo AI CHAT:
echo http://localhost:3000
echo.
echo AI AGENT:
echo http://localhost:3001
echo.
echo AI IMAGE:
echo http://localhost:7860
echo.
echo VECTOR DATABASE:
echo http://localhost:6333
echo.

pause
