FROM ubuntu:latest
LABEL maintainer="shivraj <shivrajkadam@example.com>"
RUN apt update
RUN apt install nginx -y
COPY . usr/share/nginx/html/
EXPOSE 80
CMD ["nginx","-g","daemon off;"]




--------------------------------------------------------
    
FROM mariadb:11

ENV MARIADB_ROOT_PASSWORD=redhat
ENV MARIADB_DATABASE=student_db
ENV MARIADB_USER=studentapp
ENV MARIADB_PASSWORD=redhat

EXPOSE 3306





--------------------------------------------------------------------------------------------------

services:

  # DATABASE CONTAINER
  db:
    image: mysql:8.0
    container_name: student-db
    restart: unless-stopped

    environment:
      MYSQL_DATABASE: student_db
      MYSQL_USER: studentapp
      MYSQL_PASSWORD: ${DB_PASSWORD:?Set DB_PASSWORD in .env}
      MYSQL_ROOT_PASSWORD: ${DB_ROOT_PASSWORD:?Set DB_ROOT_PASSWORD in .env}

    ports:
      - "3306:3306"

    volumes:
      - db_data:/var/lib/mysql

    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-uroot", "-p$${MYSQL_ROOT_PASSWORD}"]
      interval: 10s
      timeout: 5s
      retries: 10


  # BACKEND CONTAINER
  backend:
    build:
      context: ./backend
      dockerfile: Dockerfile

    container_name: student-backend
    restart: unless-stopped

    ports:
      - "8080:8080"

    environment:
      SPRING_DATASOURCE_URL: jdbc:mysql://db:3306/student_db
      SPRING_DATASOURCE_USERNAME: studentapp
      SPRING_DATASOURCE_PASSWORD: ${DB_PASSWORD:?Set DB_PASSWORD in .env}

    depends_on:
      db:
        condition: service_healthy


  # FRONTEND CONTAINER
  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile

      args:
        VITE_API_URL: /api

    container_name: student-frontend
    restart: unless-stopped

    ports:
      - "80:80"

    depends_on:
      - backend


volumes:
  db_data:    
    