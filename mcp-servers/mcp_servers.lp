% Rules for https://github.com/modelcontextprotocol/servers, checked against commit 27190e142ff4.
% 1 of 3 rules quotes the project's own instructions. The others are general rules.

% Source: https://github.com/modelcontextprotocol/servers/blob/27190e142ff46b7795382ebdb54bff916d751726/AGENTS.md#L838-L839
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "AGENTS.md: \"Handle errors with `try`/`catch` and return clear error messages to the client\". Empty catch/except blocks hide server tool failures.").
fix("no-swallowed-errors", "Return a structured MCP error or re-raise.").
applies("no-swallowed-errors", "src/*").
scope("no-swallowed-errors", F) :- def(F, (function;method), _, _).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "General rule. Reference MCP servers must not execute dynamic code strings.").
fix("no-eval", "Replace dynamic evaluation with structured parsing.").
applies("no-eval", "src/*").
scope("no-eval", M) :- module(M, _, _).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "src/*test*").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).
