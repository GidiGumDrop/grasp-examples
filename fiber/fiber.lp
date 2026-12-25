% Rules for https://github.com/gofiber/fiber, checked against commit adf3c354ad9f.
% 1 of 4 rules quotes the project's own instructions. The others are general rules.

% Source: https://github.com/gofiber/fiber/blob/adf3c354ad9f5fd39f330cb83f809c271a05e061/AGENTS.md#L9
rule("tests-call-parallel", warn).
title("tests-call-parallel", "Go tests should invoke t.Parallel()").
why("tests-call-parallel", "AGENTS.md: \"When adding Go tests, always invoke `t.Parallel()` at the start of each test and subtest to maximize concurrency.\" The rule is wider: it also flags the exceptions fiber allows, such as tests that call testing.AllocsPerRun.").
fix("tests-call-parallel", "Add t.Parallel() at the start of the test (or document why it stays sequential).").
applies("tests-call-parallel", "*_test.go").
has_parallel(T) :- call(_, T, _, "Parallel").
scope("tests-call-parallel", T) :- test(T), def(T, _, M, _), module(M, _, go).
violation("tests-call-parallel", T, At) :- test(T), not has_parallel(T), def(T, _, M, At), module(M, _, go).

% General rule
rule("no-swallowed-error", warn).
title("no-swallowed-error", "Do not leave empty if err != nil blocks").
why("no-swallowed-error", "General rule. Empty error blocks silently hide failures.").
fix("no-swallowed-error", "Return or handle the error explicitly.").
applies("no-swallowed-error", "*.go").
scope("no-swallowed-error", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-swallowed-error", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, go).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped Go tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*_test.go").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, go).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, go).

% General rule
rule("no-context-in-struct", warn).
title("no-context-in-struct", "Do not store context.Context in a struct").
why("no-context-in-struct", "General rule. Pass contexts explicitly per call.").
fix("no-context-in-struct", "Pass ctx context.Context as a parameter instead.").
applies("no-context-in-struct", "*.go").
scope("no-context-in-struct", S) :- def(S, struct, M, _), module(M, _, go).
violation("no-context-in-struct", (S, F), At) :-
    def(S, struct, M, At), module(M, _, go), field_type(S, F, "context.Context").
