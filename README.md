# Mundo Chiquito en Prolog

Proyecto 2 de CI-3661, Laboratorio de Lenguajes de Programación I, Universidad Simón Bolívar, septiembre–diciembre 2026.

**Estudiantes:** Cristina Puyosa (23-10395) y Brian Orta (21-10447).

## ¿De qué trata el proyecto?

Duelo de Mostros es un juego de cartas coleccionables en el que cada jugador arma un mazo con entre 40 y 60 cartas y se enfrenta a otro. Hay dos clases de cartas. Los mostros son criaturas, cada uno tiene un nombre único, un nivel (un entero entre 1 y 12), un atributo (agua, fuego, viento, tierra, luz, oscuridad o divino) y un poder (un número múltiplo de 50, como 2100 o 2500). Los conjuros, en cambio, no son criaturas, sino que son cartas con un efecto escrito. Un mazo puede tener hasta tres copias de una misma carta, y durante la partida el jugador sostiene en la mano algunas cartas que sacó del mazo.

Entre todos los conjuros existe uno muy famoso, llamado **Mundo Chiquito**, que sirve para buscar una carta concreta dentro del mazo sin depender de la suerte. Funciona así: el jugador revela un mostro de su mano y elige, de su mazo, otro mostro que comparta **exactamente una** característica con el revelado, es decir, que coincidan en el nivel, o en el atributo, o en el poder, pero no en dos de ellos a la vez. Ese segundo mostro es el puente. Después, el jugador agrega a su mano un tercer mostro del mazo que también comparta exactamente una característica con el puente. Ese tercer mostro es el que en realidad quería encontrar. La dificultad está en que el mostro buscado no tiene por qué parecerse al de la mano, es decir, hace falta encontrar un puente intermedio, y revisar a mano un mazo de 40 a 60 cartas para ver cuál sirve.

Nuestro programa es una herramienta para duelistas que hace ese trabajo automáticamente. Lee un mazo desde un archivo, comprueba que esté bien armado, y encuentra todas las jugadas posibles de Mundo Chiquito. También puede responder preguntas escritas en español sobre las cartas del mazo.

## Un ejemplo para entenderlo

Imaginemos un catálogo con solo tres mostros: `uno` (nivel 5, luz, poder 2100), `dos` (nivel 7, luz, poder 2400) y `tres` (nivel 7, viento, poder 2500). `uno` y `dos` comparten únicamente el atributo luz, así que son compatibles. `dos` y `tres` comparten únicamente el nivel 7, así que también lo son. En cambio `uno` y `tres` no tienen nada en común, y no son compatibles entre sí.

Si el jugador tiene `uno` en la mano, puede revelarlo y usar a `dos` como puente, porque ambos son de luz. Y desde `dos` llega a `tres`, porque ambos son de nivel 7. De esta manera, con Mundo Chiquito, el jugador que tiene `uno` en la mano puede traer `tres` desde el mazo. A cada una de estas jugadas, formada por el mostro de la mano, el puente y el buscado, la llamamos **terna**. Con los tres mostros en la mano y en el mazo, el programa encuentra seis ternas y las imprime una por línea:

```
dos tres dos
dos uno dos
tres dos tres
tres dos uno
uno dos tres
uno dos uno
```

La primera línea quiere decir: se revela `dos` de la mano, se usa `tres` como puente y se busca otra copia de `dos` en el mazo, lo cual es posible porque el mazo tiene esa carta.

## Qué hace cada parte del programa

**Las jugadas.** El programa decide cuándo dos mostros son compatibles, encuentra todas las ternas posibles (sin repetirlas y en orden alfabético) y, dados un mostro de la mano y uno buscado, lista todos los puentes que sirven. El mostro buscado puede llamarse igual que el de la mano solo si esa carta también está en el mazo,además, cabe destacar que los conjuros nunca forman parte de una jugada.

**La cadena más corta.** Si se pudieran encadenar puentes sin límite, ¿cuál es el camino más corto entre dos mostros? Esto se resuelve con una búsqueda en anchura, que explora primero los mostros más cercanos y siempre termina, incluso si no existe camino.

**La validación.** El programa revisa que el mazo esté bien armado y reporta los errores con nombres precisos, por ejemplo copias fuera de 1 a 3, una carta repetida, una carta que no existe en el catálogo, un nivel fuera de 1 a 12, un poder que no es múltiplo de 50 o un atributo que no es uno de los siete.

**Los archivos de mazo.** Un mazo se guarda en un archivo de texto con hechos de Prolog, uno por línea, como `mostro(madoka, 8, luz, 2500).` o `en_mazo(madoka, 3).`. El programa puede cargar un mazo desde un archivo y guardar el actual, de modo que lo que se guarda se recupera exactamente igual.

**Las consultas.** Se pueden hacer preguntas escritas en español, como «ternas con kyubey», «puentes de madoka a homura», «cadena de kyubey a walpurgis», «cartas con nivel mayor que 5 y no atributo oscuridad» o «cuántas cartas con atributo luz o atributo agua». El programa las traduce a términos que luego puede responder. Por ejemplo, el texto «puentes de madoka a homura» se convierte en `puentes(madoka, homura)`.

## Cómo usarlo

Hace falta SWI-Prolog 9 o superior (lo probamos con la 9.0.4 y con la 11.0.1). Desde la raíz del repositorio se abre el programa, se carga un mazo y se piden las jugadas:

```
swipl mundo_chiquito.pl
?- consult('mazos/mitakihara.pl').
?- mundo_chiquito.
```

Para cargar un mazo reemplazando el anterior se usa `cargar_mazo('mazos/mitakihara.pl')`, y para guardar el actual, `guardar_mazo(Archivo)`.

## Cómo correr las pruebas

Nuestras pruebas con plunit están en `pruebas.pl`, y las pruebas públicas del profesor en `pruebas_proyecto2.pl`. Ambas se corren desde la raíz del repositorio:

```
swipl -g run_tests -t halt pruebas.pl
swipl -g run_tests -t halt pruebas_proyecto2.pl
```

## Estructura del repositorio

`mundo_chiquito.pl` es el punto de entrada: declara los hechos dinámicos y los operadores, y carga los demás archivos de código. `nucleo.pl` tiene las jugadas de Mundo Chiquito (`compatibles/2`, `terna/3`, `mundo_chiquito/0`, `puentes/3`) y la búsqueda en anchura (`cadena_minima/3`). `mazo.pl` contiene la validación (`errores_mazo/1`, `mazo_valido/0`) y la carga y guardado de mazos, y `consultas.pl` los operadores, la evaluación de condiciones (`cartas/2`) y el reconocimiento de consultas en español (`leer_consulta/2`).

La carpeta `mazos/` guarda los mazos: `mitakihara.pl` es el mazo válido de ejemplo del profesor, `invalido_validacion.pl` es el mazo con errores para probar la validación, y `clash_royale_christian.pl` es nuestro mazo propio. `pruebas.pl` reúne nuestras pruebas, y `pruebas_proyecto2.pl` son las públicas del profesor. `DECISIONES.md` explica las decisiones de diseño, e `IA.md` registra el uso de inteligencia artificial.
