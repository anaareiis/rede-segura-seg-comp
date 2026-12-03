# Módulo 3 — Autenticação e integridade

**Responsável:** Pessoa C — Marina Pimentel Moreno (222014071)

## Objetivo (roteiro)

Autenticação de usuários para a área protegida e hash/HMAC para verificar a integridade de mensagens. Testar acessos autorizados e não autorizados e a detecção de alteração em mensagem protegida por HMAC.

## Evidência exigida

Registros dos testes de autenticação e da verificação de integridade antes e depois de alterar uma mensagem.

## Autenticação em `/restrito`

O Nginx pede HTTP Basic na rota `https://web/restrito`. A imagem do servidor
gera o arquivo `htpasswd` com bcrypt para a conta de laboratório
`demonstracao` (senha pública `senha-demo-m3`). A página fica fora da pasta
pública. HTTP Basic codifica a credencial em Base64, por isso o cliente
envia a senha somente em HTTPS e valida o certificado com a CA do Módulo 2.

## Integridade com HMAC-SHA256

O script gera uma chave aleatória de 32 bytes para simular uma chave
compartilhada entre emissor e receptor. O emissor calcula a tag de
`pedido=42;valor=100`. O receptor recalcula a tag e compara com a recebida.
Quando `100` vira `900`, muda um byte e a tag original é rejeitada. Com
SHA-256 simples, qualquer pessoa pode recalcular o hash da mensagem
alterada e substituir o valor enviado. O HMAC também permite validar uma
mensagem fora da conexão TLS, desde que a chave permaneça secreta.

## Como reproduzir

Na raiz do repositório, em Bash com Docker Compose v2 e OpenSSL:

```bash
bash modulo3_autenticacao/demo.sh
```

O script prepara os certificados se necessário, sobe o ambiente e executa
os testes pelo contêiner `cliente`. Se o Docker Desktop impedir o tráfego
entre as duas redes internas, `bash modulo3_autenticacao/demo.sh --local`
executa as mesmas requisições dentro do contêiner `web`, com validação da
CA e dos códigos HTTP. Esse modo testa o Nginx por loopback e a saída
identifica a origem das requisições.

Para rodar apenas o HMAC, basta Python 3:

```bash
python modulo3_autenticacao/demo_hmac.py
```

## O que mostrar na apresentação

1. Mostre `200` com a senha correta e `401` com a senha errada ou ausente.
   Aponte as mesmas requisições no `access.log`, com o usuário e o código
   HTTP das tentativas. Em HTTP, a rota retorna `404` ou redireciona para
   HTTPS (`301`) quando o redirecionamento do Módulo 2 está ativo.
2. Mostre a mensagem original aceita e a mensagem adulterada rejeitada
   quando ambas são verificadas com a mesma tag.
3. Mostre a mensagem adulterada aceita quando o SHA-256 sem chave também é
   substituído. Explique que a verificação HMAC depende da chave secreta.

O script completo grava `evidencias/m3_autenticacao.txt`,
`evidencias/m3_access_log.txt` e `evidencias/m3_hmac.txt` com os resultados
da execução.
