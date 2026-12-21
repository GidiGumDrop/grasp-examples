% Derived from nushell AGENTS.md / CLAUDE.md
exclude("**/tests/*").
exclude("**/target/*").

rule("no-unwrap", warn).
title("no-unwrap", "Avoid .unwrap() in production code").
why("no-unwrap", "Unwrap panics on None/Err instead of returning structured errors.").
fix("no-unwrap", "Return an error with ? or handle explicitly.").
applies("no-unwrap", "crates/*.rs").
scope("no-unwrap", F) :- def(F, (function;method), M, _), module(M, _, rust), not test(F).
violation("no-unwrap", O, At) :- call(At, O, _, "unwrap"), def(O, _, M, _), module(M, _, rust), not test(O).

rule("no-unsafe", warn).
title("no-unsafe", "Avoid unsafe blocks").
why("no-unsafe", "Unsafe code bypasses Rust memory-safety guarantees.").
fix("no-unsafe", "Prefer safe Rust or justify the invariant.").
applies("no-unsafe", "crates/*.rs").
scope("no-unsafe", M) :- module(M, _, rust).
violation("no-unsafe", M, at(P, L, C)) :- dynamic(at(P, L, C), unsafe), module(M, P, rust).

rule("no-ignored-tests", warn).
title("no-ignored-tests", "Avoid ignored Rust tests").
why("no-ignored-tests", "Ignored tests silently drop coverage.").
fix("no-ignored-tests", "Fix and re-enable the test.").
applies("no-ignored-tests", "*.rs").
scope("no-ignored-tests", T) :- test(T), def(T, _, M, _), module(M, _, rust).
violation("no-ignored-tests", T, At) :- test(T), skipped(T, _), def(T, _, M, At), module(M, _, rust).
