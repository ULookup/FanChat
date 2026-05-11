# Local Dev — docker-compose

`deploy/compose/docker-compose.yml` brings up every runtime dependency
FanChat needs for local development.

## Services & default endpoints

All ports bind to `127.0.0.1` to avoid exposing dev data to the LAN.

| Service       | Port(s)            | Default credentials                  | Web UI                  |
|---------------|--------------------|--------------------------------------|-------------------------|
| MySQL 8.0     | 3306               | `fanchat` / `fanchat` (db: fanchat)  | —                       |
| Redis 7       | 6379               | (no auth)                            | —                       |
| Kafka 7 KRaft | 9092               | PLAINTEXT                            | —                       |
| Elasticsearch | 9200               | xpack disabled                       | `http://127.0.0.1:9200` |
| MinIO         | 9000 (S3) / 9001   | `minioadmin` / `minioadmin`          | `http://127.0.0.1:9001` |
| etcd v3.5     | 2379 (client) / 2380 | (no auth)                          | —                       |
| Jaeger        | 16686 / 4317 / 4318 | —                                   | `http://127.0.0.1:16686` |
| Prometheus    | 9090               | —                                    | `http://127.0.0.1:9090`  |
| Grafana       | 3000               | `admin` / `admin`                    | `http://127.0.0.1:3000`  |

> **Canal is intentionally not in compose.** It is wired in M4 when the
> `binlog.sync` pipeline lands. Until then the broker is unused.

## Usage

```bash
make up            # docker compose up -d
make down          # docker compose down (keeps volumes)
make logs          # follow all services
make compose-config  # validate docker-compose.yml syntax
```

Data is persisted to `deploy/compose/data/` (git-ignored). To start fresh:

```bash
make down
rm -rf deploy/compose/data
make up
```

## Health

Every service declares a `healthcheck`. Kafka / ES take ~30s to turn
`healthy`; wait for green before running `make migrate`:

```bash
docker compose -f deploy/compose/docker-compose.yml ps
```

## Known port collisions

If you run another MySQL/Redis/ES locally, stop it first or edit the port
mappings in `docker-compose.yml`. The `PORT` env var in `app/*/config.yaml`
can be used to move service ports as well.
