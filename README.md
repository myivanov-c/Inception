# Inception

## Description

Inception is a system administration and containerization project.

The goal of the project is to build a small infrastructure using **Docker** and **Docker Compose**, where each service runs inside its own dedicated container.

Instead of running all services directly on the host machine, the project separates the infrastructure into independent containers that communicate through a private Docker network.

The main stack contains:

-   **NGINX**: HTTPS web server and reverse proxy.
    
-   **WordPress**: Content management system and main website.
    
-   **MariaDB**: Database used by WordPress.
    
-   **Redis**: Object cache used by WordPress.
    
-   **FTP**: File transfer service for the WordPress files.
    
-   **Static Website**: Independent static website served by NGINX.
    
-   **Adminer**: Web interface for managing the MariaDB database.
    
-   **Portainer**: Web interface for managing Docker containers.
    

The main WordPress website is exposed through HTTPS on port `443`.

Additional services are available on:

```text
FTP              -> localhost:21
Static Website   -> http://localhost:8080
Adminer          -> http://localhost:8081
Portainer        -> http://localhost:9000
WordPress        -> https://localhost
```

### Project Architecture

Each service is isolated in its own container and is built locally from a dedicated Dockerfile.

The main communication flow is:

```text
                         Docker Network: inception
                                  |
        ---------------------------------------------------------
        |          |          |          |          |           |
      NGINX    WordPress   MariaDB     Redis      FTP      Other Services
        |
        |
      HTTPS
        |
      Client
```

NGINX is responsible for receiving HTTPS requests and forwarding PHP-related requests to WordPress.

WordPress uses MariaDB as its database and Redis as its object cache.

The FTP service shares the WordPress data volume so that website files can be accessed through FTP.

### Docker Usage

Docker is used to isolate each service from the others.

Every service has its own container and Dockerfile. The images are built locally during the project build process.

The project uses Docker Compose to:

-   Build the service images.
    
-   Create and manage the containers.
    
-   Create the Docker network.
    
-   Configure environment variables and Docker secrets.
    
-   Attach persistent volumes.
    
-   Define dependencies between services.
    
-   Expose the required ports.
    

The service images are built from the project Dockerfiles located under:

```text
srcs/requirements/
```

The project does not rely on pre-built application containers for the main services. The required software is installed and configured inside the project's own Dockerfiles.

### Project Sources

The project source files are organized by service:

```text
srcs/
├── docker-compose.yml
├── .env
└── requirements/
    ├── nginx/
    ├── wordpress/
    ├── mariadb/
    ├── redis/
    ├── ftp/
    ├── static/
    ├── adminer/
    └── portainer/
```

Each service directory contains its own Dockerfile and the configuration files or scripts required to build and run that service.

The static website source is stored in the static service and copied into the image during the build process.

* * *

## Main Design Choices

### One Service Per Container

Each major service runs in its own container.

For example:

```text
inception-nginx-1
inception-wordpress-1
inception-mariadb-1
inception-redis-1
inception-ftp-1
inception-static-1
inception-adminer-1
inception-portainer-1
```

This keeps services isolated and makes it possible to restart, rebuild, inspect or update them independently.

### Private Docker Network

All services that need to communicate internally are attached to the `inception` Docker network.

Containers communicate using service names instead of the host's `localhost`.

For example, WordPress can reach MariaDB using:

```text
mariadb
```

rather than the host machine's IP address.

### HTTPS Through NGINX

The main website is exposed through NGINX using HTTPS on port `443`.

The NGINX configuration restricts TLS to the required modern versions:

```text
TLS 1.2
TLS 1.3
```

### WordPress and PHP-FPM

WordPress runs with PHP-FPM.

NGINX handles HTTP/HTTPS requests while WordPress handles the PHP application.

### Redis Object Cache

Redis is used as an object cache for WordPress.

This allows frequently used WordPress objects to be stored in memory instead of being fetched or calculated repeatedly.

Redis can be checked with:

```bash
docker exec -it inception-redis-1 redis-cli ping
```

which should return:

