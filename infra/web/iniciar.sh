#!/bin/sh
set -e
mkdir -p /etc/dropbear
dropbear -R -E -p 22
socat TCP-LISTEN:3306,fork,reuseaddr SYSTEM:'echo "banco-interno: servico restrito"' &
exec nginx -g 'daemon off;'
