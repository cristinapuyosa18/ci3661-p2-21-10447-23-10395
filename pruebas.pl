:- encoding(utf8).
:- [mundo_chiquito].
:- use_module(library(plunit)).

% Auxiliares en el módulo user

limpiar_base_pruebas :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

cargar_mazo_tres_mostros :-
    limpiar_base_pruebas,
    assertz(mostro(uno,  5, luz,    2100)),
    assertz(mostro(dos,  7, luz,    2400)),
    assertz(mostro(tres, 7, viento, 2500)),
    assertz(en_mazo(uno,  2)),
    assertz(en_mazo(dos,  3)),
    assertz(en_mazo(tres, 1)),
    assertz(en_mano(uno)),
    assertz(en_mano(dos)),
    assertz(en_mano(tres)).

% Grafo de compatibilidad con ciclos (a-b-c-a y a-b-d-e-c-a),
% camino mínimo único a -> d de longitud 3 ([a, b, d] vs [a, c, e, d])
% y nodo aislado f sin camino desde a.
cargar_grafo_bfs :-
    limpiar_base_pruebas,
    assertz(mostro(a, 1, agua,   100)),
    assertz(mostro(b, 1, fuego,  300)),
    assertz(mostro(c, 2, agua,   300)),
    assertz(mostro(d, 3, fuego,  400)),
    assertz(mostro(e, 2, tierra, 400)),
    assertz(mostro(f, 9, divino, 900)).

camino_valido([_]).
camino_valido([X, Y | Resto]) :-
    compatibles(X, Y),
    camino_valido([Y | Resto]).

% Suite de pruebas

:- begin_tests(mundo_chiquito).

% --- 1. Núcleo: compatibles/2, terna/3, mundo_chiquito/0, puentes/3 ---

