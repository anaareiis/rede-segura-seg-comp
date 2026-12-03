# Ambiente de Rede com Políticas de Segurança

Trabalho de Implementação 3 da disciplina CIC0201 - Segurança Computacional,
ministrada pela Profa. Priscila Solis na Universidade de Brasília.
Entrega: **03/12/2026, até 23:55h (Moodle)**. Apresentações por sorteio:
03/12 e 05/12.

Pequena rede corporativa virtual em Docker Compose, com cliente interno,
servidor web (Nginx, HTTP e HTTPS), firewall/gateway (nftables) e
monitoramento (tcpdump/Wireshark). O ambiente compara cenários protegidos e
não protegidos nas camadas de aplicação, transporte e rede.

## Equipe e divisão do trabalho

- **Pessoa A - Ana Luísa Reis Nascente (211045688):** topologia e `docker-compose.yml` (infraestrutura
  comum) e Módulo 1 — serviço HTTP sem criptografia, captura e análise do
  tráfego em texto claro.
- **Pessoa B - Gabriel de Sousa (211056000):** Módulo 2 — CA de laboratório, certificado do
  servidor, HTTPS com TLS no Nginx, análise do handshake e validação do
  certificado.
- **Pessoa C - Marina Pimentel Moreno (222014071):** Módulo 3 — autenticação de usuários na área
  protegida e verificação de integridade com HMAC (mensagem íntegra ×
  adulterada).
- **Pessoa D - Pedro de Paula Campos (231036050):** Módulo 4 — política de segurança, regras
  nftables, logs de bloqueio e testes de conexões permitidas e bloqueadas.

Relatório e slides: cada pessoa escreveu a parte do seu módulo; as partes
gerais e a integração foram fechadas nos ajustes finais. Revisão final e
ensaio: todo o grupo.

Integrantes: Ana Luísa Reis Nascente (211045688), Gabriel de Sousa
(211056000), Marina Pimentel Moreno (222014071) e Pedro de Paula Campos
(231036050).

O plano detalhado, com o contrato da topologia (nomes, IPs e portas) e os
critérios de aceite de cada módulo, está em
[docs/planejamento/PLANO.md](docs/planejamento/PLANO.md).

## Entregáveis

| Produto | Onde está | Status |
|---|---|---|
| 1. Ambiente implementado | `docker-compose.yml`, `infra/`, `moduloN_*/` | pronto (4 módulos) |
| Evidências (capturas, logs, saídas) | `capturas/`, `evidencias/` | pronto |
| 2. Relatório técnico (IEEE, até 10 páginas) | `relatorio/relatorio.pdf` | pronto |
| 3. Apresentação (15 min + 5 de perguntas, ≥ 3 experimentos) | `slide/apresentacao/apresentacao.pdf` e `slide/roteiro_apresentacao.md` | pronto |

## Estrutura do projeto

```text
rede-segura-seg-comp/
|-- infra/                 # Dockerfiles, topologia e scripts de subida
|-- modulo1_http/          # HTTP sem TLS, captura e análise
|-- modulo2_tls/           # CA, certificado, HTTPS e análise do TLS
|-- modulo3_autenticacao/  # autenticação e HMAC
|-- modulo4_firewall/      # política, nftables, logs e testes
|-- capturas/              # .pcap usados como evidência
|-- evidencias/            # saídas de terminal, logs e prints
|-- docs/planejamento/     # plano, contrato da topologia e critérios de aceite
|-- relatorio/             # relatório em LaTeX (IEEEtran)
|-- slide/                 # apresentação (Beamer) e conteúdo por módulo
`-- README.md
```

Cada módulo tem um `README.md` próprio com o objetivo, a evidência exigida
pelo roteiro, os comandos de reprodução e os resultados.

## Execução

Requisitos: Linux com Docker e o plugin Compose (v2), OpenSSL e Bash.
No Docker Desktop (Windows/macOS) o tráfego entre as duas redes internas
pode não passar pelo firewall; veja a nota em `modulo4_firewall/README.md`.

```bash
bash modulo2_tls/gerar_certificados.sh  # CA do laboratório e certificado do web
docker compose up -d --build            # sobe cliente, admin, externo, firewall e web
bash modulo1_http/demo.sh               # Módulo 1: captura do HTTP em texto claro
bash modulo2_tls/demo.sh                # Módulo 2: HTTPS e validação do certificado
bash modulo3_autenticacao/demo.sh       # Módulo 3: autenticação e HMAC
bash modulo4_firewall/demo.sh           # Módulo 4: conexões permitidas e bloqueadas
docker compose exec cliente bash        # shell no cliente para testes manuais
docker compose down                     # derruba o ambiente
```

O firewall sobe com as regras do Módulo 4 (`modulo4_firewall/regras.nft`).
Os Módulos 1 a 3 funcionam com elas ativas, porque usam só o tráfego que a
política permite (cliente → web nas portas 80 e 443).

Todas as evidências versionadas em `capturas/` e `evidencias/` foram geradas
nessa sequência, numa só execução do ambiente completo.

Topologia e onde cada módulo se encaixa: [infra/README.md](infra/README.md).

## Fluxo de trabalho com git

Uma branch por parte (`feat/infra-modulo1-http`, `feat/modulo2-tls`,
`feat/modulo3-autenticacao`, `feat/modulo4-firewall`), integradas à `main`
depois de testadas no ambiente, e uma branch `ajustes-finais` com a
integração dos quatro módulos, o relatório e os slides.
