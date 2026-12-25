% Rules for https://github.com/traefik/traefik, checked against commit 65afa7ef5788.
% 1 of 4 rules quotes the project's own instructions. The others are general rules.

% Source: https://github.com/traefik/traefik/blob/65afa7ef5788e1bbbb4f2185d05ab6d473f06ee5/AGENTS.md#L78
rule("use-zerolog-only", error).
title("use-zerolog-only", "Use zerolog instead of stdlib log or logrus/zap").
why("use-zerolog-only", "AGENTS.md: \"The project uses `github.com/rs/zerolog` exclusively — do not import `log`, `slog`, or `logrus`.\" One logging library keeps log output consistent. The rule differs: it also flags zap, but does not check slog.").
fix("use-zerolog-only", "Replace with github.com/rs/zerolog/log.").
applies("use-zerolog-only", "pkg/*.go").
banned_log("log").
banned_log("github.com/sirupsen/logrus").
banned_log("go.uber.org/zap").
scope("use-zerolog-only", M) :- module(M, _, go).
violation("use-zerolog-only", (M, L), At) :-
    module(M, P, go), imports(M, L, At, _), banned_log(L), not within(P, "cmd").

% General rule
rule("no-context-in-struct", error).
title("no-context-in-struct", "Do not store context.Context in a struct").
why("no-context-in-struct", "General rule. Go contexts are request-scoped and should be passed explicitly.").
fix("no-context-in-struct", "Pass ctx context.Context as the first parameter instead.").
applies("no-context-in-struct", "pkg/*.go").
scope("no-context-in-struct", S) :- def(S, struct, M, _), module(M, _, go).
violation("no-context-in-struct", (S, F), At) :-
    def(S, struct, M, At), module(M, _, go), field_type(S, F, "context.Context").

% General rule
rule("no-swallowed-error", warn).
title("no-swallowed-error", "Do not leave empty if err != nil blocks").
why("no-swallowed-error", "General rule. Empty error blocks silently hide failures.").
fix("no-swallowed-error", "Return, log via zerolog, or handle the error.").
applies("no-swallowed-error", "pkg/*.go").
scope("no-swallowed-error", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-swallowed-error", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, go).

% General rule
rule("no-panic", warn).
title("no-panic", "Avoid panic() in library packages").
why("no-panic", "General rule. Return errors instead of panicking in request-handling code.").
fix("no-panic", "Return an error to the caller.").
applies("no-panic", "pkg/*.go").
scope("no-panic", F) :- def(F, (function;method), M, _), module(M, _, go).
violation("no-panic", O, At) :- raises(O, "panic", At, _), def(O, _, M, _), module(M, _, go).
