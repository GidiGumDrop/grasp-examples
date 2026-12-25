% Rules for https://github.com/biomejs/biome, checked against commit 5aa485945205.
% 1 of 3 rules quotes the project's own instructions. The others are general rules.

% Test inputs that are invalid syntax on purpose.
exclude("crates/biome_js_parser/tests/js_test_suite/error/*").
exclude("crates/biome_js_formatter/tests/specs/js/module/invalid/*").
exclude("crates/biome_js_formatter/tests/specs/prettier/typescript/error-recovery/*").
exclude("crates/biome_js_analyze/tests/specs/suspicious/noTsIgnore/invalidWithParseErrors.ts").
exclude("crates/biome_js_analyze/tests/specs/suspicious/noMisleadingCharacterClass/valid-malformed-ast.js").

exclude("**/fixtures/*").

% General rule
rule("no-ignored-tests", warn).
title("no-ignored-tests", "Avoid ignored Rust tests").
why("no-ignored-tests", "General rule. Ignored tests silently drop coverage.").
fix("no-ignored-tests", "Fix and re-enable the test.").
applies("no-ignored-tests", "crates/*.rs").
scope("no-ignored-tests", T) :- test(T), def(T, _, M, _), module(M, _, rust).
violation("no-ignored-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, rust).

% General rule
rule("no-unsafe", warn).
title("no-unsafe", "Avoid unsafe blocks").
why("no-unsafe", "General rule. Unsafe code bypasses Rust memory-safety guarantees.").
fix("no-unsafe", "Use safe Rust or document the invariant carefully.").
applies("no-unsafe", "crates/*.rs").
scope("no-unsafe", M) :- module(M, _, rust).
violation("no-unsafe", M, at(P, L, C)) :- dynamic(at(P, L, C), unsafe), module(M, P, rust).

% Source: https://github.com/biomejs/biome/blob/5aa48594520558a2d96cbf10a1795e0131bc2d88/.agents/skills/biome-code-review/SKILL.md#L131
rule("no-unwrap", warn).
title("no-unwrap", "Avoid .unwrap() in production code").
why("no-unwrap", ".agents/skills/biome-code-review/SKILL.md: \"Report production `unwrap`, `expect`, indexing, slicing, panic macros, integer division/remainder, and other partial operations unless release-mode control flow, types, or API contracts establish totality.\" Unwrap panics on None or Err instead of returning context.").
fix("no-unwrap", "Propagate with ? or handle with match.").
applies("no-unwrap", "crates/*.rs").
scope("no-unwrap", F) :- def(F, (function;method), M, _), module(M, _, rust).
violation("no-unwrap", O, At) :- call(At, O, _, "unwrap"), def(O, _, M, _), module(M, _, rust), not test(O).
