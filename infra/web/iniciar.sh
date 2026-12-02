#!/bin/sh
set -e
CONF=/etc/nginx/rede-segura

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
