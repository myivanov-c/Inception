FROM debian:bookworm

RUN apt update && apt install -y vsftpd

COPY tools/entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
