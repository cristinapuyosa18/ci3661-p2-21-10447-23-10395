:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

cargar_mazo(Archivo) :- 
    limpiar_mazo, setup_call_cleanup(open(Archivo, read, Stream, [encoding(utf8)]), leer_hechos(Stream), close(Stream)).

errores_mazo(Es) :-
    findall(E, error_mazo(E), Todos), sort(Todos, Es).

nombre_en_catalogo(N) :- mostro(N, _, _, _).
nombre_en_catalogo(N) :- conjuro(N).

atributo_valido(agua).
atributo_valido(fuego).
atributo_valido(viento).
atributo_valido(tierra).
atributo_valido(luz).
atributo_valido(oscuridad).
atributo_valido(divino).

error_mazo(duplicada(N)) :-
    nombre_en_catalogo(N),
    findall(1, nombre_en_catalogo(N), Apariciones),
    length(Apariciones, Cringe),
    Cringe >= 2.

error_mazo(nivel_invalido(N, V)) :-
    mostro(N, V, _, _), \+ (integer(V), V >= 1, V =< 12).

error_mazo(poder_invalido(N, V)) :-
    mostro(N, _, _, V), \+ (integer(V), V >= 0, 0 =:= V mod 50).

error_mazo(atributo_invalido(N, V)) :-
    mostro(N, _, V, _), \+ atributo_valido(V).

error_mazo(copias_invalidas(N, K)) :-
    en_mazo(N, K), \+ (integer(K), K >= 1, K =< 3).

error_mazo(repetida_en_mazo(N)) :-
    en_mazo(N, _),
    findall(1, en_mazo(N, _), Apariciones),
    length(Apariciones, Cringe),
    Cringe >= 2.

error_mazo(desconocida(N)) :-
    (en_mazo(N, _); en_mano(N)), \+ nombre_en_catalogo(N).

error_mazo(mano_no_mostro(N)) :-
    en_mano(N), conjuro(N).

mazo_valido :-
    errores_mazo([]).

guardar_mazo(Archivo) :-
    setup_call_cleanup(open(Archivo, write, Stream, [encoding(utf8)]), escribir_hechos(Stream), close(Stream)).

escribir_hechos(Stream) :-
    forall(mostro(N, Niv, Atr, Pod), format(Stream, '~q.~n', [mostro(N, Niv, Atr, Pod)])),
    forall(conjuro(N), format(Stream, '~q.~n', [conjuro(N)])),
    forall(en_mazo(N, C), format(Stream, '~q.~n', [en_mazo(N, C)])),
    forall(en_mano(N), format(Stream, '~q.~n', [en_mano(N)])).

limpiar_mazo :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

leer_hechos(Stream) :-
    read(Stream, Termino), procesar_termino(Termino, Stream).

% corte verde. Este corte simplemente optimiza el procesamiento del texto del archivo
% y evita un warning. 
procesar_termino(end_of_file, _) :- !.

procesar_termino(Termino, Stream) :-
    Termino \== end_of_file, assertz(Termino), leer_hechos(Stream).