FROM debian:bookworm

RUN apt update && apt install -y \
        php \
        php-mysqli \
        wget

RUN wget https://www.adminer.org/latest-mysql.php \
        -O /var/www/html/index.php

CMD ["php", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]
