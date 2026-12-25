# The default is for a look at the pages on this computer. The server sets it in api/docker-compose.yml.
ARG CADDY_IMAGE=caddy:2-alpine
FROM $CADDY_IMAGE
COPY Caddyfile /etc/caddy/Caddyfile
COPY public /srv
