# Módulo 2 — Criptografia, certificados e comunicação segura

**Responsável:** Pessoa B — Gabriel de Sousa (211056000)

## Objetivo (roteiro)

Configurar HTTPS com TLS no servidor, com certificado digital gerado para o laboratório. Analisar o estabelecimento da conexão TLS, o certificado apresentado e as diferenças entre HTTP e HTTPS.

## Evidência exigida

Conteúdo da aplicação deixa de ser legível na captura; validação do certificado.

## O que foi feito

- `gerar_certificados.sh` cria a CA do laboratório e o certificado do servidor
  (RSA 2048, SAN `web` e `10.20.0.10`), em `certs/`. Nada disso é versionado,
  e o contêiner `web` recebe só `certs/servidor/`, sem a chave da CA.
- `infra/web/nginx/tls.conf` serve a mesma aplicação em 443, com TLS 1.2/1.3 e
  cifras ECDHE com AEAD. Sem certificado, o `web` sobe só com HTTP.
- O redirecionamento 80 → 443 é o cenário protegido, ativado por
  `REDIRECIONAR_HTTPS=sim`. O padrão continua `nao`, para o Módulo 1 poder
  demonstrar o HTTP em texto claro.

## Como reproduzir

```bash
bash modulo2_tls/gerar_certificados.sh   # uma vez por máquina
docker compose up -d --build
bash modulo2_tls/demo.sh

# manter o cenário protegido no ar (80 redireciona para 443)
REDIRECIONAR_HTTPS=sim docker compose up -d web
```

Se os certificados forem gerados de novo: `docker compose restart web`.

## Resultados

| Evidência | Arquivo |
|---|---|
| Captura da sessão (abrir no Wireshark, filtro `tls`) | `../capturas/m2_https_login.pcap` |
| ClientHello, ServerHello e Application Data | `../evidencias/m2_tls_handshake.txt` |
| Busca pelos dados expostos no Módulo 1 | `../evidencias/m2_busca_texto_claro.txt` |
| Validação do certificado com `curl` | `../evidencias/m2_validacao_certificado.txt` |
| Cadeia e certificado (`openssl s_client`) | `../evidencias/m2_openssl_s_client.txt` |
| Redirecionamento | `../evidencias/m2_redirecionamento.txt` |

### HTTP × HTTPS

| Aspecto | HTTP (Módulo 1) | HTTPS (Módulo 2) |
|---|---|---|
| Usuário e senha | legíveis | cifrados |
| Cookie de sessão | legível | cifrado |
| Caminho, cabeçalhos e páginas | legíveis | cifrados |
| Nome do servidor (SNI) | legível | legível |
| IPs, portas, tamanhos e horários | visíveis | visíveis |
| Autenticação do servidor | não há | certificado assinado pela CA |
| Integridade | não há | AEAD em cada registro |

No TLS 1.3 o certificado também trafega cifrado, por isso ele é inspecionado
com `openssl s_client` e não na captura.

### Limitações

- A CA é própria do laboratório: só confia nela quem recebe `ca.crt`.
- Não há revogação (CRL/OCSP) nem HSTS. No redirecionamento, a primeira
  requisição ainda sai em HTTP: um `POST` enviado para a porta 80 já expõe os
  dados antes da resposta 301.
