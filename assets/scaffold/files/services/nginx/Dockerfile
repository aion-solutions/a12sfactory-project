FROM nginx:1.28-alpine

COPY . /app
COPY services/nginx/nginx.conf /etc/nginx/nginx.conf
COPY services/nginx/performance.prod.conf /etc/nginx/conf.d/performance.conf
COPY services/nginx/fastcgi-php.conf.template /etc/nginx/fastcgi-php.conf.template
COPY services/nginx/docker-entrypoint.d/99-render-config.sh /docker-entrypoint.d/99-render-config.sh

# FASTCGI_URL/FASTCGI_PORT/NGINX_ALLOWED_PHP_FILES/FASTCGI_EXTRA_DIRECTIVES are no longer build
# args: nginx.conf is a plain static file (the container's root filesystem is read-only), and only
# fastcgi-php.conf.template is rendered - into /etc/nginx/generated/fastcgi-php.conf, a separate
# writable volume - at container *start* by /docker-entrypoint.d/99-render-config.sh. Each
# deployment sets these as ordinary Kubernetes env vars matching its own environment, instead of
# one value baked into the image for every environment forever (see that script's own docstring
# for the incident this replaces). /etc/nginx/generated is created here too so a plain `docker run`
# without the Kubernetes volume mounted still has somewhere to write on a writable root filesystem.
RUN chmod +x /docker-entrypoint.d/99-render-config.sh \
 && mkdir -p /etc/nginx/generated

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
