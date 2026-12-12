% nucleo.pl: nucleo de Mundo Chiquito y busqueda en anchura

:- dynamic mostro/4, conjuro/1, en_mazo/2, en_mano/1.

% compatibles(?A, ?B)
% A y B son mostros del catalogo que comparten exactamente una caracteristica (nivel, atributo o poder)
compatibles(A, B) :-
    mostro(A, N1, At1, P1),
    mostro(B, N2, At2, P2),
    A \== B,
    coincide(N1, N2, X),
    coincide(At1, At2, Y),
    coincide(P1, P2, Z),
    Total is X + Y + Z,
    Total =:= 1.

% coincide(+V1, +V2, -K): K es 1 si los valores son iguales y 0 si no
coincide(V1, V2, 1) :- V1 == V2.
coincide(V1, V2, 0) :- V1 \== V2.

% terna(?M, ?P, ?B)
% M es un mostro de la mano, P es un mostro del mazo compatible con M, y B es un mostro (que buscamos) del mazo compatible con P
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).
