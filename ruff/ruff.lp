% Rules for https://github.com/astral-sh/ruff, checked against commit 5c566ac75960.
% 1 of 3 rules quotes the project's own instructions. The others are general rules.

% Test inputs that are not valid Python: parser error cases, files with <CURSOR> markers,
% and broken files in the corpus that ty must not crash on.
exclude("crates/ruff_python_parser/resources/inline/err/*").
exclude("crates/ruff_python_parser/resources/invalid/*").
exclude("crates/ty_completion_eval/truth/*").
exclude("crates/ty_python_semantic/resources/corpus/10_if_invalid.py").
exclude("crates/ty_python_semantic/resources/corpus/16_for_invalid.py").
exclude("crates/ty_python_semantic/resources/corpus/25_func_annotations_starred.py").
exclude("crates/ty_python_semantic/resources/corpus/85_match_invalid.py").
exclude("crates/ty_python_semantic/resources/corpus/88_regression_issue_738.py").
exclude("crates/ty_python_semantic/resources/corpus/callable_invalid.py").
exclude("crates/ty_python_semantic/resources/corpus/ty_2317_fuzzed_slice_expression.py").
exclude("crates/ty_python_semantic/resources/corpus/ty_3195_recursive_union_complement.py").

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

% Source: https://github.com/astral-sh/ruff/blob/5c566ac75960ffbe63d238671f735e645f99c2ff/AGENTS.md#L242
rule("no-unwrap", warn).
title("no-unwrap", "Avoid .unwrap() in production code").
why("no-unwrap", "AGENTS.md: \"Try hard to avoid patterns that require `panic!`, `unreachable!`, `.unwrap()` or `.expect()`.\" Unwrap panics on None or Err instead of returning context.").
fix("no-unwrap", "Propagate with ? or handle with match.").
applies("no-unwrap", "crates/*.rs").
scope("no-unwrap", F) :- def(F, (function;method), M, _), module(M, _, rust).
violation("no-unwrap", O, At) :- call(At, O, _, "unwrap"), def(O, _, M, _), module(M, _, rust), not test(O).
