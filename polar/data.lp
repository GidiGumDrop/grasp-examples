% Database access, models and secrets.

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L92
rule("org-scope", error).
title("org-scope", "Resolve a user's organizations only through the scope-aware helpers").
why("org-scope", "server/AGENTS.md: \"Never inline a `UserOrganization.user_id == auth_subject...` filter\". The helpers apply the session and token down-scope. An inline UserOrganization filter silently bypasses it and leaks other organizations. The rule is wider: it also flags `select_user_org_ids`, which Polar allows for raw membership.").
fix("org-scope", "Use select_accessible_org_ids(auth_subject) in queries or get_accessible_org_ids(...) in services.").
applies("org-scope", "polar/*.py").

% The helpers themselves are the one place raw membership may be read.
org_helper("polar.authz.repository.select_accessible_org_ids").
org_helper("polar.user_organization.repository.select_user_org_ids").
org_helper("polar.authz.repository.select_user_org_ids").
membership("polar.models.user_organization.UserOrganization.organization_id").
membership_column(C) :- member(C,"polar.models.user_organization.UserOrganization").
scope("org-scope", O) :- call(S,O,_,_), target(S,H), org_helper(H).
violation("org-scope", O, S) :- target(S,T), select_fn(T), arg(S,_,ref(C)), membership(C), call(S,O,_,_), app_def(O,_,_,_), not org_helper(O).
violation("org-scope", O, At) :- compares(O,C,"polar.auth.models.AuthSubject",At), membership_column(C), app_def(O,_,_,_).
violation("org-scope", O, S) :- call(S,O,_,"get_organizations_with_role"), app_def(O,_,_,_).
violation("org-scope", O, S) :- call(S,O,_,"select_user_org_ids"), app_def(O,_,_,_), not org_helper(O).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L110
rule("subquery-columns", error).
title("subquery-columns", "Subqueries project explicit columns").
why("subquery-columns", "server/AGENTS.md: \"Subqueries must project explicit columns.\" select(Model).subquery() re-reads every mapped column, deferred ones included. Dropping such a column once caused an outage.").
fix("subquery-columns", "Use count_subquery(statement) for counts, otherwise .with_only_columns(...) before .subquery().").
applies("subquery-columns", "polar/*.py").

upstream(S,P) :- subquery_call(S), chain(S,P).
upstream(S,P) :- upstream(S,X), chain(X,P).
subquery_call(S) :- call(S,O,_,"subquery"), app_def(O,_,_,_).
narrowed(S) :- upstream(S,P), call(P,_,_,("with_only_columns";"union";"union_all";"intersect")).
selects_model(P) :- target(P,T), select_fn(T), arg(P,0,ref(C)), model(C), not arg(P,1,_).
scope("subquery-columns", S) :- subquery_call(S).
violation("subquery-columns", O, S) :- upstream(S,P), selects_model(P), not narrowed(S), call(S,O,_,_).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L112
rule("no-table-column", error).
title("no-table-column", "Query mapped attributes, not Model.__table__.c").
why("no-table-column", "server/AGENTS.md: \"Don't work around it with `ProductPrice.__table__.c.meter_id`\". Reaching under the ORM to dodge a subclass's discriminator filter hides why the query is shaped that way. The rule is wider: it flags `__table__.c` on every model.").
fix("no-table-column", "price = with_polymorphic(ProductPrice, [...]) and use price.ProductPriceMeteredUnit.meter_id").
applies("no-table-column", "polar/*.py").

definition("default"). definition("server_default"). definition("onupdate"). definition("type").
definition("nullable"). definition("name"). definition("key").
reads_definition(O,At) :- access(O,D,_,"c",At), access(O,_,"c","__table__",At), definition(D).
scope("no-table-column", M) :- app(M), within(M,"polar.models").
violation("no-table-column", O, At) :- access(O,"c","__table__",_,At), app_def(O,_,_,_), not reads_definition(O,At).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L116-L117
rule("read-session-writes", error).
title("read-session-writes", "A function given an AsyncReadSession only reads").
why("read-session-writes", "server/AGENTS.md: \"Methods that only read take an `AsyncReadSession`; methods that write take an `AsyncSession`.\" Read sessions go to the replica. Writes fail there, or worse, pass in tests where both point at one database.").
fix("read-session-writes", "Take AsyncSession and get_db_session if the function writes.").
applies("read-session-writes", "polar/*.py").

read_session("polar.kit.db.postgres.AsyncReadSession").
write_session("polar.kit.db.postgres.AsyncSession").
reader(F) :- param_type(F,_,T), read_session(T), not writer_param(F), app_def(F,_,_,_).
writer_param(F) :- param_type(F,_,T), write_session(T).
write_call("add"). write_call("add_all"). write_call("delete"). write_call("flush"). write_call("merge").
writes(F,S) :- call(S,F,body,W), write_call(W), receiver(S,T), session_class(T), not arg(S,"load",int(0)).
writes(F,S) :- call(S,F,body,_), target(S,W), repository_write(W).
repository_write("polar.kit.repository.base.RepositoryBase.create").
repository_write("polar.kit.repository.base.RepositoryBase.update").
repository_write("polar.kit.repository.base.RepositorySoftDeletionMixin.soft_delete").
scope("read-session-writes", F) :- reader(F).
violation("read-session-writes", F, S) :- reader(F), writes(F,S).
exemplar("read-session-writes", F) :- reader(F), call(S,F,body,"get_readable_statement").

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L449
rule("relationship-lazy-raise", error).
title("relationship-lazy-raise", "Relationships are lazy=\"raise\"").
why("relationship-lazy-raise", "server/AGENTS.md: \"All relationships use `lazy=\"raise\"`\". An unloaded relationship then fails loudly instead of sending a hidden query per row.").
fix("relationship-lazy-raise", "relationship(..., lazy=\"raise\") and eager-load with joinedload/selectinload where it is needed. Association tables may use selectin or joined.").
applies("relationship-lazy-raise", "polar/models/*.py").

