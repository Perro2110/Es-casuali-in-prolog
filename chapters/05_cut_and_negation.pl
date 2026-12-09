/*  Chapter 5 — Cut, negation and if-then-else
    ==========================================

    By default Prolog backtracks: when asked for more answers (;) it goes
    back and tries every other clause. Three tools control that:

      !               cut: commit to this clause, drop the remaining
                      alternatives of the current predicate.
      \+ Goal         negation as failure: true if Goal has no solution.
      (C -> T ; E)    if-then-else: if C succeeds, run T, else run E.

    Green cut: only removes useless choice points; the meaning is unchanged.
    Red cut:   the program is WRONG without it — the clauses below the
               cut rely on it being there.

    Prefer, in order: mutually exclusive guards (as in chapters 3-4),
    then if-then-else, then cut.
*/

% ---------------------------------------------------------------
% 5.1  The same predicate, four ways
% ---------------------------------------------------------------

%! max_guards(+X, +Y, -Max) — pure logic, no cut.
max_guards(X, Y, X) :- X >= Y.
max_guards(X, Y, Y) :- X < Y.

%! max_green(+X, +Y, -Max) — green cut: still correct if you delete the !.
max_green(X, Y, X) :- X >= Y, !.
max_green(X, Y, Y) :- X < Y.

%! max_red(+X, +Y, -Max) — red cut: the second clause has no guard.
%  Pitfall: max_red(5, 1, 1) succeeds! The head fails to unify 5 with 1,
%  the cut is never reached and the unguarded clause answers "yes".
max_red(X, Y, X) :- X >= Y, !.
max_red(_, Y, Y).

%! max_ite(+X, +Y, -Max) — if-then-else: one clause, no pitfalls.
max_ite(X, Y, M) :- ( X >= Y -> M = X ; M = Y ).

% ---------------------------------------------------------------
% 5.2  Cut to stop at the first answer
% ---------------------------------------------------------------

%! member_once(+X, +List) is semidet.
%  Like member/2 but succeeds at most once (this is what memberchk/2 does).
member_once(X, [X|_]) :- !.
member_once(X, [_|T]) :- member_once(X, T).

% ---------------------------------------------------------------
% 5.3  Negation as failure
% ---------------------------------------------------------------

%! not_member(+X, +List) is semidet.
not_member(X, L) :- \+ member(X, L).

% \+ is "not provable", not logical negation. With unbound variables:
%   ?- \+ member(X, [1,2]).   false — because SOME X is a member.
% So always call \+ on goals whose variables are already bound.

% ---------------------------------------------------------------
% 5.4  If-then-else inside recursion
% ---------------------------------------------------------------

%! count_ite(+X, +List, -N) is det.
%  Same as count_occurrences/3 from chapter 2, in a single recursive clause.
count_ite(_, [], 0).
count_ite(X, [Y|T], N) :-
    count_ite(X, T, N0),
    ( X == Y -> N is N0 + 1 ; N = N0 ).
