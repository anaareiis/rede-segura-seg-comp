#!/usr/bin/env bash
# Módulo 1: captura no firewall uma sessão HTTP (página + login + acesso com
# cookie) e extrai da captura o que um observador da rede consegue ler.
#
# Uso (na raiz do projeto, com o ambiente no ar):
#   bash modulo1_http/demo.sh
# Saídas:
#   capturas/m1_http_login.pcap          -> abrir no Wireshark
#   evidencias/m1_http_texto_claro.txt   -> trechos legíveis extraídos
set -euo pipefail
cd "$(dirname "$0")/.."

PCAP=m1_http_login.pcap
EVID=evidencias/m1_http_texto_claro.txt
USUARIO=ana.silva
SENHA='S3nh@Secreta!'

echo "[1/4] Iniciando tcpdump no firewall (interface da rede de clientes)..."
docker compose exec -T firewall rm -f "/capturas/$PCAP"
docker compose exec -d firewall tcpdump -i eth_clientes -s 0 -U -w "/capturas/$PCAP" 'tcp port 80'
sleep 2

echo "[2/4] Cliente acessa a intranet e faz login por HTTP..."
docker compose exec -T cliente sh -c "
  curl -s -o /dev/null -w 'GET /       -> %{http_code}\n' http://web/
  curl -s -c /tmp/cookies -o /dev/null -w 'POST /login -> %{http_code}\n' \
       --data-urlencode 'usuario=$USUARIO' --data-urlencode 'senha=$SENHA' http://web/login
  curl -s -b /tmp/cookies -o /dev/null -w 'GET / (cookie) -> %{http_code}\n' http://web/
"
sleep 1

echo "[3/4] Encerrando a captura..."
docker compose exec -T firewall pkill -INT tcpdump || true
sleep 1

echo "[4/4] O que um observador da rede lê na captura:"
docker compose exec -T firewall tcpdump -r "/capturas/$PCAP" -nn -A 2>/dev/null \
  | grep -avE '^[0-9]{2}:[0-9]{2}:[0-9]{2}\.' \
  | grep -aoE '(GET|POST) [^ ]+ HTTP/1\.1|HTTP/1\.1 [0-9]{3} [A-Za-z ]+|(Host|User-Agent|Server|Set-Cookie|Cookie|Content-Type): .*|usuario=.*|<h1>.*' \
  | sed -E 's/^(GET|POST|HTTP)/\n&/' \
  | tee "$EVID"

echo
echo "Captura: capturas/$PCAP   Evidência: $EVID"
echo "No Wireshark: filtro 'http' e, no POST, Follow > HTTP Stream."
