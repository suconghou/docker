## PHP

静态编译 php,基于 alpine,只依赖 musl 和内核,镜像内只有 `php` / `php-fpm` 二进制

当前版本 `8.6.1`

## Usage

```
docker run --rm -it suconghou/php php -v
docker run --rm -it suconghou/php php-fpm -v
```

## docker image

https://hub.docker.com/r/suconghou/php/

## dockerfile

https://github.com/suconghou/docker/tree/master/php

## 目录

| 目录 | php 版本 | 说明 |
| --- | --- | --- |
| `php/86` | `8.6.1` | 主线,对应 `latest` |
| `php/85` | `8.5.14` | 8.5 分支,仅安全修复 |
| `php/84` | `8.4.29` | 8.4 分支,仅安全修复 |
| `php/83` | `8.3.38` | 8.3 分支,仅安全修复 |
| `php/82` | `8.2.37` | 8.2 已 EOL,保留最后一个版本 |

每个版本一个目录,目录下自带四个 Dockerfile 和四个 make 脚本,不再有外层目录。
各版本目录之间基本只差 php/扩展版本号(82/83/84 未启用 opcache JIT;86 额外带 PHP 8.6 兼容补丁),升级时同步改

## tags

`latest` `8.6.1` 基础版,包含 cli + fpm 和官方大部分扩展,静态编译

`redis` `8.6.1_redis` 在基础版上增加第三方扩展

- redis(启用 igbinary 序列化)
- igbinary
- msgpack
- imagick
- apcu

并把 php.ini 的 `session.serialize_handler` 改为 `igbinary`

## opcache / JIT

8.5 / 8.6 系列编译时加了 `--enable-opcache-jit`,opcache 和 JIT 都静态编进二进制,
php.ini 里默认 `opcache.jit=tracing` / `opcache.jit_buffer_size=64M`

8.2/8.3/8.4 没有 opcache:PHP 8.5 之前 `ext/opcache/config.m4` 里硬编码
`ext_shared=yes`,opcache 只能编成 `opcache.so`;而静态二进制不支持动态加载
(`Dynamic loading not supported`),所以加载不了。要支持得给 php-src 打补丁
(改 `ZendAccelerator.c` / `config.m4` / `main.c` 三处),暂未做

`mongo` `8.6.1_mongo` 在 `redis` 基础上增加

- mongodb

`swoole` `8.5.14_swoole_6.3.2` 在 `mongo` 基础上增加

- swoole

此标签**不含** fpm,只有 cli

> 注意: swoole 6.3.x 上游不支持 PHP 8.6(`php_swoole_private.h` 硬编码
> `#error "require PHP version 8.5 or earlier"`,issue #6576 回复暂无时间表),
> 因此 8.6 系列暂无 `8.6.1_swoole_*` 标签,浮动 `swoole` 仍指向 8.5 系列。
> 等 swoole 上游适配 8.6 后再补构建。

## 版本

| 组件 | 版本 |
| --- | --- |
| php | 8.6.1 |
| libxml2 | 2.15.4 |
| libxslt | 1.1.45 |
| curl | 8.24.0 |
| freetype | 2.15.0 |
| libzip | 1.12.1 |
| ImageMagick | 7.1.2-38 |
| redis | 6.3.0(8.6 用 6.4.0RC3,适配 PHP 8.6) |
| msgpack | 3.0.1 |
| igbinary | 3.2.17RC1 |
| imagick | 3.8.1 |
| apcu | 5.2.0 |
| mongodb | 2.6.0 |
| swoole | 6.3.2 |

8.6 目录额外带 `igbinary-php86.patch` / `imagick-php86.patch` / `msgpack-php86.patch`,
构建时给对应扩展打补丁以兼容 PHP 8.6;phpredis 在 8.6 用 6.4.0RC3。

## 构建

```
cd php/86 && ./make.sh          # 基础版
cd php/86 && ./make-redis.sh    # redis 版
cd php/86 && ./make-mongo.sh    # mongo 版
cd php/86 && ./make-swoole.sh   # swoole 版
```

国内构建可替换 alpine 源,已默认写入各 Dockerfile

```
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.ustc.edu.cn/g' /etc/apk/repositories
```

libxslt 1.1.45 起 configure 仅在启用 python 绑定时才检查 python3,构建用 `--without-python` 跳过

igbinary 稳定版 `3.2.16` 不支持 php 8.5 及以后(编译失败),`3.2.17RC1` 才加入 8.5 支持,
所以 86/85 用 RC 版,84/83/82 目录仍用 `3.2.16`。等 3.2.17 正式版发布后统一替换
