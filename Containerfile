FROM docker.io/library/alpine:latest as builder

ARG FENNEL_VERSION
ARG FENNEL_LS_VERSION
ARG FNLFMT_VERSION

ADD https://git.sr.ht/~technomancy/fennel/archive/${FENNEL_VERSION}.tar.gz /fennel-${FENNEL_VERSION}.tar.gz
ADD https://git.sr.ht/~technomancy/fennel-ls/archive/${FENNEL_LS_VERSION}.tar.gz /fennel-ls-${FENNEL_LS_VERSION}.tar.gz
ADD https://git.sr.ht/~technomancy/fnlfmt/archive/${FNLFMT_VERSION}.tar.gz /fnlfmt-${FNLFMT_VERSION}.tar.gz
ADD https://p.hagelb.org/docsets/love2d.lua /docsets/love2d.lua

RUN <<HERE
set -xeuo pipefail

apk --no-cache add luajit-dev make

mkdir -p /fennel
tar -C /fennel --strip-components=1 -xvf /fennel-${FENNEL_VERSION}.tar.gz
make -C /fennel LUA=luajit fennel

mkdir -p /fennel-ls
tar -C /fennel-ls --strip-components=1 -xvf /fennel-ls-${FENNEL_LS_VERSION}.tar.gz
make -C /fennel-ls LUA=luajit

mkdir -p /fnlfmt
tar -C /fnlfmt --strip-components=1 -xvf /fnlfmt-${FNLFMT_VERSION}.tar.gz
make -C /fnlfmt LUA=luajit FENNEL="luajit ./fennel"
HERE

FROM docker.io/library/alpine:latest

RUN apk --no-cache add luajit-dev

ENV XDG_DATA_HOME=/usr/local/share

COPY --from=builder --chmod=0755 /fennel/fennel /fennel-ls/fennel-ls /fnlfmt/fnlfmt /usr/local/bin/
COPY --from=builder --chmod=0644 /docsets/love2d.lua "${XDG_DATA_HOME}/fennel-ls/docsets/love2d.lua"
