IMAGE := localhost/hexlights-dev:latest

RUNNER := podman

LOVE_VERSION := 11.5
FENNEL_VERSION := 1.6.1
FENNEL_LS_VERSION := main
FNLFMT_VERSION := 0.4.0
FAITH_VERSION := 0.2.1

define run
	$(RUNNER) run --rm --interactive $(if $(MAKE_TERMOUT),--tty,) \
	--network=none \
	--volume="$(CURDIR):$(CURDIR):ro,z" \
	--workdir "$(CURDIR)"
endef

.DELETE_ON_ERROR:

.PHONY: all
all: build

.PHONY: clean
clean: clean-release clean-deps


################################################################
# Development container image

.PHONY: image
image:
	$(RUNNER) build --file Containerfile \
	--build-arg=FENNEL_VERSION=$(FENNEL_VERSION) \
	--build-arg=FENNEL_LS_VERSION=$(FENNEL_LS_VERSION) \
	--build-arg=FNLFMT_VERSION=$(FNLFMT_VERSION) \
	--tag $(IMAGE)


################################################################
# Dependencies

lib:
	mkdir -p $@

LOVE_APPIMAGE := lib/love-$(LOVE_VERSION)-x86_64.AppImage
$(LOVE_APPIMAGE): | lib
	curl -sSLf https://github.com/love2d/love/releases/download/$(LOVE_VERSION)/love-$(LOVE_VERSION)-x86_64.AppImage -o $@
	chmod 0755 $@

LOVE := lib/love-$(LOVE_VERSION)/AppRun
LIB += $(LOVE)
$(LOVE): $(LOVE_APPIMAGE)
	cd lib && ./$(notdir $<) --appimage-extract
	rm -rf lib/love-$(LOVE_VERSION) && mv lib/squashfs-root lib/love-$(LOVE_VERSION)
	touch $@

LIB += lib/fennel.lua
lib/fennel.lua: | lib
	curl -sSLf https://fennel-lang.org/downloads/fennel-$(FENNEL_VERSION).lua -o $@

LIB += lib/faith.fnl
lib/faith.fnl: | lib
	curl -sSLf https://git.sr.ht/~technomancy/faith/blob/$(FAITH_VERSION)/faith.fnl -o $@

.PHONY: clean-deps
clean-deps:
	rm -rf lib


################################################################
# Release build

FENNELFILES := $(filter-out src/dev.fnl, $(wildcard src/*.fnl))
LUAFILES := conf.lua
ASSETFILES := $(wildcard assets/*)

OUTDIR := out

FENNELOUT := $(patsubst $(OUTDIR)/hexlights.lua,$(OUTDIR)/main.lua, \
	$(patsubst src/%.fnl,$(OUTDIR)/%.lua,$(FENNELFILES)))

COPYFILES = $(LUAFILES) $(ASSETFILES)
COPYOUT := $(COPYFILES:%=$(OUTDIR)/%)

FENNEL_FLAGS := --correlate --use-bit-lib --add-macro-path "src/release/?.fnlm;src/release/?/init.fnlm"

.PHONY: build
build: $(FENNELOUT) $(COPYOUT)

$(OUTDIR):
	mkdir -p $@

$(OUTDIR)/main.lua: src/hexlights.fnl | $(OUTDIR)
	$(run) $(IMAGE) fennel $(FENNEL_FLAGS) --compile $< > $@

$(OUTDIR)/%.lua: src/%.fnl | $(OUTDIR)
	$(run) $(IMAGE) fennel $(FENNEL_FLAGS) --compile $< > $@

$(COPYOUT): $(OUTDIR)/%: %
	install -D -m 0644 $< $@

.PHONY: clean-release
clean-release:
	rm -rf $(OUTDIR)


################################################################
# Development tools

LUALS_IMAGE := ghcr.io/bkhl/tool-images/lua-language-server:latest
LUALS_CACHE := $(or $(XDG_RUNTIME_DIR),$(TMPDIR),/tmp)/lua-language-server/$(notdir $(CURDIR))

.PHONY: test
test: $(LIB)
	$(LOVE) test $(ARGS)

.PHONY: run-dev
run-dev: $(LIB)
	$(LOVE) $(CURDIR)

.PHONY: run-release
run-release: build $(LOVE)
	$(LOVE) $(OUTDIR)

.PHONY: fennel-ls
fennel-ls:
	@exec $(run) $(IMAGE) fennel-ls

.PHONY: fnlfmt
fnlfmt:
	@exec $(run) $(IMAGE) fnlfmt /dev/stdin

$(LUALS_CACHE):
	install -d -m 0755 $@

LUALS_CACHE_ARGS := --env=LUALS_CACHE="$(LUALS_CACHE)" --volume="$(LUALS_CACHE):$(LUALS_CACHE):z"
.PHONY: lua-language-server
lua-language-server: $(LUALS_CACHE)
	@exec $(run) $(LUALS_CACHE_ARGS) $(LUALS_IMAGE) --metapath="$(LUALS_CACHE)/meta" --logpath="$(LUALS_CACHE)/log"
