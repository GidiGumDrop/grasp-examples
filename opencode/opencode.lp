% Derived from anomalyco/opencode AGENTS.md

rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "packages/*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

rule("no-eval", error).
title("no-eval", "Do not evaluate dynamic code strings").
why("no-eval", "eval() and new Function() bypass static checks.").
fix("no-eval", "Replace dynamic evaluation with explicit code.").
applies("no-eval", "packages/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, typescript).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, typescript).

rule("no-client-imports-server", error).
title("no-client-imports-server", "Client runtime code may not import Core or Server").
why("no-client-imports-server", "AGENTS.md requires Client to depend only on Schema and Protocol.").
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
