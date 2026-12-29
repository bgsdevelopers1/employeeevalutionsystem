FROM php:8.2-apache

RUN a2enmod rewrite \
    && { \
        echo "output_buffering = On"; \
        echo "display_errors = Off"; \
        echo "log_errors = On"; \
        echo "error_reporting = E_ALL & ~E_DEPRECATED & ~E_STRICT & ~E_WARNING & ~E_NOTICE"; \
    } > /usr/local/etc/php/conf.d/epes.ini

COPY epes/ /var/www/html/
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
    && chmod +x /usr/local/bin/docker-entrypoint.sh \
    && mkdir -p /var/www/html/assets/uploads \
    && chown -R www-data:www-data /var/www/html/assets/uploads \
    && chmod -R 755 /var/www/html/assets/uploads

EXPOSE 80

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
