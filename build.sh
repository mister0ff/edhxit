#!/bin/bash
# Build do EdhXit APK (sem Gradle): aapt2 + javac + d8 + zipalign + apksigner
# Reaproveita a toolchain do StarCat Client (../starcat-client/toolchain);
# se existir ./toolchain aqui, usa ela.
# O painel é o index.html da raiz — o build cifra ele (gzip + AES-256-GCM)
# pra dentro do APK como assets/p.bin. HTML legível não entra no APK.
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

export JAVA_HOME="$TC/jdk"
export PATH="$JAVA_HOME/bin:$PATH"
BT="$TC/sdk/build-tools/34.0.0"
ANDROID_JAR="$TC/sdk/platforms/android-34/android.jar"
OUT="$PWD/build"

rm -rf "$OUT" && mkdir -p "$OUT/gen" "$OUT/classes" "$OUT/dex"

echo "== icones =="
python3 tools/make-icon.py

echo "== cifrar payload (AES-256-GCM) =="
mkdir -p "$OUT/tools"
javac -encoding UTF-8 -d "$OUT/tools" tools/Encrypt.java
java -cp "$OUT/tools" Encrypt "$PWD" index.html p.bin P
java -cp "$OUT/tools" Encrypt "$PWD" ../edhxit-jogo/htmlapp/root/index.html g.bin G
java -cp "$OUT/tools" Encrypt "$PWD" esp-jogo.html e.bin E
if [ -f "$APP/assets/www/index.html" ]; then
  echo "ERRO: HTML puro nos assets" >&2; exit 1
fi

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

echo "== R8 (ofuscar + dex) =="
R8_JAR="$TC/sdk/cmdline-tools/latest/lib/r8.jar"
if [ -f "$R8_JAR" ]; then
  java -cp "$R8_JAR" com.android.tools.r8.R8 --release --min-api 26 \
    --lib "$ANDROID_JAR" --pg-conf "$PWD/keep.pro" \
    --output "$OUT/dex" $(find "$OUT/classes" -name "*.class")
else
  echo "sem R8, usando d8"
  "$BT/d8" --lib "$ANDROID_JAR" --min-api 26 --output "$OUT/dex" $(find "$OUT/classes" -name "*.class")
fi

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
