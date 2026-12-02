FROM alpine:3.20
RUN apk add --no-cache bash curl openssl iproute2 iputils netcat-openbsd nmap tcpdump python3
COPY rota_padrao.sh /usr/local/bin/rota_padrao.sh
ENTRYPOINT ["/usr/local/bin/rota_padrao.sh"]
CMD ["sleep", "infinity"]
