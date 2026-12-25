% Rules for https://github.com/colinhacks/zod, checked against commit a68a1aee7b3b.
% 3 of 4 rules quote the project's own instructions. The others are general rules.

exclude("packages/bench/*").
exclude("packages/zod/src/v3/benchmarks/*").
exclude("packages/zod/src/v4/benchmarks/*").
exclude("packages/treeshake/*").
exclude("packages/docs/*").
exclude("play.ts").

ts_src(M, P) :- module(M, P, typescript), not generated(M).

% Source: https://github.com/colinhacks/zod/blob/a68a1aee7b3b4c189bac19680dd6f0a1ac9e9e9f/AGENTS.md#L40
rule("no-console-log", error).
title("no-console-log", "No console.log statements in tests or production code").
why("no-console-log", "AGENTS.md: \"No log statements (`console.log`, `debugger`) in tests or production code\". Leftover log output reaches everyone who uses the library.").
fix("no-console-log", "Remove console.log() before committing; use play.ts for quick experimentation.").
applies("no-console-log", "packages/zod/src/*.ts").
scope("no-console-log", M) :- ts_src(M, _).
violation("no-console-log", F, At) :- call(At, F, _, "log"), on(At, "console"), def(F, _, M, _), ts_src(M, _).
violation("no-console-log", M, At) :- call(At, M, _, "log"), on(At, "console"), ts_src(M, _).

% Source: https://github.com/colinhacks/zod/blob/a68a1aee7b3b4c189bac19680dd6f0a1ac9e9e9f/AGENTS.md#L45
rule("no-branch-on-schema-type", error).
title("no-branch-on-schema-type", "Do not branch on specific schema types in shared code").
why("no-branch-on-schema-type", "AGENTS.md: \"Never branch on specific schema types in shared code.\" A structural property also works for schema types added later.").
fix("no-branch-on-schema-type", "Replace def.type === \"...\" conditionals with a structural property on the schema internals.").
applies("no-branch-on-schema-type", "packages/zod/src/*.ts").
schema_wrapper("optional"). schema_wrapper("nonoptional"). schema_wrapper("nullable").
schema_wrapper("readonly"). schema_wrapper("default"). schema_wrapper("prefault").
schema_wrapper("catch"). schema_wrapper("promise"). schema_wrapper("transform").
schema_wrapper("pipe"). schema_wrapper("array"). schema_wrapper("set"). schema_wrapper("lazy").
scope("no-branch-on-schema-type", M) :- ts_src(M, _).
violation("no-branch-on-schema-type", F, At) :- compares(F, "def.type", W, At), schema_wrapper(W), def(F, _, M, _), ts_src(M, _).

% Source: https://github.com/colinhacks/zod/blob/a68a1aee7b3b4c189bac19680dd6f0a1ac9e9e9f/AGENTS.md#L37
rule("no-skipped-tests", error).
title("no-skipped-tests", "Do not skip tests").
why("no-skipped-tests", "AGENTS.md: \"Don't skip tests due to type issues - fix the types instead\". A skipped test checks nothing. The rule is wider: it flags every skipped test, whatever the reason.").
fix("no-skipped-tests", "Remove .skip / xit and fix the underlying type or behavior.").
applies("no-skipped-tests", "*.test.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), ts_src(M, _).
violation("no-skipped-tests", T, At) :- test(T), def(T, _, M, At), ts_src(M, _), skipped(T, _).

% General rule
rule("tests-assert", error).
title("tests-assert", "Every test asserts behavior").
why("tests-assert", "General rule. A test without an assertion passes whatever the code does.").
fix("tests-assert", "Add expect(...) or type assertions covering both valid and invalid inputs.").
applies("tests-assert", "*.test.ts").
asserting(F) :- asserts(F, _, N), N > 0.
asserting(F) :- call(_, F, _, ("expectTypeOf";"assertEqual";"assertIs";"assertNever")).
scope("tests-assert", T) :- test(T), def(T, _, M, _), ts_src(M, _).
violation("tests-assert", T, At) :- test(T), def(T, _, M, At), ts_src(M, _), not asserting(T).
