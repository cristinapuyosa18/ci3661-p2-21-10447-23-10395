# Uso de inteligencia artificial

Proyecto 2 — Mundo Chiquito en Prolog (CI-3661, Laboratorio de Lenguajes de Programación I)

## Resumen

Durante el proyecto usamos una herramienta de IA (Claude y Gemini) como apoyo en cuatro frentes: la redacción de la documentación, la depuración del código, la escritura de las pruebas y la consulta de conceptos de Prolog. La IA no sustituyó el diseño ni la implementación. La estructura del código, la representación de la base de conocimiento y las decisiones que se justifican en `DECISIONES.md` son nuestras, y revisamos y ejecutamos nosotros todo lo que la herramienta sugirió antes de incorporarlo.

## Documentación

La IA nos ayudó a redactar el `README.md`, el archivo `DECISIONES.md` y este mismo `IA.md`. En los tres casos partimos de lo que habíamos implementado y de las decisiones que habíamos tomado, y usamos la herramienta para ordenar las ideas y mejorar la redacción. Cada decisión de `DECISIONES.md` se refiere a código escrito por quien la firma.

## Depuración

Usamos la herramienta para entender por qué algunas consultas fallaban o devolvían resultados inesperados, por ejemplo ternas repetidas o predicados que no se comportaban como esperábamos al reintentar. Además la IA nos ayudó a detectar y solucionar problemas que teníamos en el código.

## Pruebas

La IA colaboró en la escritura de las pruebas de `nucleo.pl` y de `mundo_chiquito.pl`. Las ejecutamos, comprobamos que los resultados esperados fueran correctos según el enunciado y ajustamos los casos que no lo eran.

## Consultas a la IA

- El framework de pruebas unitarias `plunit`: Consultamos los bloques `:- begin_tests(nucleo).` y `:- end_tests(nucleo).`, y la forma `test(nombre, [opciones])` con opciones como `setup(...)`, `nondet`, `true(...)` y `fail`. También consultamos las utilidades que usamos dentro de las pruebas y del programa: `with_output_to(string(S), ...)` para capturar la salida impresa, `split_string/4`, `length/2` y `memberchk/2`.

- Las directivas de archivo: `:- encoding(utf8).`, para que los nombres con tildes se lean bien, y la carga de un archivo desde otro con `:- ensure_loaded([nucleo, mazo, consultas]).`. La directiva `:- dynamic ...` 

- Comparación estricta e igualdad aritmética: Los operadores `==` y `\==` comparan identidad estructural sin unificar, y los usamos en `coincide/3` y `compatibles/2`. El operador `=:=` evalúa aritméticamente ambos lados, como en `X + Y + Z =:= 1`.

- La construcción condicional `( Cond -> Entonces ; Sino )`, que usamos en `coincide/3`.

- El estilo de documentación PlDoc: los comentarios estructurados con `%% predicado(?A, ?B)` y los indicadores de modo `+`, `-` y `?`, que usamos para documentar los predicados.

## Qué es nuestro

Del resto, todo el código fuente del proyecto, incluido el mazo propio de `mazos/`, la DCG de consultas, la búsqueda en anchura y la validación, lo escribimos nosotros. Cuando la herramienta propuso código o explicaciones, comprobamos su comportamiento ejecutándolo en SWI-Prolog y lo adaptamos a nuestra solución.
