% Rules for https://github.com/denoland/deno, checked against commit 07205f38503f.
% 2 of 3 rules quote the project's own instructions. The others are general rules.
exclude("**/tests/*").
exclude("**/target/*").

% Test inputs that are broken on purpose: invalid syntax, or text that is not UTF-8.
exclude("tests/registry/npm/@denotest/lossy-utf8-*").
exclude("tests/testdata/encoding/utf-16*").
exclude("tests/testdata/run/invalid_utf8.ts").
exclude("tests/specs/compile/bytes_and_text_imports/basic/lossy.ts").
exclude("tests/specs/fmt/parse_error/parse_error.ts").
exclude("tests/specs/lint/*/malformed.js").
exclude("tests/specs/lint/syntax_error_reporting/script.ts").
exclude("tests/specs/publish/no_check_surfaces_syntax_error/mod.ts").
exclude("tests/specs/run/cjs_analyzer_no_ambient_read/secret.cjs").
exclude("tests/specs/run/npm_cjs_reexport_outside_package/secret.cjs").
exclude("tests/specs/run/error_syntax*").
exclude("tests/specs/run/swc_syntax_error/swc_syntax_error.ts").

% Source: https://github.com/denoland/deno/blob/07205f38503f1c56fb2b385b7ab6a5369038f773/.claude/skills/review-pr/SKILL.md#L60
rule("no-unwrap", warn).
title("no-unwrap", "Avoid .unwrap() in production code").
why("no-unwrap", ".claude/skills/review-pr/SKILL.md: \"No `.unwrap()` on user-controlled data?\". Unwrap panics on None/Err instead of returning structured errors. The rule is wider: it flags every .unwrap() outside tests.").
fix("no-unwrap", "Return an error with ? or handle explicitly.").
applies("no-unwrap", "crates/*.rs").
scope("no-unwrap", F) :- def(F, (function;method), M, _), module(M, _, rust), not test(F).
violation("no-unwrap", O, At) :- call(At, O, _, "unwrap"), def(O, _, M, _), module(M, _, rust), not test(O).

% Source: https://github.com/denoland/deno/blob/07205f38503f1c56fb2b385b7ab6a5369038f773/.claude/skills/review-pr/SKILL.md#L64
rule("no-unsafe", warn).
title("no-unsafe", "Avoid unsafe blocks").
why("no-unsafe", ".claude/skills/review-pr/SKILL.md: \"No `unsafe` without strong justification.\" Unsafe code bypasses Rust memory-safety guarantees.").
fix("no-unsafe", "Prefer safe Rust or justify the invariant.").
applies("no-unsafe", "crates/*.rs").
scope("no-unsafe", M) :- module(M, _, rust).
violation("no-unsafe", M, at(P, L, C)) :- dynamic(at(P, L, C), unsafe), module(M, P, rust).

% General rule
rule("no-ignored-tests", warn).
title("no-ignored-tests", "Avoid ignored Rust tests").
why("no-ignored-tests", "General rule. Ignored tests silently drop coverage.").
fix("no-ignored-tests", "Fix and re-enable the test.").
applies("no-ignored-tests", "*.rs").
scope("no-ignored-tests", T) :- test(T), def(T, _, M, _), module(M, _, rust).
violation("no-ignored-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, rust).
