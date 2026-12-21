% Derived from sqlfluff/sqlfluff AGENTS.md

rule("no-sqlparseerror-raises", error).
title("no-sqlparseerror-raises", "Do not assert invalid SQL fails with SQLParseError").
why("no-sqlparseerror-raises", "AGENTS.md forbids negative parser tests using pytest.raises(SQLParseError).").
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

rule("no-helpers-import-upper", error).
title("no-helpers-import-upper", "Lower sqlfluff layers may not import upper layers").
why("no-helpers-import-upper", "Dependencies flow linter -> rules -> parser -> errors/types -> helpers.").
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

rule("no-swallowed-errors", warn).
title("no-swallowed-errors", "Do not swallow exceptions silently").
why("no-swallowed-errors", "Empty except blocks hide failures.").
fix("no-swallowed-errors", "Handle, log, or re-raise the exception.").
applies("no-swallowed-errors", "src/*.py").
scope("no-swallowed-errors", F) :- def(F, (function;method), M, _), module(M, _, python).
violation("no-swallowed-errors", O, At) :- catches(O, _, At, swallows).

rule("no-skipped-tests", warn).
title("no-skipped-tests", "Avoid skipped tests").
why("no-skipped-tests", "Skipped tests silently drop coverage.").
fix("no-skipped-tests", "Fix and re-enable the test or document why it is skipped.").
applies("no-skipped-tests", "test/*.py").
scope("no-skipped-tests", T) :- test(T).
violation("no-skipped-tests", T, At) :- test(T), skipped(T, _), def(T, _, _, At).
