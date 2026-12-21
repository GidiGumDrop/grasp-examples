# grasp-examples

Real-world rule packs derived from published `AGENTS.md` / `CLAUDE.md` rules, `.agents/rules/*.mdc`, and review checklists, tested with [grasp](https://github.com/GidiGumDrop/grasp) (Apache-2.0).

No target repository source code is included in this repository. Each directory contains only `.lp` rules and tiny synthetic `good-*` / `bad-*` fixtures.

## Packs (26 repositories)

| Directory | Target repo | Language | Rules | Latest verified audit |
|---|---|---|---:|---|
| [`biome/`](biome/) | [biomejs/biome](https://github.com/biomejs/biome) | Rust | 3 | `5aa48594`: 1,084 `unwrap`, 44 `#[ignore]` (`13.6s / 333 MB`) |
| [`caddy/`](caddy/) | [caddyserver/caddy](https://github.com/caddyserver/caddy) | Go | 7 | `5e8b49a`: 1 empty err, 4 `log.Printf`, 21 ctx-in-struct (`1.1s / 60 MB`) |
| [`calcom/`](calcom/) | [calcom/cal.com](https://github.com/calcom/cal.com) | TypeScript | 4 | `ae027bb`: 444 `any`, 0 UI barrel imports, 21 empty catches (`3.6s / 100 MB`) |
| [`deno/`](deno/) | [denoland/deno](https://github.com/denoland/deno) | Rust | 3 | `07205f38`: 3,200 `unwrap`, 3,011 `unsafe`, 6 `#[ignore]` (`10.9s / 441 MB`) |
| [`excalidraw/`](excalidraw/) | [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw) | TypeScript | 4 | `9743fa5`: 464 `any`, 42 skipped, 5 empty catches (`1.7s / 86 MB`) |
| [`fiber/`](fiber/) | [gofiber/fiber](https://github.com/gofiber/fiber) | Go | 4 | `adf3c35`: 219 tests without `t.Parallel()`, 29 skipped (`2.2s / 100 MB`) |
| [`gh-cli/`](gh-cli/) | [cli/cli](https://github.com/cli/cli) | Go | 3 | `6fa5b58`: 20 skipped tests, 165 panics incl. gen/tests (`2.1s / 46 MB`) |
| [`gitea/`](gitea/) | [go-gitea/gitea](https://github.com/go-gitea/gitea) | Go | 4 | `0842f7f`: 111 panics, 25 ctx-in-struct, 22 skipped (`3.7s / 70 MB`) |
| [`gstack/`](gstack/) | [garrytan/gstack](https://github.com/garrytan/gstack) | TypeScript | 11 | `6c7cbe3`: 658 prod swallowed catches, 197 bare tests (`15.7s / 377 MB`) |
| [`langgraph/`](langgraph/) | [langchain-ai/langgraph](https://github.com/langchain-ai/langgraph) | Python | 4 | `88bcebd`: 75 dup bodies, 72 swallowed excepts, 6 skipped (`2.6s / 148 MB`) |
| [`mcp-servers/`](mcp-servers/) | [modelcontextprotocol/servers](https://github.com/modelcontextprotocol/servers) | TypeScript / Python | 3 | `27190e1`: 41 swallowed catches, 7 skipped tests (`0.96s / 52 MB`) |
| [`nushell/`](nushell/) | [nushell/nushell](https://github.com/nushell/nushell) | Rust | 3 | `a08acc2`: 193 `unwrap`, 142 `unsafe`, 25 `#[ignore]` (`3.3s / 106 MB`) |
| [`opencode/`](opencode/) | [anomalyco/opencode](https://github.com/anomalyco/opencode) | TypeScript | 4 | `0926bfd2`: 0 client-imports-server, 79 swallowed catches (`46.6s / 752 MB`) |
| [`polar/`](polar/) | [polarsource/polar](https://github.com/polarsource/polar) (`server/`) | Python | 47 | `5c34d7c`: 29/41 rules violated, 1,806 findings (`12.7s / 425 MB`) |
| [`prisma/`](prisma/) | [prisma/prisma](https://github.com/prisma/prisma) | TypeScript | 6 | `d12394db`: 399 `node:path`, 436 barrels, 51 empty catches, 1,235 dupes (`12.0s / 290 MB`) |
| [`prometheus/`](prometheus/) | [prometheus/prometheus](https://github.com/prometheus/prometheus) | Go | 4 | `032e10b`: 285 panics, 47 skipped, 17 ctx-in-struct (`3.2s / 88 MB`) |
| [`pydantic-ai/`](pydantic-ai/) | [pydantic/pydantic-ai](https://github.com/pydantic/pydantic-ai) | Python | 4 | `283db23`: 198 swallowed excepts, 35 eval/exec, 501 dupes (`35.0s / 789 MB`) |
| [`ruff/`](ruff/) | [astral-sh/ruff](https://github.com/astral-sh/ruff) | Rust | 3 | `5c566ac`: 956 `unwrap`, 10 `#[ignore]` (`5.6s / 217 MB`) |
| [`sqlfluff/`](sqlfluff/) | [sqlfluff/sqlfluff](https://github.com/sqlfluff/sqlfluff) | Python | 4 | `3c668c7`: 12 `SQLParseError` raises, 3 layer imports (`2.9s / 128 MB`) |
| [`svelte/`](svelte/) | [sveltejs/svelte](https://github.com/sveltejs/svelte) | JS / TypeScript | 4 | `25b9f81`: 269 `any`, 31 empty catches, 12 skipped (`1.3s / 49 MB`) |
| [`tanstack-query/`](tanstack-query/) | [TanStack/query](https://github.com/TanStack/query) | TypeScript | 4 | `40991b1`: 306 `any`, 15 empty catches (`1.8s / 81 MB`) |
| [`traefik/`](traefik/) | [traefik/traefik](https://github.com/traefik/traefik) | Go | 4 | `65afa7e`: 2 ctx-in-struct, 19 non-zerolog, 98 panics (`2.2s / 144 MB`) |
| [`trpc/`](trpc/) | [trpc/trpc](https://github.com/trpc/trpc) | TypeScript | 5 | `cc24408`: 0/655 `no-test-hooks` vs 24/701 optional params (`1.0s / 59 MB`) |
| [`uv/`](uv/) | [astral-sh/uv](https://github.com/astral-sh/uv) | Rust | 6 | 6/6 rules violated, 1,033 findings (`8.0s / 279 MB`) |
| [`valibot/`](valibot/) | [fabian-hiller/valibot](https://github.com/fabian-hiller/valibot) | TypeScript | 4 | `80bf019`: 0 in `library/src/`, 20 `any[]` in codemod (`1.2s / 38 MB`) |
| [`zod/`](zod/) | [colinhacks/zod](https://github.com/colinhacks/zod) | TypeScript | 4 | `a68a1ae`: 17 `def.type` branches (`0.84s / 57 MB`) |

## Run locally

```bash
grasp test --rules ./prisma
grasp check --rules ./prisma /path/to/prisma
```

## License

Apache License 2.0 (see [LICENSE](LICENSE)).
