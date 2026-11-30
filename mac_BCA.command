#!/bin/bash
# =========================================
# Convert BCA VA - launcher macOS
# Double-click file ini (seperti .bat / .exe di Windows).
# Input : folder "download" (di sebelah file ini)
# Output: folder "result/va/bca"
#
# Urutan prioritas:
#   1. python3 + DLL/convert.py  (selalu kode terbaru)
#   2. binary compile di DLL/mac/ (jika python/pandas tidak tersedia)
# =========================================

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
export BCA_BASE_DIR="$BASE_DIR"
SRC="$BASE_DIR/DLL/convert.py"

pause_exit() {
    read -r -p "Tekan Enter untuk keluar..."
    exit "${1:-1}"
}

# folder input wajib ada
if [ ! -d "$BASE_DIR/download" ]; then
    echo "ERROR: folder download tidak ditemukan: $BASE_DIR/download"
    pause_exit 1
fi

# 1. jalankan dari source python (kode selalu terbaru)
#    (set BCA_USE_BIN=1 untuk memaksa pakai binary, mis. saat test CI)
if [ -z "$BCA_USE_BIN" ] && [ -f "$SRC" ] && command -v python3 >/dev/null 2>&1 \
   && python3 -c "import pandas" >/dev/null 2>&1; then
    python3 "$SRC"
    exit $?
fi

# 2. fallback ke binary compile
if [ "$(uname -m)" = "arm64" ]; then
    NAME="mac_BCA_arm64"    # Apple Silicon (M1/M2/M3/M4)
else
    NAME="mac_BCA_intel"    # Mac Intel
fi

BIN=""
# cari juga di folder yang di-rename OneDrive atau tersalin ke subfolder
for f in "$BASE_DIR/DLL/mac/$NAME" "$BASE_DIR"/DLL/mac*/"$NAME" \
         $(find "$BASE_DIR/DLL" -maxdepth 4 -type f -name "$NAME" 2>/dev/null); do
    if [ -f "$f" ]; then BIN="$f"; break; fi
done

if [ -z "$BIN" ]; then
    echo "ERROR: tidak bisa menjalankan program."
    echo " - python3 + pandas tidak tersedia (install: python3 -m pip install pandas)"
    echo " - binary $NAME tidak ditemukan di $BASE_DIR/DLL/mac/"
    pause_exit 1
fi

# pastikan bisa dieksekusi & tidak diblokir Gatekeeper (karantina download/sync)
chmod +x "$BIN" 2>/dev/null
xattr -dr com.apple.quarantine "$BIN" 2>/dev/null

"$BIN"
