# Slides do Módulo 1 (Pessoa A — Ana)

Conteúdo para os responsáveis pelos slides encaixarem na apresentação.
Tempo sugerido: ~3 min, incluindo a demonstração ao vivo.

---

## Slide 1 — Arquitetura do ambiente

- Figura da topologia (mesma do relatório, Fig. 1).
- Duas redes Docker isoladas: clientes (10.10.0.0/24) e servidores (10.20.0.0/24).
- Firewall no meio é o gateway de todos: filtra (nftables) e monitora (tcpdump/tshark).
- `docker compose up -d --build` reconstrói tudo do zero.

**Fala:** "Todo o tráfego entre o cliente e o servidor passa obrigatoriamente
pelo firewall. É lá que capturamos e é lá que o Módulo 4 vai filtrar."

---

## Slide 2 — Experimento 1: login por HTTP

- Intranet com formulário de login em HTTP puro (porta 80).
- Cliente faz: página inicial → `POST /login` → novo acesso com cookie.
- Captura no firewall, que não tem nenhuma chave.

**Demonstração ao vivo:**

```bash
bash modulo1_http/demo.sh
```

Apontar na saída a linha `usuario,senha  ana.silva,S3nh@Secreta!` e o
`Set-Cookie: sessao=...`.

---

## Slide 3 — O que um observador da rede vê

| Informação | Risco |
|---|---|
| Usuário e senha | roubo de credenciais |
| Cookie de sessão | sequestro de sessão sem a senha |
| Conteúdo das páginas | vazamento de dados |
| `Host`, `User-Agent`, recurso | perfil do usuário |
| `Server: nginx/1.27.5` | busca de falhas conhecidas |

**Fala:** "A senha só passa por codificação de URL, que qualquer um desfaz.
E o HTTP também não garante integridade nem autentica o servidor: quem está
no meio pode alterar a resposta. É isso que o Módulo 2 resolve."

**Plano B:** se o ambiente falhar, mostrar `evidencias/m1_tshark_follow_login.txt`.
