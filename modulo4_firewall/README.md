# Módulo 4 — Firewall, controle de acesso e monitoramento

**Responsável:** Pessoa D — Pedro de Paula Campos (231036050)

## Objetivo (roteiro)

Configurar regras de firewall que permitem apenas as conexões necessárias à
aplicação, definidas a partir de critérios da aplicação e de uma política de
segurança hipotética. Testar conexões permitidas e bloqueadas, acompanhando
registros e tráfego.

## Evidência exigida

Tabela de regras, registros de bloqueio e demonstração de indisponibilidade
dos serviços não autorizados.

## O que foi feito

### Política de segurança adotada

A filtragem foi implementada na chain `forward` do `nftables` no contêiner
`firewall` (entre `eth_clientes` — `10.10.0.0/24` — e `eth_servid` —
`10.20.0.0/24`), seguindo os princípios de **bloqueio por padrão
(*default-deny*)** e **menor privilégio**:

- **P1 — Bloqueio padrão:** todo tráfego não explicitamente autorizado é
  descartado (`drop`) e registrado em log.
- **P2 — Controle de estado (*stateful*):** pacotes de retorno de conexões já
  estabelecidas (`established,related`) são aceitos; pacotes inválidos
  (`invalid`) são descartados com log.
- **P3 — Acesso à aplicação web:** apenas a estação corporativa autorizada
  (`cliente`, `10.10.0.10`) pode acessar o servidor `web` (`10.20.0.10`) nas
  portas TCP `443` (HTTPS) e `80` (HTTP, usada para redirecionamento).
- **P4 — Isolamento de origem não confiável:** o host `externo`
  (`10.10.0.66`) é bloqueado de acessar qualquer serviço da rede de
  servidores.
- **P5 — Proteção de serviços internos e administrativos:** o banco de dados
  simulado (TCP `3306`) não pode ser acessado da rede de clientes; o SSH (TCP
  `22`) é restrito a um IP administrativo dedicado (`10.10.0.50`, contêiner
  `admin`), ficando
  indisponível para `cliente` e `externo`.
- **P6 — Diagnóstico controlado:** apenas `cliente` pode enviar ICMP
  *echo-request* (`ping`) ao `web`, limitado a `2/second` para evitar abuso.

### Tabela de regras (`modulo4_firewall/regras.nft`)

| # | Interfaces | Origem | Destino | Proto / Porta | Ação | Critério |
|---|---|---|---|---|---|---|
| 1 | Qualquer | Qualquer | Qualquer | `ct state established,related` | `ACCEPT` | P2 |
| 2 | Qualquer | Qualquer | Qualquer | `ct state invalid` | `LOG + DROP` | P2 |
| 3 | `eth_clientes` → `eth_servid` | `10.10.0.66` (`externo`) | `10.20.0.0/24` | Qualquer | `LOG + DROP` | P4 |
| 4 | `eth_clientes` → `eth_servid` | `10.10.0.10` (`cliente`) | `10.20.0.10` (`web`) | TCP `80, 443` (`new`) | `ACCEPT` | P3 |
| 5 | `eth_clientes` → `eth_servid` | `10.10.0.50` (admin) | `10.20.0.10` (`web`) | TCP `22` (`new`) | `ACCEPT` | P5 |
| 6 | `eth_clientes` → `eth_servid` | `10.10.0.10` (`cliente`) | `10.20.0.10` (`web`) | ICMP `echo-request` (`2/s`) | `ACCEPT` | P6 |
| 7 | `eth_clientes` → `eth_servid` | `10.10.0.0/24` | `10.20.0.10` (`web`) | TCP `3306` | `LOG + DROP` | P5 |
| 8 | `eth_clientes` → `eth_servid` | `10.10.0.0/24` | `10.20.0.10` (`web`) | TCP `22` | `LOG + DROP` | P5 |
| 9 | Qualquer | Qualquer | Qualquer | Qualquer (*default*) | `LOG + DROP` | P1 |

- Todas as regras possuem `counter` para contabilizar pacotes e bytes aceitos
  ou descartados.
