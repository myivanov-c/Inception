FROM debian:bookworm

RUN apt update && apt install -y nginx

COPY tools/index.html /var/www/html/index.html

RUN chmod 644 /var/www/html/index.html

CMD ["nginx", "-g", "daemon off;"]
