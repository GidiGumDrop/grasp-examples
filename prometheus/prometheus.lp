% Rules for https://github.com/prometheus/prometheus, checked against commit 032e10b20723.
% All of them are general rules: the project's own instructions do not state them.
exclude("**/vendor/*").
exclude("**/testdata/*").
exclude("**/*_mock.go").
exclude("**/generated/*").

% General rule
rule("no-context-in-struct", warn).
title("no-context-in-struct", "Do not store context.Context in a struct").
why("no-context-in-struct", "General rule. Contexts are request-scoped and should be passed explicitly as parameters.").
fix("no-context-in-struct", "Remove the context field and pass ctx context.Context to each method.").
applies("no-context-in-struct", "*.go").
scope("no-context-in-struct", S) :- def(S, struct, M, _), module(M, _, go).
violation("no-context-in-struct", (S, F), At) :-
    def(S, struct, M, At), module(M, _, go), field_type(S, F, "context.Context").

% General rule
rule("no-swallowed-error", warn).
title("no-swallowed-error", "Do not leave empty if err != nil blocks").
why("no-swallowed-error", "General rule. Empty error blocks silently hide failures.").
fix("no-swallowed-error", "Return, log, or handle the error explicitly.").
applies("no-swallowed-error", "*.go").
scope("no-swallowed-error", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-swallowed-error", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, go).

% General rule
rule("no-panic", warn).
title("no-panic", "Avoid panic() in production packages").
why("no-panic", "General rule. Return errors instead of panicking.").
fix("no-panic", "Return an error to the caller.").
applies("no-panic", "*.go").
scope("no-panic", F) :- def(F, (function;method), M, _), module(M, _, go), not test(F).
violation("no-panic", O, At) :- raises(O, "panic", At, _), def(O, _, M, _), module(M, _, go), not test(O).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped Go tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*_test.go").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, go).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, go).
