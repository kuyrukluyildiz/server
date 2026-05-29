@echo off
echo FULL AI AUTOMATION SERVER kuruluyor...

wsl -u root -- bash -c "

apt update && apt upgrade -y
apt install -y curl git docker-compose

mkdir -p /home/\$USER/ai-server
cd /home/\$USER/ai-server

cat <<EOF > docker-compose.yml
services:

  postgres:
    image: postgres
    restart: always
    environment:
      POSTGRES_USER: ai
      POSTGRES_PASSWORD: ai123
      POSTGRES_DB: ai
    ports:
      - '5432:5432'

  n8n:
    image: n8nio/n8n
    restart: always
    ports:
      - '5678:5678'
    volumes:
      - n8n_data:/home/node/.n8n

  ollama:
    image: ollama/ollama
    restart: always
    ports:
      - '11434:11434'
    volumes:
      - ollama:/root/.ollama

  openwebui:
    image: ghcr.io/open-webui/open-webui:main
    restart: always
    ports:
      - '3000:8080'

  flowise:
    image: flowiseai/flowise
    restart: always
    ports:
      - '3001:3000'

  qdrant:
    image: qdrant/qdrant
    restart: always
    ports:
      - '6333:6333'

  stable-diffusion:
    image: lscr.io/linuxserver/stable-diffusion-webui
    restart: always
    ports:
      - '7860:7860'

volumes:
  n8n_data:
  ollama:

EOF

docker compose up -d
docker ps

"

echo.
echo AI SERVER KURULDU
echo.
echo n8n: http://localhost:5678
echo AI CHAT: http://localhost:3000
echo AI AGENT: http://localhost:3001
echo AI IMAGE: http://localhost:7860
echo VECTOR DB: http://localhost:6333

pause
