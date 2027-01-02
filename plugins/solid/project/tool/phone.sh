#!/bin/sh
# The signing key of an app, always outside the project: ~/.signing/<app ID>/ with upload.jks and password, readable only for the owner.
# sh tool/phone.sh key <app ID>   makes it. Only the owner types this, in their own terminal: nobody else may see the password.
# The kits use the rest: . tool/phone.sh; signing <app ID>; signed <file>; hand_over <file> <part>
case "$(uname -o 2> /dev/null)" in Msys) path() { cygpath -m "$1"; } ;; *) path() { echo "$1"; } ;; esac
keytool() { if command -v keytool > /dev/null; then command keytool "$@"; elif [ -n "$JAVA_HOME" ]; then "$JAVA_HOME/bin/keytool" "$@"; else echo "keytool is missing: it comes with Java (JAVA_HOME)" >&2; return 1; fi; }
signing() { # sets store and password, or says what is missing; never prints what stands in them
  place=$HOME/.signing/$1; store=$(path "$place/upload.jks"); password=$(path "$place/password"); alias=upload
  if [ ! -f "$place/upload.jks" ] || [ ! -f "$place/password" ]; then echo "No signing key for $1 yet. The owner types in their own terminal, in the project's folder: sh tool/phone.sh key $1"; return 1; fi
  case "$place" in "$(git rev-parse --show-toplevel 2> /dev/null)"/*) echo "The signing key lies inside the project: move ~/.signing out of it"; return 1 ;; esac
}
signed() { # signed <file>: with this key and no other?
  ours=$(keytool -list -v -keystore "$store" -alias $alias -storepass:file "$password" 2> /dev/null | sed -n 's/.*SHA256: *//p' | head -1 | tr -d '\r')
  its=$(keytool -printcert -jarfile "$(path "$1")" 2> /dev/null | sed -n 's/.*SHA256: *//p' | tr -d '\r' | sort -u)
  if [ -z "$ours" ] || [ "$its" != "$ours" ]; then echo "$(basename "$1") is not signed with the key in ~/.signing"; return 1; fi
}
hand_over() { # hand_over <file> <words for the owner>: the finished file where the owner finds it
  mkdir -p ../build/for-the-owner && cp "$1" ../build/for-the-owner/ || return 1
  echo "Ready for the owner: build/for-the-owner/$(basename "$1")"; echo "$2"
}
if [ "$1" = key ] && [ "$(basename "$0")" = phone.sh ]; then
  if ! echo "$2" | grep -qE '^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*){2,}$'; then echo 'The app ID looks like com.linasalon.booking'; exit 64; fi
  place=$HOME/.signing/$2
  if [ -e "$place/upload.jks" ]; then echo "There is a key already in ~/.signing/$2. A new one would lock you out of every later update. Nothing was changed."; exit 1; fi
  umask 077; mkdir -p "$place"
  if [ -t 0 ]; then stty -echo; trap 'stty echo' EXIT; fi
  printf 'A new password for the key, at least 12 signs: '; read -r first; echo
  printf 'Once more: '; read -r second; echo
  if [ "$first" != "$second" ] || [ ${#first} -lt 12 ]; then echo "Not the same twice, or too short. Nothing was made."; exit 1; fi
  printf %s "$first" > "$place/password"
  keytool -genkeypair -keystore "$(path "$place/upload.jks")" -storetype PKCS12 -storepass:file "$(path "$place/password")" -alias upload -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=$2" || { rm -f "$place/upload.jks" "$place/password"; exit 1; }
  echo "Done. Now copy the folder ~/.signing/$2 to two safe places, for example a password manager and a USB stick."
fi
