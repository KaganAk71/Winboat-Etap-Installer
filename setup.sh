#!/bin/bash
set -e

# ============================================================================
#  WinBoat Etap Installer — Akıllı Tahta Kurulum Scripti
#  Desteklenen Sistemler: Etap Pardus 19 (GNOME), Etap Pardus 23 (Cinnamon)
# ============================================================================

# --- Renkler ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- Yardımcı fonksiyonlar ---
info()    { echo -e "${CYAN}[BİLGİ]${NC} $*"; }
success() { echo -e "${GREEN}[TAMAM]${NC} $*"; }
warn()    { echo -e "${YELLOW}[UYARI]${NC} $*"; }
error()   { echo -e "${RED}[HATA]${NC} $*"; }

# --- Root kontrolü ---
if [ "$EUID" -ne 0 ]; then
  error "Bu script sudo ile çalıştırılmalı!"
  echo "  Kullanım: sudo ./setup.sh"
  exit 1
fi

# Gerçek kullanıcıyı al (sudo ile çalıştırıldığında)
REAL_USER=${SUDO_USER:-$(whoami)}
REAL_HOME=$(eval echo "~${REAL_USER}")
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- WinBoat GitHub bilgileri ---
WINBOAT_GITHUB_REPO="winboat-org/winboat"
WINBOAT_API_URL="https://api.github.com/repos/${WINBOAT_GITHUB_REPO}/releases/latest"
# Yedek repo (eski konum)
WINBOAT_GITHUB_REPO_ALT="TibixDev/winboat"
WINBOAT_API_URL_ALT="https://api.github.com/repos/${WINBOAT_GITHUB_REPO_ALT}/releases/latest"

clear
echo -e "${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║        🚀 WinBoat Etap Installer — Akıllı Tahta Setup       ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# ============================================================================
# BÖLÜM 0: Temel araçları kur (curl, wget)
# ============================================================================
info "Temel araçlar kontrol ediliyor (curl, wget)..."

NEED_APT_UPDATE=false

if ! command -v curl &>/dev/null; then
  warn "curl bulunamadı, kuruluyor..."
  NEED_APT_UPDATE=true
fi

if ! command -v wget &>/dev/null; then
  warn "wget bulunamadı, kuruluyor..."
  NEED_APT_UPDATE=true
fi

if [ "$NEED_APT_UPDATE" = true ]; then
  apt-get update -qq
  apt-get install -y curl wget
  success "curl ve wget kuruldu."
else
  success "curl ve wget zaten mevcut."
fi

# ============================================================================
# BÖLÜM 1: Sistem güncelleme
# ============================================================================
echo ""
info "Sistem güncellemeleri yapılıyor..."
apt-get update && apt-get upgrade -y
success "Sistem güncellemeleri tamamlandı."
read -p "Devam etmek için Enter'a basın..."

# ============================================================================
# BÖLÜM 2: Docker kurulumu
# ============================================================================
clear
info "Docker için gerekli paketler kuruluyor..."
apt-get install -y ca-certificates curl gnupg lsb-release

info "Docker reposu ekleniyor..."
mkdir -p /usr/share/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

info "Repoların algılanması için APT güncelleniyor..."
apt-get update

info "Docker motoru ve gerekli paketler indiriliyor..."
apt-get install -y docker-ce docker-ce-cli containerd.io
success "Docker kurulumu başarılı!"
read -p "Devam etmek için Enter'a basın..."

# ============================================================================
# BÖLÜM 3: FreeRDP3 kurulumu (Flatpak)
# ============================================================================
clear
info "FreeRDP3 kuruluyor (Flatpak ile)..."
apt-get install -y flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y com.freerdp.FreeRDP
success "FreeRDP3 başarıyla kuruldu!"
read -p "Devam etmek için Enter'a basın..."

# ============================================================================
# BÖLÜM 4: Docker kullanıcı grubu ayarları
# ============================================================================
clear
info "Kullanıcı: $REAL_USER docker grubuna ekleniyor..."
if ! getent group docker > /dev/null; then
  groupadd docker
