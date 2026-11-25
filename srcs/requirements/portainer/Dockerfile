FROM debian:bookworm

RUN apt update && apt install -y curl tar

RUN curl -L https://github.com/portainer/portainer/releases/download/2.45.1/portainer-2.45.1-linux-amd64.tar.gz \
	-o /tmp/portainer.tar.gz

RUN tar -xzf /tmp/portainer.tar.gz -C /tmp

RUN mkdir -p /opt/portainer

RUN cp -a /tmp/portainer/. /opt/portainer/

RUN rm -rf /tmp/portainer /tmp/portainer.tar.gz

CMD ["/opt/portainer/portainer", "--data", "/var/lib/portainer"]
