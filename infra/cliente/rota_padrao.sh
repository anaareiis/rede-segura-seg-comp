#!/bin/sh
# Faz todo o tráfego do contêiner sair pelo firewall ($GATEWAY) e depois
# executa o comando principal do contêiner.
set -e
ip route replace default via "$GATEWAY"
exec "$@"