fi
usermod -aG docker "$REAL_USER"

info "Docker servisi başlatılıyor..."
systemctl start docker
systemctl enable docker
success "Docker yapılandırması tamamlandı."

# ============================================================================
# BÖLÜM 5: WinBoat indirme ve kurulum
# ============================================================================
clear
echo -e "${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║              📦 WinBoat İndirme ve Kurulum                  ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# --- Masaüstü ortamını algıla ---
detect_desktop() {
  local de=""
  # XDG_CURRENT_DESKTOP değişkenini kontrol et
  if [ -n "$XDG_CURRENT_DESKTOP" ]; then
    de="$XDG_CURRENT_DESKTOP"
  elif [ -n "$DESKTOP_SESSION" ]; then
    de="$DESKTOP_SESSION"
  elif [ -n "$XDG_SESSION_DESKTOP" ]; then
    de="$XDG_SESSION_DESKTOP"
  fi
  # sudo altında bu değişkenler kaybolabilir, kullanıcıdan oku
  if [ -z "$de" ] && [ -n "$REAL_USER" ]; then
    de=$(su - "$REAL_USER" -c 'echo $XDG_CURRENT_DESKTOP' 2>/dev/null || true)
  fi
  echo "$de" | tr '[:upper:]' '[:lower:]'
}

DESKTOP_ENV=$(detect_desktop)
info "Algılanan masaüstü ortamı: ${BOLD}${DESKTOP_ENV:-bilinmiyor}${NC}"

if echo "$DESKTOP_ENV" | grep -qi "cinnamon"; then
  info "Cinnamon masaüstü algılandı (Etap Pardus 23)"
elif echo "$DESKTOP_ENV" | grep -qi "gnome"; then
  info "GNOME masaüstü algılandı (Etap Pardus 19)"
else
  warn "Masaüstü ortamı otomatik algılanamadı. Desktop kısayolu yine de oluşturulacak."
fi

# --- Paket yöneticisini algıla ---
detect_pkg_manager() {
  if command -v dpkg &>/dev/null && command -v apt-get &>/dev/null; then
    echo "deb"
  elif command -v rpm &>/dev/null && (command -v dnf &>/dev/null || command -v yum &>/dev/null); then
    echo "rpm"
  else
    echo "none"
  fi
}

PKG_TYPE=$(detect_pkg_manager)
info "Algılanan paket sistemi: ${BOLD}${PKG_TYPE}${NC}"

# --- GitHub'dan en son sürümü çek ---
info "WinBoat'un en son sürümü kontrol ediliyor..."

RELEASE_JSON=""
# Önce ana repoyu dene
RELEASE_JSON=$(curl -sfL "$WINBOAT_API_URL" 2>/dev/null || true)
# Boşsa yedek repoyu dene
if [ -z "$RELEASE_JSON" ] || echo "$RELEASE_JSON" | grep -q "Not Found"; then
  warn "Ana repo yanıt vermedi, yedek repo deneniyor..."
  RELEASE_JSON=$(curl -sfL "$WINBOAT_API_URL_ALT" 2>/dev/null || true)
fi

if [ -z "$RELEASE_JSON" ] || echo "$RELEASE_JSON" | grep -q "Not Found"; then
  error "GitHub'dan release bilgisi alınamadı!"
  error "İnternet bağlantınızı kontrol edin."
  exit 1
fi

# Sürüm etiketini çek (ör: v0.9.2)
VERSION_TAG=$(echo "$RELEASE_JSON" | grep -oP '"tag_name"\s*:\s*"\K[^"]+' | head -1)
if [ -z "$VERSION_TAG" ]; then
  error "Sürüm etiketi çözümlenemedi!"
  exit 1
fi

# "v" ön ekini kaldır (ör: 0.9.2)
VERSION="${VERSION_TAG#v}"
success "En son WinBoat sürümü: ${BOLD}${VERSION_TAG}${NC} (${VERSION})"

