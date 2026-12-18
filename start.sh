#!/bin/sh
# 部署 ytenx：构建镜像，并以 Traefik 配置重建容器
set -e
cd "$(dirname "$0")"

sudo docker build -t ytenx .

sudo docker rm -f ytenx
sudo docker run --detach --restart=unless-stopped --name ytenx \
  --network web \
  -e YTENX_ENV=production -e WEB_CONCURRENCY=2 \
  -l traefik.enable=true \
  -l 'traefik.http.routers.ytenx.rule=Host(`ytenx.digitalhumanities.dev`)' \
  -l traefik.http.routers.ytenx.entrypoints=web \
  -l traefik.http.services.ytenx.loadbalancer.server.port=8000 \
  ytenx
