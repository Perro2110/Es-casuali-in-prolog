/*  Chapter 1 — Facts, rules and queries
    ====================================

    A Prolog program is a database of:
      * facts   — things that are unconditionally true      father(ugo, luisa).
      * rules   — things that are true IF a body holds      Head :- Body.
    and you run it by asking queries:                       ?- father(X, luisa).

    Names starting with a lowercase letter are atoms (constants),
    names starting with an Uppercase letter or _ are variables.
    A comma in a body means AND, a semicolon means OR.

    Try:
      ?- grandparent(X, luisa).
      ?- ancestor(carlo, Who).
      ?- colleague(emp3, Y).
      ?- path(a, d).
*/

% ---------------------------------------------------------------
% 1.1  Facts: a small family tree
% ---------------------------------------------------------------

father(iolo,    ugo).
father(ugo,     luisa).
father(carlo,   flavio).
father(flavio,  mario).
father(mario,   luigi).
father(mario,   giovanna).
father(marco,   giorgio).
father(giorgio, andrea).
father(giorgio, ilaria).

mother(anna,  luisa).
mother(elena, mario).

% ---------------------------------------------------------------
% 1.2  Rules built on top of facts
% ---------------------------------------------------------------

%! parent(?P, ?C) is nondet.
%  Two clauses with the same head = logical OR.
parent(P, C) :- father(P, C).
parent(P, C) :- mother(P, C).

%! grandparent(?G, ?C) is nondet.
%  The shared variable P joins the two goals (like a SQL join).
grandparent(G, C) :- parent(G, P), parent(P, C).

%! great_grandparent(?G, ?C) is nondet.
great_grandparent(G, C) :- grandparent(G, P), parent(P, C).

%! grandchild(?C, ?G) is nondet.
%  Inverse relations are just the same rule with the arguments swapped.
grandchild(C, G)       :- grandparent(G, C).
great_grandchild(C, G) :- great_grandparent(G, C).

% ---------------------------------------------------------------
% 1.3  Recursion: ancestor of any depth
% ---------------------------------------------------------------
% A first attempt often lists every level by hand
% (parent, grandparent, great_grandparent, ...) and stops at some depth.
% Recursion handles every depth with two clauses:

%! ancestor(?A, ?D) is nondet.
ancestor(A, D) :- parent(A, D).                  % base case
ancestor(A, D) :- parent(A, X), ancestor(X, D).  % recursive case

% ---------------------------------------------------------------
% 1.4  Comparing terms: colleagues
% ---------------------------------------------------------------

works_at(emp1, ibm).
works_at(emp2, ibm).
works_at(emp3, google).
works_at(emp4, crif).
works_at(emp5, google).

%! colleague(?X, ?Y) is nondet.
%  X \== Y must come AFTER the goals that bind X and Y:
%  two unbound variables are always "different".
colleague(X, Y) :-
    works_at(X, Company),
    works_at(Y, Company),
    X \== Y.

% ---------------------------------------------------------------
% 1.5  Transitive closure (and the left-recursion trap)
% ---------------------------------------------------------------

edge(a, b).
edge(b, c).
edge(c, d).

% WRONG — loops forever once the facts run out:
%
%   edge(X, Z) :- edge(X, Y), edge(Y, Z).
%
% The rule calls itself as its first goal with nothing bound, so Prolog
% keeps descending without ever making progress.
% Fix: keep base facts and the closure in two different predicates,
% and put the base relation first in the body.

%! path(?X, ?Z) is nondet.
path(X, Y) :- edge(X, Y).
path(X, Z) :- edge(X, Y), path(Y, Z).