test(compatibles_exactamente_una_caracteristica, [nondet]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    compatibles(madoka, mami),
    compatibles(sayaka, kyoko),
    \+ compatibles(madoka, madoka),
    \+ compatibles(homura, elsa_maria),
    \+ compatibles(madoka, walpurgis).

test(ternas_copias_y_exclusion_de_conjuros, [nondet]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    % kyubey está en mano y en mazo: puede buscar otra copia de sí mismo
    terna(kyubey, mami, kyubey),
    % madoka solo está en mano (no en mazo): no puede buscarse a sí misma
    \+ terna(madoka, _, madoka),
    % ningún conjuro puede aparecer en una terna
    \+ (terna(M, P, B), (conjuro(M) ; conjuro(P) ; conjuro(B))).

test(mundo_chiquito_tres_mostros_enunciado, [nondet]) :-
    cargar_mazo_tres_mostros,
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "\r\n", Lineas),
    Lineas == [
        "dos tres dos",
        "dos uno dos",
        "tres dos tres",
        "tres dos uno",
        "uno dos tres",
        "uno dos uno"
    ].

test(mundo_chiquito_mitakihara_orden_y_sin_repetidos, [nondet]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "\r\n", Lineas),
    Lineas == [
        "kyubey mami elsa_maria",
        "kyubey mami homura",
        "kyubey mami kyubey",
        "madoka kyubey mami",
        "madoka mami elsa_maria",
        "madoka mami homura",
        "madoka mami kyubey",
        "madoka oktavia sayaka"
    ].

test(puentes_ordenados_sin_repetidos_y_vacio, [nondet]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    puentes(madoka, homura, P1),
    P1 == [mami],
    puentes(madoka, madoka, P2),
    P2 == [kyubey, mami, oktavia],
    puentes(kyubey, walpurgis, P3),
    P3 == [].

% --- 2. Búsqueda en anchura: cadena_minima/3 ---

test(cadena_minima_identidad, [nondet]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    cadena_minima(kyubey, kyubey, C),
    C == [kyubey].

test(cadena_minima_con_ciclos_elige_mas_corta, [nondet]) :-
    cargar_grafo_bfs,
    cadena_minima(a, d, C),
    C == [a, b, d].

test(cadena_minima_sin_camino_termina_y_falla, [fail]) :-
    cargar_grafo_bfs,
    cadena_minima(a, f, _).

test(cadena_minima_en_mitakihara, [nondet]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    cadena_minima(kyubey, walpurgis, C),
    length(C, 4),
    C = [kyubey | _],
    last(C, walpurgis),
    camino_valido(C).

% --- 3. Validación: errores_mazo/1, mazo_valido/0 y mazo propio ---

test(validacion_mitakihara_sin_errores) :-
    cargar_mazo('mazos/mitakihara.pl'),
    errores_mazo([]),
    mazo_valido.

test(validacion_nueve_errores_y_mazo_invalido, [true(Es == Esperados)]) :-
    Esperados = [
        desconocida(sayaka),
        duplicada(madoka),
        mano_no_mostro(contrato),
        repetida_en_mazo(mami),
        atributo_invalido(homura, tiempo),
        copias_invalidas(homura, 0),
        copias_invalidas(kyubey, 4),
        nivel_invalido(walpurgis, 13),
        poder_invalido(kyubey, 75)
    ],
    cargar_mazo('mazos/invalido_validacion.pl'),
    errores_mazo(Es),
    \+ mazo_valido.

test(mazo_propio_valido_y_al_menos_seis_ternas, [nondet]) :-
    cargar_mazo('mazos/clash_royale_christian.pl'),
    errores_mazo([]),
    mazo_valido,
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "\r\n", Lineas),
    length(Lineas, Cantidad),
    Cantidad >= 6.

% --- 4. Archivo de mazo: cargar_mazo/1 y guardar_mazo/1 ---

test(ida_y_vuelta_guardar_cargar, [cleanup(catch(delete_file('tmp_pruebas_roundtrip.pl'), _, true))]) :-
    cargar_mazo('mazos/mitakihara.pl'),
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), M1),
    findall(conjuro(N),               conjuro(N),               C1),
    findall(en_mazo(N, K),            en_mazo(N, K),            D1),
    findall(en_mano(N),               en_mano(N),               H1),
    guardar_mazo('tmp_pruebas_roundtrip.pl'),
    cargar_mazo('tmp_pruebas_roundtrip.pl'),
    findall(mostro(N, Niv, Atr, Pod), mostro(N, Niv, Atr, Pod), M2),
    findall(conjuro(N),               conjuro(N),               C2),
    findall(en_mazo(N, K),            en_mazo(N, K),            D2),
    findall(en_mano(N),               en_mano(N),               H2),
    M1 == M2,
    C1 == C2,
    D1 == D2,
    H1 == H2.

test(cargar_mazo_reemplaza_base_anterior) :-
    cargar_mazo('mazos/mitakihara.pl'),
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mostro(oktavia, _, _, _),
    \+ conjuro(mundo_chiquito).

% --- 5. Consultas: op/3, cartas/2 y DCG leer_consulta/2 ---

test(cartas_operadores_y_comparacion_sin_sentido) :-
    cargar_mazo('mazos/mitakihara.pl'),
    cartas(nivel > 5 y no atributo = oscuridad, L1),
    L1 == [kyoko, madoka, mami, oktavia, sayaka],
    cartas(atributo = fuego o atributo = agua y nivel >= 8, L2),
    L2 == [izabel, kyoko, oktavia],
    cartas(poder =< 1200, L3),
    L3 == [kyubey, nagisa],
    cartas(atributo > luz, L4),
    L4 == [].

test(dcg_precedencia_no_y_o_y_conexion_con_cartas) :-
    leer_consulta("cartas con atributo fuego o atributo agua y no nivel 7", C1),
    C1 == cartas(atributo = fuego o (atributo = agua y (no nivel = 7))),
    leer_consulta("cartas con nivel 5 y atributo luz o poder mayor que 2000", C2),
    C2 == cartas((nivel = 5 y atributo = luz) o poder > 2000),
    cargar_mazo('mazos/mitakihara.pl'),
    leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", cartas(Cond)),
    cartas(Cond, L),
    L == [kyoko, madoka, mami, oktavia, sayaka].

test(dcg_consultas_normalizacion_y_rechazo) :-
    leer_consulta("ternas con kyubey", C1),
    C1 == ternas(kyubey),
    leer_consulta("  PUENTES   de Madoka a HOMURA  ", C2),
    C2 == puentes(madoka, homura),
    leer_consulta("cadena de kyubey a walpurgis", C3),
    C3 == cadena(kyubey, walpurgis),
    leer_consulta("  CUÁNTAS   cartas con atributo luz o atributo agua ", C4),
    C4 == cuantas(atributo = luz o atributo = agua),
    leer_consulta("cuantas cartas con poder menor que 1500", C5),
    C5 == cuantas(poder < 1500),
    \+ leer_consulta("cartas con nivel mayor", _).

:- end_tests(mundo_chiquito).