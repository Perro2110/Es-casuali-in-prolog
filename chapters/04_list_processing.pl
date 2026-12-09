/*  Chapter 4 — Classic list exercises
    ==================================

    Taking, splitting, filtering, deleting, set operations and sorted lists.
    Most of these are typical exam questions.

    Try:
      ?- take(3, [a,b,c,d,e], L).
      ?- subtract_all([1,2,3], [1,2,3,4,2,1,5], L).
      ?- merge_sorted([1,4,7], [2,3,9], L).
*/

% ---------------------------------------------------------------
% 4.1  Taking and splitting
% ---------------------------------------------------------------

%! take(+N, +List, -Prefix) is semidet.
%  First N elements; fails if the list has fewer than N.
%    ?- take(3, [a,b,c,d], L).   L = [a,b,c].
%    ?- take(3, [i,k], L).       false.
take(0, _, []).
take(N, [H|T], [H|R]) :- N > 0, N1 is N - 1, take(N1, T, R).

%! split_at(+N, +List, -Front, -Back) is semidet.
%    ?- split_at(2, [1,2,3,4,5], F, B).   F = [1,2], B = [3,4,5].
split_at(0, L, [], L).
split_at(N, [H|T], [H|F], B) :- N > 0, N1 is N - 1, split_at(N1, T, F, B).

%! split_by_sign(+List, -NonNegative, -Negative) is det.
split_by_sign([], [], []).
split_by_sign([H|T], [H|P], N) :- H >= 0, split_by_sign(T, P, N).
split_by_sign([H|T], P, [H|N]) :- H < 0,  split_by_sign(T, P, N).

%! partition_by(+Pivot, +List, -Greater, -NotGreater) is det.
%    ?- partition_by(3, [1,4,2,5,3], G, L).   G = [4,5], L = [1,2,3].
partition_by(_, [], [], []).
partition_by(P, [H|T], [H|G], L) :- H > P,  partition_by(P, T, G, L).
partition_by(P, [H|T], G, [H|L]) :- H =< P, partition_by(P, T, G, L).

% ---------------------------------------------------------------
% 4.2  Deleting and replacing
% ---------------------------------------------------------------

%! delete_all(+X, +List, -Rest) is det.
%  Remove every occurrence of X.
delete_all(_, [], []).
delete_all(X, [Y|T], R)     :- X == Y,  delete_all(X, T, R).
delete_all(X, [Y|T], [Y|R]) :- X \== Y, delete_all(X, T, R).

%! delete_first(+X, +List, -Rest) is semidet.
%  Remove only the first occurrence of X; fails if X is not in the list.
%    ?- delete_first(2, [1,2,3,2], L).   L = [1,3,2].
delete_first(X, [Y|T], T)     :- X == Y.
delete_first(X, [Y|T], [Y|R]) :- X \== Y, delete_first(X, T, R).

%! subtract_all(+ToRemove, +List, -Rest) is det.
%  Remove from List every element that appears in ToRemove.
%    ?- subtract_all([1,2,3], [1,2,3,4,2,1,5], L).   L = [4,5].
subtract_all([], L, L).
subtract_all([X|Xs], L, R) :- delete_all(X, L, L1), subtract_all(Xs, L1, R).

%! substitute(+Old, +New, +List, -Result) is det.
%    ?- substitute(2, 9, [1,2,3,2], L).   L = [1,9,3,9].
substitute(_, _, [], []).
substitute(Old, New, [X|T], [New|R]) :- X == Old,  substitute(Old, New, T, R).
substitute(Old, New, [X|T], [X|R])   :- X \== Old, substitute(Old, New, T, R).

% ---------------------------------------------------------------
% 4.3  Lists as sets
% ---------------------------------------------------------------

%! remove_duplicates(+List, -Set) is det.
%  Keeps the FIRST occurrence of each element, in order.
%    ?- remove_duplicates([1,2,2,3,1,4], S).   S = [1,2,3,4].
remove_duplicates([], []).
remove_duplicates([H|T], [H|R]) :- delete_all(H, T, T1), remove_duplicates(T1, R).

%! set_intersection(+A, +B, -AB) is det.
%  \+ Goal is "negation as failure": true if Goal cannot be proven.
%    ?- set_intersection([1,2,3], [2,3,4], L).   L = [2,3].
set_intersection([], _, []).
set_intersection([H|T], B, [H|R]) :- memberchk(H, B),    set_intersection(T, B, R).
set_intersection([H|T], B, R)     :- \+ memberchk(H, B), set_intersection(T, B, R).

%! select_greater_in(+List, +Min, +Allowed, -Result) is det.
%  Keep the elements of List that are greater than Min AND appear in Allowed.
select_greater_in([], _, _, []).
select_greater_in([H|T], Min, A, [H|R]) :-
    H > Min, memberchk(H, A),
    select_greater_in(T, Min, A, R).
