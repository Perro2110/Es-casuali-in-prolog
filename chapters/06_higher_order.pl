/*  Chapter 6 — Higher-order predicates and collecting answers
    ==========================================================

    Many of the recursive predicates from earlier chapters are one-liners
    with the library predicates below (SWI-Prolog, library(apply) and
    library(yall), both autoloaded).

      maplist(G, L1, L2)       apply G to every pair of elements
      include(G, L, Kept)      keep the elements for which G succeeds
      exclude(G, L, Dropped)   the opposite of include
      foldl(G, L, V0, V)       left fold with an accumulator
      [X,Y]>>Goal              anonymous predicate (lambda)

      findall(T, Goal, L)      all solutions (empty list if none)
      bagof(T, Goal, L)        like findall, but fails if none and groups
                               by free variables
      setof(T, Goal, L)        like bagof, sorted and without duplicates

    Try:
      ?- children_of(mario, Cs).
      ?- greater_than(3, [1,4,2,5,3], L).
*/

:- ensure_loaded('01_facts_and_rules').

%! pairwise_product_hof(+L1, +L2, -L3) — chapter 3, with maplist/4.
pairwise_product_hof(L1, L2, L3) :-
    maplist([A, B, C]>>(C is A * B), L1, L2, L3).

%! squares(+List, -Squares)
squares(L, S) :- maplist([X, Y]>>(Y is X * X), L, S).

%! greater_than(+Pivot, +List, -Greater) — chapter 4, with include/3.
%  <(Pivot) is a partial goal: call(<(3), X) runs 3 < X.
greater_than(P, L, G) :- include(<(P), L, G).

%! sum_fold(+List, -Sum) — chapter 3, with foldl/4.
sum_fold(L, S) :- foldl([X, A0, A]>>(A is A0 + X), L, 0, S).

%! children_of(+Parent, -Children) — sorted, no duplicates, fails if none.
children_of(P, Cs) :- setof(C, parent(P, C), Cs).

%! all_ancestors(+Person, -Ancestors) — empty list if none.
all_ancestors(X, As) :- findall(A, ancestor(A, X), As).
