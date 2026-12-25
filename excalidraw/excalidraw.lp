% Rules for https://github.com/excalidraw/excalidraw, checked against commit 9743fa54f920.
% 1 of 4 rules quotes the project's own instructions. The others are general rules.
exclude("**/node_modules/*").
exclude("**/dist/*").
exclude("**/locales/*").

% Source: https://github.com/excalidraw/excalidraw/blob/9743fa54f920249a594305c9306e8204b6dbeaf7/.github/copilot-instructions.md#L36
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", ".github/copilot-instructions.md: \"Always log errors with contextual information\". Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "packages/*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "General rule. Dynamic code evaluation bypasses CSP and static review.").
fix("no-eval", "Replace dynamic evaluation with structured parsing.").
applies("no-eval", "packages/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-any", warn).
title("no-any", "Avoid untyped any").
why("no-any", "General rule. Using any disables type checking.").
fix("no-any", "Use unknown or a concrete type.").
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
