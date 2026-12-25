% Rules for https://github.com/calcom/cal.com, checked against commit ae027bb70e69.
% 2 of 4 rules quote the project's own instructions. The others are general rules.
exclude("**/node_modules/*").
exclude("**/*.generated.ts").
exclude("**/dist/*").

% Source: https://github.com/calcom/cal.com/blob/ae027bb70e694e2d2c44569f398d6cbcee0389b1/AGENTS.md#L25
rule("no-any", warn).
title("no-any", "Never use any in TypeScript").
why("no-any", "AGENTS.md: \"Never use `as any` - use proper type-safe solutions instead\". any turns off type checking. The rule is wider: it also flags `any` annotations.").
fix("no-any", "Use unknown or a concrete type.").
applies("no-any", "*.ts").
scope("no-any", M) :- module(M, _, typescript).
violation("no-any", M, at(P, L, C)) :- dynamic(at(P, L, C), any), module(M, P, typescript).

% Source: https://github.com/calcom/cal.com/blob/ae027bb70e694e2d2c44569f398d6cbcee0389b1/AGENTS.md#L14
rule("no-barrel-import-ui", warn).
title("no-barrel-import-ui", "Avoid barrel imports from @calcom/ui").
why("no-barrel-import-ui", "AGENTS.md: \"Import directly from source files, not barrel files (e.g., `@calcom/ui/components/button` not `@calcom/ui`)\". A barrel import can pull in the whole UI package.").
fix("no-barrel-import-ui", "Import from @calcom/ui/components/<name> directly.").
applies("no-barrel-import-ui", "*.tsx").
scope("no-barrel-import-ui", M) :- module(M, _, typescript).
violation("no-barrel-import-ui", M, At) :-
    module(M, _, typescript),
    import_source(M, "@calcom/ui", At).

% General rule
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "General rule. Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "General rule. Dynamic code evaluation bypasses static checks.").
fix("no-eval", "Use structured parsing or explicit dispatch.").
applies("no-eval", "*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).
