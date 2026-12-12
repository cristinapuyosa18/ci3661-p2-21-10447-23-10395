:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

cargar_mazo(Archivo) :- 
    limpiar_mazo, setup_call_cleanup(open(Archivo, read, Stream), leer_hechos(Stream), close(Stream)).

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
