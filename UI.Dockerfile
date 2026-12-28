# build via (docker root = project root):
# docker build -t absagroup/status-board-ui:latest -f UI.Dockerfile .
#
# build [with customizations] via (docker root = project root):
# docker build -t absagroup/status-board-ui:latest \
# --build-arg BASE_IMAGE=nginx:1.31.11-alpine-slim \
# --build-arg TRUSTED_SSL_CERTS=./myTrustedCertsStorage \
# -f UI.Dockerfile .
#
# run via:
# docker run -p 4200:4200 absagroup/status-board-ui:latest >>log.log 2>>err.log &
#
# URL:
# http://localhost:4200

ARG BASE_IMAGE=nginx:1.31.11-alpine-slim

FROM $BASE_IMAGE
LABEL org.opencontainers.image.authors="ABSA"

# Directory with TRUSTED certs in PEM format (e.g. corporate TLS-intercepting proxy CAs)
ARG TRUSTED_SSL_CERTS=./trusted_certs

COPY $TRUSTED_SSL_CERTS /tmp/trusted_certs/

RUN for file in /tmp/trusted_certs/*.pem; do \
      [ -e "$file" ] && cat "$file" >> /etc/ssl/certs/ca-certificates.crt; \
    done; \
    rm -rf /tmp/trusted_certs && \
    apk upgrade --no-cache

# Project should be build locally by running `npm run build`
COPY ./ui/dist/ui/browser/ /usr/share/nginx/html
COPY ./ui/conf/nginx.conf /etc/nginx/conf.d/default.conf

RUN chmod -R 777 /var/cache/nginx /var/run

USER nginx

EXPOSE 4200

CMD ["nginx", "-g", "daemon off;"]