```text
PONG
```

WordPress cache keys can also be inspected with:

```bash
docker exec -it inception-redis-1 redis-cli --scan
```

* * *

# Docker Design Comparisons

## Virtual Machines vs Docker

| Virtual Machines | Docker |
| :--- | :--- |
| Virtualizes a complete operating system | Shares the host kernel |
| Usually heavier in memory and storage usage | Usually lighter and faster to start |
| Each VM has its own operating system | Containers share the host kernel |
| Strong isolation between complete operating systems | Application-level isolation |
| Useful when different operating systems are required | Useful for isolated application services |


Docker was chosen for the infrastructure because the project requires multiple isolated services that can run efficiently on the same system.

The project itself is run inside a virtual machine as required by the 42 Inception project.

In this case, the technologies are complementary:

```text
Physical Host
      |
      v
Virtual Machine
      |
      v
Docker
      |
      +-- NGINX container
      +-- WordPress container
      +-- MariaDB container
      +-- Redis container
      +-- FTP container
      +-- ...
```

* * *

## Secrets vs Environment Variables

### Environment Variables

Environment variables are useful for non-sensitive configuration.

Example:

```text
MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user
```

They are simple to configure and can be accessed by containers through Docker Compose.

### Docker Secrets

Secrets are designed for sensitive information such as passwords.

This project stores passwords in:

```text
secrets/
├── db_password.txt
├── db_root_password.txt
└── ftp_password.txt
```

Docker provides these secrets to the containers that need them.

### Comparison

| Environment Variables | Docker Secrets |
| ----- | ----- |
| Good for general configuration | Designed for sensitive data |
| Simple to configure | Better separation of credentials |
| Values can be exposed through configuration or inspection | Delivered specifically to the services that require them |
| Suitable for non-sensitive settings | Suitable for passwords and other secrets |

The project therefore uses environment variables for general configuration and Docker secrets for passwords.

* * *

## Docker Network vs Host Network

### Docker Network

Containers communicate through a dedicated Docker bridge network.

Advantages:

-   Service isolation.
    
-   Internal DNS resolution using service names.
    
-   Only selected ports need to be exposed to the host.
    
-   Better separation between the application network and the host network.
    

The project uses:

```text
inception
```

as its Docker network.

### Host Network

With host networking, the container uses the host machine's network stack directly.

This can reduce some networking overhead, but it also removes much of the network isolation provided by Docker.

### Comparison

| Docker Network | Host Network | 
| ----- | ----- | 
| Containers have isolated networking | Container shares host network | 
| Service-name DNS available | Uses host network directly | 
| Better separation | Less network isolation | 
| Ports can be explicitly published | Container uses host networking 

The project uses a dedicated Docker network because service isolation and internal communication are important parts of the architecture.

* * *

## Docker Volumes vs Bind Mounts

### Docker Volumes

Docker-managed volumes are created and managed by Docker.

Example:

```text
portainer-data
```

Advantages:

-   Managed by Docker.
    
-   Easy to attach to containers.
    
-   Independent from the container lifecycle.
    
-   Useful for application data that does not need a fixed host path.
    

### Bind Mounts

Bind mounts map a specific host directory into a container.

This project uses bind-mounted host directories for the main application data:

```text
/home/myivanov/data/mariadb
/home/myivanov/data/wordpress
```

Advantages:

-   Data location is explicitly controlled.
    
-   Easy to inspect directly from the host.
    
-   Useful when data needs to remain accessible outside Docker.
    

### Comparison

| Docker Volumes | Bind Mounts | 
| ----- | ----- | 
| Managed by Docker | Managed using a specific host path | 
| Docker chooses the storage location | Developer controls the storage location | 
| Good for application-managed persistent data | Good when direct host access is useful | 
| Easier to move between environments | Tied to the host filesystem structure | 

This project uses both approaches depending on the service.

* * *

# Instructions

## Prerequisites

The project requires a Linux environment with:

-   Docker
    
-   Docker Compose
    
-   Make
    
-   Git
    

Check the installed versions:

