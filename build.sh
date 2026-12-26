#!/bin/bash
# Build do EdhXit APK (sem Gradle): aapt2 + javac + d8 + zipalign + apksigner
# Reaproveita a toolchain do StarCat Client (../starcat-client/toolchain);
# se existir ./toolchain aqui, usa ela.
# O painel é o index.html da raiz — o build copia ele pra dentro do APK.
set -e
cd "$(dirname "$0")"

if [ -d "$PWD/toolchain" ]; then
  TC="$PWD/toolchain"
elif [ -d "$PWD/../starcat-client/toolchain" ]; then
  TC="$PWD/../starcat-client/toolchain"
else
  echo "ERRO: toolchain não encontrada (./toolchain nem ../starcat-client/toolchain)" >&2
  exit 1
fi

APP="$PWD/app/src/main"
mkdir -p "$APP/assets/www"
cp "$PWD/index.html" "$APP/assets/www/index.html"

export JAVA_HOME="$TC/jdk"
export PATH="$JAVA_HOME/bin:$PATH"
BT="$TC/sdk/build-tools/34.0.0"
ANDROID_JAR="$TC/sdk/platforms/android-34/android.jar"
OUT="$PWD/build"
rm -rf "$OUT" && mkdir -p "$OUT/gen" "$OUT/classes" "$OUT/dex"

echo "== icones =="
python3 tools/make-icon.py

echo "== aapt2 compile/link =="
"$BT/aapt2" compile --dir "$APP/res" -o "$OUT/res.zip"
"$BT/aapt2" link -o "$OUT/base.apk" -I "$ANDROID_JAR" \
  --manifest "$APP/AndroidManifest.xml" \
  -A "$APP/assets" \
  --java "$OUT/gen" \
  "$OUT/res.zip"

echo "== javac =="
find "$APP/java" "$OUT/gen" -name "*.java" > "$OUT/sources.txt"
javac -encoding UTF-8 -source 17 -target 17 -cp "$ANDROID_JAR" -d "$OUT/classes" @"$OUT/sources.txt"

echo "== d8 =="
"$BT/d8" --lib "$ANDROID_JAR" --min-api 26 --output "$OUT/dex" $(find "$OUT/classes" -name "*.class")

echo "== empacotar dex =="
cd "$OUT/dex" && zip -q ../base.apk classes.dex && cd "$OLDPWD"

echo "== zipalign =="
"$BT/zipalign" -f 4 "$OUT/base.apk" "$OUT/aligned.apk"

echo "== keystore (cria se não existir) =="
KS="$PWD/edhxit-release.keystore"
if [ ! -f "$KS" ]; then
  PASS=$(head -c 18 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 20)
  echo "$PASS" > "$PWD/keystore-pass.txt"
  chmod 600 "$PWD/keystore-pass.txt"
  keytool -genkeypair -keystore "$KS" -alias edhxit -keyalg RSA -keysize 2048 \
    -validity 10000 -storepass "$PASS" -keypass "$PASS" \
    -dname "CN=EdhXit, O=StarPlay, C=BR" >/dev/null 2>&1
  echo "keystore criada"
fi
if [ ! -f "$PWD/keystore-pass.txt" ]; then
  echo "ERRO: existe keystore mas falta keystore-pass.txt" >&2
  exit 1
fi
PASS=$(cat "$PWD/keystore-pass.txt")

echo "== assinar =="
"$BT/apksigner" sign --ks "$KS" --ks-key-alias edhxit \
  --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
  --out "$PWD/EdhXit.apk" "$OUT/aligned.apk"

echo "== verificar =="
"$BT/apksigner" verify --verbose "$PWD/EdhXit.apk" | head -6
"$BT/aapt2" dump badging "$PWD/EdhXit.apk" | head -8
ls -la "$PWD/EdhXit.apk"
echo "BUILD_OK"
