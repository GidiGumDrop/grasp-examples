% Rules for https://github.com/sqlfluff/sqlfluff, checked against commit 3c668c7bdb74.
% 3 of 4 rules quote the project's own instructions. The others are general rules.

% Source: https://github.com/sqlfluff/sqlfluff/blob/3c668c7bdb748c841690ef5b805e605a2717d6f2/AGENTS.md#L141-L142
rule("no-sqlparseerror-raises", error).
title("no-sqlparseerror-raises", "Do not assert invalid SQL fails with SQLParseError").
why("no-sqlparseerror-raises", "AGENTS.md: \"Don't add (or ask contributors to add) \"negative tests\" asserting that invalid SQL fails to parse\".").
fix("no-sqlparseerror-raises", "Test valid SQL parsing or rule-level rejection instead.").
applies("no-sqlparseerror-raises", "*test*.py").
is_sql_parse_err("SQLParseError").
is_sql_parse_err("sqlfluff.core.errors.SQLParseError").
is_sql_parse_err("sqlfluff.core.SQLParseError").
scope("no-sqlparseerror-raises", F) :- def(F, (function;method), M, _), module(M, _, python).
violation("no-sqlparseerror-raises", O, At) :-
    call(At, O, _, "raises"),
    arg(At, 0, ref(T)),
    is_sql_parse_err(T).

% Source: https://github.com/sqlfluff/sqlfluff/blob/3c668c7bdb748c841690ef5b805e605a2717d6f2/AGENTS.md#L110
rule("no-helpers-import-upper", error).
title("no-helpers-import-upper", "Lower sqlfluff layers may not import upper layers").
why("no-helpers-import-upper", "AGENTS.md: \"Dependencies flow: `linter` → `rules` → `parser` → `errors`/`types` → `helpers`\". Dependencies flow linter -> rules -> parser -> errors/types -> helpers.").
fix("no-helpers-import-upper", "Move shared code down into helpers or types.").
applies("no-helpers-import-upper", "src/sqlfluff/core/helpers/*.py").
upper_layer("sqlfluff.core.linter").
upper_layer("sqlfluff.core.rules").
upper_layer("sqlfluff.core.parser").
upper_layer("src.sqlfluff.core.linter").
upper_layer("src.sqlfluff.core.rules").
upper_layer("src.sqlfluff.core.parser").
helper_mod(M) :- module(M, _, python), segment(M, "helpers"), segment(M, "sqlfluff").
scope("no-helpers-import-upper", M) :- helper_mod(M).
violation("no-helpers-import-upper", (M, S), At) :-
    helper_mod(M),
    import_source(M, S, At),
    upper_layer(U),
    within(S, U).
violation("no-helpers-import-upper", (M, S), At) :-
    helper_mod(M),
    import_source(M, S, At),
    upper_layer(S).

% Source: https://github.com/sqlfluff/sqlfluff/blob/3c668c7bdb748c841690ef5b805e605a2717d6f2/src/sqlfluff/AGENTS.md#L377
rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow exceptions silently").
why("no-swallowed-errors", "src/sqlfluff/AGENTS.md: \"Don't use bare except\". Empty except blocks hide failures. The rule is wider: it flags every empty handler, bare or not.").
fix("no-swallowed-errors", "Handle, log, or re-raise the exception.").
applies("no-swallowed-errors", "src/*.py").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, python).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

% General rule
rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "General rule. Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test or document why it is skipped.").
applies("no-skipped-tests", "test/*.py").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).
