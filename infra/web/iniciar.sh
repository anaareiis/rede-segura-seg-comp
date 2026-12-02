#!/bin/sh
set -e
CONF=/etc/nginx/rede-segura

# Porta 80: aplicação (cenário inseguro) ou redirecionamento para HTTPS.
porta80=aplicacao
[ "$REDIRECIONAR_HTTPS" = "sim" ] && porta80=redirecionamento
ln -sf "$CONF/$porta80.inc" "$CONF/porta80.inc"

if [ -f /certs/servidor.crt ]; then
  cp "$CONF/tls.conf" /etc/nginx/conf.d/tls.conf
else
  rm -f /etc/nginx/conf.d/tls.conf
  echo "web: sem certificado, HTTPS desativado (modulo2_tls/gerar_certificados.sh)"
fi

mkdir -p /etc/dropbear
dropbear -R -E -p 22
socat TCP-LISTEN:3306,fork,reuseaddr SYSTEM:'echo "banco-interno: servico restrito"' &
exec nginx -g 'daemon off;'
