#!/bin/bash
# Pixelcade LED for ES-DE (EmulationStation Desktop Edition) on Linux
#
# Run this script with this command
# wget https://raw.githubusercontent.com/alinke/pixelcade-linux-builds/main/install-scripts/setup-esde.sh && chmod +x setup-esde.sh && ./setup-esde.sh
#
# Add "beta" to install the beta version of Pixelcade:  ./setup-esde.sh beta

version=1  #increment this as the script is updated
beta=false
machine_arch=default
INSTALLPATH="$HOME/"
BASE_URL="https://raw.githubusercontent.com/alinke/pixelcade-linux-builds/main"
ESDE_EVENTS="startup quit system-select game-select game-start game-end screensaver-start screensaver-end"

cyan='\033[0;36m'
red='\033[0;31m'
yellow='\033[0;33m'
green='\033[0;32m'
magenta='\033[0;35m'
nc='\033[0m'

for arg in "$@"; do
  if [[ "$arg" == "beta" ]]; then
    echo -e "${cyan}[INFO] Installing Beta Version of Pixelcade${nc}"
    beta=true
  fi
done

cat << "EOF"
       _          _               _
 _ __ (_)_  _____| | ___ __ _  __| | ___
| '_ \| \ \/ / _ \ |/ __/ _` |/ _` |/ _ \
| |_) | |>  <  __/ | (_| (_| | (_| |  __/
| .__/|_/_/\_\___|_|\___\__,_|\__,_|\___|
|_|
EOF

echo -e "${magenta}       Pixelcade LED for ES-DE : Installer Version $version    ${nc}"
echo ""
echo -e "${cyan}This script installs the Pixelcade software in ${INSTALLPATH}pixelcade and its ES-DE scripts in ~/ES-DE/scripts${nc}"
echo -e "${cyan}Please ensure you have at least 800 MB of free disk space in $HOME and that Pixelcade is connected to a USB port${nc}"
echo ""

for tool in curl; do
  if ! command -v $tool &> /dev/null; then
    echo -e "${red}[ERROR] $tool is needed (ES-DE's scripts use it too). Install it with your package manager and run this again.${nc}"
    exit 1
  fi
done

# ---------------------------------------------------------------- ES-DE
# ES-DE keeps its data (and the scripts folder) in ~/ES-DE. It creates it the first time it runs.
ESDE_DIR="$HOME/ES-DE"
if [[ ! -d "$ESDE_DIR" ]]; then
  if [[ -d "$HOME/.var/app/org.es_de.frontend" ]]; then
    echo -e "${yellow}[WARN] ES-DE looks like a Flatpak install. Its sandbox may not allow scripts to reach Pixelcade, and this installer does not support it yet.${nc}"
  fi
  echo -e "${yellow}[WARN] $ESDE_DIR was not found. Start ES-DE once so it creates this folder, or enter ES-DE's data folder now (blank to create ~/ES-DE).${nc}"
  read -r -p "ES-DE data folder: " custom_dir
  if [[ -n "$custom_dir" ]]; then
    ESDE_DIR="${custom_dir/#\~/$HOME}"
  fi
fi
mkdir -p "$ESDE_DIR/scripts" || { echo -e "${red}[ERROR] Cannot create $ESDE_DIR/scripts${nc}"; exit 1; }

# ---------------------------------------------------------------- platform
case "$(uname -m)" in
  x86_64)  machine_arch=amd64 ;;
  aarch64|arm64) machine_arch=arm64 ;;
  armv7*|armv8l) machine_arch=arm_v7 ;;
  i386|i686) machine_arch=386 ;;
  *) echo -e "${red}[ERROR] Unsupported processor: $(uname -m)${nc}"; exit 1 ;;
esac
echo -e "${cyan}[INFO] Detected linux_${machine_arch}${nc}"

if command -v lsusb &> /dev/null; then
  if lsusb | grep -q -e '1b4f:0008' -e '2e8a:1050'; then
    echo -e "${yellow}Pixelcade LED Marquee Detected${nc}"
  else
    echo -e "${yellow}[WARN] Pixelcade LED Marquee was not detected on USB. Continuing anyway; connect it before starting ES-DE.${nc}"
  fi
fi

# ---------------------------------------------------------------- pixelweb
echo -e "${yellow}Stopping Pixelcade (if running...)${nc}"
curl -s -m 3 localhost:8080/quit > /dev/null 2>&1
sleep 1

