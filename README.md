# Go Build Tools

`go-build-tools` is a Go-based Makefile utility designed to automate the development environment setup for projects.

Its main goal is to automate the installation of common tools used in Go development, such as protocol buffers, linting 
and mocks. It also provides a simple set of targets to cover the most common build, test and release scenarios.
It can be used locally or as part of a CI pipeline.

It also includes a set of GitHub workflows to automate the release process.

## Features

- **Linting**: Runs `golangci-lint` on all Go source files using a strict configuration file.
- **Testing**: Runs all Go tests with coverage.
- **Release**: Creates a GitHub release with the compiled binaries.
- **Protoc Generation**: Fetches the official `protoc` compiler release from GitHub and compiles your protocol buffers.
- **Mock Generation**: Generates mocks using `gomock` and `gomockhandler` for Go interfaces.
- **Dependencies**: `make vuln` runs `govulncheck`, and `make licenses` refuses a dependency, direct or indirect, whose license is not allowed.
- **Code Formatting**: Runs `gofmt` on all Go source files.
- **CI Workflows**: GitHub Actions workflows to automate the release process that can be found in the `.github/workflows` directory.
They can be imported into your own GitHub workflows.

## Prerequisites

- **Go**: You need at least Go 1.26.
- **Make**: Make is required to run the Makefile.

## Installation

You can install these tools by cloning the repository as submodule in your project:

```bash
git submodule add https://github.com/Drathveloper/go-build-tools .parent
```

Then you can include the Makefile in your project:

```Makefile
PARENT_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

include $(PARENT_DIR).parent/parent.mk

# Override variables here
SOURCE.DIR   := ./
```

## Variables:

The following variables can be overridden in your Makefile:

### Directories
- SRC.DIR: The root directory containing the source code.
- BIN.DIR: The directory where the compiled binaries will be placed.
- REPORTS.DIR: The directory where the test reports will be placed.
- LINT.CONFIG: The path to the linting configuration file.
- PB.DIR: The directory where the protocol buffers are located.
- SERVICE_NAME: The name of the service.

### Dependencies
- LICENSES.ALLOWED: The licenses a dependency may have, comma separated. Default: Apache-2.0,BSD-2-Clause,BSD-3-Clause,ISC,MIT
- LICENSES.IGNORE: The packages that are not looked at, by prefix. Default: the module's own

### Tools Versions
GOMOCK.VERSION: Gomock version. Default: 0.6.0
GOMOCKHANDLER.VERSION: Gomockhandler version. Default: 1.7.0
GOLANGCI_LINT.VERSION: GolangCI lint version. Default: v2.16.0
PROTOC.VERSION: Protoc compiler version. Default: 37.1
PROTOC_GEN.VERSION: Protoc gen plugin version. Default: v1.36.12
PROTOC_GEN_GRPC.VERSION: Protoc gen gRPC plugin version. Default: v1.6.2
GOVULNCHECK.VERSION: Govulncheck version. Default: v1.11.0
GO_LICENSES.VERSION: Go-licenses version. Default: v2.0.1

## Workflow

```yaml
jobs:
  ci:
    uses: Drathveloper/go-build-tools/.github/workflows/golang_lib_workflow.yml@master
    with:
      before-test: docker compose up -d --wait postgres
      dependencies: true
    secrets:
      CODECOV_TOKEN: ${{ secrets.CODECOV_TOKEN }}
```

Every input is optional:

- go-version: The Go version. Default: the one in `go.mod`
- before-test: Shell commands run before `make test`, such as the ones that start a database. Default: none
- codecov: Whether the coverage is sent to Codecov. It is kept as an artifact either way. Default: true
- dependencies: Whether `make vuln` and `make licenses` run too, in a job of their own. Default: false
- timeout-minutes: How long each job may take. Default: 30
