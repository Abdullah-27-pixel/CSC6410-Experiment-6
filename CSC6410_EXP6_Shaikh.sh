#!/bin/bash
set -e

# Reuse the experiment network if it already exists
docker network inspect exp6net >/dev/null 2>&1 || \
docker network create --driver bridge --subnet 10.66.6.0/24 exp6net

# Use valid container names and short network aliases
docker run -d --name exp6-a --network exp6net --network-alias a alpine:3.20 sleep infinity

docker run -d --name exp6-b --network exp6net --network-alias b alpine:3.20 sleep infinity

# Container c uses the default bridge
docker run -d --name exp6-c --network bridge alpine:3.20 sleep infinity

# Publish the web server on localhost
docker run -d --name web --network exp6net -p 127.0.0.1:8080:80 nginx:1.27-alpine

docker ps
