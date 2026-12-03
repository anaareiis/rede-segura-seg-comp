# Slides do Módulo 3 — Marina

Conteúdo para inserir na apresentação do grupo após o Módulo 2.
Tempo sugerido: 3 minutos, incluindo a demonstração.

---

## Slide 1 — Acesso à área restrita

`https://web/restrito` usa HTTP Basic. O Nginx verifica a senha com bcrypt.

| Tentativa em HTTPS | Resposta do Nginx |
|---|---|
| Senha correta | `200` · página entregue |
| Senha incorreta | `401` · acesso recusado |
| Sem credencial | `401` · autenticação exigida |

*Resultados do teste pela rede: `cliente` (10.10.0.10) → firewall → `web`.*

**Fala sugerida**

“No módulo anterior, o cliente usou o certificado para verificar a identidade
do servidor. Aqui, o servidor também verifica a credencial do usuário. A
requisição é para a mesma página nos três casos. O que muda é a credencial.”

---

## Slide 2 — HMAC detecta a alteração de um byte

Emissor e receptor compartilham a chave secreta usada para calcular a tag.

| Mensagem verificada | Valor recebido para conferência | Resultado |
|---|---|---|
| `pedido=42;valor=100` | Tag HMAC original | Aceita |
| `pedido=42;valor=900` | Mesma tag HMAC | Rejeitada |
| `pedido=42;valor=900` | SHA-256 recalculado sem chave | Aceita |

**Fala sugerida**

“O receptor recalcula a tag usando a mensagem que recebeu e a chave
compartilhada. Ao trocar `100` por `900`, mudamos um byte e a tag original
deixa de conferir. No exemplo com SHA-256 simples, qualquer pessoa consegue
alterar a mensagem e substituir o hash pelo novo valor.”

---

## Slide 3 — Demonstração de autenticação e integridade

```bash
bash modulo3_autenticacao/demo.sh
```

- Mostre `200`, `401`, `401` e aponte os mesmos códigos no log do Nginx.
- Mostre a mensagem original aceita e a adulterada rejeitada com a mesma tag.

**Notas para a demonstração**

- Rode o comando na raiz do repositório, numa máquina Linux. No log do
  Nginx, mostre `10.10.0.10` como origem: a requisição saiu do `cliente` e
  passou pelo firewall.
- Plano B no Docker Desktop (Windows), onde o tráfego entre as redes
  internas não passa: `bash modulo3_autenticacao/demo.sh --local` faz as
  mesmas requisições de dentro do `web` (origem `127.0.0.1`). No PowerShell:
  `& "C:\Program Files\Git\bin\bash.exe" ./modulo3_autenticacao/demo.sh --local`.
- Se a demo ao vivo falhar, abra as evidências de
  [autenticação](../evidencias/m3_autenticacao.txt),
  [acesso ao Nginx](../evidencias/m3_access_log.txt) e
  [HMAC](../evidencias/m3_hmac.txt).

**Transição para o Módulo 4**

“Até aqui, o Nginx decidiu quais usuários podiam abrir a página. Agora vamos
ver como o firewall decide quais máquinas podem chegar ao servidor.”
