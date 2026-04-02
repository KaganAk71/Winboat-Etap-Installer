<div align="center">

# WinBoat Etap Installer — Smart Board Setup Script

<p>
  <a href="#english">🇬🇧 English</a> •
  <a href="#türkçe">🇹🇷 Türkçe</a> •
  <a href="#tech-stack">🛠️ Tech Stack / Teknoloji Stack</a> •
  <a href="#star-history">📈 Star History</a>
</p>

<p>
  <img src="https://img.shields.io/github/stars/KaganAk71/WinBoat-Etap-Installer?style=for-the-badge&color=ff0080" alt="GitHub Stars" />
  <img src="https://img.shields.io/github/forks/KaganAk71/WinBoat-Etap-Installer?style=for-the-badge&color=00eaff" alt="GitHub Forks" />
  <img src="https://img.shields.io/github/issues/KaganAk71/WinBoat-Etap-Installer?style=for-the-badge&color=ffe600" alt="GitHub Issues" />
  <img src="https://img.shields.io/github/license/KaganAk71/WinBoat-Etap-Installer?style=for-the-badge&color=7CFF00" alt="License" />
</p>

<p>
  <em>A lightning-fast, automated setup script to run Windows apps natively on Pardus Smart Boards via WinBoat.</em><br/>
  <em>Etap Pardus akıllı tahtalarda WinBoat için tam otomatik kurulum aracı.</em>
</p>

</div>

---

<h2 id="tech-stack">🛠️ Tech Stack / Teknoloji Stack</h2>

<div align="center">

