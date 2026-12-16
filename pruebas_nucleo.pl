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
