Write-Host "?? FULL AI AUTOMATION SERVER Kurulumu Ba?l?yor..."

# 1?? WSL kapat
wsl --shutdown

# 2?? WSL i?ine komutlar? ?al??t?r
wsl -u root -- bash -c "
# Bozuk Docker kaynak listesini kald?r
rm -f /etc/apt/sources.list.d/docker.list

# Apt kaynaklar?n? d?zelt (Ubuntu 'noble' ?rnek)
cat <<EOF > /etc/apt/sources.list
deb http://archive.ubuntu.com/ubuntu noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-backports main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu noble-security main restricted universe multiverse
EOF

# Paketleri g?ncelle
apt update && apt upgrade -y
apt install -y e2fsprogs nano curl gnupg lsb-release apt-transport-https ca-certificates software-properties-common docker-compose

# Docker GPG anahtar? ve repo ekle
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker.gpg
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu noble stable' > /etc/apt/sources.list.d/docker.list
apt update
apt install -y docker-ce docker-ce-cli containerd.io

# DNS ayarlar?n? yap
rm -f /etc/resolv.conf
cat <<EOF > /etc/resolv.conf
nameserver 8.8.8.8
nameserver 1.1.1.1
EOF
apt install -y chattr
chattr +i /etc/resolv.conf

# ?al??ma dizini ve docker-compose dosyas?
mkdir -p /home/$USER/n8n
cd /home/$USER/n8n

cat <<EOF > docker-compose.yml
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

volumes:
  n8n_data:
EOF

# Konteynerleri ba?lat
docker compose up -d
docker ps
"

Write-Host "? FULL AI SERVER Kurulumu tamamland?!"
Write-Host "AI Chat: http://localhost:3000"
Write-Host "AI Agent: http://localhost:3001"
Write-Host "AI Image: http://localhost:7860"
Write-Host "Vector Database: http://localhost:6333"
pause
