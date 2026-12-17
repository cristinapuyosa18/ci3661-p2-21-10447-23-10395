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
