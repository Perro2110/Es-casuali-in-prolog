/*  Chapter 2 — Lists and recursion
    ===============================

    A list is either
      []        the empty list, or
      [H|T]     a head element H followed by a tail list T.

    [1,2,3] is just sugar for [1|[2|[3|[]]]], and [X] is the same as [X|[]].

    Almost every list predicate follows the same recipe:
      1. a base case for []  (or a one-element list)
      2. a recursive case that handles H and recurses on T

    The standard library already has member/2, append/3, last/2, length/2,
    reverse/2 ... The my_ versions below exist to show how they work.

    Try:
      ?- my_append(X, Y, [1,2,3]).     % append also runs "backwards"!
      ?- my_reverse([a,b,c], R).
      ?- count_occurrences(3, [1,3,2,3,3], N).
*/

%! my_member(?X, ?List) is nondet.
%  No base case for []: the empty list contains nothing, so we just fail.
my_member(X, [X|_]).
my_member(X, [_|T]) :- my_member(X, T).

%! first(?List, ?X) is semidet.
first([X|_], X).

%! my_last(?List, ?X) is semidet.
my_last([X], X).
my_last([_|T], X) :- T = [_|_], my_last(T, X).   % T non-empty: no duplicate answers

%! my_append(?A, ?B, ?AB) is nondet.
%  The head of A becomes the head of the result; A shrinks until it is [].
my_append([], L, L).
my_append([H|T], L, [H|R]) :- my_append(T, L, R).

%! my_length(+List, -N) is det.
%  `is` evaluates arithmetic: N = N1 + 1 would only build the term N1+1.
my_length([], 0).
my_length([_|T], N) :- my_length(T, N1), N is N1 + 1.

%! my_reverse(+List, -Reversed) is det.
%  Naive version: O(n^2), because append walks the whole partial result.
my_reverse([], []).
my_reverse([H|T], R) :- my_reverse(T, RT), my_append(RT, [H], R).

%! reverse_acc(+List, -Reversed) is det.
%  Accumulator version: O(n). The accumulator is the "reversed so far" list.
reverse_acc(L, R) :- reverse_acc(L, [], R).

reverse_acc([], Acc, Acc).
reverse_acc([H|T], Acc, R) :- reverse_acc(T, [H|Acc], R).

%! count_occurrences(+X, +List, -N) is det.
%  The guards (==, \==) make the two recursive clauses mutually exclusive,
%  so no cut is needed and there is exactly one answer.
count_occurrences(_, [], 0).
count_occurrences(X, [Y|T], N) :-
    X == Y,
    count_occurrences(X, T, N1),
    N is N1 + 1.
count_occurrences(X, [Y|T], N) :-
    X \== Y,
    count_occurrences(X, T, N).

%! odd_positions(+List, -Odds) is det.
%  Keep the 1st, 3rd, 5th, ... elements by consuming two at a time.
odd_positions([], []).
odd_positions([X], [X]).
odd_positions([X,_|T], [X|R]) :- odd_positions(T, R).