```bash
docker --version
docker compose version
make --version
git --version
```

Make sure Docker is running:

```bash
sudo systemctl status docker
```

* * *

## Installation and Setup

Clone the repository and enter the project directory:

```bash
git clone <repository-url>
cd inception
```

The project expects the following files:

```text
srcs/.env

secrets/
├── db_password.txt
├── db_root_password.txt
└── ftp_password.txt
```

The environment file contains general configuration such as:

```text
MYSQL_DATABASE
MYSQL_USER
```

The secret files contain the passwords used by the corresponding services.

Real credentials should never be committed to the repository.

* * *

## Build and Start

From the project root:

```bash
make
```

or:

```bash
make up
```

The Makefile uses Docker Compose to build and launch the complete infrastructure.

The equivalent Docker Compose command is:

```bash
docker compose up --build -d
```

* * *

## Stop the Project

```bash
make down
```

or:

```bash
docker compose down
```

* * *

## Rebuild the Project

To rebuild the complete project:

```bash
make re
```

To rebuild without using the Docker build cache:

```bash
docker compose build --no-cache
```

Then start the services again:

```bash
docker compose up -d
```

* * *

# Data Persistence

Persistent application data is stored independently from the containers.

## MariaDB

MariaDB uses the volume:

```text
mariadb-data
```

which is backed by:

```text
/home/myivanov/data/mariadb
```

The directory is mounted inside the MariaDB container as:

```text
/var/lib/mysql
```

This ensures that the database survives container recreation.

## WordPress

WordPress uses the volume:

```text
wordpress-data
```

which is backed by:

```text
/home/myivanov/data/wordpress
```

The volume is mounted as:

```text
/var/www/html
```

The FTP container uses the same WordPress volume so that website files can be transferred through FTP.

NGINX mounts this volume as read-only:

```text
/var/www/html:ro
```

This allows NGINX to serve the WordPress files without modifying them.

## Portainer

Portainer uses:

```text
portainer-data
```

This is a Docker-managed volume used to preserve Portainer data.

## Redis

Redis does not use a persistent volume in this configuration.

Redis is used as a cache, so its data is considered temporary and can be recreated when the container is recreated.

## Static Website

The static website does not use a persistent volume.

Its files are copied into the Docker image during the build:

```dockerfile
COPY tools/index.html /var/www/html/index.html
```

Changes to the static website therefore require rebuilding the static image.

* * *

# Checking the Infrastructure

List the running containers:

```bash
docker ps
```

The expected containers include:

```text
inception-nginx-1
inception-wordpress-1
inception-mariadb-1
inception-redis-1
inception-ftp-1
inception-static-1
inception-adminer-1
inception-portainer-1
```

Check the Docker network:

```bash
docker network ls
```

The project network is:

```text
inception
```

Inspect the network:

```bash
docker network inspect inception
```

Check the project volumes:

```bash
docker volume ls
```

Inspect a volume:

```bash
docker volume inspect <volume_name>
```

* * *

# Access

## WordPress

```text
https://localhost/
```

## WordPress Administration

```text
https://localhost/wp-admin/
```

## Static Website

```text
http://localhost:8080/
```

## Adminer

```text
http://localhost:8081/
```

## Portainer

```text
http://localhost:9000/
```

## FTP

```text
localhost:21
```

FTP passive mode uses:

```text
21000-21010
```

* * *    

# Project Management

The project can be managed through the provided `Makefile`.

Common commands:

```bash
make
```

Start the complete project.

```bash
make up
```

Build and start the services.

```bash
make down
```

Stop the services.

```bash
make re
```

Rebuild and restart the project.

The underlying Docker Compose configuration can also be used directly when more detailed control is required.

* * *

# Conclusion

Inception demonstrates how a multi-service infrastructure can be built and managed using Docker.

The final architecture separates each service into its own container, connects the services through a private Docker network, uses persistent storage where required, and protects sensitive credentials through Docker secrets.

The project combines web serving, application hosting, database management, caching, file transfer and container administration into a single reproducible infrastructure.
