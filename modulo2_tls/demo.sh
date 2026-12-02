#!/usr/bin/env bash
# Módulo 2: repete em HTTPS a sessão do Módulo 1, captura no firewall e
# valida o certificado. Ao final, o web volta ao modo padrão (HTTP aberto).
#
# Uso (na raiz do projeto, com o ambiente no ar):
#   bash modulo2_tls/demo.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PCAP=m2_https_login.pcap
USUARIO=ana.silva
SENHA='S3nh@Secreta!'
CA=/tmp/ca.crt

no_cliente() { docker compose exec -T cliente sh -c "$1"; }
no_firewall() { docker compose exec -T firewall "$@"; }
analisar() { no_firewall tshark -r "/capturas/$PCAP" "$@" 2>/dev/null; }
titulo() { printf '\n== %s ==\n' "$1"; }

# Recria o web com o modo pedido (sim/nao) e espera a porta 443.
subir_web() {
  REDIRECIONAR_HTTPS=$1 docker compose up -d --build --force-recreate web >/dev/null 2>&1
  no_cliente 'for i in $(seq 20); do nc -z web 443 && exit 0; sleep 0.5; done; exit 1'
}

preparar() {
  [ -f modulo2_tls/certs/servidor/servidor.crt ] || bash modulo2_tls/gerar_certificados.sh
  subir_web sim
  docker compose cp modulo2_tls/certs/ca.crt "cliente:$CA" >/dev/null 2>&1
}

capturar_sessao() {
  no_firewall rm -f "/capturas/$PCAP"
  docker compose exec -d firewall tcpdump -i eth_clientes -s 0 -U -w "/capturas/$PCAP" 'tcp port 443'
  sleep 2
  no_cliente "
    curl --cacert $CA -s -o /dev/null -w 'GET /       -> %{http_code}\n' https://web/
    curl --cacert $CA -s -c /tmp/cookies -o /dev/null -w 'POST /login -> %{http_code}\n' \
         --data-urlencode 'usuario=$USUARIO' --data-urlencode 'senha=$SENHA' https://web/login
    curl --cacert $CA -s -b /tmp/cookies -o /dev/null -w 'GET / (cookie) -> %{http_code}\n' https://web/
  "
  sleep 1
  no_firewall pkill -INT tcpdump || true
  sleep 1
}

analisar_handshake() {
  titulo "ClientHello: SNI e versões oferecidas"
  analisar -Y 'tls.handshake.type == 1' -T fields -E header=y \
    -e tcp.stream -e tls.handshake.extensions_server_name -e tls.handshake.extensions.supported_version
  titulo "ServerHello: versão e cipher suite escolhidas"
  analisar -Y 'tls.handshake.type == 2' -T fields -E header=y \
    -e tcp.stream -e tls.handshake.extensions.supported_version -e tls.handshake.ciphersuite
  titulo "Registros TLS da primeira conexão"
  analisar -Y 'tls && tcp.stream eq 0'
}

procurar_texto_claro() {
  titulo "Busca na captura pelos dados que o Módulo 1 expôs"
  local conteudo termo
  conteudo=$(no_firewall tcpdump -r "/capturas/$PCAP" -nn -A 2>/dev/null)
  for termo in 'POST /login' 'usuario=' 'S3nh' 'sessao=' 'Intranet' 'nginx/'; do
    printf '%-12s %s ocorrência(s)\n' "$termo" "$(grep -acF "$termo" <<<"$conteudo" || true)"
  done
}

testar() { # descrição argumentos_do_curl
  titulo "$1"
  no_cliente "curl -sS -o /dev/null -w 'HTTP %{http_code}\n' $2 2>&1 | head -1; true"
}

validar_certificado() {
  testar "Com a CA do laboratório (nome web)" "--cacert $CA https://web/"
  testar "Com a CA do laboratório (IP 10.20.0.10)" "--cacert $CA https://10.20.0.10/"
  testar "Sem a CA do laboratório" "https://web/"
  testar "Nome que não está no certificado" "--cacert $CA --resolve intranet:443:10.20.0.10 https://intranet/"
  testar_versao_obsoleta
}

# SECLEVEL=0 faz o cliente realmente oferecer TLS 1.1; quem recusa é o servidor.
testar_versao_obsoleta() {
  titulo "TLS 1.1 (versão obsoleta)"
  no_cliente "openssl s_client -connect web:443 -tls1_1 -cipher DEFAULT@SECLEVEL=0 </dev/null 2>&1; true" \
    | grep -o 'tlsv1 alert .*' | sed 's/:ssl.*//'
}

inspecionar_certificado() {
  no_cliente "openssl s_client -connect web:443 -servername web -CAfile $CA -showcerts </dev/null 2>/dev/null" \
    | sed '/BEGIN CERTIFICATE/,/END CERTIFICATE/d; /Session Ticket/,$d'
  titulo "Campos do certificado do servidor"
  no_cliente "openssl s_client -connect web:443 -servername web </dev/null 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates -ext subjectAltName,extendedKeyUsage"
}

testar_redirecionamento() {
  no_cliente "curl -sS -D - -o /dev/null http://web/" | tr -d '\r' | grep -E '^(HTTP|Location)'
}

main() {
  trap 'subir_web nao' EXIT
  echo "Preparando HTTPS com redirecionamento 80 -> 443..."
  preparar
  echo "Capturando a sessão HTTPS no firewall..."
  capturar_sessao
  analisar_handshake      | tee evidencias/m2_tls_handshake.txt
  procurar_texto_claro    | tee evidencias/m2_busca_texto_claro.txt
  validar_certificado     | tee evidencias/m2_validacao_certificado.txt
  inspecionar_certificado | tee evidencias/m2_openssl_s_client.txt
  titulo "Redirecionamento 80 -> 443"
  testar_redirecionamento | tee evidencias/m2_redirecionamento.txt
  printf '\nCaptura: capturas/%s\n' "$PCAP"
}

main
