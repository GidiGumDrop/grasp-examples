# grasp-examples

[grasp](https://github.com/GidiGumDrop/grasp) rules for 26 well-known open source projects: 156 rules in all.

87 of them quote a sentence from the project's own `AGENTS.md`, `CLAUDE.md`, review checklists or contributing
guides. The other 69 are **general rules**, such as "do not swallow errors", which the project's instructions do not state.
Each rule in the `.lp` files says which it is. A sourced rule links the exact line, and says so where it checks more
or less than the sentence asks.

A finding is a place to look at, not a defect. The project may have a good reason for that code.

These packs are examples. The projects did not write them and do not endorse them. The repository holds only rules and
small made-up `good-*` and `bad-*` fixtures, no code from the projects.

## Start with these

### [`uv/`](uv/): 5 of 6 rules quote uv

> PREFER `#[expect()]` over `[allow()]` if clippy must be disabled

[AGENTS.md, line 30](https://github.com/astral-sh/uv/blob/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md#L30), checked by `prefer-expect-over-allow`. It reports the first and accepts the second:

```rust
#[allow(dead_code)]
fn f() {}
```

```rust
#[expect(dead_code)]
fn f() {}
```

### [`polar/`](polar/): 43 of 47 rules quote Polar

> Never call `session.commit()`

[server/AGENTS.md, line 155](https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L155), checked by `no-session-commit`. It follows the session through other objects, so it reports the first and accepts the second:

```python
async def create(session: AsyncSession):
    repository = ThingRepository.from_session(session)
    await repository.session.commit()
```

```python
async def create(session: AsyncSession):
    await session.flush()
```

### [`zod/`](zod/): 3 of 4 rules quote Zod

> Never branch on specific schema types in shared code.

[AGENTS.md, line 45](https://github.com/colinhacks/zod/blob/a68a1aee7b3b4c189bac19680dd6f0a1ac9e9e9f/AGENTS.md#L45), checked by `no-branch-on-schema-type`. It reports the first and accepts the second:

```typescript
export function f(def: any) { return def.type === "optional"; }
```

```typescript
export function f(def: any) { return def.optin === "optional"; }
```

### [`caddy/`](caddy/): 5 of 7 rules quote Caddy

> don't store contexts in structs

[AGENTS.md, line 96](https://github.com/caddyserver/caddy/blob/5e8b49ad6fd12e6509f48b92b66b8c1416917f09/AGENTS.md#L96), checked by `no-context-in-struct`. It reports the first and accepts the second:

```go
type S struct { ctx context.Context }
```

```go
type S struct { name string }
func (s *S) Run(ctx context.Context) {}
```

## All other packs

"Sourced" counts the rules that quote the project. The commit is the one the quotes were checked against.

| Pack | Project | Language | Rules | Sourced | Commit |
|---|---|---|---:|---:|---|
| [`biome/`](biome/) | [biomejs/biome](https://github.com/biomejs/biome) | Rust | 3 | 1 | [`5aa4859`](https://github.com/biomejs/biome/tree/5aa48594520558a2d96cbf10a1795e0131bc2d88) |
| [`calcom/`](calcom/) | [calcom/cal.com](https://github.com/calcom/cal.com) | TypeScript | 4 | 2 | [`ae027bb`](https://github.com/calcom/cal.com/tree/ae027bb70e694e2d2c44569f398d6cbcee0389b1) |
| [`deno/`](deno/) | [denoland/deno](https://github.com/denoland/deno) | Rust | 3 | 2 | [`07205f3`](https://github.com/denoland/deno/tree/07205f38503f1c56fb2b385b7ab6a5369038f773) |
| [`excalidraw/`](excalidraw/) | [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw) | TypeScript | 4 | 1 | [`9743fa5`](https://github.com/excalidraw/excalidraw/tree/9743fa54f920249a594305c9306e8204b6dbeaf7) |
| [`fiber/`](fiber/) | [gofiber/fiber](https://github.com/gofiber/fiber) | Go | 4 | 1 | [`adf3c35`](https://github.com/gofiber/fiber/tree/adf3c354ad9f5fd39f330cb83f809c271a05e061) |
| [`gh-cli/`](gh-cli/) | [cli/cli](https://github.com/cli/cli) | Go | 3 | 1 | [`6fa5b58`](https://github.com/cli/cli/tree/6fa5b58fbc9b54cb7fd57e63ad6315864467598b) |
| [`gitea/`](gitea/) | [go-gitea/gitea](https://github.com/go-gitea/gitea) | Go | 4 | 0 | [`0842f7f`](https://github.com/go-gitea/gitea/tree/0842f7fc0ca554fd18565ea7cd6d240182511f3c) |
| [`gstack/`](gstack/) | [garrytan/gstack](https://github.com/garrytan/gstack) | TypeScript | 11 | 8 | [`6c7cbe3`](https://github.com/garrytan/gstack/tree/6c7cbe33ea3b2b79799c6a38b6604b89a47fe9ca) |
| [`langgraph/`](langgraph/) | [langchain-ai/langgraph](https://github.com/langchain-ai/langgraph) | Python | 4 | 0 | [`88bcebd`](https://github.com/langchain-ai/langgraph/tree/88bcebd3ffcc98d1ddc0ec80ce65283b8f43e99e) |
| [`mcp-servers/`](mcp-servers/) | [modelcontextprotocol/servers](https://github.com/modelcontextprotocol/servers) | TypeScript / Python | 3 | 1 | [`27190e1`](https://github.com/modelcontextprotocol/servers/tree/27190e142ff46b7795382ebdb54bff916d751726) |
| [`nushell/`](nushell/) | [nushell/nushell](https://github.com/nushell/nushell) | Rust | 3 | 2 | [`a08acc2`](https://github.com/nushell/nushell/tree/a08acc2ce7cfbedadae4f527fa62da0e577f7209) |
| [`opencode/`](opencode/) | [anomalyco/opencode](https://github.com/anomalyco/opencode) | TypeScript | 4 | 1 | [`0926bfd`](https://github.com/anomalyco/opencode/tree/0926bfd2a307b46bb2f28f98195cdcefdb1f9f55) |
| [`prisma/`](prisma/) | [prisma/prisma](https://github.com/prisma/prisma) | TypeScript | 6 | 2 | [`d12394d`](https://github.com/prisma/prisma/tree/d12394db0d669ea22699d6fee82f8a9f884b4642) |
| [`prometheus/`](prometheus/) | [prometheus/prometheus](https://github.com/prometheus/prometheus) | Go | 4 | 0 | [`032e10b`](https://github.com/prometheus/prometheus/tree/032e10b20723050d460ef9c273c4321e5af207b5) |
| [`pydantic-ai/`](pydantic-ai/) | [pydantic/pydantic-ai](https://github.com/pydantic/pydantic-ai) | Python | 4 | 1 | [`283db23`](https://github.com/pydantic/pydantic-ai/tree/283db2370f82da9a1102bec5f8d3a218f459828e) |
| [`ruff/`](ruff/) | [astral-sh/ruff](https://github.com/astral-sh/ruff) | Rust | 3 | 1 | [`5c566ac`](https://github.com/astral-sh/ruff/tree/5c566ac75960ffbe63d238671f735e645f99c2ff) |
| [`sqlfluff/`](sqlfluff/) | [sqlfluff/sqlfluff](https://github.com/sqlfluff/sqlfluff) | Python | 4 | 3 | [`3c668c7`](https://github.com/sqlfluff/sqlfluff/tree/3c668c7bdb748c841690ef5b805e605a2717d6f2) |
| [`svelte/`](svelte/) | [sveltejs/svelte](https://github.com/sveltejs/svelte) | JS / TypeScript | 4 | 0 | [`25b9f81`](https://github.com/sveltejs/svelte/tree/25b9f812c7b3e57ca7b35a4e7518ed5361a47b59) |
| [`tanstack-query/`](tanstack-query/) | [TanStack/query](https://github.com/TanStack/query) | TypeScript | 4 | 0 | [`40991b1`](https://github.com/TanStack/query/tree/40991b1632e48d50b43c0016fdf4253bd78bc62e) |
| [`traefik/`](traefik/) | [traefik/traefik](https://github.com/traefik/traefik) | Go | 4 | 1 | [`65afa7e`](https://github.com/traefik/traefik/tree/65afa7ef5788e1bbbb4f2185d05ab6d473f06ee5) |
| [`trpc/`](trpc/) | [trpc/trpc](https://github.com/trpc/trpc) | TypeScript | 5 | 3 | [`cc24408`](https://github.com/trpc/trpc/tree/cc244082da130563811707d8d3bd0bbfef1c99dd) |
| [`valibot/`](valibot/) | [fabian-hiller/valibot](https://github.com/fabian-hiller/valibot) | TypeScript | 4 | 0 | [`80bf019`](https://github.com/fabian-hiller/valibot/tree/80bf019bae6d60ddf3325678ea5278cfc3fe002c) |

## Run them

```bash
grasp test --rules ./uv                  # check the rules against their fixtures
grasp check --rules ./uv /path/to/uv     # check a clone of the project
```

## License

Apache License 2.0 (see [LICENSE](LICENSE)).
