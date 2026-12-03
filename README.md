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

Relatório: _a definir_. Slides e roteiro da demonstração: _a definir_.
Revisão final e ensaio: todo o grupo.

Integrantes: Ana Luísa Reis Nascente (211045688), Gabriel de Sousa
(211056000), Marina Pimentel Moreno (222014071) e Pedro de Paula Campos
(231036050).

O plano detalhado, com o contrato da topologia (nomes, IPs e portas) e os
critérios de aceite de cada módulo, está em
[docs/planejamento/PLANO.md](docs/planejamento/PLANO.md).

## Entregáveis

| Produto | Onde está | Status |
|---|---|---|
| 1. Ambiente implementado | `docker-compose.yml`, `infra/`, `moduloN_*/` | infra e Módulos 1 e 2 prontos |
| Evidências (capturas, logs, saídas) | `capturas/`, `evidencias/` | a fazer |
| 2. Relatório técnico (IEEE, até 10 páginas) | `relatorio/relatorio.pdf` | a fazer |
| 3. Apresentação (15 min + 5 de perguntas, ≥ 3 experimentos) | `slide/` | a fazer |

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
|-- slide/                 # apresentação
`-- README.md
```

Cada módulo tem um `README.md` próprio com o objetivo, a evidência exigida
pelo roteiro, os comandos de reprodução e os resultados.

## Execução

Requisitos: Docker com o plugin Compose (v2).

```bash
docker compose up -d --build          # sobe cliente, externo, firewall e web
bash modulo1_http/demo.sh             # Módulo 1: captura do HTTP em texto claro
bash modulo2_tls/demo.sh              # Módulo 2: HTTPS e validação do certificado
bash modulo3_autenticacao/demo.sh     # Módulo 3: autenticação e HMAC
docker compose exec cliente bash      # shell no cliente para testes manuais
docker compose down                   # derruba o ambiente
```

Topologia e onde cada módulo se encaixa: [infra/README.md](infra/README.md).

## Fluxo de trabalho com git

Uma branch por parte (`feat/infra-modulo1-http`, `feat/modulo2-tls`,
`feat/modulo3-autenticacao`, `feat/modulo4-firewall`), além de `relatorio`
e `slides`, cada uma integrada à `main` por pull request depois de testada
no ambiente.
