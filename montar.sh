#!/bin/bash
# Monta o index.html do site a partir da fonte da prévia.
# Uso: montar.sh <fonte> <destino> [ar]
#   sem "ar": prévia (CONFIG vazio, dados de exemplo)
#   com "ar": CONFIG do site no ar (clientId e pastas)
set -euo pipefail
S="$1"; DEST="$2"; MODO="${3:-previa}"
CONFIG_PREVIA="const CONFIG={clientId:'',pastas:{diario:'',clientes:[],guias:''},painelDr:'https://claude.ai/artifact/7UKLPaBGQa8nx7GbqTJMsT',drHash:''};"
CONFIG_AR="const CONFIG={clientId:'896594971326-e3pbnlljrk15gke1ln4fnn04taa917v9.apps.googleusercontent.com',pastas:{diario:'1k0vmO8G7yWce_KKZnaFByWb3aVo0XC4e',clientes:['1PhnSU9fasHJgpT2ZlYwF3ezLlq-8BhiS','1u2fsr0E7yUK2iMZmOKX6u9YLngwFP79s'],guias:'1Zznx0WHDJ1y9EePBO7RDRMKM7WZn9cUx'},painelDr:'https://claude.ai/artifact/7UKLPaBGQa8nx7GbqTJMsT',drHash:'a7585bd18ed83fbcf94e3e0a30853ab38d0ce4ff68f4a5ca9802fc8317b30bf6'};"
grep -qF "$CONFIG_PREVIA" "$S" || { echo "CONFIG da prévia não encontrado na fonte" >&2; exit 1; }
CORPO=$(cat "$S")
if [ "$MODO" = "ar" ]; then CORPO="${CORPO/"$CONFIG_PREVIA"/"$CONFIG_AR"}"; fi
{
cat <<'EOF'
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="referrer" content="no-referrer">
<meta name="robots" content="noindex,nofollow">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'self' 'unsafe-inline' https://accounts.google.com/gsi/client; style-src 'unsafe-inline' https://fonts.googleapis.com https://accounts.google.com/gsi/style; font-src https://fonts.gstatic.com; connect-src https://www.googleapis.com https://accounts.google.com/gsi/; frame-src https://accounts.google.com/gsi/; img-src 'self' data:; base-uri 'none'; form-action 'none'">
EOF
printf '%s\n' "$CORPO" | grep -v -e '^<meta name="claude:' | sed -n '1,/^<\/style>/p'
echo '</head>'
echo '<body>'
printf '%s\n' "$CORPO" | sed -n '/^<\/style>/,$p' | sed '1d'
echo '</body>'
echo '</html>'
} > "$DEST"
echo "montado: $DEST ($MODO)"
