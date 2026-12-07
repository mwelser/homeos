# HomeOS build targets. Requires Go (version in go.mod) and, for `lint`, golangci-lint v2.

MODULE  := github.com/mwelser/homeos
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
LDFLAGS := -s -w -buildid= -X $(MODULE)/internal/buildinfo.Version=$(VERSION)
BIN     := bin

export CGO_ENABLED := 0

.PHONY: build test lint vuln fuzz repro clean

## build: build all binaries into ./bin (static, no cgo, reproducible flags)
build:
	go build -trimpath -ldflags '$(LDFLAGS)' -o $(BIN)/ ./cmd/...

## test: run all tests with the race detector (the race detector needs cgo)
test:
	CGO_ENABLED=1 go test -race ./...

## lint: formatting, vet and golangci-lint
lint:
	@test -z "$$(gofmt -l .)" || (echo "gofmt needed:"; gofmt -l .; exit 1)
	go vet ./...
	golangci-lint run

## vuln: check dependencies and standard library for known vulnerabilities
vuln:
	go run golang.org/x/vuln/cmd/govulncheck@latest ./...

## fuzz: run every fuzz target for FUZZTIME (default 30s)
FUZZTIME ?= 30s
fuzz:
	@for pkg in $$(go list ./...); do \
	  for f in $$(go test -list '^Fuzz' $$pkg | grep '^Fuzz' || true); do \
	    echo "fuzz $$pkg $$f"; go test -run '^$$' -fuzz "^$$f$$" -fuzztime $(FUZZTIME) $$pkg || exit 1; \
	  done; \
	done

## repro: build twice in separate directories and compare checksums
repro:
	rm -rf $(BIN)/repro-a $(BIN)/repro-b
	$(MAKE) build BIN=$(BIN)/repro-a
	$(MAKE) build BIN=$(BIN)/repro-b
	cd $(BIN)/repro-a && sha256sum * > ../repro-a.sha256
	cd $(BIN)/repro-b && sha256sum * > ../repro-b.sha256
	diff $(BIN)/repro-a.sha256 $(BIN)/repro-b.sha256
	@echo "reproducible: identical binaries"

clean:
	rm -rf $(BIN)
