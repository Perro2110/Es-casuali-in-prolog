# Prolog, by example

A small, hands-on guide to Prolog, built from the exercises I solved while learning it.
Each chapter is one loadable `.pl` file. Its comments explain the concept, and its
predicates are worked examples you can query.

## Getting started

Install [SWI-Prolog](https://www.swi-prolog.org/download/stable), then:

```bash
swipl chapters/01_facts_and_rules.pl
```

```prolog
?- grandparent(G, luigi).
G = flavio ;
G = elena.
```

Press `;` for the next answer and `.` to stop. Use `make.` to reload after editing a file,
and `halt.` to quit.

## Chapters

| # | File | You will learn |
|---|------|----------------|
| 1 | [Facts and rules](chapters/01_facts_and_rules.pl) | facts, rules, queries, recursion, the left-recursion trap |
| 2 | [Lists and recursion](chapters/02_lists_and_recursion.pl) | `[H\|T]`, base and recursive cases, accumulators |
| 3 | [Arithmetic](chapters/03_arithmetic.pl) | `is`, comparisons, sums, max and min, element-wise operations |
| 4 | [List processing](chapters/04_list_processing.pl) | take and split, delete, sets, sorted insert and merge |
| 5 | [Cut and negation](chapters/05_cut_and_negation.pl) | `!`, green and red cuts, `\+`, if-then-else |
| 6 | [Higher-order](chapters/06_higher_order.pl) | `maplist`, `include`, `foldl`, lambdas, `findall`/`bagof`/`setof` |

Chapters 2–4 end with a **Variants** section. It holds alternative solutions to the same
exercises (with cuts, with counters, counting up instead of down, ...), so you can compare styles.

### Reading the predicate headers

Each predicate is documented in [PlDoc](https://www.swi-prolog.org/pldoc/package/pldoc.html)
style, SWI-Prolog's documentation format:

```prolog
%! take(+N, +List, -Prefix) is semidet.
```

- `+` is an input (must be bound), `-` is an output, and `?` can be either.
- `det` succeeds exactly once.
- `semidet` succeeds at most once (it may fail).
- `nondet` can give several answers on backtracking.

## Cheat sheet

```prolog
father(ugo, luisa).                 % fact
parent(X, Y) :- father(X, Y).       % rule: head :- body
a, b                                % AND
a ; b                               % OR
\+ goal                             % NOT (negation as failure)
( Cond -> Then ; Else )             % if-then-else
!                                   % cut: commit to this clause

[H|T]                               % list with head H and tail T
X = Y                               % unify (pattern match)
X == Y      X \== Y                 % identical / not identical (no binding)
N is 1 + 2                          % evaluate arithmetic
X < Y   X =< Y   X =:= Y   X =\= Y  % arithmetic comparison
```

**The recipe for list predicates:**

```prolog
len([], 0).                                   % 1. base case
len([_|T], N) :- len(T, N0), N is N0 + 1.     % 2. handle the head, recurse on the tail
```

## Common pitfalls

- **`=` is not assignment.** `X = 1 + 2` gives `X = 1+2`. Use `X is 1 + 2`.
- **`is` needs bound values.** Put arithmetic after the goals that compute its inputs.
- **Left recursion loops forever.** `p(X,Z) :- p(X,Y), p(Y,Z).` never terminates. See `path/2` in chapter 1.
- **Red cuts are fragile.** If removing a `!` changes the answers, make the guards explicit instead. See `max_red/3` in chapter 5.
- **`\+` with unbound variables** does not mean "for all". Bind the variables first.

## Running the tests

Every predicate has a unit test ([plunit](https://www.swi-prolog.org/pldoc/package/plunit.html)):

```bash
swipl -g run_tests -t halt tests/tests.pl
```

The *"succeeded with choicepoint"* warnings are expected. Most predicates here use
mutually exclusive guards (`X >= Y` / `X < Y`) instead of cuts. After the first answer
Prolog still keeps the other clause open, then finds it fails. That is correct, only slightly
less efficient. Chapter 5 shows how `!` and `->` remove those choice points.

## License

[MIT](LICENSE)
