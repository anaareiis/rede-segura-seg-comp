FROM alpine:3.20
RUN apk add --no-cache bash nftables tcpdump tshark iproute2 iputils conntrack-tools
COPY regras_base.nft /etc/nftables/regras_base.nft
COPY iniciar.sh /usr/local/bin/iniciar.sh
CMD ["/usr/local/bin/iniciar.sh"]
