# Developer Documentation

## 1\. Project Overview

This project is built using Docker and Docker Compose.

Each service has its own Dockerfile and is built locally from a Debian Bookworm base image. The services communicate through the Docker network `inception`.

The project contains the following services:

-   NGINX
    
-   WordPress
    
-   MariaDB
    
-   Redis
    
-   FTP
    
-   Static Website
    
-   Adminer
    
-   Portainer
    

A simplified project structure is:

```text
inception/
├── Makefile
├── srcs/
│   ├── docker-compose.yml
│   ├── .env
│   └── requirements/
│       ├── nginx/
│       ├── wordpress/
│       ├── mariadb/
│       ├── redis/
│       ├── ftp/
│       ├── static/
│       ├── adminer/
│       └── portainer/
└── secrets/
    ├── db_password.txt
    ├── db_root_password.txt
    └── ftp_password.txt
```

* * *

## 2\. Prerequisites

The project requires a Linux environment with:

-   Docker
    
-   Docker Compose
    
-   Make
    
-   Git
    

Check the installed versions with:

```bash
docker --version
docker compose version
make --version
git --version
```

The project should be run inside the dedicated virtual machine used for the Inception project.

Make sure the Docker service is running:

```bash
sudo systemctl status docker
```

If necessary:

```bash
sudo systemctl start docker
```

* * *

## 3\. Getting the Project

Clone the repository:

```bash
git clone <repository-url>
cd inception
```

Make sure the project contains the `srcs` directory and the `Makefile`.

* * *

## 4\. Configuration

### Environment File

The Docker Compose configuration uses environment variables stored in:

```text
srcs/.env
```

The file contains values such as:

```text
MYSQL_DATABASE
MYSQL_USER
```

Create or edit this file before starting the project.

Example:

```text
MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user
```

Do not store real credentials in the Git repository.

### Docker Secrets

Sensitive passwords are stored separately in:

```text
secrets/
```

The required secret files are:

```text
secrets/db_password.txt
secrets/db_root_password.txt
secrets/ftp_password.txt
```

Each file should contain only the corresponding password.

Make sure these files exist before starting the stack.

* * *

## 5\. Building and Launching the Project

The project is designed to be managed through the `Makefile`.

From the project root:

```bash
make
```

The default target starts the complete infrastructure.

The explicit equivalent is:

```bash
make up
```

The Makefile uses Docker Compose to build the service images and launch the containers.

To rebuild the images:

```bash
docker compose build
```

To rebuild and start the project in one command:

```bash
docker compose up --build
```

To force a complete image rebuild without using the build cache:

```bash
docker compose build --no-cache
```

* * *

## 6\. Stopping and Restarting

Stop the running stack with:

```bash
make down
```

or:

```bash
docker compose down
```

Start it again with:

```bash
make up
```

To rebuild the project and restart it:

```bash
make re
```

The exact Makefile targets available in the project can be inspected with:

```bash
cat Makefile
```

* * *

## 7\. Docker Compose Commands

The following commands are useful during development.

List the services defined by Compose:

```bash
docker compose config --services
```

Validate the Compose configuration:

```bash
docker compose config
```

Show the status of the project containers:

```bash
docker compose ps
```

View logs from all services:

```bash
docker compose logs
```

Follow logs in real time:

```bash
docker compose logs -f
```

View the logs of one service:

```bash
docker compose logs nginx
```

Follow the logs of one service:

```bash
docker compose logs -f nginx
```

Restart a single service:

```bash
docker compose restart nginx
```

Open a shell inside a running container:

```bash
docker exec -it <container_name> /bin/bash
```

If Bash is not available:

```bash
docker exec -it <container_name> /bin/sh
```

* * *

## 8\. Managing Containers

List running containers:

```bash
docker ps
```

List all containers:

```bash
docker ps -a
```

Inspect a container:

```bash
docker inspect <container_name>
```

View the logs of a container:

```bash
docker logs <container_name>
```

Follow container logs:

```bash
docker logs -f <container_name>
```

Stop a container:

```bash
docker stop <container_name>
```

Start a stopped container:

```bash
docker start <container_name>
```

Remove a stopped container:

```bash
docker rm <container_name>
```

The Compose project normally handles container creation and removal, so manual container removal should only be used when necessary.

* * *

