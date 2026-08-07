FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y \
        php8.2-fpm \
        php8.2-mysql \
        mariadb-client \
        curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN curl -Os https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

RUN sed -i '/^listen/c\listen = 0.0.0.0:9000' /etc/php/8.2/fpm/pool.d/www.conf

RUN mkdir -p /run/php /var/www/html && \
    chown -R www-data:www-data /run/php

COPY tools/wordpress.sh /usr/local/bin/wordpress.sh
RUN chmod +x /usr/local/bin/wordpress.sh

WORKDIR /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/wordpress.sh"]