- Os registros de bloqueio usam **NFLOG** (`group 0`) com prefixos distintos
  (`[FW-DROP-EXTERNO]`, `[FW-DROP-SSH22]`, `[FW-DROP-DB3306]`,
  `[FW-DROP-INVALID]` e `[FW-DROP-DEFAULT]`), capturados diretamente dentro do
  contêiner `firewall` com `tshark -i nflog:0`, sem depender do `dmesg` do
  host.

## Como reproduzir

```bash
bash modulo2_tls/gerar_certificados.sh   # necessário para o web subir com HTTPS (443)
docker compose up -d --build
bash modulo4_firewall/demo.sh
```

> **Nota para Docker Desktop (Windows/WSL2):** em redes marcadas com
> `internal: true`, o filtro de bridge do daemon pode descartar pacotes entre
> sub-redes antes de chegarem ao contêiner `firewall`. Se o roteamento
> `cliente → web` falhar, desative o filtro no namespace do Docker Desktop
> antes de rodar `demo.sh`:
>
> ```bash
> docker run --rm --privileged --net=host alpine sysctl -w net.bridge.bridge-nf-call-iptables=0
> ```

Para desativar temporariamente a filtragem (ex.: ao rodar o Módulo 1):

```bash
docker compose exec firewall nft flush ruleset
```

## Resultados

### Evidências geradas

| Evidência | Arquivo |
|---|---|
| Captura de tráfego dos testes (abrir no Wireshark) | `../capturas/m4_firewall_testes.pcap` |
| Tabela de regras carregada com contadores (`nft -a list ruleset`) | `../evidencias/m4_tabela_regras.txt` |
| Matriz de testes (permitidos × bloqueados) | `../evidencias/m4_testes_conexoes.txt` |
| Registros de bloqueio do firewall via NFLOG (`[FW-DROP-*]`) | `../evidencias/m4_logs_bloqueio.txt` |
| Pacotes `SYN` sem resposta extraídos com `tshark` | `../evidencias/m4_tshark_syn_bloqueados.txt` |

### Resumo dos testes

| Teste | Origem → Destino | Esperado | Obtido |
|---|---|---|---|
| HTTPS | `cliente` → `web:443` | PASSOU | PASSOU |
| HTTP | `cliente` → `web:80` | PASSOU | PASSOU |
| Diagnóstico ICMP | `cliente` → `web` (`ping`) | PASSOU | PASSOU |
| SSH administrativo | `admin` → `web:22` | PASSOU | PASSOU |
| SSH | `cliente` → `web:22` | BLOQUEADO | BLOQUEADO |
| Banco simulado | `cliente` → `web:3306` | BLOQUEADO | BLOQUEADO |
| HTTPS pela estação de administração | `admin` → `web:443` | BLOQUEADO | BLOQUEADO |
| HTTPS não autorizado | `externo` → `web:443` | BLOQUEADO | BLOQUEADO |
| HTTP não autorizado | `externo` → `web:80` | BLOQUEADO | BLOQUEADO |
| Banco não autorizado | `externo` → `web:3306` | BLOQUEADO | BLOQUEADO |

Nos testes bloqueados, o cliente sofre *timeout* (sem resposta `SYN-ACK`), o
`tshark` na interface `nflog:0` registra cada tentativa com o prefixo da regra
acionada e os contadores do `nftables` confirmam o descarte dos pacotes.

### Limitações

- O `nftables` atua nas camadas de rede e transporte (L3/L4): não inspeciona o
  conteúdo das requisições HTTP/HTTPS nem substitui criptografia (Módulo 2) ou
  autenticação na aplicação (Módulo 3).
- Regras baseadas apenas em endereço IP podem ser contornadas por *IP spoofing*
  dentro da mesma rede local caso não existam controles adicionais na camada
  de enlace ou autenticação mútua.
- Por utilizar `DROP` em vez de `REJECT`, clientes bloqueados aguardam até o
  *timeout*, o que dificulta varreduras, mas pode atrasar o diagnóstico de
  falhas legítimas se não houver monitoramento dos logs.