![Bash](https://img.shields.io/badge/Bash_Script-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Debian](https://img.shields.io/badge/Pardus_/_Debian_12-A81D33?style=for-the-badge&logo=debian&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Flatpak](https://img.shields.io/badge/Flatpak-4A90D9?style=for-the-badge&logo=flatpak&logoColor=white)
![GNOME & Cinnamon](https://img.shields.io/badge/GNOME_%26_Cinnamon-4A86CF?style=for-the-badge&logo=gnome&logoColor=white)

</div>

| Katman / Layer | Teknoloji / Technology | Açıklama / Description |
| :--- | :--- | :--- |
| **Automation Script** | **GNU Bash (`setup.sh`)** | Sistem algılama, bağımlılık kurulumu, kullanıcı yetkilendirme ve hata yönetimi |
| **Container Runtime** | **Docker Engine (APT)** | Resmi Docker deposu ve GPG anahtarları üzerinden otomatik kurulum ve `docker` grup yapılandırması |
| **RDP Client** | **FreeRDP3 (Flatpak / Flathub)** | Derleme gerektirmeden Flatpak üzerinden kararlı FreeRDP3 kurulumu |
| **WinBoat Delivery** | **`curl`, `wget`, `dpkg` / `dnf` / AppImage** | En güncel WinBoat sürümünü indirip sistem paket yöneticisiyle veya `/opt/winboat/` altına kurma |
| **Desktop Integration** | **`.desktop` & `gio` / `chmod`** | Etap 19 (GNOME) ve Etap 23 (Cinnamon) için güvenilir masaüstü kısayolu oluşturma |

---

<h2 id="english">🇬🇧 English Version</h2>

**WinBoat Etap Installer** is an automated Bash script designed for Etap Pardus smart boards (both Etap 19 with GNOME and Etap 23 with Cinnamon). It installs all WinBoat dependencies and WinBoat itself in minutes, allowing you to run Windows applications smoothly and natively.

### 💻 System Requirements
- **OS:** Etap Pardus 19 (GNOME) or Etap Pardus 23.4 (Cinnamon) — Debian 12 Based
- **RAM:** 4 GB or higher
- **CPU:** Dual-core (2 Cores) or higher
- **Virtualization:** KVM must be enabled
- **Internet:** Required for downloading packages

### ✨ Features
- **Automated Docker Setup:** Fetches and installs the necessary GPG keys, repositories, and the Docker engine without manual intervention.
- **Pain-Free FreeRDP3:** Installs FreeRDP3 via Flatpak instead of compiling from source.
- **Auto Group Configuration:** Automatically adds the current user to the `docker` group so you don't have to use `sudo` for every command.
- **Automatic WinBoat Download:** Fetches the latest WinBoat release directly from [winboat.app](https://winboat.app) / GitHub Releases using `curl` and `wget`.
- **Smart Package Installation:** Detects your system's package manager and installs WinBoat via `.deb` or `.rpm` if supported.
- **AppImage Installation:** Installs the WinBoat AppImage to `/opt/winboat/` for system-wide access.
- **Desktop Shortcut:** Automatically detects GNOME (Etap 19) or Cinnamon (Etap 23) and creates a desktop shortcut with proper trust metadata.

### 🚀 Installation & Usage
1. Clone the repository or download the script:
   ```bash
   git clone https://github.com/KaganAk71/WinBoat-Etap-Installer.git
   cd WinBoat-Etap-Installer
   ```
2. Make the script executable:
   ```bash
   chmod +x setup.sh
   ```
3. Run the script with root privileges:
   ```bash
   sudo ./setup.sh
   ```
4. **Important:** Once the script finishes, log out and log back in (or reboot the smart board) for the user group changes to take effect.

### 📦 What Gets Installed

| Component | Method | Location |
| :--- | :--- | :--- |
| Docker Engine | APT (official repo) | System |
| FreeRDP3 | Flatpak (Flathub) | Flatpak |
| WinBoat (DEB/RPM) | `dpkg` / `dnf` / `yum` | System (if supported) |
| WinBoat (AppImage) | `wget` → `/opt` | `/opt/winboat/winboat.AppImage` |
| Desktop Shortcut | `.desktop` file | Desktop + App Menu |

### 🖥️ Supported Desktop Environments

| Desktop | Etap Version | Auto-Detected |
| :--- | :--- | :---: |
| GNOME | Etap Pardus 19 | ✅ |
| Cinnamon | Etap Pardus 23 | ✅ |

---

<h2 id="türkçe">🇹🇷 Türkçe Versiyon</h2>

**WinBoat Etap Installer**, Etap Pardus akıllı tahtalar (Etap 19 — GNOME ve Etap 23 — Cinnamon) için özel olarak yazılmış, WinBoat ve tüm gereksinimlerini tek komutla kuran bir otomasyon betiğidir. Bu script sayesinde tahtada Windows uygulamalarını doğal hızında ve sorunsuz bir şekilde çalıştırmaya dakikalar içinde başlayabilirsiniz.

### 💻 Sistem Gereksinimleri
- **İşletim Sistemi:** Etap Pardus 19 (GNOME) veya Etap Pardus 23.4 (Cinnamon) — Debian 12 Tabanlı
- **RAM:** 4 GB ve üzeri
- **İşlemci:** En az 2 Çekirdekli CPU
- **Sanallaştırma:** KVM açık olmalıdır
- **İnternet:** Paket indirmek için gerekli

### ✨ Özellikler
- **Otomatik Docker Kurulumu:** GPG anahtarlarını, Debian repolarını ve Docker motorunu manuel işleme gerek kalmadan kurar.
- **Zahmetsiz FreeRDP3 (Flatpak):** FreeRDP3'ü kaynak koddan derlemeye gerek kalmadan Flatpak üzerinden kurar.
- **Otomatik Kullanıcı Yetkilendirmesi:** Kurulum yapan kullanıcıyı otomatik olarak `docker` grubuna ekler.
- **Otomatik WinBoat İndirme:** [winboat.app](https://winboat.app) / GitHub Releases üzerinden en son WinBoat sürümünü `curl` ve `wget` ile otomatik indirir.
- **Akıllı Paket Kurulumu:** Sistemin paket yöneticisini algılar ve destekleniyorsa `.deb` veya `.rpm` ile WinBoat'u kurar.
- **AppImage Kurulumu:** WinBoat AppImage dosyasını `/opt/winboat/` dizinine kurarak sistem genelinde erişilebilir hale getirir.
- **Masaüstü Kısayolu:** GNOME (Etap 19) veya Cinnamon (Etap 23) masaüstü ortamını otomatik algılar ve uygun masaüstü kısayolu oluşturur.

### 🚀 Kurulum ve Kullanım
1. Repoyu klonlayın veya script dosyasını indirin:
   ```bash
   git clone https://github.com/KaganAk71/WinBoat-Etap-Installer.git
   cd WinBoat-Etap-Installer
   ```
2. Scripte çalışma izni verin:
   ```bash
   chmod +x setup.sh
   ```
3. Scripti `sudo` yetkisiyle çalıştırın:
   ```bash
   sudo ./setup.sh
   ```
4. **Önemli Not:** Kurulum tamamlandıktan sonra kullanıcı yetkilerinin (Docker grubu) devreye girmesi için hesaptan çıkış yapıp tekrar girin (Logout/Login) veya akıllı tahtayı yeniden başlatın.

### 📦 Neler Kurulur?

| Bileşen | Yöntem | Konum |
| :--- | :--- | :--- |
| Docker Engine | APT (resmi repo) | Sistem |
| FreeRDP3 | Flatpak (Flathub) | Flatpak |
| WinBoat (DEB/RPM) | `dpkg` / `dnf` / `yum` | Sistem (destekleniyorsa) |
| WinBoat (AppImage) | `wget` → `/opt` | `/opt/winboat/winboat.AppImage` |
| Masaüstü Kısayolu | `.desktop` dosyası | Masaüstü + Uygulama Menüsü |

### 🖥️ Desteklenen Masaüstü Ortamları

| Masaüstü | Etap Sürümü | Otomatik Algılanır |
| :--- | :--- | :---: |
| GNOME | Etap Pardus 19 | ✅ |
| Cinnamon | Etap Pardus 23 | ✅ |

---

<h2 id="star-history">📈 Star History</h2>

<a href="https://www.star-history.com/?repos=KaganAk71%2FWinBoat-Etap-Installer&type=date&legend=top-left">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/image?repos=KaganAk71/WinBoat-Etap-Installer&type=date&theme=dark&legend=top-left" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/image?repos=KaganAk71/WinBoat-Etap-Installer&type=date&legend=top-left" />
    <img alt="Star History Chart" src="https://api.star-history.com/image?repos=KaganAk71/WinBoat-Etap-Installer&type=date&legend=top-left" />
  </picture>
</a>

---

## Destek / Support

Eğer bu projeyi beğendiyseniz ve akıllı tahtadaki dertlerinizi çözdüyse sağ üstten `☆ Star` vererek destek olabilirsiniz!  
If this project saved your day, please consider giving it a `☆ Star` on GitHub to show your support!

<p>
  <a href="https://github.com/KaganAk71/WinBoat-Etap-Installer/stargazers">
    <img src="https://img.shields.io/github/stars/KaganAk71/WinBoat-Etap-Installer?style=social" alt="Star on GitHub" />
  </a>
</p>
