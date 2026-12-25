% Rules for https://github.com/pydantic/pydantic-ai, checked against commit 283db2370f82.
% 1 of 4 rules quotes the project's own instructions. The others are general rules.

% General rule
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow exceptions silently").
why("no-swallowed-errors", "General rule. Empty except blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or re-raise the exception.").
applies("no-swallowed-errors", "pydantic_ai_slim/*.py").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, python).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "tests/*.py").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval()").
why("no-eval", "General rule. eval() executes arbitrary code.").
fix("no-eval", "Use structured parsing instead.").
applies("no-eval", "pydantic_ai_slim/*.py").
scope("no-eval", M) :- module(M, _, python).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% Source: https://github.com/pydantic/pydantic-ai/blob/283db2370f82da9a1102bec5f8d3a218f459828e/agent_docs/index.md#L14
rule("no-duplicate-functions", warn).
title("no-duplicate-functions", "Avoid duplicate function bodies").
why("no-duplicate-functions", "agent_docs/index.md: \"Extract duplicated logic into shared helpers after 2+ occurrences\". Duplicate bodies drift when only one copy is updated.").
fix("no-duplicate-functions", "Share a helper function.").
applies("no-duplicate-functions", "pydantic_ai_slim/*.py").
sizable(F, H) :- body(F, H, N), N >= 8, def(F, _, _, _).
scope("no-duplicate-functions", F) :- body(F, _, _).
violation("no-duplicate-functions", F, At) :- sizable(F, H), sizable(G, H), F > G, def(F, _, _, At).
