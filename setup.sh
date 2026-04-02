#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
  echo "Bu script sudo ile çalıştırılmalı!"
  exit 1
fi
clear
echo "Sistem Güncellemeleri Yapılıyor..."
apt-get update && apt-get upgrade -y
echo "Docker İçin Gerekli Paketler Kuruluyor..."
apt-get install -y ca-certificates curl gnupg lsb-release
echo "Docker Reposu Ekleniyor..."
mkdir -p /usr/share/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian bookworm stable \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
echo "Repoların Algılanması İçin APT Güncelleniyor..."
apt-get update
echo "Docker Motoru ve Gerekli Paketler İndiriliyor..."
apt-get install -y docker-ce docker-ce-cli containerd.io
apt-cache madison docker-ce
echo "Docker Kurulumu Başarılı!"
read -p "Devam etmek için Enter'a basın..."
clear
echo "FreeRDP3 Kuruluyor..."
apt install flatpak -y
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -noninteractive com.freerdp.FreeRDP 
echo "FreeRDP3 Başarıyla Kuruldu!"
read -p "Devam etmek için Enter'a basın..."
clear
REAL_USER=${SUDO_USER:-$(whoami)}
echo "Kullanıcı: $REAL_USER docker grubuna ekleniyor..."
if ! getent group docker > /dev/null; then
  groupadd docker
fi
usermod -aG docker "$REAL_USER"
echo "Docker servisi başlatılıyor..."
systemctl start docker
systemctl enable docker
echo "Bağımlılık Kurulumları Tamamlandı!"
echo "NOT: Değişikliklerin geçerli olması için kullanıcı logout/login yapmalı."
