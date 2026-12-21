% Derived from gofiber/fiber AGENTS.md

rule("tests-call-parallel", warn).
title("tests-call-parallel", "Go tests should invoke t.Parallel()").
why("tests-call-parallel", "AGENTS.md asks every test to call t.Parallel() unless it mutates global state or calls AllocsPerRun.").
fix("tests-call-parallel", "Add t.Parallel() at the start of the test (or document why it stays sequential).").
applies("tests-call-parallel", "*_test.go").
has_parallel(T) :- call(_, T, _, "Parallel").
scope("tests-call-parallel", T) :- test(T), def(T, _, M, _), module(M, _, go).
violation("tests-call-parallel", T, At) :- test(T), not has_parallel(T), def(T, _, M, At), module(M, _, go).

rule("no-swallowed-error", warn).
title("no-swallowed-error", "Do not leave empty if err != nil blocks").
why("no-swallowed-error", "Empty error blocks silently hide failures.").
fix("no-swallowed-error", "Return or handle the error explicitly.").
applies("no-swallowed-error", "*.go").
scope("no-swallowed-error", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-swallowed-error", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, go).

rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped Go tests").
why("no-skipped-tests", "Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*_test.go").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, go).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, go).

rule("no-context-in-struct", warn).
title("no-context-in-struct", "Do not store context.Context in a struct").
why("no-context-in-struct", "Pass contexts explicitly per call.").
fix("no-context-in-struct", "Pass ctx context.Context as a parameter instead.").
applies("no-context-in-struct", "*.go").
scope("no-context-in-struct", S) :- def(S, struct, M, _), module(M, _, go).
violation("no-context-in-struct", (S, F), At) :-
    def(S, struct, M, At), module(M, _, go), field_type(S, F, "context.Context").
