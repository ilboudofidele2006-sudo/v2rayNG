#!/usr/bin/env bash
# DMS TUNNEL - rebrand v2rayNG (a lancer a la racine du depot v2rayNG)
set -euo pipefail

APP_NAME="DMS TUNNEL"
APP_ID="com.delfi.dmstunnel"
OLD_ID="com.v2ray.ang"
APP_DIR="V2rayNG/app"
RES="$APP_DIR/src/main/res"

[ -d "$APP_DIR" ] || { echo "Dossier $APP_DIR introuvable"; exit 1; }

# 1) Identifiant de l'application (le namespace Kotlin reste inchange)
for f in "$APP_DIR/build.gradle" "$APP_DIR/build.gradle.kts"; do
  if [ -f "$f" ]; then
    sed -i -E 's/(applicationId[[:space:]]*=?[[:space:]]*")com\.v2ray\.ang"/\1'"$APP_ID"'"/' "$f"
  fi
done

# 2) Nom affiche de l'application (toutes les langues)
find "$RES" -name strings.xml -exec \
  sed -i -E 's|(<string name="app_name"[^>]*>)[^<]*(</string>)|\1'"$APP_NAME"'\2|' {} +

# 3) Raccourcis Android qui ciblent l'ancien identifiant
if [ -d "$RES/xml" ]; then
  grep -rl "$OLD_ID" "$RES/xml" 2>/dev/null \
    | xargs -r sed -i 's/targetPackage="'"$OLD_ID"'"/targetPackage="'"$APP_ID"'"/' || true
fi

# 4) Icone DMS TUNNEL (icone adaptative Android 8+ : fond bleu nuit, symbole power orange)
mkdir -p "$RES/drawable" "$RES/values" "$RES/mipmap-anydpi-v26"
cat > "$RES/values/dmst_colors.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="dmst_ic_bg">#0F1B2D</color>
</resources>
XML
cat > "$RES/drawable/dmst_ic_fg.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <group
        android:translateX="27.6"
        android:translateY="27.6"
        android:scaleX="2.2"
        android:scaleY="2.2">
        <path
            android:pathData="M12,3 L12,12"
            android:strokeColor="#F5A524"
            android:strokeWidth="2"
            android:strokeLineCap="round" />
        <path
            android:pathData="M6.4,6.4 A8,8 0 1,0 17.6,6.4"
            android:strokeColor="#F5A524"
            android:strokeWidth="2"
            android:strokeLineCap="round" />
    </group>
</vector>
XML
for n in ic_launcher ic_launcher_round; do
cat > "$RES/mipmap-anydpi-v26/$n.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/dmst_ic_bg" />
    <foreground android:drawable="@drawable/dmst_ic_fg" />
</adaptive-icon>
XML
done

# 5) Verification
if grep -rqs "\"$APP_ID\"" "$APP_DIR"/build.gradle "$APP_DIR"/build.gradle.kts; then
  echo "OK : applicationId = $APP_ID, nom = $APP_NAME, icone DMS TUNNEL"
else
  echo "ERREUR : applicationId non modifie, verifie V2rayNG/app/build.gradle(.kts)"
  exit 1
fi
