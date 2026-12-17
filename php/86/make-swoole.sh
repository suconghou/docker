#!/bin/bash
docker build -t=suconghou/php:swoole -t=suconghou/php:8.6.1_swoole_6.3.1 . -f Dockerfile-swoole
