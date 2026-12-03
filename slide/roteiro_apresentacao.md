# Roteiro da apresentação (15 min + 5 de perguntas)

Slides: `slide/apresentacao/apresentacao.pdf` (14 slides).
O roteiro pede pelo menos três experimentos; a apresentação tem quatro.

## Antes de começar (5 min antes, numa máquina Linux)

```bash
bash modulo2_tls/gerar_certificados.sh
docker compose up -d --build
docker compose ps        # 5 contêineres "Up"
```

Deixar um terminal aberto na raiz do repositório e as evidências
(`evidencias/`) abertas numa aba, como plano B.

## Sequência

| Tempo | Slides | Quem | Conteúdo | Demonstração |
|---|---|---|---|---|
| 0:00–2:00 | 1–3 | Ana | objetivo e arquitetura | `docker compose ps` |
| 2:00–5:00 | 4–5 | Ana | Módulo 1: HTTP em texto claro | `bash modulo1_http/demo.sh` |
| 5:00–8:00 | 6–7 | Gabriel | Módulo 2: TLS e certificados | `bash modulo2_tls/demo.sh` |
| 8:00–11:00 | 8–9 | Marina | Módulo 3: autenticação e HMAC | `bash modulo3_autenticacao/demo.sh` |
| 11:00–14:00 | 10–11 | Pedro | Módulo 4: firewall | `bash modulo4_firewall/demo.sh` |
| 14:00–15:00 | 12–14 | todos | resultados, limitações e conclusão | — |

As falas de cada módulo estão em `slide/conteudo_moduloN.md`.

## Se o ambiente falhar

Mostrar os arquivos de `evidencias/` do módulo: foram gerados numa execução
completa do ambiente, com a política do firewall ativa.
