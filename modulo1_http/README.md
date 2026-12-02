# Módulo 1 — Comunicação insegura e análise de vulnerabilidades

**Responsável:** Pessoa A — Ana Luísa Reis Nascente (211045688)

## Objetivo (roteiro)

Implementar um serviço HTTP sem criptografia e capturar o tráfego entre cliente e servidor. Identificar informações observáveis nos pacotes: cabeçalhos, conteúdo das requisições e dados transmitidos em texto claro.

## Evidência exigida

Captura de pacotes demonstrando a exposição de informações no tráfego HTTP.

## O que foi feito

- O Nginx do contêiner `web` serve a intranet em HTTP (porta 80), com um
  formulário de login. O `POST /login` responde 200 e define o cookie
  `sessao` (configuração em `infra/web/nginx.conf`).
- O `tcpdump` e o `tshark` rodam no `firewall`, na interface `eth_clientes`. Como ele é o
  gateway, enxerga todo o tráfego entre cliente e servidor, como um
  observador num ponto intermediário da rede.

## Como reproduzir

```bash
docker compose up -d --build
bash modulo1_http/demo.sh
```

O script captura uma sessão com três requisições (página inicial, login e
novo acesso com o cookie de sessão) e extrai da captura o que está legível.

- `capturas/m1_http_login.pcap`: abrir no Wireshark, filtrar por `http` e, no
  `POST /login`, usar *Follow > HTTP Stream*.
- `evidencias/m1_http_texto_claro.txt`: trechos legíveis extraídos com
  `tcpdump -A`.
- `evidencias/m1_tshark_follow_login.txt`: a mesma captura dissecada pelo
  tshark (Wireshark em linha de comando): lista de pacotes HTTP, campos do
  formulário já decodificados (`usuario,senha → ana.silva,S3nh@Secreta!`) e
  o *Follow HTTP Stream* do login. Não precisa ter o Wireshark instalado.

## Resultados

Tudo o que aparece abaixo foi lido direto dos pacotes, sem chave nenhuma:

| Informação exposta | Onde aparece | Risco |
|---|---|---|
| Usuário e senha (`usuario=ana.silva&senha=S3nh%40Secreta%21`) | corpo do `POST /login` | roubo de credenciais; o URL-encoding não protege nada |
| Cookie de sessão (`sessao=a1b2c3d4e5f6`) | `Set-Cookie` da resposta e `Cookie` da requisição seguinte | sequestro de sessão sem precisar da senha |
| Conteúdo das páginas | corpo das respostas | vazamento de dados da aplicação |
| Recurso acessado, `Host`, `User-Agent` | linha de requisição e cabeçalhos | perfil do usuário e do cliente |
| Versão do servidor (`Server: nginx/1.27.5`) | cabeçalho da resposta | facilita a busca de vulnerabilidades conhecidas |

Além de ler, um atacante na mesma posição pode **alterar** o tráfego, porque
o HTTP não tem verificação de integridade nem autenticação do servidor. O
Módulo 2 refaz exatamente a mesma sessão em HTTPS para comparação.

Texto do relatório: seções II e III-A de `relatorio/relatorio.tex`.
Conteúdo dos slides: `slide/conteudo_modulo1.md`.
