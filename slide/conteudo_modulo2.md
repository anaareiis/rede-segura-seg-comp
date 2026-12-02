# Slides do Módulo 2 (Pessoa B — Gabriel)

Tempo sugerido: ~3 min, incluindo a demonstração ao vivo.

---

## Slide 1 — CA de laboratório e HTTPS

- CA própria assina o certificado do servidor (SAN `web`, `10.20.0.10`).
- Nginx: TLS 1.2/1.3, cifras ECDHE com AEAD, 80 redireciona para 443.
- A chave da CA nunca vai para o servidor.

**Fala:** "O cliente só aceita o servidor porque confia na CA que assinou o
certificado dele."

---

## Slide 2 — Experimento: o mesmo login, agora em HTTPS

```bash
bash modulo2_tls/demo.sh
```

Apontar na saída: ClientHello com SNI `web`, `Application Data`, zero
ocorrências de usuário, senha e cookie, e o erro `curl: (60)` sem a CA.

**Plano B:** mostrar os arquivos `evidencias/m2_*.txt`.

---

## Slide 3 — HTTP × HTTPS

| | HTTP | HTTPS |
|---|---|---|
| Credenciais, cookie, páginas | legíveis | cifrados |
| SNI, IPs, tamanhos | visíveis | visíveis |
| Autenticação do servidor | não | sim |
| Integridade | não | sim |

**Fala:** "O TLS protege o conteúdo, mas não esconde com quem o cliente fala."
