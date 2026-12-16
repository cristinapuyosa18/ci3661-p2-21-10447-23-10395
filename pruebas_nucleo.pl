:- use_module(library(plunit)).
:- consult(nucleo).

limpiar :-
    retractall(mostro(_,_,_,_)), retractall(conjuro(_)),
    retractall(en_mazo(_,_)), retractall(en_mano(_)).

catalogo :-
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    assertz(mostro(tres, 7, viento, 2500)).

ejemplo :-                
    limpiar, catalogo,
    forall(member(N, [uno,dos,tres]), (assertz(en_mazo(N,1)), assertz(en_mano(N)))).

sin_copia_de_uno :-
    limpiar, catalogo,
    assertz(en_mazo(dos,1)), assertz(en_mazo(tres,1)), assertz(en_mano(uno)).
    
con_conjuro :-
    ejemplo,
    assertz(conjuro(mundo_chiquito)),
    assertz(en_mazo(mundo_chiquito,3)), assertz(en_mano(mundo_chiquito)).

con_cadena :-
    ejemplo,
    assertz(mostro(cuatro, 9, agua,   2500)),
    assertz(mostro(cinco,  1, fuego,   100)).

ternas(L) :- findall(t(M,P,B), terna(M,P,B), L0), sort(L0, L).


:- begin_tests(nucleo).

test(compatibles_exactamente_una, [setup(ejemplo), nondet]) :-
    compatibles(uno, dos), compatibles(dos, tres), \+ compatibles(uno, tres).

test(no_consigo_mismo, [setup(ejemplo)]) :-
    \+ compatibles(uno, uno).

test(ternas_del_enunciado, [setup(ejemplo), true(L == [t(dos,tres,dos), t(dos,uno,dos),
        t(tres,dos,tres), t(tres,dos,uno), t(uno,dos,tres), t(uno,dos,uno)])]) :-
    ternas(L).

test(copias_buscado_igual_a_mano_solo_si_en_mazo, [setup(sin_copia_de_uno), true(L == [t(uno,dos,tres)])]) :-
    ternas(L).

test(conjuro_nunca_en_terna, [setup(con_conjuro)]) :-
    \+ ( terna(M,P,B), memberchk(mundo_chiquito, [M,P,B]) ).

test(mundo_chiquito_imprime_sin_repetidos, [setup(ejemplo)]) :-
    with_output_to(string(S), mundo_chiquito),
    split_string(S, "\n", "", Partes), exclude(==(""), Partes, Lineas),
    length(Lineas, 6),
    Lineas = ["dos tres dos"|_].

test(puentes_con_puente, [setup(ejemplo), true(Ps == [dos])]) :- puentes(uno, tres, Ps).
test(puentes_sin_puente, [setup(ejemplo), true(Ps == [])]) :- puentes(uno, dos, Ps).

test(cadena_larga, [setup(con_cadena), true(C == [uno,dos,tres,cuatro])]) :-
    cadena_minima(uno, cuatro, C).
test(cadena_a_si_mismo, [setup(con_cadena), true(C == [uno])]) :- cadena_minima(uno, uno, C).
test(cadena_sin_camino, [setup(con_cadena), fail]) :- cadena_minima(uno, cinco, _).

:- end_tests(nucleo).

