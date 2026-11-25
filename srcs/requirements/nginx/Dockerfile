FROM debian:bookworm

RUN apt update && apt install -y nginx openssl

RUN mkdir -p /etc/nginx/ssl
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout /etc/nginx/ssl/myivanov.42.fr.key \
-out /etc/nginx/ssl/myivanov.42.fr.crt \
-subj "/C=PT/ST=Lisbon/L=Lisbon/O=42/OU=Inception/CN=myivanov.42.fr"

COPY conf/nginx.conf /etc/nginx/nginx.conf

CMD ["nginx", "-g", "daemon off;"]
