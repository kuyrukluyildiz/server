# AI Automation Server Otomatik Kurulum Scripti

# 1️⃣ WSL ve temel paketler
wsl --set-default-version 2
wsl -d Ubuntu-22.04 -- bash -c "
sudo apt update -y
sudo apt upgrade -y
sudo apt install -y curl ca-certificates gnupg lsb-release software-properties-common nano e2fsprogs
"

# 2️⃣ Docker repository ekleme ve kurulumu
wsl -d Ubuntu-22.04 -- bash -c "
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker.gpg
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu  stable' | sudo tee /etc/apt/sources.list.d/docker.list
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose
sudo usermod -aG docker \
"

# 3️⃣ NVIDIA GPU için WSL CUDA sürücüsü
wsl -d Ubuntu-22.04 -- bash -c "
sudo apt install -y nvidia-cuda-toolkit
nvidia-smi
"

# 4️⃣ AI Container dizinlerini oluştur
wsl -d Ubuntu-22.04 -- bash -c "
mkdir -p ~/AI_SERVER
cd ~/AI_SERVER
"

# 5️⃣ docker-compose.yml oluştur
wsl -d Ubuntu-22.04 -- bash -c "
cat <<EOF > ~/AI_SERVER/docker-compose.yml
version: '3.8'
services:
  n8n:
    image: n8nio/n8n
    ports:
      - '5678:5678'
    restart: always
    volumes:
      - n8n_data:/home/node/.n8n

  ollama:
    image: ollama/ollama
    ports:
      - '11434:11434'
    restart: always

  stable-diffusion:
    image: ghcr.io/compvis/stable-diffusion:latest
    ports:
      - '7860:7860'
    restart: always

  vector-db:
    image: vecto/vector-db
    ports:
      - '6333:6333'
    restart: always

volumes:
  n8n_data:
EOF
"

# 6️⃣ Konteynerleri başlat
wsl -d Ubuntu-22.04 -- bash -c "
cd ~/AI_SERVER
docker compose up -d
docker ps
"

Write-Host '✅ AI Automation Server kurulumu tamamlandı. Sunucular:'
Write-Host 'AI CHAT: http://localhost:5678'
Write-Host 'AI AGENT: http://localhost:11434'
Write-Host 'AI IMAGE: http://localhost:7860'
Write-Host 'VECTOR DATABASE: http://localhost:6333'
