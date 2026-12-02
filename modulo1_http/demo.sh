#!/usr/bin/env bash
# Módulo 1: captura no firewall uma sessão HTTP (página + login + acesso com
# cookie) e extrai da captura o que um observador da rede consegue ler.
#
# Uso (na raiz do projeto, com o ambiente no ar):
#   bash modulo1_http/demo.sh
# Saídas:
#   capturas/m1_http_login.pcap              -> abrir no Wireshark
#   evidencias/m1_http_texto_claro.txt       -> trechos legíveis (tcpdump -A)
#   evidencias/m1_tshark_follow_login.txt    -> análise com tshark (Wireshark CLI)
set -euo pipefail
cd "$(dirname "$0")/.."

PCAP=m1_http_login.pcap
EVID=evidencias/m1_http_texto_claro.txt
USUARIO=ana.silva
SENHA='S3nh@Secreta!'

echo "[1/5] Iniciando tcpdump no firewall (interface da rede de clientes)..."
docker compose exec -T firewall rm -f "/capturas/$PCAP"
docker compose exec -d firewall tcpdump -i eth_clientes -s 0 -U -w "/capturas/$PCAP" 'tcp port 80'
sleep 2

echo "[2/5] Cliente acessa a intranet e faz login por HTTP..."
docker compose exec -T cliente sh -c "
  curl -s -o /dev/null -w 'GET /       -> %{http_code}\n' http://web/
  curl -s -c /tmp/cookies -o /dev/null -w 'POST /login -> %{http_code}\n' \
       --data-urlencode 'usuario=$USUARIO' --data-urlencode 'senha=$SENHA' http://web/login
  curl -s -b /tmp/cookies -o /dev/null -w 'GET / (cookie) -> %{http_code}\n' http://web/
"
sleep 1

echo "[3/5] Encerrando a captura..."
docker compose exec -T firewall pkill -INT tcpdump || true
sleep 1

echo "[4/5] O que um observador da rede lê na captura:"
docker compose exec -T firewall tcpdump -r "/capturas/$PCAP" -nn -A 2>/dev/null \
  | grep -avE '^[0-9]{2}:[0-9]{2}:[0-9]{2}\.' \
  | grep -aoE '(GET|POST) [^ ]+ HTTP/1\.1|HTTP/1\.1 [0-9]{3} [A-Za-z ]+|(Host|User-Agent|Server|Set-Cookie|Cookie|Content-Type): .*|usuario=.*|<h1>.*' \
  | sed -E 's/^(GET|POST|HTTP)/\n&/' \
  | tee "$EVID"


echo
echo "[5/5] Mesma captura dissecada pelo tshark (Wireshark em linha de comando):"
TSHARK="docker compose exec -T firewall tshark -r /capturas/$PCAP"
STREAM=$($TSHARK -Y 'http.request.method == "POST"' -T fields -e tcp.stream 2>/dev/null | head -1 | tr -d '\r')
{
  echo "== Pacotes HTTP (filtro de exibição: http) =="
  $TSHARK -Y http 2>/dev/null
  echo
  echo "== Campos do formulário decodificados (filtro: urlencoded-form) =="
  $TSHARK -Y urlencoded-form -T fields -E header=y -e ip.src -e ip.dst \
    -e urlencoded-form.key -e urlencoded-form.value 2>/dev/null
  echo
  echo "== Follow > HTTP Stream do login (tcp.stream eq $STREAM) =="
  $TSHARK -q -z "follow,http,ascii,$STREAM" 2>/dev/null
} | tee evidencias/m1_tshark_follow_login.txt

echo
echo "Captura: capturas/$PCAP"
echo "Evidências: $EVID e evidencias/m1_tshark_follow_login.txt"
