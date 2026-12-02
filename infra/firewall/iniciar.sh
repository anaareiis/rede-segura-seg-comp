#!/bin/sh
# Carrega as regras do Módulo 4 se existirem; senão, as regras base.
set -e
if [ -f /modulo4_firewall/regras.nft ]; then
  nft -f /modulo4_firewall/regras.nft
  echo "firewall: regras do Módulo 4 carregadas"
else
  nft -f /etc/nftables/regras_base.nft
  echo "firewall: regras base (sem filtragem) carregadas"
fi
exec sleep infinity
