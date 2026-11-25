NAME = inception

COMPOSE = docker compose -p $(NAME) -f srcs/docker-compose.yml

all: build up

up:
	$(COMPOSE) up -d

build:
	$(COMPOSE) build

down:
	$(COMPOSE) down

re: down build up

.PHONY: all up build down clean fclean re