select_greater_in([H|T], Min, A, R) :-
    \+ (H > Min, memberchk(H, A)),
    select_greater_in(T, Min, A, R).

% ---------------------------------------------------------------
% 4.4  Sorted lists
% ---------------------------------------------------------------

%! insert_sorted(+X, +Sorted, -Result) is det.
insert_sorted(X, [], [X]).
insert_sorted(X, [H|T], [X,H|T]) :- X =< H.
insert_sorted(X, [H|T], [H|R])   :- X > H, insert_sorted(X, T, R).

%! insertion_sort(+List, -Sorted) is det.
insertion_sort([], []).
insertion_sort([H|T], S) :- insertion_sort(T, S1), insert_sorted(H, S1, S).

%! merge_sorted(+A, +B, -Merged) is det.
%  Merge two sorted lists into one sorted list (the core of merge sort).
merge_sorted([], L, L).
merge_sorted([H|T], [], [H|T]).
merge_sorted([A|As], [B|Bs], [A|R]) :- A =< B, merge_sorted(As, [B|Bs], R).
merge_sorted([A|As], [B|Bs], [B|R]) :- A > B,  merge_sorted([A|As], Bs, R).

% ---------------------------------------------------------------
% Variants — same job, different style
% ---------------------------------------------------------------

%! take_count_up(?N, +List, -Prefix) is nondet.
%  Counts UP instead of down: N is computed after the recursive call
%  (N is N1 + 1). Works with N bound, and with N unbound it enumerates
%  every prefix: ?- take_count_up(N, [a,b], P).
take_count_up(0, _, []).
take_count_up(N, [H|T], [H|R]) :- take_count_up(N1, T, R), N is N1 + 1.

%! take_upto(+N, +List, -Prefix) is det.
%  Lenient take: if the list is shorter than N, return the whole list
%  instead of failing.
take_upto(0, _, []) :- !.
take_upto(_, [], []) :- !.
take_upto(N, [H|T], [H|R]) :- N1 is N - 1, take_upto(N1, T, R).

%! delete_all_cut(+X, +List, -Rest) is det.
%  Cut version of delete_all/3.
delete_all_cut(_, [], []) :- !.
delete_all_cut(X, [X|T], R) :- !, delete_all_cut(X, T, R).
delete_all_cut(X, [Y|T], [Y|R]) :- delete_all_cut(X, T, R).

%! delete_last(+X, +List, -Rest) is semidet.
%  Remove the LAST occurrence: drop X only where it no longer appears later.
%    ?- delete_last(2, [1,2,3,2], L).   L = [1,2,3].
delete_last(X, [X|T], T) :- \+ memberchk(X, T), !.
delete_last(X, [Y|T], [Y|R]) :- delete_last(X, T, R).

%! subtract_all_cut(+ToRemove, +List, -Rest) is det.
%  Cut version of subtract_all/3, with an early exit on an empty list.
subtract_all_cut(_, [], []) :- !.
subtract_all_cut([], L, L) :- !.
subtract_all_cut([X|Xs], L, R) :- delete_all_cut(X, L, L1), subtract_all_cut(Xs, L1, R).

%! remove_duplicates_keep_last(+List, -Set) is det.
%  Keep an element only if it does NOT appear again later,
%  so the LAST occurrence survives.
%    ?- remove_duplicates_keep_last([1,2,2,3,1,4], S).   S = [2,3,1,4].
remove_duplicates_keep_last([], []).
remove_duplicates_keep_last([H|T], R) :-
    (   memberchk(H, T)
    ->  R = R1
    ;   R = [H|R1]
    ),
    remove_duplicates_keep_last(T, R1).

%! insert_sorted_cut(+X, +Sorted, -Result) is det.
%  Green cut: stop as soon as X has found its place.
insert_sorted_cut(X, [], [X]).
insert_sorted_cut(X, [H|T], [X,H|T]) :- X =< H, !.
insert_sorted_cut(X, [H|T], [H|R]) :- insert_sorted_cut(X, T, R).

%! insert_sorted_skip(+X, +Sorted, -Result) is det.
%  Flipped logic: skip elements while X is bigger, otherwise put X in front.
%  The second clause catches both "end of list" and "found the place".
insert_sorted_skip(X, [H|T], [H|R]) :- X > H, !, insert_sorted_skip(X, T, R).
insert_sorted_skip(X, L, [X|L]).

%! merge_sorted_cut(+A, +B, -Merged) is det.
merge_sorted_cut([], L, L) :- !.
merge_sorted_cut(L, [], L) :- !.
merge_sorted_cut([A|As], [B|Bs], [A|R]) :- A =< B, !, merge_sorted_cut(As, [B|Bs], R).
merge_sorted_cut(As, [B|Bs], [B|R]) :- merge_sorted_cut(As, Bs, R).
