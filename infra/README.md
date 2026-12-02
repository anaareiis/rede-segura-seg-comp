# Infraestrutura e topologia

**Responsável:** Pessoa A — Ana Luísa Reis Nascente (211045688)

Rede corporativa virtual em Docker Compose ([`../docker-compose.yml`](../docker-compose.yml)),
seguindo o contrato da seção 2 de [`docs/planejamento/PLANO.md`](../docs/planejamento/PLANO.md).

```text
   rede_clientes 10.10.0.0/24                 rede_servidores 10.20.0.0/24
 ┌─────────────────────┐   ┌──────────────────────────┐   ┌──────────────────────┐
 │ cliente  10.10.0.10 ├───┤ eth_clientes 10.10.0.254 │   │ web  10.20.0.10      │
 │ externo  10.10.0.66 ├───┤ firewall (nftables,      ├───┤ :80   Nginx HTTP     │
 └─────────────────────┘   │ tcpdump)                 │   │ :22   SSH (dropbear) │
                           │ eth_servid   10.20.0.254 │   │ :3306 banco simulado │
                           └──────────────────────────┘   └──────────────────────┘
```

- As duas redes são `internal`: sem internet e sem acesso ao host.
- `cliente`, `externo` e `web` usam o firewall como rota padrão
  (`rota_padrao.sh`). Todo tráfego entre as redes passa por ele, e por isso
  a captura é feita lá.
- `cliente` e `externo` resolvem `web` por `/etc/hosts` (`extra_hosts`).

## Como subir

```bash
docker compose up -d --build     # sobe tudo do zero
docker compose ps                # 4 contêineres "Up"
docker compose exec cliente traceroute -n web   # 10.10.0.254 -> 10.20.0.10
docker compose down              # derruba
```

## Onde cada parte encaixa

| Parte | O que mexer | Observação |
|---|---|---|
| Módulo 2 (TLS) | `infra/web/nginx.conf` (novo `server` em 443) e expor a porta 443; certificados montados como volume | a mesma requisição do `modulo1_http/demo.sh` serve de comparação |
| Módulo 3 (autenticação/HMAC) | `infra/web/nginx.conf` (`location /restrito`) e arquivos em `modulo3_autenticacao/` | o `access.log` está em `/var/log/nginx/` no contêiner `web` |
| Módulo 4 (firewall) | criar `modulo4_firewall/regras.nft` | `infra/firewall/iniciar.sh` carrega esse arquivo automaticamente no lugar das regras base; para recarregar: `docker compose restart firewall`. Interfaces: `eth_clientes` e `eth_servid` |

O site e o `nginx.conf` são copiados para a imagem do `web`: depois de
editá-los, rode `docker compose up -d --build web`.

As regras base (`infra/firewall/regras_base.nft`) não filtram nada: o
firewall só roteia. A filtragem de verdade é do Módulo 4.

## Contêineres

| Serviço | Imagem | Ferramentas |
|---|---|---|
| `cliente`, `externo` | `alpine:3.20` | curl, openssl, nc, nmap, tcpdump, python3 |
| `firewall` | `alpine:3.20` | nftables, tcpdump, tshark, conntrack |
| `web` | `nginx:1.27-alpine` | Nginx, dropbear (SSH), socat (porta 3306) |
