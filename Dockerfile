FROM alpine:3.20 AS fetch
RUN apk add --no-cache curl unzip && curl -fsSL -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip && unzip -o /tmp/xray.zip -d /out xray && chmod +x /out/xray
FROM alpine:3.20
RUN apk add --no-cache ca-certificates nginx && mkdir -p /run/nginx /var/www/html
COPY --from=fetch /out/xray /usr/local/bin/xray
COPY index.html /var/www/html/index.html
COPY entrypoint.sh /entrypoint.sh
RUN --mount=type=secret,id=ncenv,required=false sh -c 'if [ -f /run/secrets/ncenv ]; then cp /run/secrets/ncenv /nc.env && chmod 600 /nc.env; fi'
RUN chmod +x /entrypoint.sh
ENV PORT=3000
EXPOSE 3000
CMD ["/entrypoint.sh"]
