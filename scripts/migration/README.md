# MySQL Migration

Managed with [`golang-migrate/migrate`](https://github.com/golang-migrate/migrate).

## Convention

- File name: `{timestamp}_{slug}.{up|down}.sql` — e.g.
  `20260511000001_init_user.up.sql`.
- Every change must ship an `up` + a matching `down`.
- Sharded families (`message_{00..15}`, `user_msg_inbox_{00..15}`) MUST be
  created in a single migration file, not split 16-ways.

## Usage

```bash
make migrate              # apply all pending
make migrate.down         # roll back one step
make migrate.version      # show current version
```

Under the hood: `make up` must be running first so MySQL is up.

## Current baseline (M0)

| # | File | Tables |
|---|---|---|
| 1 | `20260511000001_init_user`        | `user` |
| 2 | `20260511000002_init_friend`      | `friend` |
| 3 | `20260511000003_init_group`       | `group_info`, `group_member` |
| 4 | `20260511000004_init_conversation`| `conversation` |
| 5 | `20260511000005_init_read_pointer`| `read_pointer` |
| 6 | `20260511000006_init_message_shards` | `message_00 .. message_15` |
| 7 | `20260511000007_init_inbox_shards`   | `user_msg_inbox_00 .. user_msg_inbox_15` |

All indexes follow `docs/arch.md §3`.
