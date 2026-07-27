FROM ghcr.io/aion-solutions/php-8.3:8.3.21-r2

COPY . /app
COPY services/php/zz-drupal.ini /usr/local/etc/php/conf.d/zz-drupal.ini
COPY services/php/www.conf /usr/local/etc/php-fpm.d/www.conf

RUN cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini
RUN rm -rf /app/services/
