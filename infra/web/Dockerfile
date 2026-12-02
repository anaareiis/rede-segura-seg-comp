FROM nginx:1.27-alpine
# dropbear: SSH real (porta 22), socat: serviço interno simulado (porta 3306).
# Os dois existem para o Módulo 4 demonstrar serviços bloqueados.
RUN apk add --no-cache iproute2 dropbear socat
COPY rota_padrao.sh /usr/local/bin/rota_padrao.sh
COPY iniciar.sh /usr/local/bin/iniciar.sh
# Site e configuração ficam na imagem (e não em volume) para não
# quebrarem quando o git recria as pastas ao trocar de branch.
# Depois de editar: docker compose up -d --build web
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY nginx/ /etc/nginx/rede-segura/
COPY site/ /usr/share/nginx/html/
ENTRYPOINT ["/usr/local/bin/rota_padrao.sh"]
CMD ["/usr/local/bin/iniciar.sh"]
