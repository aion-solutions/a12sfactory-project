FROM nginx:1.28-alpine

# Default value for "CI_PROJECT_NAME".
ARG FASTCGI_URL=backend
ARG FASTCGI_PORT=9000

COPY . /app
COPY services/nginx/nginx.conf /etc/nginx/nginx.conf.template

# Add template processing before copying the config.
RUN envsubst "\${FASTCGI_URL}" < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf.template2 \
 && envsubst "\${FASTCGI_PORT}" < /etc/nginx/nginx.conf.template2 > /etc/nginx/nginx.conf \
 && rm /etc/nginx/nginx.conf.template \
 && rm /etc/nginx/nginx.conf.template2
