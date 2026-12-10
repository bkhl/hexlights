FROM docker.io/library/alpine:latest as builder

ARG FENNEL_VERSION

RUN <<HERE
set -xeuo pipefail

apk --no-cache add luajit-dev git make curl

mkdir /fennel
curl -sSL https://fennel-lang.org/downloads/fennel-${FENNEL_VERSION} -o /fennel/fennel
sed -i '1s/lua$/luajit/' /fennel/fennel
install --mode=0755 /fennel/fennel /usr/local/bin/fennel

git clone https://git.sr.ht/~xerool/fennel-ls /fennel-ls
make -C /fennel-ls LUA=luajit

git clone https://git.sr.ht/~technomancy/fnlfmt /fnlfmt
make -C /fnlfmt LUA=luajit FENNEL="luajit ./fennel"

git clone https://git.sr.ht/~technomancy/faith /faith
make -C /faith faith.lua
HERE

FROM docker.io/library/alpine:latest

ENV XDG_DATA_HOME=/usr/local/share

RUN <<HERE
set -xeuo pipefail

apk --no-cache add luajit-dev lua5.1-posix

mkdir -p "${XDG_DATA_HOME}/fennel-ls/docsets/"
wget "https://p.hagelb.org/docsets/love2d.lua" -O "${XDG_DATA_HOME}/fennel-ls/docsets/love2d.lua"
HERE

COPY --from=builder --chmod=0755 /fennel/fennel /fennel-ls/fennel-ls /fnlfmt/fnlfmt /usr/local/bin/
COPY --from=builder --chmod=0644 /faith/faith.lua /usr/local/share/lua/5.1/