mkdir -p "${INSTALLPATH}pixelcade"
if [[ "$beta" == "true" ]]; then
  url="https://github.com/alinke/pixelcade-linux-builds/raw/main/beta/linux_${machine_arch}/pixelweb"
else
  url="https://github.com/alinke/pixelcade-linux-builds/raw/main/linux_${machine_arch}/pixelweb"
fi
echo -e "${yellow}Downloading Pixelcade...${nc}"
if ! curl -L -f -o "${INSTALLPATH}pixelcade/pixelweb.new" "$url"; then
  echo -e "${red}[ERROR] Could not download $url${nc}"
  exit 1
fi
mv -f "${INSTALLPATH}pixelcade/pixelweb.new" "${INSTALLPATH}pixelcade/pixelweb"
chmod a+x "${INSTALLPATH}pixelcade/pixelweb"

echo -e "${yellow}Installing the Pixelcade artwork (this can take several minutes)...${nc}"
cd "${INSTALLPATH}pixelcade" && ./pixelweb -install-artwork
if [[ $? == 2 ]]; then #artwork was already there, so check for updates
  echo -e "${cyan}[INFO] Checking for new Pixelcade artwork...${nc}"
  ./pixelweb -update-artwork
fi

# ---------------------------------------------------------------- ES-DE scripts
# The scripts live in the builds repo (esde/scripts/linux) so they can be updated without a new build.
echo -e "${yellow}Installing the Pixelcade scripts for ES-DE...${nc}"
backup_dir="$ESDE_DIR/scripts-pixelcade-backup-$(date +%Y%m%d-%H%M%S)"
failed=0
for ev in $ESDE_EVENTS; do
  dest="$ESDE_DIR/scripts/$ev/pixelcade.sh"
  mkdir -p "$ESDE_DIR/scripts/$ev"
  tmp="$(mktemp)"
  if curl -s -f -m 20 -o "$tmp" "$BASE_URL/esde/scripts/linux/$ev/pixelcade.sh" && [[ -s "$tmp" ]]; then
    if [[ -f "$dest" ]] && ! cmp -s "$tmp" "$dest"; then
      mkdir -p "$backup_dir/$ev" && cp "$dest" "$backup_dir/$ev/pixelcade.sh"
      echo -e "${cyan}[INFO] Saved your previous $ev script in $backup_dir${nc}"
    fi
    cp "$tmp" "$dest" && chmod 755 "$dest"
  else
    echo -e "${red}[ERROR] Could not download the $ev script${nc}"
    failed=1
  fi
  rm -f "$tmp"
done
if [[ $failed == 1 ]]; then
  echo -e "${red}[ERROR] Some scripts could not be downloaded (internet connection?). Run this installer again.${nc}"
  exit 1
fi

# ---------------------------------------------------------------- USB permission
if [[ -d "/etc/udev/rules.d" ]]; then
  echo -e "${yellow}Adding the udev rule for Pixelcade (asks for your password)...${nc}"
  sudo curl -L -f -o /etc/udev/rules.d/99-pixelcade.rules "$BASE_URL/install-scripts/99-pixelcade.rules" \
    && sudo udevadm control --reload-rules && sudo udevadm trigger
fi

# ---------------------------------------------------------------- start with the desktop
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/pixelcade.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Pixelcade
Comment=Pixelcade LED marquee
Exec=sh -c 'cd "$HOME/pixelcade" && ./pixelweb -startup'
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
echo -e "${cyan}[INFO] Pixelcade will start when you log in${nc}"

echo -e "${yellow}Starting Pixelcade...${nc}"
cd "${INSTALLPATH}pixelcade" && (nohup ./pixelweb -startup > /dev/null 2>&1 &)

echo ""
echo -e "${green}[INFO] $(cd "${INSTALLPATH}pixelcade" && ./pixelweb -version 2>/dev/null) installed${nc}"
echo ""
echo -e "${magenta}One more step, in ES-DE:${nc}"
echo "  Main menu > Other settings:"
echo "    - turn on  \"Enable custom event scripts\""
echo "    - turn on  \"Browsing custom events\" (so Pixelcade follows as you scroll)"
echo "    - turn on  \"Run browsing events as non-blocking\""
echo "  Then restart ES-DE."
echo ""
echo -e "${cyan}[INFO] An LED art pack is available at https://pixelcade.org/artpack/${nc}"
