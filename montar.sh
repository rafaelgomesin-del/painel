#!/bin/bash
# Monta o index.html do site a partir da fonte da prévia.
# Uso: montar.sh <fonte> <destino> [ar]
#   sem "ar": prévia (CONFIG vazio, dados de exemplo)
#   com "ar": CONFIG do site no ar (clientId e pastas)
set -euo pipefail
S="$1"; DEST="$2"; MODO="${3:-previa}"
CONFIG_PREVIA="const CONFIG={clientId:'',pastas:{diario:'',prazosDras:'',clientes:[],apresentacao:[],guias:'',sistema:''}};"
SEIA_PREVIA="const SEIA={apiKey:'',appId:'',sistemaPai:'',enviar:'https://claude.ai/artifact/DiY6GCraRL2iQN2jseJFcW',carteiro:false};"
SEIA_AR="const SEIA={apiKey:'AIzaSyD9IkVpZZSDRxJTrIb_W38f4_USHNbJifs',appId:'896594971326',sistemaPai:'12GDzd84zgCqYSVIL5JTzl_5Q8ceUsyz8',enviar:'https://claude.ai/artifact/DiY6GCraRL2iQN2jseJFcW',carteiro:true};"
CONFIG_AR="const CONFIG={clientId:'896594971326-e3pbnlljrk15gke1ln4fnn04taa917v9.apps.googleusercontent.com',pastas:{diario:'1k0vmO8G7yWce_KKZnaFByWb3aVo0XC4e',prazosDras:'1zfvWiiOxhbUrgHruk1TDetE16lmdKhgM',clientes:['1PhnSU9fasHJgpT2ZlYwF3ezLlq-8BhiS','1u2fsr0E7yUK2iMZmOKX6u9YLngwFP79s'],apresentacao:['1PhnSU9fasHJgpT2ZlYwF3ezLlq-8BhiS'],guias:'1Zznx0WHDJ1y9EePBO7RDRMKM7WZn9cUx',sistema:'1een6XEIZPz4I_Rr028bSqj8ZfdNYoaQ-'}};"
grep -qF "$CONFIG_PREVIA" "$S" || { echo "CONFIG da prévia não encontrado na fonte" >&2; exit 1; }
CORPO=$(cat "$S")
if [ "$MODO" = "ar" ]; then CORPO="${CORPO/"$CONFIG_PREVIA"/"$CONFIG_AR"}"; CORPO="${CORPO/"$SEIA_PREVIA"/"$SEIA_AR"}"; fi
{
cat <<'EOF'
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="referrer" content="strict-origin">
<meta name="robots" content="noindex,nofollow">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'self' 'unsafe-inline' https://accounts.google.com/gsi/client https://apis.google.com; style-src 'unsafe-inline' https://fonts.googleapis.com https://accounts.google.com/gsi/style; font-src https://fonts.gstatic.com; connect-src https://www.googleapis.com https://oauth2.googleapis.com https://accounts.google.com/gsi/; frame-src 'self' https://accounts.google.com/gsi/ https://docs.google.com; img-src 'self' data:; base-uri 'none'; form-action 'none'">
EOF
printf '%s\n' "$CORPO" | grep -v -e '^<meta name="claude:' | sed -n '1,/^<\/style>/p'
echo '</head>'
echo '<body>'
printf '%s\n' "$CORPO" | sed -n '/^<\/style>/,$p' | sed '1d'
echo '</body>'
echo '</html>'
} > "$DEST"
echo "montado: $DEST ($MODO)"
