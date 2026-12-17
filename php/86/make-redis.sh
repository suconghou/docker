#!/bin/bash
docker build -t=suconghou/php:redis -t=suconghou/php:8.6.1_redis . -f Dockerfile-redis
