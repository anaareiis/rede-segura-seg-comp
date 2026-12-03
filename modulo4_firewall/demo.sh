#!/usr/bin/env bash
set -euo pipefail

mkdir -p capturas evidencias

echo "=== 1. Aplicando regras do Módulo 4 ==="
docker compose exec -T firewall nft -f /modulo4_firewall/regras.nft

echo "=== 2. Iniciando captura no firewall (eth_clientes) ==="
docker compose exec -d firewall tcpdump -i eth_clientes -w /capturas/m4_firewall_testes.pcap "host 10.20.0.10"
docker compose exec -d firewall sh -c 'tshark -l -i nflog:0 -T fields -E separator=" | " -e frame.time_relative -e nflog.prefix -e ip.src -e ip.dst -e tcp.dstport > /capturas/m4_nflog.txt 2>/dev/null'
sleep 1

testar() {
  local desc="$1"
  local esperado="$2" # PASSOU ou BLOQUEADO
  shift 2
  if "$@" >/dev/null 2>&1; then
    res="PASSOU"
  else
    res="BLOQUEADO"
  fi
  printf "%-50s | Esperado: %-9s | Obtido: %s\n" "$desc" "$esperado" "$res"
}

echo "=== 3. Executando bateria de testes ===" | tee evidencias/m4_testes_conexoes.txt
{
  # Permitidos
  testar "cliente -> web:443 (HTTPS)"        "PASSOU"    docker compose exec -T cliente curl -sk --max-time 3 https://10.20.0.10
  testar "cliente -> web:80  (HTTP)"         "PASSOU"    docker compose exec -T cliente curl -s --max-time 3 http://10.20.0.10
  testar "cliente -> web     (ICMP ping)"    "PASSOU"    docker compose exec -T cliente ping -c 2 -W 2 10.20.0.10
  testar "admin   -> web:22  (SSH)"          "PASSOU"    docker compose exec -T admin nc -zv -w 2 10.20.0.10 22

  # Bloqueados
  testar "cliente -> web:22  (SSH)"          "BLOQUEADO" docker compose exec -T cliente nc -zv -w 2 10.20.0.10 22
  testar "cliente -> web:3306 (Banco)"       "BLOQUEADO" docker compose exec -T cliente nc -zv -w 2 10.20.0.10 3306
  testar "admin   -> web:443 (HTTPS)"        "BLOQUEADO" docker compose exec -T admin curl -sk --max-time 3 https://10.20.0.10
  testar "externo -> web:443 (HTTPS)"        "BLOQUEADO" docker compose exec -T externo curl -sk --max-time 3 https://10.20.0.10
  testar "externo -> web:80  (HTTP)"         "BLOQUEADO" docker compose exec -T externo curl -s --max-time 3 http://10.20.0.10
  testar "externo -> web:3306 (Banco)"       "BLOQUEADO" docker compose exec -T externo nc -zv -w 2 10.20.0.10 3306
} | tee -a evidencias/m4_testes_conexoes.txt

echo "=== 4. Encerrando captura e coletando evidências ==="
docker compose exec -T firewall pkill tcpdump || true
sleep 1

# Tabela de regras com contadores (pacotes aceitos e bloqueados)
docker compose exec -T firewall nft -a list ruleset > evidencias/m4_tabela_regras.txt

# Logs de bloqueio do kernel (no Linux/WSL2, dmesg no host ou no contêiner)
docker compose exec -T firewall pkill tshark || true
sleep 1
mv capturas/m4_nflog.txt evidencias/m4_logs_bloqueio.txt

# Resumo da captura mostrando SYN sem resposta (tshark)
docker compose exec -T firewall tshark -r /capturas/m4_firewall_testes.pcap \
  -Y "tcp.flags.syn == 1 && tcp.flags.ack == 0" > evidencias/m4_tshark_syn_bloqueados.txt

echo "Concluído! Evidências salvas em capturas/ e evidencias/."