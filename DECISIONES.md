# Decisiones de diseño

## ADR 1 (obligatoria): cómo evita `mundo_chiquito/0` repetir ternas y cómo respeta las copias

**Autora:** Cristina. **Código al que se refiere:** `terna/3` y `mundo_chiquito/0` en `nucleo.pl`.

### Contexto

`mundo_chiquito/0` debe imprimir cada jugada una sola vez, en orden lexicográfico, y respetando las copias: el mostro buscado puede llamarse igual que el mostro revelado solo si esa carta también está en el mazo. El primer paso fue entender dónde pueden aparecer duplicados. Con una base de conocimiento bien formada, donde cada hecho `en_mano/1` y `en_mazo/2` aparece una sola vez y los nombres del catálogo son únicos, `terna/3` produce cada combinación una única vez, porque cada solución sale de una combinación distinta de hechos. Los duplicados aparecen cuando la base está mal formada: si el mismo `en_mano(uno)` está repetido, o si el mazo repite un `en_mazo` o el catálogo define dos veces un nombre, Prolog devuelve la misma terna una vez por cada combinación de hechos. Lo comprobé con el mazo de tres mostros del enunciado y `en_mano(uno)` repetido: `terna/3` dio 4 soluciones y solo 2 eran distintas. Esos mazos mal formados son justamente los que reporta `errores_mazo/1`, pero `mundo_chiquito/0` igual tiene que comportarse bien con ellos, porque el programa se prueba con mazos que no conocemos.

### Opciones consideradas

La primera opción era recolectar todas las ternas con `findall/3` y luego aplicar `sort/2`, que ordena y elimina repetidos en un solo paso. La segunda era usar `setof/3` directamente sobre `terna/3`, que también ordena y quita repetidos, pero falla cuando no hay ninguna solución, de modo que `mundo_chiquito/0` tendría que manejar ese caso aparte, y exige declarar con `^` las variables que no se quieren agrupar. La tercera era mantener una lista de ternas ya impresas e ir comprobando con `\+ member/2` antes de imprimir cada una, funciona, pero es cuadrática y mezcla la generación con la impresión. La cuarta era deduplicar los hechos antes de buscar, lo que obligaría a modificar la base de conocimiento del usuario, algo que no nos corresponde.

### Decisión

Usamos `findall/3` y `sort/2`. `findall/3` devuelve una lista vacía cuando no hay ternas, así que `mundo_chiquito/0` simplemente no imprime nada en ese caso. `sort/2` aplicado a términos `t(M, P, B)` los ordena por el orden estándar de términos de Prolog, que compara primero M, luego P y luego B, es decir, el orden lexicográfico que pide el enunciado, y elimina los repetidos. Para las copias no hace falta ninguna condición extra: `terna/3` saca el mostro buscado de `en_mazo/2` y nunca de `en_mano/1`, así que si B se llama igual que M, eso solo es posible cuando esa carta está en el mazo. El número de copias `K` de `en_mazo(N, K)` no interviene en la búsqueda. Los valores inválidos de `K` los reporta `errores_mazo/1`. Los conjuros quedan excluidos porque `compatibles/2` solo mira hechos `mostro/4`.

### Consecuencias

La solución es corta y deja la generación separada de la impresión. Su costo es que se guardan en memoria todas las ternas antes de imprimir, lo cual para un mazo de hasta 60 cartas es irrelevante. Una consecuencia menos obvia es que una terna con las cartas repetidas por un error del mazo se imprime una sola vez, eso es lo que queremos, pero oculta el error, que solo se ve con `errores_mazo/1`. Si el enunciado hubiera pedido contar jugadas distintas por copia física, esta decisión habría que revisarla.

## ADR 2: (opcional) la frontera de la búsqueda en anchura

**Autora:** Cristina. **Código al que se refiere:** `cadena_minima/3` y `bfs/4` en `nucleo.pl`.

### Contexto

`cadena_minima/3` debe encontrar el camino más corto entre dos mostros, siempre terminar, y fallar si no hay camino. Como la relación de compatibilidad es simétrica, el grafo tiene ciclos, y una búsqueda ingenua en profundidad podría no terminar.

### Opciones consideradas

Una búsqueda en profundidad con límite de profundidad creciente (profundización iterativa) también encuentra el camino más corto, pero repite trabajo y es más difícil de explicar. Una búsqueda en profundidad sin control de visitados no termina en grafos con ciclos. La búsqueda en anchura con una cola de caminos y una lista de visitados encuentra el camino más corto de forma natural y termina porque cada mostro se encola a lo sumo una vez.

