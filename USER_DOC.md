# User Documentation

## 1\. Overview

This project is a containerized infrastructure managed with Docker Compose.

The stack provides the following services:

| Service | Purpose | Access |
| :--- | :--- | :--- |
| **NGINX** | HTTPS web server and reverse proxy for WordPress | `https://localhost/` |
| **WordPress** | Main website and content management system | `https://localhost/` |
| **MariaDB** | Database used by WordPress | Internal |
| **Redis** | Object cache used by WordPress | Internal |
| **FTP** | File transfer service for website files | `localhost:21` |
| **Static Website** | Static website served by its own NGINX server | `http://localhost:8080/` |
| **Adminer** | Web interface for managing the MariaDB database | `http://localhost:8081/` |
| **Portainer** | Web interface for managing Docker containers | `http://localhost:9000/` |

All services communicate through the Docker network `inception`.

* * *

## 2\. Starting the Project

Open a terminal and go to the project directory containing the `Makefile`.

```bash
cd /path/to/inception
```

Start the project with:

```bash
make
```

or:

```bash
make up
```

The project will build the Docker images and start all configured services.

To check that the containers are running:

```bash
docker ps
```

* * *

## 3\. Stopping the Project

To stop the project:

```bash
make down
```

You can also use:

```bash
docker compose down
```

Persistent data is stored in Docker volumes and is kept when the containers are stopped.

* * *

## 4\. Accessing the Website

### Main Website

The main WordPress website is available at:

```text
https://localhost/
```

The website is served through NGINX using HTTPS.

Because the project uses a local certificate, the browser may display a security warning. This is expected in a local environment.

### WordPress Administration Panel

The WordPress administration panel is available at:

```text
https://localhost/wp-admin/
```

Use the WordPress administrator credentials configured for the project.

* * *

## 5\. Static Website

The project also provides a separate static website.

It can be accessed at:

```text
http://localhost:8080/
```

The static website is served by the `static` container using NGINX.

* * *

## 6\. Adminer

Adminer provides a web interface for managing the MariaDB database.

Access it at:

```text
http://localhost:8081/
```

Typical connection information:

```text
System: MySQL
Server: mariadb
Database: wordpress
Username: <MYSQL_USER>
Password: <MYSQL_PASSWORD>
```

The exact database name, username and password are defined by the project configuration.

* * *

## 7\. Portainer

Portainer provides a web interface for managing Docker containers.

Access it at:

```text
http://localhost:9000/
```

Use the Portainer administrator account created during the initial setup.

* * *

## 8\. FTP

The FTP service is available on port `21`.

Connect using:

```text
Host: localhost
Port: 21
Username: <FTP_USER>
Password: <FTP_PASSWORD>
```

For a simple command-line test:

```bash
ftp localhost 21
```

The FTP service provides access to the WordPress website files.

Passive FTP connections use ports `21000` to `21010`.

* * *

## 9\. Credentials and Secrets

The project uses environment variables and Docker secrets to manage credentials.

### Environment File

The environment configuration is stored in:

```text
srcs/.env
```

It contains configuration values such as:

```text
MYSQL_DATABASE
MYSQL_USER
```

### Docker Secrets

Sensitive passwords are stored in:

```text
secrets/
├── db_password.txt
├── db_root_password.txt
└── ftp_password.txt
```

These files are provided to the appropriate containers through Docker secrets.

Real passwords and secret files should never be committed to Git.

### Changing Credentials

To change a configuration value or secret:

1.  Stop the project.
    
2.  Edit the corresponding `.env` value or secret file.
    
3.  Restart the project.
    

For example:

```bash
make down
make
```

* * *

## 10\. Checking the Services

### Check All Containers

Use:

```bash
docker ps
```

The expected services include:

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

Each container should have a status similar to:

```text
Up
```

### Check the Docker Network

Use:

```bash
docker network ls
```

The main project network is:

```text
inception
```

### Check NGINX

Test the main website:

```bash
curl -k -I https://localhost/
```

A valid HTTP response should be returned.

### Check Redis

Test that Redis is responding:

```bash
docker exec -it inception-redis-1 redis-cli ping
```

Expected result:

```text
PONG
```

To check that WordPress is storing objects in Redis:

```bash
docker exec -it inception-redis-1 redis-cli DBSIZE
```

To inspect Redis keys:

```bash
docker exec -it inception-redis-1 redis-cli --scan
```

WordPress object-cache keys normally use the `wp:` prefix.

### Check MariaDB

Check that the MariaDB container is running:

```bash
docker ps
```

To inspect the MariaDB logs:

```bash
docker logs inception-mariadb-1
```

### Check FTP

Test the FTP service:

```bash
ftp localhost 21
```

A working FTP server should return a response beginning with:

```text
220
```

### Check the Static Website

Open:

```text
http://localhost:8080/
```

Or test it from the terminal:

```bash
curl -I http://localhost:8080/
```

### Check Adminer

Open:

```text
http://localhost:8081/
```

### Check Portainer

Open:

```text
http://localhost:9000/
```

* * *

## 11\. Useful Docker Commands

View running containers:

```bash
docker ps
```

View all containers:

```bash
docker ps -a
```

View the logs of a container:

```bash
docker logs <container_name>
```

Example:

```bash
docker logs inception-nginx-1
```

Follow logs in real time:

```bash
docker logs -f <container_name>
```

Rebuild the project:

```bash
make re
```

You can also rebuild directly with Docker Compose:

```bash
docker compose up --build
```

* * *

## 12\. Troubleshooting

If a service is not working correctly, first check the container status:

```bash
docker ps -a
```

Then check the logs of the affected service:

```bash
docker logs <container_name>
```

You can also check whether a required port is already being used:

```bash
sudo ss -ltnp
```

Main ports used by the project:

| Port | Service |
| :--- | :--- |
| **21** | FTP |
| **443** | NGINX HTTPS |
| **8080** | Static Website |
| **8081** | Adminer |
| **9000** | Portainer |
| **21000–21010** | FTP passive mode |

* * *

## 13\. Quick Access

```text
Main Website:
https://localhost/

WordPress Admin:
https://localhost/wp-admin/

Static Website:
http://localhost:8080/

Adminer:
http://localhost:8081/

Portainer:
http://localhost:9000/

FTP:
localhost:21
```

Start the project:

```bash
make
```

Stop the project:

```bash
make down
```
