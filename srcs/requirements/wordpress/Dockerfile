FROM debian:bookworm

RUN apt update
RUN apt install -y php-fpm php-mysql wget tar

RUN mkdir -p /usr/src/wordpress

RUN wget https://wordpress.org/wordpress-7.1.1.tar.gz \
    -O /tmp/wordpress.tar.gz

RUN tar -xzf /tmp/wordpress.tar.gz \
    --strip-components=1 \
    -C /usr/src/wordpress

RUN rm /tmp/wordpress.tar.gz

RUN mkdir -p /var/www/html

RUN sed -i 's|^listen = .*|listen = 9000|' \
    /etc/php/8.2/fpm/pool.d/www.conf

COPY tools/entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