# --- İndirme URL'lerini oluştur ---
# Asset URL'lerini doğrudan JSON'dan çek
APPIMAGE_URL=$(echo "$RELEASE_JSON" | grep -oP '"browser_download_url"\s*:\s*"\K[^"]*\.AppImage' | head -1)
DEB_URL=$(echo "$RELEASE_JSON" | grep -oP '"browser_download_url"\s*:\s*"\K[^"]*\.deb' | head -1)
RPM_URL=$(echo "$RELEASE_JSON" | grep -oP '"browser_download_url"\s*:\s*"\K[^"]*\.rpm' | head -1)

echo ""
info "Bulunan indirme linkleri:"
[ -n "$APPIMAGE_URL" ] && echo "  📦 AppImage : $APPIMAGE_URL"
[ -n "$DEB_URL" ]      && echo "  📦 DEB      : $DEB_URL"
[ -n "$RPM_URL" ]      && echo "  📦 RPM      : $RPM_URL"
echo ""

# --- Paket yöneticisine göre kurulum ---
INSTALLED_VIA_PKG=false

if [ "$PKG_TYPE" = "deb" ] && [ -n "$DEB_URL" ]; then
  info "DEB paketi ile kurulum yapılıyor..."
  DEB_FILE="${SCRIPT_DIR}/winboat.deb"
  wget -q --show-progress -O "$DEB_FILE" "$DEB_URL"
  dpkg -i "$DEB_FILE" || apt-get install -f -y
  success "WinBoat DEB paketi başarıyla kuruldu!"
  INSTALLED_VIA_PKG=true

elif [ "$PKG_TYPE" = "rpm" ] && [ -n "$RPM_URL" ]; then
  info "RPM paketi ile kurulum yapılıyor..."
  RPM_FILE="${SCRIPT_DIR}/winboat.rpm"
  wget -q --show-progress -O "$RPM_FILE" "$RPM_URL"
  if command -v dnf &>/dev/null; then
    dnf install -y "$RPM_FILE"
  else
    yum install -y "$RPM_FILE"
  fi
  success "WinBoat RPM paketi başarıyla kuruldu!"
  INSTALLED_VIA_PKG=true
fi

# --- AppImage kurulumu (her durumda indir, /opt'a kur) ---
if [ -n "$APPIMAGE_URL" ]; then
  info "AppImage indiriliyor..."
  APPIMAGE_FILE="${SCRIPT_DIR}/winboat.AppImage"
  wget -q --show-progress -O "$APPIMAGE_FILE" "$APPIMAGE_URL"
  chmod +x "$APPIMAGE_FILE"
  success "AppImage indirildi: $APPIMAGE_FILE"

  # /opt/winboat dizinine kur
  info "WinBoat AppImage /opt/winboat/ dizinine kuruluyor..."
  mkdir -p /opt/winboat
  cp "$APPIMAGE_FILE" /opt/winboat/winboat.AppImage
  chmod +x /opt/winboat/winboat.AppImage
  success "AppImage /opt/winboat/winboat.AppImage olarak kuruldu."

  # --- Desktop kısayolu oluştur ---
  info "Masaüstü kısayolu oluşturuluyor..."

  # .desktop dosyası içeriği
  DESKTOP_ENTRY="[Desktop Entry]
