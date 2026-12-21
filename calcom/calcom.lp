% Derived from calcom/cal.com AGENTS.md
exclude("**/node_modules/*").
exclude("**/*.generated.ts").
exclude("**/dist/*").

rule("no-any", warn).
title("no-any", "Never use any in TypeScript").
why("no-any", "AGENTS.md forbids `as any` and untyped any escapes.").
fix("no-any", "Use unknown or a concrete type.").
applies("no-any", "*.ts").
scope("no-any", M) :- module(M, _, typescript).
violation("no-any", M, at(P, L, C)) :- dynamic(at(P, L, C), any), module(M, P, typescript).

rule("no-barrel-import-ui", warn).
title("no-barrel-import-ui", "Avoid barrel imports from @calcom/ui").
why("no-barrel-import-ui", "AGENTS.md requires importing directly from source files, not barrel index files.").
fix("no-barrel-import-ui", "Import from @calcom/ui/components/<name> directly.").
applies("no-barrel-import-ui", "*.tsx").
scope("no-barrel-import-ui", M) :- module(M, _, typescript).
violation("no-barrel-import-ui", M, At) :-
    module(M, _, typescript),
    import_source(M, "@calcom/ui", At).

rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "Dynamic code evaluation bypasses static checks.").
fix("no-eval", "Use structured parsing or explicit dispatch.").
applies("no-eval", "*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).
