# grasp-examples

Real-world rule packs derived from published `AGENTS.md` / `CLAUDE.md` rules and review checklists, tested with [grasp](https://github.com/GidiGumDrop/grasp) (Apache-2.0).

No target repository source code is included in this repository. Each directory contains only `.lp` rules and tiny synthetic `good-*` / `bad-*` fixtures.

## Existing packs

| Directory | Target repo | Language | Rules |
|---|---|---|---:|
| [`caddy/`](caddy/) | [caddyserver/caddy](https://github.com/caddyserver/caddy) | Go | 7 |
| [`gstack/`](gstack/) | [garrytan/gstack](https://github.com/garrytan/gstack) | TypeScript | 11 |
| [`polar/`](polar/) | [polarsource/polar](https://github.com/polarsource/polar) (`server/`) | Python | 47 |
| [`trpc/`](trpc/) | [trpc/trpc](https://github.com/trpc/trpc) | TypeScript | 5 |
| [`uv/`](uv/) | [astral-sh/uv](https://github.com/astral-sh/uv) | Rust | 6 |
| [`zod/`](zod/) | [colinhacks/zod](https://github.com/colinhacks/zod) | TypeScript | 4 |

## Run locally

```bash
grasp test --rules ./caddy
grasp check --rules ./caddy /path/to/caddy
```

## License

Apache License 2.0 (see [LICENSE](LICENSE)).