Name=WinBoat
Comment=Run Windows apps natively on Linux via WinBoat
Comment[tr]=WinBoat ile Linux üzerinde Windows uygulamalarını çalıştırın
Exec=/opt/winboat/winboat.AppImage
Icon=winboat
Terminal=false
Type=Application
Categories=System;Utility;Emulator;
StartupWMClass=winboat
Keywords=windows;wine;rdp;docker;winboat;"

  # 1) Sistem genelinde .desktop dosyası (/usr/share/applications)
  echo "$DESKTOP_ENTRY" > /usr/share/applications/winboat.desktop
  chmod 644 /usr/share/applications/winboat.desktop
  success "Sistem menüsüne WinBoat kısayolu eklendi."

  # 2) Kullanıcının masaüstüne kısayol kopyala
  # Masaüstü klasörünü bul (xdg-user-dir veya varsayılan)
  USER_DESKTOP=""
  if command -v xdg-user-dir &>/dev/null; then
    USER_DESKTOP=$(su - "$REAL_USER" -c 'xdg-user-dir DESKTOP' 2>/dev/null || true)
  fi
  # Varsayılan yolları dene
  if [ -z "$USER_DESKTOP" ] || [ ! -d "$USER_DESKTOP" ]; then
    if [ -d "${REAL_HOME}/Masaüstü" ]; then
      USER_DESKTOP="${REAL_HOME}/Masaüstü"
    elif [ -d "${REAL_HOME}/Desktop" ]; then
      USER_DESKTOP="${REAL_HOME}/Desktop"
    fi
  fi

  if [ -n "$USER_DESKTOP" ] && [ -d "$USER_DESKTOP" ]; then
    cp /usr/share/applications/winboat.desktop "${USER_DESKTOP}/winboat.desktop"
    chmod +x "${USER_DESKTOP}/winboat.desktop"
    chown "$REAL_USER":"$REAL_USER" "${USER_DESKTOP}/winboat.desktop"

    # Cinnamon ve GNOME'da masaüstü kısayollarına güven ver
    if echo "$DESKTOP_ENV" | grep -qi "cinnamon"; then
      # Cinnamon: Nemo ile trust metadata ekle
      su - "$REAL_USER" -c "dbus-launch gio set '${USER_DESKTOP}/winboat.desktop' metadata::trusted true" 2>/dev/null || true
    elif echo "$DESKTOP_ENV" | grep -qi "gnome"; then
      # GNOME: gio ile güvenilir olarak işaretle
      su - "$REAL_USER" -c "dbus-launch gio set '${USER_DESKTOP}/winboat.desktop' metadata::trusted true" 2>/dev/null || true
    fi

    success "Masaüstüne WinBoat kısayolu eklendi: ${USER_DESKTOP}/winboat.desktop"
  else
    warn "Masaüstü klasörü bulunamadı. Kısayol sadece uygulama menüsüne eklendi."
  fi

  # Masaüstü veritabanını güncelle
  if command -v update-desktop-database &>/dev/null; then
    update-desktop-database /usr/share/applications/ 2>/dev/null || true
  fi
else
  if [ "$INSTALLED_VIA_PKG" = false ]; then
    error "AppImage indirme linki bulunamadı! Lütfen https://winboat.app adresini kontrol edin."
    exit 1
  fi
fi

# ============================================================================
# BÖLÜM 6: Özet ve bitiş
# ============================================================================
echo ""
echo -e "${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║              ✅ Kurulum Tamamlandı!                         ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
success "Kurulan bileşenler:"
echo "  ✅ Docker Engine"
echo "  ✅ FreeRDP3 (Flatpak)"
if [ "$INSTALLED_VIA_PKG" = true ]; then
  echo "  ✅ WinBoat (${PKG_TYPE} paketi)"
fi
if [ -f /opt/winboat/winboat.AppImage ]; then
  echo "  ✅ WinBoat AppImage (/opt/winboat/)"
  echo "  ✅ Masaüstü kısayolu"
fi
echo ""
echo -e "${YELLOW}${BOLD}⚠  ÖNEMLİ:${NC} Değişikliklerin geçerli olması için kullanıcı ${BOLD}logout/login${NC} yapmalı."
echo -e "${YELLOW}${BOLD}⚠  ÖNEMLİ:${NC} İlk açılışta AppImage'a sağ tıklayıp ${BOLD}'Çalıştırmaya İzin Ver'${NC} demeniz gerekebilir."
echo ""
echo -e "${CYAN}🌐 WinBoat:${NC} https://winboat.app"
echo -e "${CYAN}📦 Sürüm :${NC} ${VERSION_TAG:-bilinmiyor}"
echo ""
