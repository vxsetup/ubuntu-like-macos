#!/bin/bash

set -e

echo "🔧 Updating system..."
sudo apt update

echo "📦 Installing dependencies..."
sudo apt install -y \
  gnome-shell-extensions \
  gnome-tweaks \
  chrome-gnome-shell \
  curl \
  wget \
  git \
  unzip

# -----------------------------
# 📁 Copy themes, icons, fonts
# -----------------------------
echo "🎨 Installing themes & icons..."

mkdir -p ~/.themes ~/.icons ~/.local/share/fonts

cp -r themes/* ~/.themes/ 2>/dev/null || true
cp -r icons/* ~/.icons/ 2>/dev/null || true
cp -r fonts/* ~/.local/share/fonts/ 2>/dev/null || true

fc-cache -fv

# -----------------------------
# 🧩 Install GNOME Extensions
# -----------------------------
echo "🧩 Installing GNOME extensions..."

EXT_DIR=~/.local/share/gnome-shell/extensions
mkdir -p $EXT_DIR

while read -r url; do
  echo "➡️ Installing from $url"

  uuid=$(curl -s "$url" | grep -Po 'data-uuid="\K[^"]+')

  if [ -z "$uuid" ]; then
    echo "❌ Failed to get UUID from $url"
    continue
  fi

  zip_url="https://extensions.gnome.org/download-extension/${uuid}.shell-extension.zip"

  tmpfile=$(mktemp)

  curl -L -o "$tmpfile" "$zip_url"

  mkdir -p "$EXT_DIR/$uuid"
  unzip -o "$tmpfile" -d "$EXT_DIR/$uuid" >/dev/null

  rm "$tmpfile"

  gnome-extensions enable "$uuid" || true

done < gnome-extensions.txt

# -----------------------------
# ⚙️ Apply GNOME settings
# -----------------------------
echo "⚙️ Applying dconf settings..."
dconf load / < dconf-settings.ini

# -----------------------------
# 🧠 GNOME tweaks (macOS feel)
# -----------------------------
echo "🧠 Applying extra tweaks..."

gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
gsettings set org.gnome.mutter dynamic-workspaces true
gsettings set org.gnome.desktop.interface enable-animations true

# -----------------------------
# 🎉 Done
# -----------------------------
echo "✅ Done!"
echo "⚠️ Restart GNOME (Alt+F2 → r) or log out/in"
