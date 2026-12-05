#!/bin/bash

# Purpose: I created this script to automate deploying four Docker containers
# reproducibly so I could investigate container networking, virtual Ethernet
# pairs, bridge connectivity, embedded DNS name resolution, and host port
# publishing.

# Logic: I placed container c on the default bridge while attaching a, b, and
# web to exp6net to compare same-network communication and embedded DNS
# against cross-network isolation.

# Assumptions: Successful execution requires Docker Engine running in WSL
# Ubuntu with sufficient user permissions, accessible container images, a non-
# overlapping subnet (10.66.6.0/24), unused container names, and an available
# host port 8080.

# Testing: I verified the setup using docker ps, ping, tcpdump, curl, and
# iptables, confirming four running containers, 0% loss from a to b, 100% loss
# from a to c by IP, 10 captured ICMP packets, an HTTP 200 response from
# Nginx, and configured DNAT/MASQUERADE rules.

# Limitations: A second run will fail if containers with conflicting names
# already exist because the script does not remove them automatically, nor
# does it verify whether an existing exp6net network uses the expected subnet.

# Fallback: Docker rejected the single-character name a, so I switched to
# descriptive names (exp6-a and exp6-b) paired with network aliases a and b,
# confirming the fix worked when container a resolved the name b and pinged it
# with 0% packet loss.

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