relationship(V,S) :- call(S,V,_,_), target(S,("sqlalchemy.orm.relationship";"sqlalchemy.orm.relationships.relationship")), app_def(V,_,_,_).
safe_lazy("raise"). safe_lazy("raise_on_sql"). safe_lazy("selectin"). safe_lazy("joined"). safe_lazy("write_only"). safe_lazy("noload").
eager_or_raise(S) :- arg(S,"lazy",str(L)), safe_lazy(L).
scope("relationship-lazy-raise", V) :- relationship(V,_).
violation("relationship-lazy-raise", V, S) :- relationship(V,S), not eager_or_raise(S).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/server/AGENTS.md#L438
rule("orm-object-not-id", error).
title("orm-object-not-id", "Create ORM objects from related objects, not their ids").
why("orm-object-not-id", "server/AGENTS.md: \"Set the related ORM object, not its foreign-key id\". case=case is type-checked and fills the relationship in-session; case_id=case.id leaves it unloaded, and reading it later raises.").
fix("orm-object-not-id", "SupportCaseMessage(case=case), adding the relationship() to the model if it is missing.").
applies("orm-object-not-id", "polar/*.py").

creates(S,O,C) :- call(S,O,_,_), target(S,C), model(C), app_def(O,_,_,_).
scope("orm-object-not-id", C) :- creates(_,_,C).
violation("orm-object-not-id", O, S) :- creates(S,O,C), arg(S,K,attr("id")), split(K,_,"id").
exemplar("orm-object-not-id", O) :- creates(S,O,C), arg(S,K,ref(_)), member(V,C), named(V,K), relationship(V,_).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/adr/0009-use-bare-boolean-expressions-in-sqlalchemy-predicates.md#L22-L23
rule("bare-boolean-predicates", error).
title("bare-boolean-predicates", "Write boolean SQL predicates directly").
why("bare-boolean-predicates", "adr/0009-use-bare-boolean-expressions-in-sqlalchemy-predicates.md: \"Do not use `.is_(True)` or `.is_(False)` unless SQL identity semantics are intentionally required.\" `.is_(True)` also means IS TRUE to Postgres, which can skip a partial index and treats NULL differently (ADR-0009).").
fix("bare-boolean-predicates", "statement.where(Order.flag) or statement.where(~Order.flag). Use is_not(True) only when NULL must count as false.").
applies("bare-boolean-predicates", "polar/*.py").

scope("bare-boolean-predicates", M) :- app(M), segment(M,"repository").
violation("bare-boolean-predicates", O, S) :- call(S,O,_,"is_"), arg(S,0,int(0..1)), app_def(O,_,_,_).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/.agents/skills/ship-safety/SKILL.md#L60
rule("money-foreign-keys", error).
title("money-foreign-keys", "Foreign keys on money tables restrict deletes").
why("money-foreign-keys", ".agents/skills/ship-safety/SKILL.md: \"New foreign keys on money tables get `ondelete=\"restrict\"`.\" A stray DELETE must not cascade through orders or payments. The rule is wider: it checks existing foreign keys too.").
fix("money-foreign-keys", "ForeignKey(\"...\", ondelete=\"restrict\")").
applies("money-foreign-keys", "polar/models/*.py").

money("Order"). money("OrderItem"). money("Subscription"). money("Payment"). money("Refund").
money("Dispute"). money("Transaction"). money("WalletTransaction"). money("BillingEntry"). money("Payout").
money_fk(V,S) :- call(S,V,_,"ForeignKey"), member(V,C), named(C,N), money(N), model(C).
money_fk(V,S) :- call(S,V,_,"ForeignKey"), member(V,C), subclass(C,"polar.models.transaction.Transaction").
scope("money-foreign-keys", V) :- money_fk(V,_).
violation("money-foreign-keys", V, S) :- money_fk(V,S), not arg(S,"ondelete",str("restrict")).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/adr/0008-encrypt-secrets-at-rest.md#L22
rule("secrets-encrypted", error).
title("secrets-encrypted", "Secrets are never plain-text columns").
why("secrets-encrypted", "adr/0008-encrypt-secrets-at-rest.md: \"A secret is never a plain-text column.\" A database leak must not leak credentials (ADR-0008).").
fix("secrets-encrypted", "EncryptedStringType for values you must reveal, a *_hash column for values you only look up, both if you need both.").
applies("secrets-encrypted", "polar/models/*.py").

secret_word("secret"). secret_word("password"). secret_word("token").
safe_suffix("hash"). safe_suffix("encrypted"). safe_suffix("at"). safe_suffix("id"). safe_suffix("type"). safe_suffix("count").
safe_suffix("prefix"). safe_suffix("method"). safe_suffix("required").
secret_column(V) :- member(V,C), model(C), def(V,variable,_,_), named(V,N), word(N,W), secret_word(W), not named_safely(N).
named_safely(N) :- last_word(N,W), safe_suffix(W).
encrypted(V) :- var_type(V,"polar.kit.encryption.EncryptedString").
scope("secrets-encrypted", V) :- member(V,C), model(C), encrypted(V).
violation("secrets-encrypted", V, At) :- secret_column(V), var_type(V,"builtins.str"), def(V,_,_,At).
