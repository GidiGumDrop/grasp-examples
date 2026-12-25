% Rules for https://github.com/sveltejs/svelte, checked against commit 25b9f812c7b3.
% All of them are general rules: the project's own instructions do not state them.
exclude("**/node_modules/*").
exclude("**/dist/*").
exclude("**/examples/*").
exclude("**/docs/*").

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
title("no-eval", "Do not use eval or new Function").
why("no-eval", "General rule. Dynamic code evaluation bypasses static checks.").
fix("no-eval", "Use explicit code or structured parsing.").
applies("no-eval", "packages/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-any", warn).
title("no-any", "Avoid untyped any").
why("no-any", "General rule. Using any disables type checking.").
fix("no-any", "Use unknown or a concrete generic type.").
applies("no-any", "packages/*.ts").
scope("no-any", M) :- module(M, _, typescript).
violation("no-any", M, at(P, L, C)) :- dynamic(at(P, L, C), any), module(M, P, typescript).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, typescript).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, typescript).
