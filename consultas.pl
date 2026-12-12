:- dynamic mostro/4.

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

cartas(Cond, L) :-
    findall(N, (mostro(N, Niv, Atr, Pod), cumple(mostro(N, Niv, Atr, Pod), Cond)), Todos),
    sort(Todos, L).

cumple(M, A y B) :-
    cumple(M, A), cumple(M, B).

cumple(M, A o B) :-
    cumple(M, A) ; cumple(M, B).

cumple(M, no A) :-
    \+ cumple(M, A).

cumple(M, Cond) :-
    Cond =.. [Op, Car, Val], caracteristica(M, Car, ValCarta), aplicar(Op, ValCarta, Val).

caracteristica(mostro(_, Niv, _, _), nivel, Niv).
caracteristica(mostro(_, _, Atr, _), atributo, Atr).
caracteristica(mostro(_, _, _, Pod), poder, Pod).

aplicar(Op, X, Y) :-
    op_igualdad(Op), call(Op, X, Y).

aplicar(Op, X, Y) :-
    op_orden(Op), number(X), number(Y), call(Op, X, Y).

op_igualdad(=).
op_igualdad(\=).

op_orden(<).
op_orden(>).
op_orden(=<).
op_orden(>=).