# Infraestrutura e topologia

**Responsável:** Pessoa A — Ana Luísa Reis Nascente (211045688)

Rede corporativa virtual em Docker Compose ([`../docker-compose.yml`](../docker-compose.yml)),
seguindo o contrato da seção 2 de [`docs/planejamento/PLANO.md`](../docs/planejamento/PLANO.md).

```text
   rede_clientes 10.10.0.0/24                 rede_servidores 10.20.0.0/24
 ┌─────────────────────┐   ┌──────────────────────────┐   ┌──────────────────────┐
 │ cliente  10.10.0.10 ├───┤ eth_clientes 10.10.0.254 │   │ web  10.20.0.10      │
 │ admin    10.10.0.50 │   │                          │   │                      │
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
docker compose exec cliente ip route            # default via 10.10.0.254
docker compose down              # derruba
```

## Onde cada parte encaixa

| Parte | O que mexer | Observação |
|---|---|---|
| Módulo 2 (TLS) | `infra/web/nginx/tls.conf` (443); certificados montados de `modulo2_tls/certs/servidor` | `REDIRECIONAR_HTTPS=sim` faz a porta 80 redirecionar |
| Módulo 3 (autenticação/HMAC) | `infra/web/nginx/tls.conf` (`location /restrito`, só em HTTPS) e arquivos em `modulo3_autenticacao/` | o `access.log` está em `/var/log/nginx/` no contêiner `web` |
| Módulo 4 (firewall) | criar `modulo4_firewall/regras.nft` | `infra/firewall/iniciar.sh` carrega esse arquivo automaticamente no lugar das regras base; para recarregar: `docker compose restart firewall`. Interfaces: `eth_clientes` e `eth_servid` |

O site e o `nginx.conf` são copiados para a imagem do `web`: depois de
editá-los, rode `docker compose up -d --build web`.

O `admin` (10.10.0.50) é a estação de administração: pela política do
Módulo 4, é a única que pode abrir SSH no servidor.

As regras base (`infra/firewall/regras_base.nft`) não filtram nada: o
firewall só roteia. A filtragem de verdade é do Módulo 4.

## Contêineres

| Serviço | Imagem | Ferramentas |
|---|---|---|
| `cliente`, `admin`, `externo` | `alpine:3.20` | curl, openssl, nc, nmap, tcpdump, python3 |
| `firewall` | `alpine:3.20` | nftables, tcpdump, tshark, conntrack |
| `web` | `nginx:1.27-alpine` | Nginx, dropbear (SSH), socat (porta 3306) |