### Decisión

Usamos búsqueda en anchura. La frontera es una lista de caminos, cada uno guardado al revés para extender el último mostro en tiempo constante. Los sucesores nuevos se agregan al final de la cola, lo que da el orden por niveles. Los mostros se marcan como vistos al encolarlos, no al sacarlos, de modo que ningún mostro entra dos veces en la frontera. Como el primer camino que llega a Y es de longitud mínima, el caso base se detiene ahí con un corte rojo, que sin él seguiría buscando caminos más largos al retroceder.

### Consecuencias

Termina siempre porque hay un número finito de mostros y cada uno se encola una vez, pero si la cola se vacía, el predicado falla. El costo es que añadir al final de una lista con `append/3` es lineal, lo cual no importa para catálogos pequeños pero sería un problema para catálogos muy grandes, donde habría que usar una lista diferencia.

## ADR 3 (obligatoria): Recolección de errores en `errores_mazo/1` y seguridad de la negación (`\+`)

**Autor:** Brian. **Código al que se refiere:** `mazo.pl`

### Contexto
El predicado `errores_mazo(Es)` debe detectar los ocho tipos de errores posibles en el catálogo, el mazo y la mano actuales, devolverlos en una lista ordenada sin duplicados (mediante `sort/2`), y devolver la lista vacía `[]` cuando el mazo es válido para que `mazo_valido/0` tenga éxito. Además, varias reglas de validación requieren comprobar la *ausencia* de una propiedad (por ejemplo, que un nivel esté fuera de `1..12`, que un atributo no sea uno de los siete válidos, o que una carta no exista en el catálogo).

### Opciones consideradas
1. **Recolección con `setof/3`:** Agrupar y ordenar directamente con `setof(E, error_mazo(E), Es)`.
2. **Recolección con `findall/3` + `sort/2`:** Definir una cláusula de `error_mazo/1` por cada regla de validación, recolectar todas las soluciones con `findall/3` y eliminar duplicados/ordenar con `sort/2`.
3. **Evaluación de `mano_no_mostro/1` con negación (`en_mano(N), \+ mostro(N, _, _, _)`):** Verificar que la carta en mano no sea un mostro, en lugar de verificar explícitamente `conjuro(N)`.

### Decisión
Se eligió **la opción 2 (`findall/3` + `sort/2`)** sobre un predicado modular `error_mazo/1` con ocho cláusulas contiguas, junto con las siguientes reglas para el uso de la negación por fallo (`\+`):
* **Generadores antes de `\+`:** En todas las cláusulas que usan negación (`nivel_invalido/2`, `poder_invalido/2`, `atributo_invalido/2`, `copias_invalidas/2` y `desconocida/1`), primero se instancian las variables mediante hechos de la base de conocimiento (`mostro/4`, `en_mazo/2`, `en_mano/1`) y solo después se invoca `\+`.
* **Paréntesis en conjunciones negadas:** Como `\+` tiene mayor precedencia que `,` (900 frente a 1000), las condiciones compuestas se agrupan explícitamente, por ejemplo `\+ (integer(V), V >= 1, V =< 12)`.
* **Conteo con `findall/3` para duplicados:** Para `duplicada/1` y `repetida_en_mazo/1`, se cuentan las apariciones con `findall/3` y `length/2` (`>= 2`).
* **Verificación positiva para `mano_no_mostro/1`:** Se definió como `en_mano(N), conjuro(N)` en lugar de negar `mostro/4`, para evitar reportar falsamente `mano_no_mostro(N)` cuando `N` es una carta desconocida (que ya se reporta como `desconocida(N)`).

### Consecuencias
* **Manejo correcto de mazos válidos:** A diferencia de `setof/3` (que falla si no encuentra soluciones), `findall/3` devuelve `[]` cuando no hay errores, permitiendo definir `mazo_valido :- errores_mazo([]).` de forma directa.
* **Eliminación automática de duplicados:** Si una carta está duplicada en el catálogo o repetida en el mazo, `error_mazo/1` genera el mismo término de error más de una vez, y `sort/2` lo colapsa a una sola entrada ordenada.
* **Prevención de negación insegura:** Si se llamara a `\+` con variables sin instanciar, el comportamiento sería incorrecto:
  * `\+ atributo_valido(V)` con `V` libre unificaría `V = agua`, tendría éxito internamente y haría que `\+` fallara siempre, ocultando todos los atributos inválidos.
  * `\+ nombre_en_catalogo(N)` con `N` libre fallaría en cuanto existiera al menos una carta en el catálogo, sin detectar cartas desconocidas.
  * `\+ (integer(V), ...)` con `V` libre haría fallar `integer(V)` y tendría éxito vacuamente sin validar el valor real.
  Al instanciar siempre las variables antes de `\+`, la negación actúa únicamente como prueba sobre términos ya conocidos y no requiere cortes (`!`).