## 9\. Managing Images

List local images:

```bash
docker images
```

Inspect an image:

```bash
docker image inspect <image_name>
```

Remove an image:

```bash
docker rmi <image_name>
```

The project images are built locally from the Dockerfiles located under:

```text
srcs/requirements/
```

* * *

## 10\. Managing Volumes

The project uses persistent storage for MariaDB, WordPress and Portainer.

List Docker volumes:

```bash
docker volume ls
```

Inspect a volume:

```bash
docker volume inspect <volume_name>
```

Remove an unused volume:

```bash
docker volume rm <volume_name>
```

Be careful when removing volumes because persistent application data may be lost.

* * *

## 11\. Data Persistence

### MariaDB

MariaDB stores its database files in the Docker volume:

```text
mariadb-data
```

This volume is backed by the host directory:

```text
/home/myivanov/data/mariadb
```

The directory is mounted into the MariaDB container as:

```text
/var/lib/mysql
```

Therefore, database data survives container removal and recreation.

### WordPress

WordPress files are stored in:

```text
wordpress-data
```

This volume is backed by:

```text
/home/myivanov/data/wordpress
```

and mounted into the WordPress and FTP containers as:

```text
/var/www/html
```

The NGINX container mounts the same WordPress volume as read-only:

```text
/var/www/html:ro
```

This allows NGINX to serve the WordPress files without modifying them.

### Portainer

Portainer uses the named volume:

```text
portainer-data
```

This volume stores Portainer's persistent data.

Unlike the MariaDB and WordPress volumes, this volume is managed directly by Docker.

### Redis

Redis does not use a persistent volume in the current configuration.

Its data is therefore considered temporary and may be lost when the container is removed.

This is intentional because Redis is being used as a cache.

### Static Website

The static website does not use a persistent volume.

The website files are copied into the static image during the Docker build:

```dockerfile
COPY tools/index.html /var/www/html/index.html
```

The static website is therefore rebuilt from the project source files whenever the image is rebuilt.

* * *


## 12\. Docker Network

All services communicate through the Docker network:

```text
inception
```

Check the network with:

```bash
docker network ls
```

Inspect it with:

```bash
docker network inspect inception
```

Services can communicate with each other using their Docker Compose service names.

For example:

```text
mariadb
wordpress
redis
nginx
ftp
static
adminer
portainer
```

This means containers do not need to use the host machine's `localhost` to communicate with each other.

* * *

## 13\. Rebuilding After Configuration Changes

When a Dockerfile or build-time file is modified, rebuild the affected image.

For example:

```bash
docker compose build static
```

Then recreate the service:

```bash
docker compose up -d static
```

For a complete rebuild:

```bash
make re
```

Or:

```bash
docker compose down
docker compose build --no-cache
docker compose up -d
```

* * *

## 14\. Useful Debugging Checks

Check whether all containers are running:

```bash
docker ps
```

Check containers that have stopped:

```bash
docker ps -a
```

Check service logs:

```bash
docker compose logs <service>
```

Check the complete Compose configuration:

```bash
docker compose config
```

Check Docker networks:

```bash
docker network ls
```

Check Docker volumes:

```bash
docker volume ls
```

Check which process is using a port:

```bash
sudo ss -ltnp
```

For FTP port 21:

```bash
sudo ss -ltnp | grep ':21'
```

For the HTTPS port:

```bash
sudo ss -ltnp | grep ':443'
```

For the static website:

```bash
sudo ss -ltnp | grep ':8080'
```

* * *

## 15\. Complete Reset

To stop and remove the Compose containers:

```bash
docker compose down
```

To also remove the project's containers, networks and images created by Compose:

```bash
docker compose down --rmi local
```

Do not remove persistent volumes unless you intentionally want to delete the stored application data.

For example, removing the MariaDB or WordPress data directories from the host will permanently remove the corresponding persistent data.

* * *

## 17\. Typical Development Workflow

A typical development workflow is:

```bash
# Start the project
make

# Check the containers
docker ps

# Check logs if necessary
docker compose logs -f <service>

# Make source or configuration changes

# Rebuild the affected service
docker compose build <service>

# Restart the affected service
docker compose up -d <service>

# Stop the project
make down
```

For major changes affecting several services:

```bash
make re
```

Always check the container status and logs after rebuilding the stack.
