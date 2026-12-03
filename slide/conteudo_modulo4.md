# Slides do Módulo 4 (Pessoa D — Pedro)

Tempo sugerido: ~3 min, incluindo a demonstração ao vivo.
Slides 10 e 11 de `slide/apresentacao/apresentacao.pdf`.

---

## Slide 1 — Política de segurança

- P1 bloqueio por padrão com log; P2 respostas de conexões aceitas passam.
- P3 só o `cliente` acessa a aplicação (80 e 443); P4 o `externo` não alcança nada.
- P5 banco (3306) nunca; SSH só do `admin` (10.10.0.50); P6 *ping* do `cliente` até 2/s.
- Tabela com as 9 regras da cadeia `forward` (policy `drop`).

**Fala:** "Primeiro escrevemos a política, depois as regras. Cada regra
aponta para o critério que justifica. O que não tem justificativa cai na
regra 9: descartado e registrado."

---

## Slide 2 — Experimento: conexões permitidas e bloqueadas

```bash
bash modulo4_firewall/demo.sh
```

Apontar na saída: os 10 testes com "Esperado" igual a "Obtido"; o `admin`
abre SSH mas não acessa o HTTPS (menor privilégio); os logs `[FW-DROP-*]`
com a origem de cada tentativa.

**Fala:** "Nos bloqueios o cliente só vê *timeout*: o firewall descarta sem
responder. Mas tudo fica registrado no log e nos contadores."

**Plano B:** `evidencias/m4_testes_conexoes.txt`, `evidencias/m4_logs_bloqueio.txt`
e `evidencias/m4_tabela_regras.txt`.
