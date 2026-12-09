/*  Chapter 3 — Arithmetic
    ======================

    Prolog does not evaluate expressions by itself:
      ?- X = 1 + 2.     X = 1+2          (just a term)
      ?- X is 1 + 2.    X = 3            (evaluated)

    Rules of thumb:
      * `Result is Expr`  — everything in Expr must already be bound.
      * Comparisons evaluate both sides:  <  >  =<  >=  =:=  =\=
      * So arithmetic goals usually come AFTER the recursive call that
        computes their inputs (or use an accumulator, see sum_list_acc/2).

    Try:
      ?- sum_by_sign([-2, 4, -5, 1], Pos, Neg).
      ?- pairwise_max([4,7,9], [2,12,6], L).
      ?- cube_odd_square_even([1,2,3,4], L).
*/

%! sum_list_acc(+List, -Sum) is det.
%  Tail-recursive: the running total travels down as an extra argument.
sum_list_acc(L, S) :- sum_list_acc(L, 0, S).

sum_list_acc([], S, S).
sum_list_acc([H|T], Acc, S) :- Acc1 is Acc + H, sum_list_acc(T, Acc1, S).

%! sum_first_n(+List, +N, -Sum) is semidet.
%  Sum of the first N elements; fails if the list is shorter than N.
sum_first_n(_, 0, 0).
sum_first_n([H|T], N, S) :-
    N > 0,
    N1 is N - 1,
    sum_first_n(T, N1, S1),
    S is S1 + H.

%! sum_by_sign(+List, -Pos, -Neg) is det.
%  Pos = sum of the non-negative numbers, Neg = sum of the negative ones.
%    ?- sum_by_sign([-2, 4, -5, 1], P, N).   P = 5, N = -7.
sum_by_sign([], 0, 0).
sum_by_sign([H|T], P, N) :-
    H >= 0,
    sum_by_sign(T, P1, N),
    P is P1 + H.
sum_by_sign([H|T], P, N) :-
    H < 0,
    sum_by_sign(T, P, N1),
    N is N1 + H.

%! list_max(+List, -Max) is semidet.
%! list_min(+List, -Min) is semidet.
%  Fold over the list with the best-so-far as accumulator.
list_max([H|T], M) :- list_max(T, H, M).
list_max([], M, M).
list_max([H|T], Best, M) :- Best1 is max(Best, H), list_max(T, Best1, M).

list_min([H|T], M) :- list_min(T, H, M).
list_min([], M, M).
list_min([H|T], Best, M) :- Best1 is min(Best, H), list_min(T, Best1, M).

%! pairwise_product(+L1, +L2, -L3) is semidet.
%  Element-wise product; fails if the lists have different lengths
%  (no clause matches [] against [_|_], so nothing extra is needed).
%    ?- pairwise_product([2,4,6], [1,2,3], L).   L = [2,8,18].
pairwise_product([], [], []).
pairwise_product([A|As], [B|Bs], [C|Cs]) :-
    C is A * B,
    pairwise_product(As, Bs, Cs).

%! pairwise_max(+L1, +L2, -L3) is semidet.
%! pairwise_min(+L1, +L2, -L3) is semidet.
%    ?- pairwise_max([4,7,9], [2,12,6], L).   L = [4,12,9].
pairwise_max([], [], []).
pairwise_max([A|As], [B|Bs], [C|Cs]) :- C is max(A, B), pairwise_max(As, Bs, Cs).

pairwise_min([], [], []).
pairwise_min([A|As], [B|Bs], [C|Cs]) :- C is min(A, B), pairwise_min(As, Bs, Cs).

%! cube_odd_square_even(+List, -Result) is det.
%  Cube the elements at odd positions (1st, 3rd, ...), square the others.
%  Two mutually recursive predicates replace a position counter + mod.
cube_odd_square_even([], []).
cube_odd_square_even([H|T], [C|R]) :- C is H^3, square_even(T, R).

square_even([], []).
square_even([H|T], [S|R]) :- S is H^2, cube_odd_square_even(T, R).
