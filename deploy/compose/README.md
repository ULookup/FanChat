# Local Dev — docker-compose

在 M0 脚手架阶段，由 scaffold-engineer Agent 完成 `docker-compose.yml`，拉起以下依赖：

| 组件 | 端口 | 说明 |
|---|---|---|
| MySQL 8.0 | 3306 | 主库 |
| Redis Cluster | 7000-7005 | 3 主 3 从；或 standalone 6379 起步 |
| Kafka + Zookeeper (或 KRaft) | 9092 | 单机 3 分区起步 |
| Elasticsearch 8 | 9200 | 单节点 |
| MinIO | 9000 / 9001 | S3 兼容 |
| etcd | 2379 | 单节点 |
| Canal | 11111 | binlog 订阅 |
| Jaeger | 16686 | 链路追踪 |
| Prometheus + Grafana | 9090 / 3000 | 可选 |

启动：

```bash
make up
```

停止：

```bash
make down
```
