% Rules for https://github.com/langchain-ai/langgraph, checked against commit 88bcebd3ffcc.
% All of them are general rules: the project's own instructions do not state them.
exclude("**/examples/*").
exclude("**/docs/*").

% General rule
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow exceptions silently").
why("no-swallowed-errors", "General rule. Empty except blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or re-raise the exception.").
applies("no-swallowed-errors", "libs/*.py").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, python).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval or exec").
why("no-eval", "General rule. Dynamic code evaluation executes arbitrary code.").
fix("no-eval", "Use structured parsing instead.").
applies("no-eval", "libs/*.py").
scope("no-eval", M) :- module(M, _, python).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.py").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).

% General rule
rule("no-duplicate-functions", warn).
title("no-duplicate-functions", "Avoid duplicate function bodies").
why("no-duplicate-functions", "General rule. Copied logic drifts when only one copy is updated.").
fix("no-duplicate-functions", "Share a helper function.").
applies("no-duplicate-functions", "libs/*.py").
sizable(F, H) :- body(F, H, N), N >= 10, def(F, _, _, _).
scope("no-duplicate-functions", F) :- body(F, _, _).
violation("no-duplicate-functions", F, At) :- sizable(F, H), sizable(G, H), F > G, def(F, _, _, At).
