# Plano do Trabalho 3: rede corporativa virtual com políticas de segurança

## 1. O que o roteiro exige

| Exigência | Módulo / responsável |
|---|---|
| Topologia virtualizada (cliente, servidor, firewall, monitoramento), reproduzível | Infra — Pessoa A |
| M1: HTTP sem criptografia + captura mostrando dados em texto claro | Pessoa A |
| M2: HTTPS/TLS com certificado de laboratório + captura ilegível + validação do certificado | Pessoa B |
| M3: autenticação (acesso autorizado × não autorizado) + HMAC (íntegra × alterada) | Pessoa C |
| M4: firewall com regras justificadas por política + logs de bloqueio + serviços indisponíveis | Pessoa D |
| Relatório até 10 páginas (arquitetura, mecanismos, experimentos, evidências, resultados, dificuldades, conclusões) | a definir |
| Apresentação até 15 min com pelo menos três experimentos ao vivo | a definir |

## 2. Contrato da topologia (definido antes do código)

Todos desenvolvem em paralelo contra estes nomes, IPs e portas. Mudanças só
com aviso no grupo, porque quebram as regras de firewall e os scripts de teste.

```text
   rede_clientes 10.10.0.0/24            rede_servidores 10.20.0.0/24
 ┌──────────────┐                      ┌──────────────────────────┐
 │ cliente      │      ┌──────────┐    │ web (Nginx)              │
 │ 10.10.0.10   ├──────┤ firewall ├────┤ 10.20.0.10               │
 ├──────────────┤      │ .0.254   │    │ :80 HTTP  :443 HTTPS     │
 │ externo      │      │ nftables │    │ :22 SSH (só admin)       │
 │ 10.10.0.66   ├──────┤ tcpdump  │    │ :3306 serviço interno    │
 └──────────────┘      └──────────┘    └──────────────────────────┘
   (cliente não autorizado,              (serviço que deve ficar
    usado nos testes de bloqueio)         indisponível para clientes)
```

| Contêiner | IP(s) | Papel |
|---|---|---|
| `cliente` | 10.10.0.10 | curl, openssl s_client, testes |
| `externo` | 10.10.0.66 | origem não autorizada para os testes do M4 |
| `firewall` | 10.10.0.254 / 10.20.0.254 | roteador entre as redes, nftables, tcpdump |
| `web` | 10.20.0.10 | Nginx (80/443), área protegida, endpoint HMAC |

As rotas padrão de `cliente`/`externo` e de `web` apontam para o `firewall`,
de modo que todo o tráfego passa por ele e pode ser capturado em um só
ponto. Capturas salvas em `capturas/` com o nome `mN_<descricao>.pcap`.

## 3. Partes e critérios de aceite

> Pessoa A: Ana. Pessoa B: Gabriel. Pessoa C: Marina. Pessoa D: Pedro.

### Pessoa A (Ana) — infraestrutura e Módulo 1 (HTTP inseguro)

- `docker-compose.yml` com as duas redes e os quatro contêineres acima;
  imagens em `infra/`; `docker compose up` sobe tudo do zero.
- Nginx servindo uma página simples e um formulário de login em HTTP.
- Captura no firewall de uma requisição com credenciais/dados de formulário.
- **Aceite:** no Wireshark aparecem cabeçalhos (`Host`, `User-Agent`,
  `Cookie`/`Authorization`) e o corpo do POST em texto claro. Print e `.pcap`
  em `evidencias/` e `capturas/`.
- **Entrega cedo (prioridade):** o compose precisa estar na `main` primeiro,
  porque os outros módulos dependem dele. Até lá, cada um testa localmente.

### Pessoa B (Gabriel) — Módulo 2 (TLS e certificados)

- CA de laboratório com OpenSSL e certificado do servidor assinado por ela
  (SAN `web` e `10.20.0.10`); script em `modulo2_tls/gerar_certificados.sh`.
- Nginx com TLS 1.2/1.3, cifras modernas e redirecionamento 80 → 443.
- **Aceite:** a mesma requisição do M1 capturada em HTTPS mostra só o
  handshake (ClientHello/ServerHello, SNI, versão, cipher suite) e Application
  Data ilegível; `curl --cacert ca.crt` valida, `curl` sem a CA falha;
  `openssl s_client` mostra a cadeia e o certificado. Comparação HTTP × HTTPS
  em tabela.

### Pessoa C (Marina) — Módulo 3 (autenticação e integridade)

- Área protegida `/restrito` no Nginx (HTTP Basic com `htpasswd` bcrypt, só
  sobre HTTPS) ou pequena aplicação atrás do Nginx, se for mais clara.
- Script de HMAC-SHA256 (Python `hmac` ou `openssl dgst -hmac`) com chave
  compartilhada: gera a tag, verifica, altera um byte e verifica de novo.
  Comparar com hash simples (SHA-256 sem chave), que um atacante recalcula.
- **Aceite:** registros de acesso com credencial correta (200), errada (401)
  e sem credencial (401), com o `access.log`; saída do HMAC antes e depois da
  alteração.

### Pessoa D (Pedro) — Módulo 4 (firewall, controle de acesso e monitoramento)

- Política hipotética escrita primeiro (ex.: clientes só acessam 443 do web;
  80 só redireciona; SSH só a partir do IP de administração; banco 3306 nunca
  acessível da rede de clientes; `externo` bloqueado; ICMP limitado).
- `modulo4_firewall/regras.nft` com política padrão `drop`, regras com
  `log prefix` e contadores; script que aplica as regras.
- Script de testes que tenta cada conexão (permitida e bloqueada) a partir de
  `cliente` e `externo` e imprime PASSOU/BLOQUEADO.
- **Aceite:** tabela de regras (regra → critério da política), logs de
  bloqueio do kernel/nftables, captura mostrando SYN sem resposta e serviços
  não autorizados indisponíveis.

## 4. Apresentação (15 min) — experimentos ao vivo

1. HTTP × HTTPS: mesma requisição capturada, texto claro × ilegível (M1+M2).
2. Login autorizado × não autorizado e HMAC detectando alteração (M3).
3. Conexão permitida × bloqueada com o log aparecendo em tempo real (M4).

Cada responsável escreve 2–3 slides do seu módulo e o comando exato da demo;
Os responsáveis pelos slides (a definir) montam a apresentação e o roteiro. Gravar um vídeo/print de
reserva de cada experimento caso o ambiente falhe na hora.

## 5. Relatório (IEEE, até 10 páginas)

Os responsáveis pelo relatório (a definir) montam o esqueleto e escrevem introdução, arquitetura, resultados
e conclusão; cada responsável entrega para o relatório a subseção do seu
módulo (mecanismo, experimento, evidência, dificuldades) em até meia página
mais figuras. Formato conforme `formatorelatorios.pdf`.

## 6. Cronograma (entrega 03/12, 23:55h)

| Quando | O quê |
|---|---|
| 02/12 | Contrato da topologia fechado; Pessoa A sobe o compose; módulos começam em paralelo |
| 03/12 manhã | Módulos integrados na `main`; capturas e evidências geradas no ambiente final |
| 03/12 tarde | Relatório e slides fechados; ensaio da demonstração |
| 03/12 23:55h | Entrega no Moodle (zip do repositório + relatório + slides) |
