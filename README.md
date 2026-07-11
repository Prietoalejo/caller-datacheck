# caller-datacheck
# Datacheck Caller V2 — Backend

Backend en Go del sistema de telefonía automatizada, IA y procesamiento de datos Datacheck Caller.

## Stack

- Go 1.23
- `net/http` nativo (sin framework de router)
- MySQL (`database/sql` + `go-sql-driver/mysql`)
- Docker (multi-stage build, `golang:1.23-alpine` → `scratch`)

## Variables de entorno

Copia la plantilla y complétala:

```bash
cp .env.example .env
```

| Variable | Descripción | Default |
|---|---|---|
| `APP_ENV` | `development` / `staging` / `production` | `development` |
| `HTTP_PORT` | Puerto donde escucha el binario Go | `30021` |
| `DB_HOST` | Host de la base de datos MySQL | *(requerido)* |
| `DB_PORT` | Puerto de la base de datos | `3306` |
| `DB_USER` | Usuario de MySQL | *(requerido)* |
| `DB_PASSWORD` | Password de MySQL | *(requerido)* |
| `DB_NAME` | Nombre del schema | *(requerido)* |

## Cómo correr el proyecto

### Local (sin Docker)

```bash
cd backend
export $(grep -v '^#' .env | xargs)
go run ./cmd/server/main.go
```

### Docker

```bash
docker compose up --build
```

## Verificar que funciona

```
GET /health
```

```json
{"status": "ok", "database": "ok"}
```

- Local: `http://localhost:30021/health`
- Docker: `http://localhost:30022/health`