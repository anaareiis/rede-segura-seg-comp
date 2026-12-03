#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# No Git Bash, preserva argumentos como /tmp/ca-m3.crt e /C=BR para Docker e OpenSSL.
export MSYS2_ARG_CONV_EXCL='*'

CA=/tmp/ca-m3.crt
ID="m3-$(date +%s)-$$"
URL="https://web/restrito?demo=$ID"
origem=cliente
destino=()
if [[ ${1:-} == --local && $# == 1 ]]; then
  origem=web
  destino=(--resolve 'web:80:127.0.0.1' --resolve 'web:443:127.0.0.1')
elif (( $# )); then
  echo 'Uso: bash modulo3_autenticacao/demo.sh [--local]' >&2
  exit 2
fi

certificados_gerados=0
if [[ ! -f modulo2_tls/certs/ca.crt || ! -f modulo2_tls/certs/servidor/servidor.crt || ! -f modulo2_tls/certs/servidor/servidor.key ]]; then
  bash modulo2_tls/gerar_certificados.sh
  certificados_gerados=1
fi
docker compose up -d --build
if (( certificados_gerados )); then
  docker compose restart web
fi
docker compose cp modulo2_tls/certs/ca.crt "$origem:$CA"

testar() {
  local descricao=$1 esperado=$2 codigo
  shift 2
  codigo=$(docker compose exec -T "$origem" curl --silent --show-error --max-time 5 \
    --output /dev/null --write-out '%{http_code}' "${destino[@]}" "$@") || return 1
  printf '%-27s esperado: %s | obtido: %s\n' "$descricao" "$esperado" "$codigo"
  [[ "$codigo" == "$esperado" ]]
}

if [[ $origem == cliente ]] && ! docker compose exec -T cliente sh -c 'for i in $(seq 10); do nc -z -w 1 web 443 && exit 0; sleep 0.5; done; exit 1'; then
  echo 'O cliente não conseguiu acessar a porta 443 do servidor web.' >&2
  docker compose ps -a >&2
  exit 1
fi
modo_http=$(docker compose exec -T web printenv REDIRECIONAR_HTTPS)
esperado_http=404
if [[ "$modo_http" == sim ]]; then
  esperado_http=301
fi

falhas=0
{
  printf 'Origem das requisições: contêiner %s\n' "$origem"
  testar 'HTTPS / Senha correta' 200 --cacert "$CA" --user 'demonstracao:senha-demo-m3' "$URL" || falhas=1
  testar 'HTTPS / Senha errada' 401 --cacert "$CA" --user 'demonstracao:senha-incorreta' "$URL" || falhas=1
  testar 'HTTPS / Sem credencial' 401 --cacert "$CA" "$URL" || falhas=1
  testar 'HTTP / Sem credencial' "$esperado_http" "http://web/restrito?demo=$ID" || falhas=1
} > evidencias/m3_autenticacao.txt
cat evidencias/m3_autenticacao.txt

docker compose logs --no-color --no-log-prefix web \
  | grep -F "GET /restrito?demo=$ID " \
  | grep -E '" [0-9]{3} [0-9]+ "' \
  | tee evidencias/m3_access_log.txt

docker compose exec -T cliente python3 - < modulo3_autenticacao/demo_hmac.py \
  | tee evidencias/m3_hmac.txt

if (( falhas )); then
  echo 'Um ou mais testes de autenticação falharam.' >&2
  exit 1
fi
