/*  Unit tests for every chapter.
    Run:  swipl -g run_tests -t halt tests/tests.pl
*/

:- use_module(library(plunit)).
:- ensure_loaded('../chapters/01_facts_and_rules').
:- ensure_loaded('../chapters/02_lists_and_recursion').
:- ensure_loaded('../chapters/03_arithmetic').
:- ensure_loaded('../chapters/04_list_processing').
:- ensure_loaded('../chapters/05_cut_and_negation').
:- ensure_loaded('../chapters/06_higher_order').

:- begin_tests(facts_and_rules).
test(grandparent, all(G == [flavio, elena])) :- grandparent(G, luigi).   % via father and via mother
test(great_grandparent) :- great_grandparent(carlo, luigi).
test(grandchild, all(C == [andrea, ilaria])) :- grandchild(C, marco).
test(ancestor_deep) :- ancestor(carlo, giovanna).
test(colleague, all(Y == [emp5])) :- colleague(emp3, Y).
test(path, all(Z == [b, c, d])) :- path(a, Z).
test(no_path, fail) :- path(d, a).
:- end_tests(facts_and_rules).

:- begin_tests(lists).
test(member) :- my_member(3, [1,2,3]).
test(not_member, fail) :- my_member(5, [1,2,3]).
test(first, X == a) :- first([a,b], X).
test(last, X == 4) :- my_last([1,2,3,4], X).
test(append, X == [1,2,3,4]) :- my_append([1,2], [3,4], X).
test(append_backwards, all(A-B == [[]-[1,2], [1]-[2], [1,2]-[]])) :-
    my_append(A, B, [1,2]).
test(length, N == 3) :- my_length([a,b,c], N).
test(reverse, R == [c,b,a]) :- my_reverse([a,b,c], R).
test(reverse_acc, R == [c,b,a]) :- reverse_acc([a,b,c], R).
test(count, N == 3) :- count_occurrences(3, [1,3,2,3,3], N).
test(odd_positions, L == [a,c,e]) :- odd_positions([a,b,c,d,e], L).
:- end_tests(lists).

:- begin_tests(arithmetic).
test(sum_acc, S == 6) :- sum_list_acc([1,2,3], S).
test(sum_first_n, S == 6) :- sum_first_n([1,2,3,4], 3, S).
test(sum_first_n_short, fail) :- sum_first_n([1], 3, _).
test(sum_by_sign, P-N == 5-(-7)) :- sum_by_sign([-2,4,-5,1], P, N).
test(sum_by_sign_empty, P-N == 0-0) :- sum_by_sign([], P, N).
test(max, M == 9) :- list_max([3,9,2], M).
test(min, M == 2) :- list_min([3,9,2], M).
test(prod, L == [2,8,18]) :- pairwise_product([2,4,6], [1,2,3], L).
test(prod_mismatch, fail) :- pairwise_product([1], [1,2,3], _).
test(pmax, L == [4,12,9]) :- pairwise_max([4,7,9], [2,12,6], L).
test(pmax_mismatch, fail) :- pairwise_max([4,7,9], [2,12], _).
test(pmin, L == [2,7,6]) :- pairwise_min([4,7,9], [2,12,6], L).
test(cube_square, L == [1,4,27,16]) :- cube_odd_square_even([1,2,3,4], L).
:- end_tests(arithmetic).

:- begin_tests(list_processing).
test(take, L == [a,b,c]) :- take(3, [a,b,c,d,e], L).
test(take_short, fail) :- take(3, [i,k], _).
test(split_at, F-B == [1,2]-[3,4,5]) :- split_at(2, [1,2,3,4,5], F, B).
test(split_by_sign, P-N == [4,0]-[-2,-5]) :- split_by_sign([-2,4,0,-5], P, N).
test(partition, G-L == [4,5]-[1,2,3]) :- partition_by(3, [1,4,2,5,3], G, L).
test(delete_all, L == [1,3]) :- delete_all(2, [2,1,2,3], L).
test(delete_first, L == [1,3,2]) :- delete_first(2, [1,2,3,2], L).
test(subtract, L == [4,5]) :- subtract_all([1,2,3], [1,2,3,4,2,1,5], L).
test(subtract_none, L == [1,2]) :- subtract_all([8], [1,2], L).
test(substitute, L == [1,9,3,9]) :- substitute(2, 9, [1,2,3,2], L).
test(dedup, S == [1,2,3,4]) :- remove_duplicates([1,2,2,3,1,4], S).
test(intersection, L == [2,3]) :- set_intersection([1,2,3], [2,3,4], L).
test(select_greater, L == [5,7]) :- select_greater_in([1,5,7,9], 3, [5,7,1], L).
test(insert_sorted, L == [1,3,4,7]) :- insert_sorted(4, [1,3,7], L).
test(insertion_sort, L == [1,2,3,5]) :- insertion_sort([3,1,5,2], L).
test(merge, L == [1,2,3,4,7,9]) :- merge_sorted([1,4,7], [2,3,9], L).
:- end_tests(list_processing).

