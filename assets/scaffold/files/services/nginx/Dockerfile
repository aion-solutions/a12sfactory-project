FROM nginx:1.28-alpine

ARG NGINX_ALLOWED_PHP_FILES=index
# Default values for "fastcgi_pass".
ARG FASTCGI_URL=backend
ARG FASTCGI_PORT=9000

# Build-time defaults for tuning (can be overridden at runtime via env).
ARG FASTCGI_EXTRA_DIRECTIVES=''

ARG USE_STATIC_ERROR_PAGES=false

COPY . /app
COPY services/nginx/nginx.conf /etc/nginx/nginx.conf.template
COPY services/nginx/performance.prod.conf /etc/nginx/conf.d/performance.conf

# Keep static error pages outside the web root.
COPY services/nginx/static-error-pages /app/static-error-pages

RUN if [ "$USE_STATIC_ERROR_PAGES" = "true" ]; then \
      cp /app/services/nginx/static-error-pages.conf /etc/nginx/conf.d/ && \
      cp /app/services/nginx/static-error-pages-assets.conf /etc/nginx/conf.d/ && \
      cp /app/services/nginx/static-error-pages-location.conf /etc/nginx/conf.d/ && \
      cp -f /app/static-error-pages/50x.html /app/static-error-pages/500.html && \
      sed -i 's/__ERROR_CODE__/500/g' /app/static-error-pages/500.html && \
      cp -f /app/static-error-pages/50x.html /app/static-error-pages/502.html && \
      sed -i 's/__ERROR_CODE__/502/g' /app/static-error-pages/502.html && \
      cp -f /app/static-error-pages/50x.html /app/static-error-pages/503.html && \
      sed -i 's/__ERROR_CODE__/503/g' /app/static-error-pages/503.html && \
      cp -f /app/static-error-pages/50x.html /app/static-error-pages/504.html && \
      sed -i 's/__ERROR_CODE__/504/g' /app/static-error-pages/504.html; \
    else \
      : > /etc/nginx/conf.d/static-error-pages.conf && \
      cp /app/services/nginx/static-error-pages-assets.disabled.conf /etc/nginx/conf.d/static-error-pages-assets.conf && \
      : > /etc/nginx/conf.d/static-error-pages-location.conf && \
      rm -rf /app/static-error-pages; \
    fi

# Add template processing before copying the configuration file and decline 50x
# error page to common variants.
RUN envsubst "\${NGINX_ALLOWED_PHP_FILES} \${FASTCGI_URL} \${FASTCGI_PORT} \${FASTCGI_EXTRA_DIRECTIVES}" \
      < /etc/nginx/nginx.conf.template \
      > /etc/nginx/nginx.conf \
    && rm -f /etc/nginx/nginx.conf.template \
