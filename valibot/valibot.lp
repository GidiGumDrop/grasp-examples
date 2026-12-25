% Rules for https://github.com/fabian-hiller/valibot, checked against commit 80bf019bae6d.
% All of them are general rules: the project's own instructions do not state them.

% General rule
rule("no-any", warn).
title("no-any", "Avoid TypeScript any").
why("no-any", "General rule. Using any disables type checking in a schema validation library.").
fix("no-any", "Use unknown or a concrete generic type.").
applies("no-any", "library/src/*.ts").
scope("no-any", M) :- module(M, P, typescript), not within(P, "test").
violation("no-any", M, at(P, L, C)) :- dynamic(at(P, L, C), any), module(M, P, typescript), not within(P, "test").

% General rule
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "General rule. Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle or rethrow the error.").
applies("no-swallowed-errors", "library/src/*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "General rule. Dynamic code evaluation breaks CSP and complicates auditing.").
fix("no-eval", "Replace dynamic evaluation with explicit code.").
applies("no-eval", "library/src/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "library/src/*.test.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, typescript).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, typescript).
