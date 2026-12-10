# Kong Gateway OSS Playground

[![GitHub License](https://img.shields.io/github/license/Toshiharu-Konuma-sti/hands-on-kong-oss?style=flat-square)](https://github.com/Toshiharu-Konuma-sti/hands-on-kong-oss/blob/main/LICENSE)
[![GitHub last commit](https://img.shields.io/github/last-commit/Toshiharu-Konuma-sti/hands-on-kong-oss?style=flat-square)](https://github.com/Toshiharu-Konuma-sti/hands-on-kong-oss/commits)
[![Docker](https://img.shields.io/badge/Docker-Container-blue?style=flat-square&logo=docker&logoColor=white)](https://www.docker.com/)
[![Kong](https://img.shields.io/badge/Kong%20Gateway-OSS-003459?style=flat-square&logo=kong&logoColor=white)](https://konghq.com/)
[![decK](https://img.shields.io/badge/decK-Declarative%20Config-1155CB?style=flat-square&logo=kong&logoColor=white)](https://docs.konghq.com/deck/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?style=flat-square&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-Rate%20Limiting-DC382D?style=flat-square&logo=redis&logoColor=white)](https://redis.io/)
[![Ollama](https://img.shields.io/badge/Ollama-Local%20LLM-000000?style=flat-square&logo=ollama&logoColor=white)](https://ollama.com/)
[![Lua](https://img.shields.io/badge/Lua-Custom%20Plugin-2C2D72?style=flat-square&logo=lua&logoColor=white)](https://www.lua.org/)

> **Practical resources and Docker configurations for hands-on learning of API gateway fundamentals, authentication, traffic control, custom plugin development, and AI gateway using Kong Gateway OSS.**

## 📖 Overview

This repository is a comprehensive starter kit designed for hands-on learning of **Kong Gateway (OSS) and API management**.  
By leveraging Docker Compose and decK, you can instantly spin up a fully configured API gateway environment on your local machine to experiment with request/response transformation, various authentication methods (Basic / HMAC / JWT / API Key / OAuth 2.0), rate limiting, custom Lua plugin development, and proxying requests to a local LLM as an AI gateway.

### 🚀 Tech Stack

- **Kong Gateway (OSS)**: Core API gateway handling routing, authentication, traffic control, and transformations.
- **Kong Manager OSS**: Web UI for browsing and managing gateway entities (services, routes, plugins, consumers).
- **decK**: Declarative configuration tool to sync gateway settings from YAML files (run as a container, no installation required).
- **PostgreSQL**: Database storing Kong Gateway configuration.
- **Redis / Redis Commander**: Shared counter store for the rate limiting plugin, and its Web UI.
- **Ollama**: Local LLM runtime (`qwen2.5:1.5b`) used as the upstream of the AI gateway (`ai-proxy` plugin).
- **Lua / Pongo**: Language and test framework for developing a custom Kong plugin.

## 🗂️ Repository Structure

```
.
├── container/          # Docker Compose files and the script to create/destroy containers
├── setup/              # decK state files (services / routes / plugins / consumers) and the setup script
│   └── tools/          # Helper script to generate HMAC Auth headers
└── development/
    └── plugin/
        └── my-1st-plugin/   # Custom plugin source (Lua), tests (Pongo), and its decK state file
```

## ⚡ Quick Start

> [!NOTE]
> A detailed step-by-step guide will be published as a blog article in the future.  
> Until then, you can try the hands-on with the steps below. All commands are run from the repository root.

**Table of Contents**

- [Prerequisites](#prerequisites)
- [1. Create containers](#1-create-containers)
- [2. Set up gateway configuration](#2-set-up-gateway-configuration)
- [3. Try the API gateway](#3-try-the-api-gateway)
- [4. Try authentication plugins](#4-try-authentication-plugins)
  - [Basic Auth](#basic-auth)
  - [HMAC Auth](#hmac-auth)
  - [JWT](#jwt)
  - [API Key](#api-key)
  - [OAuth 2.0 (Authorization Code Grant)](#oauth-20-authorization-code-grant)
  - [OAuth 2.0 (Client Credentials Grant)](#oauth-20-client-credentials-grant)
- [5. Try rate limiting](#5-try-rate-limiting)
- [6. Try a custom plugin](#6-try-a-custom-plugin)
- [7. Try the AI gateway](#7-try-the-ai-gateway)
- [8. Clean up](#8-clean-up)

### Prerequisites

- Docker / Docker Compose
- `curl`, `jq`, `openssl`

### 1. Create containers

```bash
# (Optional) Pre-download LLM models if `ollama pull` fails in unstable networks (resumable)
./container/BEFORE_CONTAINER_DOWNLOAD_MODELS.sh
./container/CREATE_CONTAINER.sh
```

`container/models` must already exist and be writable and accessible by your user.
Startup checks this before removing existing containers. Compose also disables
automatic creation of this bind-mount directory to prevent root-owned directories.
If you skip the optional pre-download, run `mkdir -p container/models` before
creating containers; missing GGUF files still fall back to `ollama pull`.

If `container/models` was previously created by Docker as root, check
`ls -ld container/models`. For a directory intended for your user, repair it with
`sudo chown "$(id -u):$(id -g)" container/models` before retrying.
The `down`, `list`, and `info` subcommands do not require the directory.

The script follows the log of `ollama-init` at the end. Press `Ctrl+C` once the model registration has finished.

| Tool | URL |
|---|---|
| Kong Gateway (Proxy) | http://localhost:8000 / https://localhost:8443 |
| Kong Admin API | http://localhost:8001 |
| Kong Manager OSS | http://localhost:8002 |
| Redis Commander | http://localhost:18081 |
| Ollama | http://localhost:11434 |

Other subcommands: `./container/CREATE_CONTAINER.sh down` (destroy), `list` (list containers), `info` (show URLs).

### 2. Set up gateway configuration

```bash
./setup/SETUP_HANDS-ON.sh
```

All decK state files (`*.yaml`) under `setup/` are validated and synced to Kong Gateway with `deck gateway sync`.

> [!WARNING]
> `deck gateway sync` deletes any entities that are not defined in the files. Re-running this script removes settings added manually (e.g. the custom plugin in step 6).

### 3. Try the API gateway

#### Basic routing and transformation

The upstream is the WordPress REST API of [SIOS Tech Lab](https://tech-lab.sios.jp/). Kong adds the `_fields` query string (request-transformer) and removes unnecessary response headers (response-transformer).

```bash
curl -v http://localhost:8000/wp-json/wp/v2/posts | jq
```

### 4. Try authentication plugins

All authentication routes are associated with the consumer `taro.sios`.

#### Basic Auth

```bash
curl -v -u abc:12345 http://localhost:8000/sios/techlab/basic-auth | jq
```

#### HMAC Auth

Generate the `Date` and `Authorization` headers with the helper script, then send the request with the generated `curl` command.

```bash
./setup/tools/my-hmac.sh
# Username    : abc
# Secret      : 12345
# Request URL : http://localhost:8000/sios/techlab/hmac-auth
# Method      : GET
# Body        : (empty)
```

#### JWT

```bash
b64() { openssl enc -base64 -A | tr '+/' '-_' | tr -d '='; }
H=$(printf '{"alg":"HS256","typ":"JWT"}' | b64)
P=$(printf '{"iss":"my-key"}' | b64)
S=$(printf '%s.%s' "$H" "$P" | openssl dgst -sha256 -hmac my-secret -binary | b64)
curl -v -H "Authorization: Bearer ${H}.${P}.${S}" http://localhost:8000/sios/techlab/jwt | jq
```

#### API Key

```bash
curl -v -H 'x-api-key: my-api-key' http://localhost:8000/sios/techlab/key-auth | jq
```

#### OAuth 2.0 (Authorization Code Grant)

The OAuth 2.0 plugin requires HTTPS, so use port `8443` (`-k` accepts the self-signed certificate).

```bash
BASE="https://localhost:8443/sios/techlab/oauth2-auth-code"
CTID="my-client-id"
CTST="my-client-secret"
SCOP="posts.read"
PVKY="my-provision-key"
USRN="taro.sios"

# 1. Get an authorization code (normally done by the backend after user authentication/consent)
AUTH_CODE=$(curl -sk ${BASE}/oauth2/authorize \
  --data "response_type=code" \
  --data "client_id=${CTID}" \
  --data "redirect_uri=http://localhost:8000/" \
  --data "authenticated_userid=${USRN}" \
  --data "scope=${SCOP}" \
  --data "provision_key=${PVKY}" \
  | jq . | tee /dev/stderr \
  | jq -r '.redirect_uri | capture("code=(?<code>[^&]+)").code')

# 2. Exchange the authorization code for an access token
ACTOKEN=$(curl -sk ${BASE}/oauth2/token \
  --data "grant_type=authorization_code" \
  --data "code=${AUTH_CODE}" \
  --data "client_id=${CTID}" \
  --data "client_secret=${CTST}" \
  | jq . | tee /dev/stderr \
  | jq -r '.access_token')

# 3. Call the API with the access token
curl -kv -H "Authorization: Bearer ${ACTOKEN}" ${BASE} | jq
```

#### OAuth 2.0 (Client Credentials Grant)

No user is involved, so the client gets an access token with its own credentials.

```bash
BASE="https://localhost:8443/sios/techlab/oauth2-client-cred"
CTID="my-client-id"
CTST="my-client-secret"
SCOP="posts.read"

# 1. Get an access token
ACTOKEN=$(curl -sk ${BASE}/oauth2/token \
  --data "grant_type=client_credentials" \
  --data "client_id=${CTID}" \
  --data "client_secret=${CTST}" \
  --data "scope=${SCOP}" \
  | jq . | tee /dev/stderr \
  | jq -r '.access_token')

# 2. Call the API with the access token
curl -kv -H "Authorization: Bearer ${ACTOKEN}" ${BASE} | jq
```

> [!NOTE]
> The OAuth 2.0 plugin only validates access tokens issued by Kong Gateway itself acting as the authorization server. It does not validate access tokens issued by external IdPs such as Entra ID or Keycloak.

### 5. Try rate limiting

Requests are limited to 5 per minute per IP address, with counters shared in Redis. From the 6th request on, Kong returns `HTTP 429`.

```bash
for i in $(seq 1 7); do
  curl -s -o /dev/null -D - http://localhost:8000/local/sample/rate-limiting \
    | grep -iE '^(HTTP|X-RateLimit-(Limit|Remaining)-Minute|Retry-After)'
  echo ---
done
```

### 6. Try a custom plugin

The custom plugin [`my-1st-plugin`](development/plugin/my-1st-plugin/) calls an external API in the response phase and sets the returned `url` value to a response header.  
Its plugin code is already loaded by Kong Gateway, but the plugin is intentionally **not** enabled by the setup script. Enable it on the route with `deck gateway apply` (run as a container, no installation required).

```bash
docker run --rm \
  --network intra-net \
  -v $(pwd)/development/plugin/my-1st-plugin/deck:/files \
  -w /files \
  -e DECK_KONG_ADDR=http://kong-gateway:8001 \
  kong/deck:latest gateway apply pg-my-1st-plugin.yaml
```

Check the response header added by the plugin. It may take a few seconds for the change to take effect.

```bash
curl -s -D - -o /dev/null http://localhost:8000/sios/techlab/my-1st-plugin | grep -iE '^(HTTP|X-Kong-MyPlugin)'
```

> [!TIP]
> Unlike `sync`, `deck gateway apply` only creates or updates the entities in the given file and never deletes other entities.

### 7. Try the AI gateway

The `ai-proxy` plugin proxies OpenAI-compatible chat requests to the local LLM on Ollama.

```bash
# Non-streaming
curl -v http://localhost:8000/ai/ollama/chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"AIの将来性について30字程度で教えて"}], "stream": false}' \
  | jq

# Streaming
curl -v http://localhost:8000/ai/ollama/chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"AIの将来性について30字程度で教えて"}], "stream": true}'
```

### 8. Clean up

```bash
./container/CREATE_CONTAINER.sh down
```
