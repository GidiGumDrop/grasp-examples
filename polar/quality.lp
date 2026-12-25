% Code that should not exist.

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/.agents/skills/reuse-check/SKILL.md#L12-L13
rule("no-duplicate-functions", error).
title("no-duplicate-functions", "The same function body may not exist twice").
why("no-duplicate-functions", ".agents/skills/reuse-check/SKILL.md: \"new code that duplicates something the repo already has\". The copy misses the next bug fix. Agents write one whenever they do not search first. The rule is wider: it checks existing code too.").
fix("no-duplicate-functions", "Import the existing function, or move it to polar.kit if neither module should own it.").
applies("no-duplicate-functions", "polar/*.py").

% Size counts statements and calls, so trivial bodies may repeat.
% Versioned routes repeat a body on purpose: only their schemas differ.
sizable(F,H) :- body(F,H,N), N >= 6, app_def(F,_,_,_), not route(F,_), not named(F,"__init__").
scope("no-duplicate-functions", F) :- sizable(F,_).
violation("no-duplicate-functions", F, At) :- sizable(F,H), sizable(G,H), F > G, def(F,_,_,At).

% Source: https://github.com/polarsource/polar/blob/5c34d7cf9f2ce530fd6e608085dee197be05e3c2/.agents/skills/slop-check/SKILL.md#L61
rule("no-dead-code", error).
title("no-dead-code", "Every function and class is used somewhere").
why("no-dead-code", ".agents/skills/slop-check/SKILL.md: \"Added in the diff but nothing calls it\". Code nothing calls still has to be read, tested and migrated. The rule is wider: it checks existing code too.").
fix("no-dead-code", "Delete it.").
applies("no-dead-code", "polar/*.py").

% By name: one mention anywhere, even in a string, counts as a use.
candidate(S,N) :- app_def(S,(function;method;class),_,_), named(S,N), not framework(S).
framework(S) :- decorated(S,_).
framework(S) :- call(_,S,decorator,_).
framework(S) :- member(S,C), outside_base(C).
framework(S) :- named(S,("__init__";"main")).
framework(S) :- special_method(S).
outside_base(C) :- base(C,B), not def(B,class,_,_), B != "typing.Protocol".
outside_base(C) :- base(C,B), outside_base(B), def(B,class,_,_).
special_method(S) :- named(S,N), split(N,_,""), def(S,method,_,_).
scope("no-dead-code", S) :- candidate(S,_).
violation("no-dead-code", S, At) :- candidate(S,N), not mentioned(N), def(S,_,_,At).
