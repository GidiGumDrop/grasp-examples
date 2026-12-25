% Rules for https://github.com/anomalyco/opencode, checked against commit 0926bfd2a307.
% 1 of 4 rules quotes the project's own instructions. The others are general rules.

% General rule
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "General rule. Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "packages/*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

% General rule
rule("no-eval", error).
title("no-eval", "Do not evaluate dynamic code strings").
why("no-eval", "General rule. eval() and new Function() bypass static checks.").
fix("no-eval", "Replace dynamic evaluation with explicit code.").
applies("no-eval", "packages/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, typescript).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, typescript).

% Source: https://github.com/anomalyco/opencode/blob/0926bfd2a307b46bb2f28f98195cdcefdb1f9f55/AGENTS.md#L3
rule("no-client-imports-server", error).
title("no-client-imports-server", "Client runtime code may not import Core or Server").
why("no-client-imports-server", "AGENTS.md: \"Client runtime code may depend on Schema and Protocol but never Core or Server\". Client code must not pull in server code.").
fix("no-client-imports-server", "Move shared types to Schema or Protocol.").
applies("no-client-imports-server", "packages/client/src/*.ts").
client_mod(M) :- module(M, _, typescript), segment(M, "client"), segment(M, "packages").
banned_dep("@opencode/server").
banned_dep("@opencode/core").
banned_dep("@opencode-ai/server").
banned_dep("@opencode-ai/core").
scope("no-client-imports-server", M) :- client_mod(M).
violation("no-client-imports-server", (M, S), At) :-
    client_mod(M),
    import_source(M, S, At),
    banned_dep(S).
