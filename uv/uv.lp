% Rules for https://github.com/astral-sh/uv, checked against commit 26bb5c78b06c.
% 5 of 6 rules quote the project's own instructions. The others are general rules.

exclude("scripts/*").
exclude("python/*").
exclude("test/*").

rs_test(M) :- module(M, _, rust), segment(M, "tests").
rs_test_fn(F) :- test(F).
rs_test_fn(F) :- def(F, _, M, _), rs_test(M).
rs_prod(F, M, At) :- def(F, (function;method), M, At), module(M, _, rust), not rs_test(M), not test(F), not generated(M).

% Source: https://github.com/astral-sh/uv/blob/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md#L22
rule("no-panics-or-unwrap", warn).
title("no-panics-or-unwrap", "Avoid panic!, unreachable!, .unwrap(), and .expect()").
why("no-panics-or-unwrap", "AGENTS.md: \"AVOID using `panic!`, `unreachable!`, `.unwrap()`, unsafe code, and clippy rule ignores\". A panic ends the program without an error the caller can handle. The rule is wider: it also flags .expect(), todo! and unimplemented!.").
fix("no-panics-or-unwrap", "Return Result/Option or use if let / match instead of panicking or unwrapping.").
applies("no-panics-or-unwrap", "crates/*.rs").
scope("no-panics-or-unwrap", F) :- rs_prod(F, _, _).
violation("no-panics-or-unwrap", F, At) :- rs_prod(F, _, _), raises(F, "std.panic", At, _).

% Source: https://github.com/astral-sh/uv/blob/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md#L22
rule("no-unsafe", warn).
title("no-unsafe", "Avoid unsafe blocks").
why("no-unsafe", "AGENTS.md: \"AVOID using `panic!`, `unreachable!`, `.unwrap()`, unsafe code, and clippy rule ignores\". Unsafe code bypasses Rust's memory-safety checks.").
fix("no-unsafe", "Replace with safe Rust, or document why unsafe is necessary and add a SAFETY comment.").
applies("no-unsafe", "crates/*.rs").
scope("no-unsafe", M) :- module(M, _, rust), not rs_test(M), not generated(M).
violation("no-unsafe", M, at(P, L, N)) :- dynamic(at(P, L, N), unsafe), module(M, P, rust), not rs_test(M), not generated(M).

% Source: https://github.com/astral-sh/uv/blob/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md#L30
rule("prefer-expect-over-allow", warn).
title("prefer-expect-over-allow", "Prefer #[expect()] over #[allow()]").
why("prefer-expect-over-allow", "AGENTS.md: \"PREFER `#[expect()]` over `[allow()]` if clippy must be disabled\". #[expect()] warns once the lint no longer fires, so stale exceptions get noticed.").
fix("prefer-expect-over-allow", "Replace #[allow(lint)] with #[expect(lint)].").
applies("prefer-expect-over-allow", "crates/*.rs").
scope("prefer-expect-over-allow", S) :- def(S, _, M, _), module(M, _, rust), not generated(M).
violation("prefer-expect-over-allow", S, At) :- def(S, _, M, At), module(M, _, rust), not generated(M), decorated(S, "allow").

% Source: https://github.com/astral-sh/uv/blob/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md#L40
rule("no-nested-imports", warn).
title("no-nested-imports", "Prefer top-level imports over local imports").
why("no-nested-imports", "AGENTS.md: \"PREFER top-level imports over local imports or fully qualified names\". Imports at the top show what a file depends on.").
fix("no-nested-imports", "Move the use declaration to the top of the module.").
applies("no-nested-imports", "crates/*.rs").
scope("no-nested-imports", M) :- module(M, _, rust), not rs_test(M), not generated(M).
violation("no-nested-imports", M, At) :- imports(M, _, At, nested), module(M, _, rust), not rs_test(M), not generated(M).

% Source: https://github.com/astral-sh/uv/blob/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md#L4-L5
rule("no-insta-allow-duplicates", error).
title("no-insta-allow-duplicates", "Do not use insta::allow_duplicates!").
why("no-insta-allow-duplicates", "AGENTS.md: \"DO NOT run integration test scenarios in loops or share their snapshots with `insta::allow_duplicates!`.\" A shared snapshot hides which scenario changed.").
fix("no-insta-allow-duplicates", "Write separate named tests with explicit command invocations and snapshots.").
applies("no-insta-allow-duplicates", "crates/*.rs").
scope("no-insta-allow-duplicates", T) :- rs_test_fn(T).
violation("no-insta-allow-duplicates", T, At) :- rs_test_fn(T), call(At, T, _, ("allow_duplicates";"allow_duplicates!")).

% General rule
rule("no-ignored-tests", warn).
title("no-ignored-tests", "Avoid ignored tests").
why("no-ignored-tests", "General rule. Ignored tests silently drop coverage.").
fix("no-ignored-tests", "Remove #[ignore] or gate with the appropriate #[cfg(feature = \"test-...\")].").
applies("no-ignored-tests", "crates/*.rs").
scope("no-ignored-tests", T) :- test(T), def(T, _, M, _), module(M, _, rust).
violation("no-ignored-tests", T, At) :- test(T), def(T, _, M, At), module(M, _, rust), skipped(T, _).
