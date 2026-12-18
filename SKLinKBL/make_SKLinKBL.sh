#!/bin/bash
# make_SKLinKBL.sh (v2) - Preparado por Claude
#
# Genera SKLinKBL.kext: un kext inyector de plist (sin ejecutable) que copia las
# dos personalidades de IOKit de los kexts de Kaby Lake de tu macOS y les cambia
# solo el IOPCIPrimaryMatch para que acepten tu GPU (por defecto la HD 530, 0x1912).
#
# Uso:
#   bash make_SKLinKBL.sh            -> HD 530 (0x1912)
#   bash make_SKLinKBL.sh 1912       -> igual que lo anterior
#   bash make_SKLinKBL.sh 1912 1916  -> acepta varios IDs (separados por espacios)
#
# Revisión para investigación por Codex. Genera en una carpeta nueva.
# No instala ni cambia la EFI. La primera prueba de arranque terminó en kernel panic.
set -eu
set -f
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
EXT=/System/Library/Extensions
OUTDIR="$(mktemp -d ./SKLinKBL-review.XXXXXXXX)/SKLinKBL.kext"
K="$OUTDIR/Contents"
P=/usr/libexec/PlistBuddy
ACC="$EXT/AppleIntelKBLGraphics.kext/Contents/Info.plist"
FB="$EXT/AppleIntelKBLGraphicsFramebuffer.kext/Contents/Info.plist"
TMP=$(mktemp -d /tmp/sklinkbl.XXXXXX) || { echo "ERROR: no se pudo crear carpeta temporal"; exit 1; }
trap 'rm -rf "$TMP"' EXIT

# ---------- 1. IDs de dispositivo ----------
if [ "$#" -eq 0 ]; then set -- 1912; fi
MATCH=""
for id in "$@"; do
  id=$(printf '%s' "$id" | sed 's/^0[xX]//')
  if ! [[ "$id" =~ ^[0-9A-Fa-f]{4}$ ]]; then
    echo "ERROR: ID invalido '$id' (deben ser 4 digitos hexadecimales, p. ej. 1912)"
    exit 1
  fi
  id=$(echo "$id" | tr 'a-f' 'A-F')
  # Formato IOKit: 0xDDDDVVVV (device-id + vendor 8086)
  if [ -z "$MATCH" ]; then MATCH="0x${id}8086"; else MATCH="$MATCH 0x${id}8086"; fi
done

# ---------- 2. Comprobaciones previas ----------
echo "macOS: $(sw_vers -productVersion 2>/dev/null) ($(sw_vers -buildVersion 2>/dev/null))"
echo "IOPCIPrimaryMatch que se escribira: $MATCH"
for f in "$ACC" "$FB"; do
  if [ ! -f "$f" ]; then
    echo "ERROR: no existe $f"
    echo "Este macOS no trae los kexts de Kaby Lake que necesita el inyector."
    exit 1
  fi
done
for t in plutil sw_vers; do
  command -v $t >/dev/null 2>&1 || { echo "ERROR: falta $t (este script es solo para macOS)"; exit 1; }
done
[ -x "$P" ] || { echo "ERROR: falta $P"; exit 1; }

# ---------- 3. Extraer las personalidades originales de Apple ----------

mkdir -p "$K" || { echo "ERROR creando $K"; exit 1; }

plutil -extract IOKitPersonalities.Gen7 xml1 -o "$TMP/acc.plist" "$ACC" || { echo "ERROR extrayendo Gen7"; exit 1; }
plutil -extract IOKitPersonalities.AppleIntelFramebufferController xml1 -o "$TMP/fb.plist" "$FB" || { echo "ERROR extrayendo framebuffer"; exit 1; }

for f in acc fb; do
  $P -c "Set :IOPCIPrimaryMatch \"$MATCH\"" "$TMP/$f.plist" || { echo "ERROR en Set ($f)"; exit 1; }
done

# ---------- 4. Info.plist del kext ----------
cat > "$K/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.kaoskinkae.SKLinKBL</string>
<key>CFBundleName</key><string>SKLinKBL</string>
<key>CFBundlePackageType</key><string>KEXT</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleVersion</key><string>1.0.0</string>
<key>CFBundleShortVersionString</key><string>1.0.0</string>
<key>OSBundleLibraries</key><dict>
<key>com.apple.driver.AppleIntelKBLGraphics</key><string>1.0.0b1</string>
<key>com.apple.driver.AppleIntelKBLGraphicsFramebuffer</key><string>1.0.0b1</string>
</dict>
<key>IOKitPersonalities</key><dict/>
</dict></plist>
EOF

$P -c 'Add :IOKitPersonalities:Gen7_SKL dict' -c "Merge $TMP/acc.plist :IOKitPersonalities:Gen7_SKL" "$K/Info.plist" || { echo "ERROR en Merge (Gen7_SKL)"; exit 1; }
$P -c 'Add :IOKitPersonalities:AppleIntelFramebufferController_SKL dict' -c "Merge $TMP/fb.plist :IOKitPersonalities:AppleIntelFramebufferController_SKL" "$K/Info.plist" || { echo "ERROR en Merge (framebuffer)"; exit 1; }


plutil -lint "$K/Info.plist"
for key in Gen7_SKL AppleIntelFramebufferController_SKL; do
  actual=$("$P" -c "Print :IOKitPersonalities:$key:IOPCIPrimaryMatch" "$K/Info.plist")
  [ "$actual" = "$MATCH" ] || exit 1
done
echo "Resultado para revisión local: $OUTDIR"
echo "Solo se ha validado la estructura. El arranque y Metal siguen sin confirmar."
