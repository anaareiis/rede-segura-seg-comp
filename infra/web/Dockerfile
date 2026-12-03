FROM nginx:1.27-alpine
# dropbear: SSH real (porta 22), socat: serviço interno simulado (porta 3306).
# Os dois existem para o Módulo 4 demonstrar serviços bloqueados.
RUN apk add --no-cache iproute2 dropbear socat
# Conta pública de demonstração, exclusiva do laboratório.
RUN apk add --no-cache --virtual .m3-build apache2-utils \
    && mkdir -p /etc/nginx/restrito \
    && printf '%s\n' 'senha-demo-m3' | htpasswd -ciB -C 10 /etc/nginx/restrito/usuarios.htpasswd demonstracao \
    && chmod 644 /etc/nginx/restrito/usuarios.htpasswd \
    && apk del .m3-build
COPY rota_padrao.sh /usr/local/bin/rota_padrao.sh
COPY iniciar.sh /usr/local/bin/iniciar.sh
# Site e configuração ficam na imagem (e não em volume) para não
# quebrarem quando o git recria as pastas ao trocar de branch.
# Depois de editar: docker compose up -d --build web
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY nginx/ /etc/nginx/rede-segura/
COPY site/ /usr/share/nginx/html/
COPY restrito.html /etc/nginx/restrito/index.html
ENTRYPOINT ["/usr/local/bin/rota_padrao.sh"]
CMD ["/usr/local/bin/iniciar.sh"]
