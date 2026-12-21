% Derived from langchain-ai/langgraph AGENTS.md
exclude("**/examples/*").
exclude("**/docs/*").

rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow exceptions silently").
why("no-swallowed-errors", "Empty except blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or re-raise the exception.").
applies("no-swallowed-errors", "libs/*.py").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, python).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

rule("no-eval", error).
title("no-eval", "Do not use eval or exec").
why("no-eval", "Dynamic code evaluation executes arbitrary code.").
fix("no-eval", "Use structured parsing instead.").
applies("no-eval", "libs/*.py").
scope("no-eval", M) :- module(M, _, python).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.py").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).

rule("no-duplicate-functions", warn).
title("no-duplicate-functions", "Avoid duplicate function bodies").
why("no-duplicate-functions", "AGENTS.md favors one way to do each thing; duplicate bodies drift.").
fix("no-duplicate-functions", "Share a helper function.").
applies("no-duplicate-functions", "libs/*.py").
sizable(F, H) :- body(F, H, N), N >= 10, def(F, _, _, _).
scope("no-duplicate-functions", F) :- body(F, _, _).
violation("no-duplicate-functions", F, At) :- sizable(F, H), sizable(G, H), F > G, def(F, _, _, At).
