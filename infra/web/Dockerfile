FROM nginx:1.27-alpine
# dropbear: SSH real (porta 22), socat: serviço interno simulado (porta 3306).
# Os dois existem para o Módulo 4 demonstrar serviços bloqueados.
RUN apk add --no-cache iproute2 dropbear socat
COPY rota_padrao.sh /usr/local/bin/rota_padrao.sh
COPY iniciar.sh /usr/local/bin/iniciar.sh
ENTRYPOINT ["/usr/local/bin/rota_padrao.sh"]
CMD ["/usr/local/bin/iniciar.sh"]
