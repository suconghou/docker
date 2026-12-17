#!/bin/bash
docker build -t=suconghou/php:mongo -t=suconghou/php:8.6.1_mongo . -f Dockerfile-mongo