---

## ADR 4 (obligatoria): Diseño de la DCG en `leer_consulta/2`, precedencia de operadores y recursión por la izquierda

**Autor:** Brian. **Código al que se refiere:** `consultas.pl`

### Contexto
El predicado `leer_consulta(Texto, Consulta)` debe reconocer consultas en español (ignorando mayúsculas, tildes en `cuántas`/`cuantas` y espacios extra) usando una DCG propia sin `dcg/basics`, `dcg/high_order`, `term_to_atom/2` ni expresiones regulares. Las condiciones compuestas deben traducirse exactamente a los mismos términos que acepta `cartas/2`, respetando la precedencia de los operadores declarados con `op/3`: `no` (900, `fy`) liga más fuerte que `y` (950, `xfy`), y `y` más fuerte que `o` (960, `xfy`).

### Opciones consideradas
1. **DCG sobre códigos de caracteres:** Analizar la cadena carácter por carácter directamente en la DCG.
2. **Tokenización previa + DCG plana:** Separar en tokens y usar una sola regla `cond//1` con operadores binarios, intentando corregir la precedencia después.
3. **Tokenización previa + DCG estratificada y recursiva por la derecha:** Normalizar el texto a minúsculas, dividirlo en tokens (convirtiendo números con `number_string/2` y palabras a átomos) y estructurar la gramática de condiciones en niveles de precedencia.

### Decisión
Se eligió **la opción 3**:
* **Preprocesamiento:** `leer_consulta/2` aplica `string_lower/2`, `split_string/4` sobre espacios/tabulaciones/saltos de línea y `maplist(str_a_token, ...)`, y luego invoca `once(phrase(consulta(Consulta), Tokens))`.
* **Estratificación por precedencia:** Se definieron cuatro niveles en la DCG, desde el operador de menor precedencia (más externo) hasta el de mayor precedencia (más interno):
  1. `cond_o//1` para `o` (precedencia 960)
  2. `cond_y//1` para `y` (precedencia 950)
  3. `cond_no//1` para `no` (precedencia 900)
  4. `cond_simple//1` para comparaciones atómicas (`mayor que`, `menor que` o igualdad implícita)
* **Recursión por la derecha:** Las reglas binarias se escribieron como `cond_o(A o B) --> cond_y(A), [o], cond_o(B).` y `cond_y(A y B) --> cond_no(A), [y], cond_y(B).`.
* **Protección de palabras reservadas:** `valor_tok//1` rechaza palabras clave (`y`, `o`, `no`, `mayor`, `menor`, `que`) mediante `palabra_reservada/1` para evitar que consultas incompletas (como `"cartas con nivel mayor"`) se interpreten erróneamente como `nivel = mayor`.

### Consecuencias
* **Precedencia garantizada por construcción:** Una expresión como `atributo fuego o atributo agua y no nivel 7` se analiza necesariamente como `atributo = fuego o (atributo = agua y (no nivel = 7))`, coincidiendo estructuralmente (`==`) con el árbol que construye Prolog con `op/3` y permitiendo pasar el término directamente a `cartas/2`.
* **Evita el bucle infinito de la recursión por la izquierda:** En Prolog, las DCGs se ejecutan con búsqueda descendente (*top-down*) de izquierda a derecha. Si se hubiera escrito `cond_o(A o B) --> cond_o(A), [o], cond_y(B).`, el parser llamaría a `cond_o` recursivamente sin haber consumido ningún token, entrando en recursión infinita (*stack overflow*). Colocar el no-terminal de nivel superior a la izquierda (`cond_y(A)`) y la llamada recursiva a la derecha (`cond_o(B)`) elimina la recursión por la izquierda y, además, produce árboles asociativos por la derecha que coinciden exactamente con el especificador `xfy` de `y` y `o`.
* **Determinismo limpio:** El uso de `once/1` alrededor de `phrase/2` y el corte verde documentado en `str_a_token/2` evitan puntos de elección sobrantes en `plunit` sin alterar el conjunto de soluciones.