:- begin_tests(cut_and_negation).
test(max_guards, M == 5) :- max_guards(2, 5, M).
test(max_green, M == 5) :- max_green(5, 2, M).
test(max_ite, M == 5) :- max_ite(2, 5, M).
test(red_cut_pitfall) :- max_red(5, 1, 1).   % wrong, but that is the lesson
test(member_once) :- member_once(a, [a,b,a]).
test(not_member) :- not_member(z, [a,b]).
test(count_ite, N == 3) :- count_ite(3, [1,3,2,3,3], N).
:- end_tests(cut_and_negation).

:- begin_tests(higher_order).
test(prod_hof, L == [2,8,18]) :- pairwise_product_hof([2,4,6], [1,2,3], L).
test(squares, L == [1,4,9]) :- squares([1,2,3], L).
test(greater_than, L == [4,5]) :- greater_than(3, [1,4,2,5,3], L).
test(sum_fold, S == 10) :- sum_fold([1,2,3,4], S).
test(children_of, Cs == [giovanna, luigi]) :- children_of(mario, Cs).
test(ancestors, As == [ugo, anna, iolo]) :- all_ancestors(luisa, As).
:- end_tests(higher_order).

:- begin_tests(variants).
test(last_cut, X == 4) :- my_last_cut([1,2,3,4], X).
test(count_cut, N == 3) :- count_cut(3, [1,3,2,3,3], N).
test(odd_counter, L == [a,c,e]) :- odd_positions_counter([a,b,c,d,e], L).
test(max_rec, M == 9) :- list_max_rec([3,9,2], M).
test(min_rec, M == 2) :- list_min_rec([3,9,2], M).
test(pmax_cut, L == [4,12,9]) :- pairwise_max_cut([4,7,9], [2,12,6], L).
test(pmax_cut_equal, L == [5]) :- pairwise_max_cut([5], [5], L).
test(sum_strict, S == 6) :- sum_first_n_strict([1,2,3,4], 3, S).
test(sum_strict_short, fail) :- sum_first_n_strict([1], 3, _).
test(cube_counter, L == [1,4,27,16]) :- cube_odd_square_even_counter([1,2,3,4], L).
test(take_up, L == [a,b,c]) :- take_count_up(3, [a,b,c,d,e], L).
test(take_up_short, fail) :- take_count_up(3, [i,k], _).
test(take_up_enum, all(N-P == [0-[], 1-[a], 2-[a,b]])) :- take_count_up(N, [a,b], P).
test(take_upto, L == [i,k]) :- take_upto(3, [i,k], L).
test(delete_all_cut, L == [1,3]) :- delete_all_cut(2, [2,1,2,3], L).
test(delete_last, L == [1,2,3]) :- delete_last(2, [1,2,3,2], L).
test(subtract_cut, L == [4,5]) :- subtract_all_cut([1,2,3], [1,2,3,4,2,1,5], L).
test(dedup_last, S == [2,3,1,4]) :- remove_duplicates_keep_last([1,2,2,3,1,4], S).
test(insert_cut, L == [1,3,4,7]) :- insert_sorted_cut(4, [1,3,7], L).
test(insert_skip, L == [1,3,4,7]) :- insert_sorted_skip(4, [1,3,7], L).
test(insert_skip_end, L == [1,3,9]) :- insert_sorted_skip(9, [1,3], L).
test(merge_cut, L == [1,2,3,4,7,9]) :- merge_sorted_cut([1,4,7], [2,3,9], L).
:- end_tests(variants).
