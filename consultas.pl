:- encoding(utf8).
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

leer_consulta(Texto, Consulta) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\r\n", " \t\r\n", Palabras),
    maplist(str_a_token, Palabras, Tokens),
    once(phrase(consulta(Consulta), Tokens)).

% corte verde. Si idenitifica un string numerico lo transforma y se detiene ahi
% la segunda clausula ya excluye numeros por seguridad, lo unico que ahorramos
% es la decision extra.
str_a_token(String, Number) :-
    number_string(Number, String), !.

str_a_token(String, Atom) :-
    \+ number_string(_, String), atom_string(Atom, String).

consulta(ternas(M))     --> [ternas, con, M], { atom(M) }.
consulta(puentes(M, B)) --> [puentes, de, M, a, B], { atom(M), atom(B) }.
consulta(cadena(X, Y))  --> [cadena, de, X, a, Y], { atom(X), atom(Y) }.
consulta(cartas(Cond))  --> [cartas, con], cond_o(Cond).
consulta(cuantas(Cond)) --> cuantas_tok, [cartas, con], cond_o(Cond).

cuantas_tok --> ['cuántas'].
cuantas_tok --> [cuantas].

cond_o(A o B) --> cond_y(A), [o], cond_o(B).
cond_o(A)     --> cond_y(A).

cond_y(A y B) --> cond_no(A), [y], cond_y(B).
cond_y(A)     --> cond_no(A).

cond_no(no A) --> [no], cond_no(A).
cond_no(A)    --> cond_simple(A).

cond_simple(Car > Val) --> car_tok(Car), [mayor, que], valor_tok(Val).
cond_simple(Car < Val) --> car_tok(Car), [menor, que], valor_tok(Val).
cond_simple(Car = Val) --> car_tok(Car), valor_tok(Val).

car_tok(nivel)    --> [nivel].
car_tok(atributo) --> [atributo].
car_tok(poder)    --> [poder].

valor_tok(Val) --> [Val], { number(Val) }.
valor_tok(Val) --> [Val], { atom(Val), \+ palabra_reservada(Val) }.

palabra_reservada(y).
palabra_reservada(o).
palabra_reservada(no).
palabra_reservada(mayor).
palabra_reservada(menor).
palabra_reservada(que).