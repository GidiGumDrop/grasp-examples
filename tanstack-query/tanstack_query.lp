% Derived from tanstack-query AGENTS.md
exclude("**/node_modules/*").
exclude("**/dist/*").
exclude("**/examples/*").
exclude("**/docs/*").

rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "packages/*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "Dynamic code evaluation bypasses static checks.").
fix("no-eval", "Use explicit code or structured parsing.").
applies("no-eval", "packages/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

rule("no-any", warn).
title("no-any", "Avoid untyped any").
why("no-any", "Using any disables type checking.").
fix("no-any", "Use unknown or a concrete generic type.").
applies("no-any", "packages/*.ts").
scope("no-any", M) :- module(M, _, typescript).
violation("no-any", M, at(P, L, C)) :- dynamic(at(P, L, C), any), module(M, P, typescript).

rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, typescript).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, typescript).
