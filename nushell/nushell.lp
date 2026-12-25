% Rules for https://github.com/nushell/nushell, checked against commit a08acc2ce7cf.
% 2 of 3 rules quote the project's own instructions. The others are general rules.
exclude("**/tests/*").
exclude("**/target/*").

% Source: https://github.com/nushell/nushell/blob/a08acc2ce7cfbedadae4f527fa62da0e577f7209/AGENTS.md#L6
rule("no-unwrap", warn).
title("no-unwrap", "Avoid .unwrap() in production code").
why("no-unwrap", "AGENTS.md: \"Never use `.unwrap()` except in tests\". Unwrap panics on None/Err instead of returning structured errors.").
fix("no-unwrap", "Return an error with ? or handle explicitly.").
applies("no-unwrap", "crates/*.rs").
scope("no-unwrap", F) :- def(F, (function;method), M, _), module(M, _, rust), not test(F).
violation("no-unwrap", O, At) :- call(At, O, _, "unwrap"), def(O, _, M, _), module(M, _, rust), not test(O).

% Source: https://github.com/nushell/nushell/blob/a08acc2ce7cfbedadae4f527fa62da0e577f7209/devdocs/rust_style.md#L29
rule("no-unsafe", warn).
title("no-unsafe", "Avoid unsafe blocks").
why("no-unsafe", "devdocs/rust_style.md: \"For any use of `unsafe` code we need to require even higher standards and additional review.\" Unsafe code bypasses Rust memory-safety guarantees.").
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
