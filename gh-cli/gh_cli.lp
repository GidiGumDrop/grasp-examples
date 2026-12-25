% Rules for https://github.com/cli/cli, checked against commit 6fa5b58fbc9b.
% 1 of 3 rules quotes the project's own instructions. The others are general rules.

% General rule
rule("no-swallowed-error", warn).
title("no-swallowed-error", "Do not leave empty if err != nil blocks").
why("no-swallowed-error", "General rule. Empty error blocks silently hide failures.").
fix("no-swallowed-error", "Return or handle the error explicitly.").
applies("no-swallowed-error", "*.go").
scope("no-swallowed-error", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-swallowed-error", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, go).

% General rule
rule("no-panic", warn).
title("no-panic", "Avoid panic() in CLI packages").
why("no-panic", "General rule. Return errors so the CLI exits cleanly with a message.").
fix("no-panic", "Return an error to the caller.").
applies("no-panic", "pkg/*.go").
scope("no-panic", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-panic", O, At) :- raises(O, "panic", At, _), def(O, _, M, _), module(M, _, go).

% Source: https://github.com/cli/cli/blob/6fa5b58fbc9b54cb7fd57e63ad6315864467598b/.github/skills/tech-debt-burndown/SKILL.md#L342
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped Go tests").
why("no-skipped-tests", ".github/skills/tech-debt-burndown/SKILL.md: \"Do not skip a test\". Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*_test.go").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, go).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, go).
