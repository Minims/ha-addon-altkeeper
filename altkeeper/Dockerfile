FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl jq nginx openssl tzdata usbmuxd \
    && rm -rf /var/lib/apt/lists/* \
    && rm /etc/nginx/sites-enabled/default
RUN curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 \
        https://github.com/BartolomeoRusso9/altkeeper/releases/download/v0.6.1/AltKeeper-v0.6.1-Linux-ARM64.tar.gz \
        -o /tmp/altkeeper.tar.gz \
    && echo '048020a0df2cdb6ea6e1cf1b84c76f9039eb8b695269f35f87e4a01d7df48f5e  /tmp/altkeeper.tar.gz' | sha256sum -c - \
    && tar -xzf /tmp/altkeeper.tar.gz -C /tmp \
    && cd /tmp/AltKeeper-v0.6.1-Linux-ARM64 \
    && install -m 0755 altkeeper /usr/local/bin/altkeeper \
    && install -Dm 0644 -t /usr/share/doc/altkeeper LICENSE THIRD-PARTY-NOTICES.md \
    && cd / && rm -rf /tmp/AltKeeper-v0.6.1-Linux-ARM64 /tmp/altkeeper.tar.gz \
    && test "$(altkeeper --version)" = 'altkeeper 0.6.1' \
    && ln -s /data/lockdown /var/lib/lockdown

COPY ingress.conf /etc/nginx/conf.d/altkeeper.conf
COPY run.sh /usr/local/bin/run.sh
RUN chmod 0755 /usr/local/bin/run.sh && touch /run/altkeeper-auth.conf && nginx -t && rm /run/altkeeper-auth.conf

ARG BUILD_VERSION=0.6.1
LABEL io.hass.version="${BUILD_VERSION}" \
      io.hass.type="addon" \
      io.hass.arch="aarch64" \
      org.opencontainers.image.source="https://github.com/Minims/ha-addon-altkeeper"
ENV ALTKEEPER_NO_AUTO_PAIR=1
WORKDIR /data
CMD ["/usr/local/bin/run.sh"]
