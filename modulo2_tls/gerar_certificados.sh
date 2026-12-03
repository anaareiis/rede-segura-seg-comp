#!/usr/bin/env bash
# Gera a CA do laboratório e o certificado do servidor web assinado por ela.
# Uso: bash modulo2_tls/gerar_certificados.sh
set -euo pipefail
cd "$(dirname "$0")/certs"

gerar_chave_e_pedido() { # arquivo_sem_extensao nome_comum
  MSYS2_ARG_CONV_EXCL='/C=' openssl req -new -newkey rsa:2048 -nodes \
    -keyout "$1.key" -out "$1.csr" \
    -subj "/C=BR/O=Laboratorio CIC0201/CN=$2" 2>/dev/null
}

assinar() ( # arquivo_sem_extensao dias extensoes opcoes_de_assinatura...
  local nome=$1 dias=$2 extensoes=$3 arquivo_extensoes
  shift 3
  arquivo_extensoes=$(mktemp .extensoes.XXXXXX)
  trap 'rm -f "$arquivo_extensoes"' EXIT
  printf '%b\n' "$extensoes" > "$arquivo_extensoes"
  openssl x509 -req -in "$nome.csr" -out "$nome.crt" -days "$dias" -sha256 \
    -extfile "$arquivo_extensoes" "$@" 2>/dev/null
  rm "$nome.csr"
)

gerar_ca() {
  gerar_chave_e_pedido ca "CA do Laboratorio"
  assinar ca 365 'basicConstraints=critical,CA:TRUE\nkeyUsage=critical,keyCertSign,cRLSign\nsubjectKeyIdentifier=hash' \
    -signkey ca.key
}

gerar_servidor() {
  gerar_chave_e_pedido servidor/servidor web
  assinar servidor/servidor 90 'basicConstraints=CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\nsubjectAltName=DNS:web,IP:10.20.0.10\nauthorityKeyIdentifier=keyid' \
    -CA ca.crt -CAkey ca.key -CAcreateserial
}

gerar_ca
gerar_servidor
openssl verify -CAfile ca.crt servidor/servidor.crt
