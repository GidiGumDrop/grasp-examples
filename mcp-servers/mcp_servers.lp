% Derived from modelcontextprotocol/servers AGENTS.md

rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "Empty catch/except blocks hide server tool failures.").
fix("no-swallowed-errors", "Return a structured MCP error or re-raise.").
applies("no-swallowed-errors", "src/*").
scope("no-swallowed-errors", F) :- def(F, (function;method), _, _).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "Reference MCP servers must not execute dynamic code strings.").
fix("no-eval", "Replace dynamic evaluation with structured parsing.").
applies("no-eval", "src/*").
scope("no-eval", M) :- module(M, _, _).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "src/*test*").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).
