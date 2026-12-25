% Rules for https://github.com/trpc/trpc, checked against commit cc244082da13.
% 3 of 5 rules quote the project's own instructions. The others are general rules.

exclude("examples/*").
exclude("www/*").
exclude("scripts/*").
exclude("tooling/*").

ts_pkg(M) :- module(M, _, typescript), not generated(M).

% Source: https://github.com/trpc/trpc/blob/cc244082da130563811707d8d3bd0bbfef1c99dd/.agents/skills/trpc-conventions/SKILL.md#L20
rule("no-test-hooks", error).
title("no-test-hooks", "Do not use beforeEach, beforeAll, afterEach, or afterAll").
why("no-test-hooks", ".agents/skills/trpc-conventions/SKILL.md: \"No `beforeEach`, `beforeAll`, `afterEach` or `afterAll` (`vitest/no-hooks`).\" Setup in a hook is hidden from the test that needs it.").
fix("no-test-hooks", "Replace beforeEach/afterEach/beforeAll/afterAll with using/await using resource helpers.").
applies("no-test-hooks", "packages/*.ts").
hook_name("beforeEach"). hook_name("beforeAll"). hook_name("afterEach"). hook_name("afterAll").
scope("no-test-hooks", M) :- ts_pkg(M).
violation("no-test-hooks", F, At) :- call(At, F, _, N), hook_name(N), def(F, _, M, _), ts_pkg(M).
violation("no-test-hooks", M, At) :- call(At, M, _, N), hook_name(N), ts_pkg(M).

% Source: https://github.com/trpc/trpc/blob/cc244082da130563811707d8d3bd0bbfef1c99dd/AGENTS.md#L22
rule("no-internal-optional-params", error).
title("no-internal-optional-params", "Internal functions must not have optional or defaulted parameters").
why("no-internal-optional-params", "AGENTS.md: \"Internal (non-exported) parameters, properties and options are required\". A required parameter makes every caller decide.").
fix("no-internal-optional-params", "Remove the default/optional marker and pass absence explicitly as null or undefined from callers.").
applies("no-internal-optional-params", "packages/*.ts").
scope("no-internal-optional-params", F) :- def(F, function, M, _), ts_pkg(M), visibility(F, private), not test(F).
violation("no-internal-optional-params", F, At) :- def(F, function, M, At), ts_pkg(M), visibility(F, private), not test(F), optional(F, _).

% Source: https://github.com/trpc/trpc/blob/cc244082da130563811707d8d3bd0bbfef1c99dd/.agents/skills/trpc-conventions/SKILL.md#L34
rule("no-return-type-on-internal", warn).
title("no-return-type-on-internal", "Declare return types only on public APIs").
why("no-return-type-on-internal", ".agents/skills/trpc-conventions/SKILL.md: \"Declare return types only on public APIs.\" TypeScript infers the type of internal helpers.").
fix("no-return-type-on-internal", "Remove the explicit return type annotation from internal helpers if TypeScript infers it cleanly.").
applies("no-return-type-on-internal", "packages/*.ts").
scope("no-return-type-on-internal", F) :- def(F, function, M, _), ts_pkg(M), visibility(F, private), not test(F).
violation("no-return-type-on-internal", F, At) :- def(F, function, M, At), ts_pkg(M), visibility(F, private), not test(F), returns(F, _).

% General rule
rule("no-skipped-tests", error).
title("no-skipped-tests", "Do not skip tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Remove .skip / xit and fix the underlying behavior or test setup.").
applies("no-skipped-tests", "packages/*.ts").
scope("no-skipped-tests", T) :- test(T), def(T, _, M, _), ts_pkg(M).
violation("no-skipped-tests", T, At) :- test(T), def(T, _, M, At), ts_pkg(M), skipped(T, _).

% General rule
rule("tests-assert", error).
title("tests-assert", "Every test asserts behavior").
why("tests-assert", "General rule. A test without an assertion passes whatever the code does.").
fix("tests-assert", "Add expect(...) assertions that fail without the fix.").
applies("tests-assert", "packages/*.ts").
asserting(F) :- asserts(F, _, N), N > 0.
scope("tests-assert", T) :- test(T), def(T, _, M, _), ts_pkg(M).
violation("tests-assert", T, At) :- test(T), def(T, _, M, At), ts_pkg(M), not asserting(T).
