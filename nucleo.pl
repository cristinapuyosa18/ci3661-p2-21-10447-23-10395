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

% mundo_chiquito
% Imprime todas las ternas, una por linea, sin repetidos y en orden lexicografico
mundo_chiquito :-
    findall(t(M, P, B), terna(M, P, B), Todas),
    sort(Todas, Ternas),
    forall(member(t(M, P, B), Ternas),
           format("~w ~w ~w~n", [M, P, B])).

% puentes(+M, +B, -Ps)
% Ps es la lista ordenada y sin repetidos de los mostros del mazo que sirven de puente entre M y B
puentes(M, B, Ps) :-
    findall(P, (en_mazo(P, _), compatibles(M, P), compatibles(P, B) ), Candidatos),
    sort(Candidatos, Ps).

% cadena_minima(+X, +Y, -Cadena)
% Camino mas corto de X a Y por mostros del catalogo, cada par consecutivo
% compatible (busqueda en anchura)
cadena_minima(X, Y, Cadena) :-
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    !,   % VERDE: solo descarta soluciones repetidas si el catalogo repite un nombre
    bfs([[X]], [X], Y, CaminoRev),
    reverse(CaminoRev, Cadena).

% bfs(+Cola, +Vistos, +Y, -CaminoRev)
% Caso base: el primer camino de la cola ya termina en Y
bfs([[Y|Resto]|_], _, Y, [Y|Resto]) :-
    !.   % ROJO: sin el corte, al retroceder se usaria la clausula siguiente y se
         % seguirian buscando caminos mas largos hasta Y (cambiaria el resultado)
         
bfs([[Actual|Resto]|Cola], Vistos, Y, Camino) :-
    findall(S, ( compatibles(Actual, S), \+ member(S, Vistos) ), Candidatos),
    sort(Candidatos, Sucesores),
    append(Vistos, Sucesores, Vistos1),    
    findall([S, Actual|Resto], member(S, Sucesores), Nuevos),
    append(Cola, Nuevos, Cola1),            
    bfs(Cola1, Vistos1, Y, Camino).
    
