% Rules for https://github.com/prisma/prisma, checked against commit d12394db0d66.
% 2 of 6 rules quote the project's own instructions. The others are general rules.
exclude("**/dist/*").
exclude("**/__generated__/*").
exclude("**/fixtures/*").
exclude("**/node_modules/*").

% Source: https://github.com/prisma/prisma/blob/d12394db0d669ea22699d6fee82f8a9f884b4642/.agents/rules/use-pathe-for-paths.mdc#L12
rule("use-pathe-for-paths", error).
title("use-pathe-for-paths", "Use pathe instead of node:path").
why("use-pathe-for-paths", ".agents/rules/use-pathe-for-paths.mdc: \"Use `pathe` instead of `node:path` for path manipulation\". pathe gives the same paths on every platform.").
fix("use-pathe-for-paths", "Replace node:path / path import with pathe.").
applies("use-pathe-for-paths", "*.ts").
scope("use-pathe-for-paths", M) :- module(M, _, typescript).
violation("use-pathe-for-paths", M, At) :-
    module(M, _, typescript),
    import_source(M, ("node:path";"path"), At).

% Source: https://github.com/prisma/prisma/blob/d12394db0d669ea22699d6fee82f8a9f884b4642/.agents/rules/no-barrel-files.mdc#L11
rule("no-barrel-files", warn).
title("no-barrel-files", "Avoid pure re-export barrel index.ts files").
why("no-barrel-files", ".agents/rules/no-barrel-files.mdc: \"Always avoid barrel files (`index.ts` files that only re-export from other modules) and prefer explicit, direct imports.\" Direct imports show where code comes from.").
fix("no-barrel-files", "Import directly from the defining module instead of a barrel.").
applies("no-barrel-files", "packages/*/index.ts").
is_index(M, P) :- module(M, P, typescript).
has_own_def(M) :- def(D, (function;class;interface;type;variable;enum), M, _).
has_reexport(M) :- reexports(M, _, _).
scope("no-barrel-files", M) :- is_index(M, _), has_reexport(M).
violation("no-barrel-files", M, at(P, 1, 0)) :- is_index(M, P), has_reexport(M), not has_own_def(M).

% General rule
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow errors silently").
why("no-swallowed-errors", "General rule. Empty catch blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or rethrow the error.").
applies("no-swallowed-errors", "packages/*.ts").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, typescript).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows), def(O, _, M, _), module(M, _, typescript).

% General rule
rule("no-eval", error).
title("no-eval", "Do not use eval or new Function").
why("no-eval", "General rule. Dynamic code evaluation bypasses static checks.").
fix("no-eval", "Use structured parsing or explicit dispatch.").
applies("no-eval", "packages/*.ts").
scope("no-eval", M) :- module(M, _, typescript).
violation("no-eval", O, At) :- dynamic(At, eval), call(At, O, _, _).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test.").
applies("no-skipped-tests", "*test*.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), module(M, _, typescript).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, typescript).

% General rule
rule("no-duplicate-functions", warn).
title("no-duplicate-functions", "Avoid duplicate function bodies").
why("no-duplicate-functions", "General rule. Copied logic drifts when only one copy is updated.").
fix("no-duplicate-functions", "Extract a shared helper function.").
applies("no-duplicate-functions", "packages/*.ts").
sizable(F, H) :- body(F, H, N), N >= 10, def(F, _, M, _), module(M, _, typescript).
scope("no-duplicate-functions", F) :- body(F, _, _).
violation("no-duplicate-functions", F, At) :- sizable(F, H), sizable(G, H), F > G, def(F, _, _, At).
