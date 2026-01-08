FROM alpine:latest

RUN apk add --no-cache \
    wireguard-tools \
    iptables \
    ip6tables \
    dumb-init \
    bash

RUN mkdir -p /etc/wireguard /scripts

COPY scripts/ /scripts/

RUN chmod +x /scripts/*.sh

EXPOSE 51820/udp

ENTRYPOINT ["/usr/bin/dumb-init", "--"]
CMD ["/scripts/start.sh"]
