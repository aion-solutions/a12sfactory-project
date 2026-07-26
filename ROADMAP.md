# Roadmap

## Optimize Nginx configuration for FastCGI cache

In `http {}` block:

```nginx
fastcgi_cache_path /var/cache/nginx/fastcgi
    levels=1:2
    keys_zone=PHP_CACHE:100m
    inactive=60m
    max_size=2g;
```

In the `PHP` location:

```nginx
location ~ \.php$ {

    fastcgi_cache PHP_CACHE;

    fastcgi_cache_valid 200 10m;
    fastcgi_cache_valid 404 1m;

    fastcgi_cache_bypass $skip_cache;
    fastcgi_no_cache $skip_cache;

    include fastcgi_params;
    fastcgi_pass backend:9000;
}
```

## Review OPcache settings

Check if the OPcache configuration is optimized:

```php
<?php

$status = opcache_get_status(false);

echo 'Cached scripts: ' . $status['opcache_statistics']['num_cached_scripts'] . PHP_EOL;
echo 'Max cached keys: ' . $status['opcache_statistics']['max_cached_keys'] . PHP_EOL;
```

## Production architecture

```text
                    Internet
                       |
                     Nginx
                       |
        +--------------+--------------+
        |                             |
   Static files                    Varnish
   Browser cache                      |
                                   Drupal
                                      |
                                   PHP-FPM
                                      |
                                   OPcache
                                      |
                                    Redis
                                      |
                                   MariaDB
```

### Set up a ready-to-use Valkey service

- Keep it optional
- Only store the most accessed data from Drupal cache tables and eventually some
  others, like flood...
- Do not store the cache tables with big amounts of data, for example, cache_page

### Set up a ready-to-use Varnich service

- Configure to use Drupal cache tags
