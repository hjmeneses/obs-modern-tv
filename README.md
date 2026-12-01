# obs-modern-tv

*Modern TV effects for OBS: digital glitches, a light trace, a black hole, and more to come.*

Shaders para **OBS Studio** con efectos de la televisión y el streaming de hoy: señal digital que se rompe, un trazo de luz para títulos y un agujero negro de película.

Es la colección hermana de [obs-retro-tv](https://github.com/hjmeneses/obs-retro-tv), que va de los efectos de los 60.

*[English below](#english)*

## Requisitos

- OBS Studio
- Plugin [obs-shaderfilter](https://github.com/exeldro/obs-shaderfilter)

## Shaders

| Archivo | Qué hace |
|---|---|
| `glitch.shader` | La escena se rompe sola, como si hackearan el stream: glitches pequeños cada 10–30 s y uno completo cada 30–60 s, en momentos al azar. |
| `trazo-de-luz.shader` | Una línea de luz con núcleo blanco y resplandor recorre el contorno de un texto o logo, al estilo de los plugins de "sable de luz". |
| `gargantua.shader` | Un agujero negro con disco de acreción en tiempo real, inspirado en el de *Interstellar*: el rayo de cada píxel se dobla de verdad alrededor del agujero. |
| `hongo.shader` | Un hongo (micelio) que crece sobre la escena con hebras que se ramifican, inspirado en las intros donde el hongo invade la pantalla (*The Last of Us*). |
| `hongo-transicion.shader` | El mismo hongo como **transición de escena**: cubre la escena actual, cambia a la nueva y se retira hacia su origen. |
| `lluvia-digital.shader` | Columnas de caracteres que caen: la lluvia de código verde clásica, o una lluvia que revela la imagen que hay debajo. |

## Instalación

1. Descarga los archivos `.shader` (o clona el repo).
2. En OBS, clic derecho sobre la escena o fuente → **Filtros** → **+** → **User-defined shader**.
3. Activa **Load shader text from file** y elige el archivo `.shader`.
4. Ajusta los parámetros.

Con [Shader Dock](https://github.com/hjmeneses/shader-dock) (plugin) u [obs-shader-dock](https://github.com/hjmeneses/obs-shader-dock) (de navegador) los controlas desde un dock: encender y apagar el glitch y Gargantúa, o disparar el trazo de luz con ▶.

## Glitch digital (`glitch.shader`)

![Escena limpia, glitch pequeño, limpia otra vez y glitch completo](images/glitch.gif)

<sub>Simulación aproximada del shader en una escena de ejemplo: un glitch pequeño y luego uno completo. En vivo salen al azar cada 10–30 s y cada 30–60 s. / Approximate simulation: a small glitch, then a full one.</sub>

Aplícalo a la **escena** completa (o a una fuente, si solo quieres que falle esa).

| Tipo | Cada cuánto | Qué pasa |
|---|---|---|
| Pequeño | 10–30 s, al azar | Dos o tres tirones: franjas horizontales corridas, separación RGB, algún bloque fuera de lugar |
| Completo | 30–60 s, al azar | Toda la escena se desarma: saltos verticales, pixelado, bloques con colores dañados, líneas de ruido, apagones y destellos. Luego se recupera |

La separación entre dos glitches seguidos siempre queda dentro del rango, aunque lleves horas en vivo. El primero de cada tipo puede llegar antes, porque se cuenta desde que se activa el filtro. Si un pequeño cae durante el completo, manda el completo. Fuera de los glitches la imagen pasa tal cual.

| Parámetro | Efecto |
|---|---|
| Modo | *Normal (al azar)*, o *Probar glitch pequeño / completo* en bucle para ajustarlo sin esperar |
| Glitches pequeños / Glitch completo | Enciende o apaga cada tipo |
| Mínimo / Máximo entre glitches | El rango de segundos entre un glitch y el siguiente |
| Duración / Intensidad | Cuánto dura cada glitch y qué tan fuerte es |
| Separación RGB | Qué tanto se separan los canales de color |
| Tamaño de los bloques | Tamaño de los bloques de compresión dañada |
| Cambios por segundo del glitch | Qué tan "a saltos" se mueve el glitch |
| Semilla | Cambia el patrón de tiempos. Usa una distinta en cada escena para que no fallen todas a la vez |

El conteo empieza cuando se activa el filtro: al recargar el shader o reiniciar OBS empieza de cero.

## Trazo de luz (`trazo-de-luz.shader`)

![Trazo de luz: el contorno se enciende con la fuente oculta, la fuente aparece detrás de la luz, y modo eléctrico](images/trazo-de-luz.png)

<sub>Capturas del shader en OBS: barrido con la fuente oculta, barrido con la fuente apareciendo detrás de la luz, y modo eléctrico. / Captures from OBS: sweep with the source hidden, sweep revealing the source, electric mode.</sub>

Aplícalo a una **fuente de texto, logo o imagen con transparencia**. Como el resplandor sale de la fuente, dale margen con *Expand Left/Right/Top/Bottom* en las opciones del filtro.

Es una secuencia (Progreso de 0 a 100, o en bucle). La luz recorre el contorno durante el 0–70, el contorno queda encendido hasta el 80 y luego se apaga.

| Parámetro | Efecto |
|---|---|
| Modo | *Barrido*: la luz cruza en línea recta. *Giro*: la luz le da la vuelta al título por fuera, como en una pista (por arriba, baja por un extremo, regresa por abajo), con el contorno ya encendido tenue. *Eléctrico*: tramos que se encienden y apagan al azar. *Radar*: una vuelta con velocidad angular constante (en un título ancho se demora en el centro y vuela en los extremos) |
| Dirección | Ángulo del barrido (0 = de izquierda a derecha, 90 = de arriba abajo) o punto de arranque del giro o del radar |
| Fuente | Aparece detrás del trazo, siempre visible u oculta (solo el trazo) |
| Contorno de | Transparencia, o brillo para logos sobre fondo negro |
| Color del núcleo / del resplandor | El centro de la línea y el halo |
| Grosor, alcance e intensidad | Ancho del núcleo, hasta dónde llega el resplandor y qué tan fuerte es |
| Largo de la estela / Brillo que queda | Cuánto dura la cola de luz y cuánto brilla el contorno después |
| Temblor, velocidad de la energía, parpadeo | El temblor del trazo, como de electricidad o fuego |

> Este shader barre la imagen. Si quieres que la luz siga cada contorno en orden, letra por letra y con sus huecos, usa el plugin [Light Trace](https://github.com/hjmeneses/light-trace).

## Gargantúa — agujero negro (`gargantua.shader`)

![Gargantúa: agujero negro con disco de acreción, el lado izquierdo más brillante por Doppler](images/gargantua.jpg)

<sub>Captura del shader en OBS a 1080p. / Capture from OBS at 1080p.</sub>

Tiene dos modos:

- **Fondo: Estrellas.** Aplícalo a una **fuente de color negro** (o a una escena vacía); no usa la imagen de entrada.
- **Fondo: Escena.** Aplícalo a una **escena o grupo** y el lente la deforma: se estira alrededor del agujero, junto a la sombra aparece invertida (la imagen del otro lado) y lo que queda detrás del agujero forma el anillo de Einstein. Donde el lente no llega, la escena sale idéntica. Con *Mostrar disco* apagado queda solo la distorsión; con *Posición X/Y* lo pones donde quieras, o lo animas para que cruce la escena.

Cada píxel lanza un rayo que se dobla alrededor del agujero con la aceleración de un fotón en Schwarzschild, así que el lado lejano del disco aparece arriba y abajo de la sombra. El lado que viene hacia ti brilla más y es más blanco (Doppler), y el anillo de fotones hereda ese mismo color y las vetas del disco. El centro queda negro puro.

| Parámetro | Efecto |
|---|---|
| Fondo | *Estrellas*, o *Escena*: el lente deforma la imagen a la que aplicas el filtro |
| Posición X / Y | Dónde va el agujero (0 = centro) |
| Mostrar disco | Apagado: sin disco, anillo ni glow, solo la sombra y el lente |
| Radio del agujero | Tamaño de la sombra en pantalla |
| Disco: radio interior / exterior | Dónde empieza y termina el disco, en radios del agujero |
| Disco: grosor | Qué tan opaco es el disco |
| Inclinación de la cámara | Grados sobre el plano del disco: bajo = el arco de arriba casi vertical |
| Velocidad de giro | Qué tan rápido gira el disco |
| Doppler | Diferencia de brillo y color entre el lado que se acerca y el que se aleja |
| Lente gravitacional | 0 = sin curvar la luz, 1 = física completa |
| Alcance del lente | Hasta dónde llega la deformación del fondo: bajo = solo junto al agujero |
| Brillo del disco / Glow / Exposición | Brillo del disco, resplandor alrededor y exposición final |
| Densidad de estrellas | Estrellas de fondo (0 = sin estrellas) |
| Calidad (pasos del rayo) | 32, 64 o 128 pasos. 64 tarda unos 2.7 ms de GPU a 1080p en una GTX 1650 Ti de laptop |

La spec completa y sus criterios de aceptación están en [`docs/gargantua-spec.md`](docs/gargantua-spec.md); [`tools/gargantua_tests.py`](tools/gargantua_tests.py) los verifica contra OBS por obs-websocket.

## Hongo (`hongo.shader`, `hongo-transicion.shader`)

![Hongo: hebras ocre que nacen detrás de un título de prueba y se extienden sobre fondo negro](images/hongo.jpg)

<sub>Captura del shader en OBS a mitad del crecimiento, con *Detrás de la imagen* sobre un título de prueba. / Capture from OBS halfway through the growth, with *Behind the image* on a test title.</sub>

El hongo nace en un punto (por defecto el centro) o en el origen que elijas y se extiende con hebras que serpentean y se abren. Las gruesas van adelante y las finas rellenan detrás, así que parece ramificarse; las puntas brillan donde todavía avanza. Detrás del frente se cierra un cuerpo oscuro con textura, y lo que está a punto de cubrirse se oscurece un poco. No guarda estado: todo sale del ruido fractal cada cuadro, así que puedes mover el *Progreso* hacia atrás y adelante.

Es un filtro de secuencia como los títulos: en bucle crece, se queda y se retira; con el bucle apagado lo mueves con *Progreso* (o desde el dock). En una **fuente de color negra** se ve solo el hongo.

**Como intro, detrás de un título:** pon el logo o el texto solo en una escena (sin fondo), aplícale el filtro a esa escena con *Detrás de la imagen* y coloca *Posición X/Y* en el centro del logo. El hongo nace escondido detrás del título y se abre hacia afuera; el título queda encima. Pon esa escena sobre un fondo negro, o deja *Relleno entre venas* alto para que el hongo mismo oscurezca todo.

**Como transición:** **Transiciones de escena** → **+** → **User-defined shader** → **Load shader text from file** → `hongo-transicion.shader`. Crece hasta cubrir todo, cambia de escena mientras está cubierto y se retira hacia su origen. *Tiempo cubierta* es cuánto se queda cubierto a la mitad.

| Parámetro | Efecto |
|---|---|
| Reproducir en bucle / Duración / Progreso | Igual que los otros filtros de secuencia (solo en el filtro) |
| Retirarse al final del bucle | En bucle: después de cubrir, se retira hacia el origen (solo en el filtro) |
| Origen | *Punto* (con Posición X/Y), *Puntos al azar*, *Desde los bordes* o *Desde abajo* |
| Posición X / Y | Dónde nace el hongo con *Punto* (0 = centro) |
| Detrás de la imagen | La fuente queda encima del hongo, como un logo (solo en el filtro) |
| Cantidad de puntos | Cuántas colonias con *Puntos al azar* (1–8); donde se juntan, sus hebras se cruzan |
| Tamaño de las venas | Escala de las hebras, en % del alto |
| Ramas finas | Cuántas octavas de hebras finas se dibujan |
| Relleno entre venas | Qué tan opaco es el cuerpo entre las hebras (solo en el filtro; la transición siempre cubre todo) |
| Color del cuerpo / de las venas / de las puntas | Por defecto, ocres sobre café oscuro |
| Brillo de las puntas | Resplandor donde el hongo todavía crece |
| Mancha delante del frente | Cuánto se oscurece la escena justo antes de que llegue el hongo |
| Tiempo cubierta | Solo en la transición: cuánto tiempo se queda cubierta la pantalla a la mitad |
| Movimiento | Las hebras respiran y el hongo se desliza despacio (0 = quieto) |
| Variación (semilla) | Otro dibujo y otras posiciones de los puntos |

## Lluvia digital (`lluvia-digital.shader`)

Tiene dos estilos **Película**, *1999 (títulos de apertura)* y *2003 (Reloaded / Revolutions)*, que reproducen el efecto siguiendo el análisis de [Rezmason/matrix](https://github.com/Rezmason/matrix) (MIT), el mismo que tomaron sus versiones `operator` y `classic`:

- **Los caracteres no se mueven.** Lo que cae es una onda de luz con forma de diente de sierra, que se estira y se encoge (*wobble*) en cada columna. Por eso las estelas tienen largos distintos y nunca dejan columnas vacías al azar.
- **El color sale de una paleta:** el brillo, con el bloom ya sumado, pasa por la paleta de la película (negro, verde y blanco). No es un verde multiplicado. En 1999 todos los caracteres tienen el mismo brillo y solo la cabeza destaca; en 2003 hay degradado.
- **La cabeza** es la celda donde la onda salta, y tiene su propio color: menta en 1999, casi blanca en 2003.
- **Los caracteres cambian al azar** cada ~1.7 s a saltos (1999) o cada ~0.56 s (2003), sin acelerar en la cabeza.
- **La rejilla** es de 108 columnas con celdas 1.35 veces más altas y glifos ampliados con la orilla recortada (1999), o de 80 columnas cuadradas (2003).
- **Ondas en caja (1999):** un marco de luz que se abre desde un punto al azar cada ~10 s.

El bloom no necesita pasadas extra: las escalas chicas salen del borde suave de cada glifo y las grandes de sumar las celdas vecinas con gaussianas.

El estilo **Libre** usa los ajustes de abajo: columnas de caracteres que caen de celda en celda. La cabeza baja casi blanca, como fósforo recién encendido, y la estela se vuelve verde y se apaga. Los caracteres son katakana de medio ancho (algunos en espejo) y números, y cambian solos de vez en cuando; en la cabeza, más rápido. Cada columna tiene dos gotas con su propia velocidad, y hasta tres capas de profundidad: las de atrás son más chicas, lentas, tenues y desenfocadas.

Por defecto usa los glifos clásicos de la película (1999, *Reloaded*, *Revolutions*), tal como los reconstruyó Jeremy Sachs en [Rezmason/matrix](https://github.com/Rezmason/matrix) (MIT) a partir de material promocional de la época. También trae katakana y números de [Noto Sans JP](https://fonts.google.com/noto/specimen/Noto+Sans+JP) (licencia OFL) y un juego de *Trazos al azar*: símbolos inventados que no son de ningún alfabeto. Todos van dentro del shader como mapas de bits (12×12 los de la película, 8×12 los de Noto), así que no necesita archivos aparte. [`tools/rain_glyphs.py`](tools/rain_glyphs.py) los genera a partir de `Matrix-Code.ttf` (en `assets/` de Rezmason/matrix) y de Noto Sans JP.

- **Lluvia clásica:** caracteres verdes sobre negro. En una **fuente de color negra** se ve solo la lluvia; con *Fondo transparente* la puedes poner encima de otra cosa, y con *Imagen de fondo* dejas ver la fuente atenuada detrás.
- **Revela la imagen:** la imagen queda armada con caracteres. Cada carácter toma el color y el brillo de la imagen en su celda, y la lluvia los enciende al pasar. Con *Revela* en 0 la imagen se ve solo dentro de los caracteres; en 1 la estela muestra la imagen completa. En una fuente con transparencia (un logo, un texto) la lluvia cae solo sobre la fuente.

| Parámetro | Efecto |
|---|---|
| Modo | *Lluvia clásica* o *Revela la imagen* |
| Estilo | *Película 1999*, *Película 2003* o *Libre* |
| Película: tamaño / velocidad / resplandor | Solo en los estilos de película: 1 = como en la película |
| Película 1999: ondas en caja | Enciende o apaga las ondas en caja |
| Caracteres | *Película* (por defecto), *Katakana y números*, *Solo katakana*, *Solo números* o *Trazos al azar* |
| Katakana en espejo | Voltea algunos katakana de Noto al azar (los de la película ya vienen en espejo) |
| Capas de profundidad | 1 a 3; las de atrás son más chicas, lentas, tenues y desenfocadas |
| Tamaño de los caracteres | Alto de cada celda de la capa de enfrente, en % del alto de la fuente |
| Velocidad / Largo de la estela | Celdas por segundo (cada columna varía alrededor de ese valor) y cuántas celdas dura la estela |
| Densidad de la lluvia | Qué tan seguido vuelve a caer cada columna |
| Cambio de caracteres | Cuántas veces por segundo cambia cada carácter (0 = fijos) |
| Grosor del trazo / Resplandor | Grosor de los caracteres y el brillo alrededor |
| Color de la lluvia / de la cabeza | Verde y casi blanco por defecto |
| Brillo de fósforo de la cabeza | En cuántas celdas pasa la cabeza de blanco a verde |
| Revela / Teñir | Solo en *Revela la imagen*: cuánto de la celda muestra la imagen, y cuánto se tiñe con el color de la lluvia |
| Caracteres siempre visibles | Solo en *Revela la imagen*: brillo mínimo de todas las celdas. Así la imagen completa queda armada con caracteres (las zonas claras con caracteres brillantes) y la lluvia la enciende al pasar. En 0, la imagen solo aparece donde pasa la lluvia |
| Imagen de fondo | La fuente atenuada detrás de la lluvia (0 = negro) |
| Fondo transparente | Sin el negro: solo la lluvia (y la imagen de fondo, si la subes) |
| Variación (semilla) | Otras velocidades, otros caracteres |

## macOS y Linux

En macOS y Linux, OBS dibuja con OpenGL en lugar de Direct3D, y obs-shaderfilter traduce cada shader a GLSL al cargarlo. Algunas cosas que Direct3D acepta fallan en esa traducción, por ejemplo conversiones al estilo de C como `(float)x` o `pow` de un vector con un exponente que no es vector.

Por eso cada shader de este repo se revisó sin abrir OBS por los dos caminos: con el mismo analizador de efectos de libobs y la misma traducción a GLSL que hace OBS, compilando el resultado con glslang (el compilador de referencia de OpenGL), y con el compilador de Direct3D de Microsoft. Todos compilan en los dos. La revisión encontró `pow` de vectores en Gargantúa, que impedían cargarlo en OpenGL, y ya están corregidos. Además se cargaron en OBS 33 real, sin abrir su ventana: un programa pequeño usa la misma libobs que OBS, carga obs-shaderfilter y crea el filtro con cada shader. Se probó en OpenGL y en Direct3D en Windows (tarjeta NVIDIA) y en OpenGL con Mesa en Ubuntu 26.04 (WSL). Todos cargan sin errores en los tres. Como control, versiones con los errores de arriba (`(float)x`, `pow` de vector) fallan en los tres, así que la revisión sin OBS da el mismo resultado que OBS.

Falta probarlos en una Mac; si algo se ve distinto ahí, abre un issue.

---

## English

Shaders for **OBS Studio** with today's TV and streaming effects: a broken digital signal, a light trace for titles and a movie-style black hole. Sister collection of [obs-retro-tv](https://github.com/hjmeneses/obs-retro-tv).

### Requirements

- OBS Studio
- [obs-shaderfilter](https://github.com/exeldro/obs-shaderfilter) plugin

### Shaders

| File | What it does |
|---|---|
| `en/glitch.shader` | Your scene glitches on its own, as if the stream were being hacked: small glitches every 10–30 s and a full-scene glitch every 30–60 s, at random times. |
| `en/light-trace.shader` | A line of light with a white core and a colored glow runs along the outline of a text or logo, in the style of "light saber" plugins. |
| `en/gargantua.shader` | A real-time black hole with an accretion disk, inspired by the one in *Interstellar*: each pixel's ray really bends around the black hole. |
| `en/fungus.shader` | A fungus (mycelium) that grows over the scene with branching threads, inspired by show intros where the fungus takes over the screen (*The Last of Us*). |
| `en/fungus-transition.shader` | The same fungus as a **scene transition**: it covers the current scene, switches to the new one and pulls back to its origin. Add it under **Scene Transitions → + → User-defined shader**. |
| `en/digital-rain.shader` | Columns of falling characters: the classic green code rain, or a rain that reveals the image underneath. |

The English versions, with English labels and comments, are in the [`en/`](en) folder; the Spanish originals are in the root.

### Installation

In OBS, right-click the scene or source → **Filters** → **+** → **User-defined shader**, enable **Load shader text from file** and pick the `.shader` file. With [Shader Dock](https://github.com/hjmeneses/shader-dock) (plugin) or [obs-shader-dock](https://github.com/hjmeneses/obs-shader-dock) (browser) you control them from a dock: switch the glitch and Gargantua on and off, or fire the light trace with ▶.

**Glitch**: apply it to the whole scene (or to one source). Set *Mode* to one of the *Test* options to loop a glitch while you tune it. The gap between two glitches always stays within the configured range, however long you are live. Use a different *Seed* on each scene so they don't all glitch together.

**Light trace**: apply it to a text, logo or image with transparency, and give the glow room with the filter's *Expand* options. It is a sequence (Progress 0–100, or loop): the light runs along the outline over 0–70, the outline stays lit until 80, then fades. Modes: *Sweep* (straight line), *Spin* (the light runs around the outside of the title like on a track, over a dimly lit outline), *Electric* (random flickering stretches) and *Radar* (once around at a constant angular speed). The source can appear behind the light, stay visible, or be hidden. This shader sweeps the image; for a light that follows each outline in order, letter by letter including the holes, use the [Light Trace](https://github.com/hjmeneses/light-trace) plugin.

**Gargantua**: with *Background: Stars*, apply it to a black color source (or an empty scene); it ignores the input image. With *Background: Scene*, apply it to a scene or group and the lensing warps it: it stretches around the black hole, shows up inverted next to the shadow (the image from the other side), and whatever is behind the black hole forms the Einstein ring. Where the lensing does not reach, the scene comes out unchanged. Turn *Show disk* off to keep only the warp, and use *Position X/Y* to place it anywhere or animate it across the scene. Each pixel traces a ray that bends around the black hole like a photon in Schwarzschild spacetime, so the far side of the disk shows above and below the shadow. The side moving towards you is brighter and whiter (Doppler), and the photon ring takes the same color and the disk's streaks. The center stays pure black. Parameters: background, position X/Y, show disk, black hole radius, disk inner/outer radius and thickness, camera inclination, rotation speed, Doppler, gravitational lensing (0 = straight light, 1 = full physics), lensing reach, disk brightness, glow, star density, exposure, and quality (32/64/128 ray steps; 64 takes about 2.7 ms of GPU at 1080p on a laptop GTX 1650 Ti). The full spec and its acceptance criteria are in [`docs/gargantua-spec.md`](docs/gargantua-spec.md), and [`tools/gargantua_tests.py`](tools/gargantua_tests.py) checks them against OBS over obs-websocket.

**Digital rain**: two **Film** styles, *1999 (opening titles)* and *2003 (Reloaded / Revolutions)*, reproduce the effect following the analysis in [Rezmason/matrix](https://github.com/Rezmason/matrix) (MIT), as in its `operator` and `classic` versions: the characters stay still while a sawtooth wave of light, stretched by a *wobble*, runs down each column; the brightness plus bloom goes through the film's palette; the head has its own color; glyphs change at random without speeding up at the head; the grid matches the film (108 columns with cells 1.35 times taller and cropped, enlarged glyphs in 1999; 80 square columns in 2003); and 1999 has box ripples. The bloom needs no extra passes. The **Free** style uses the other settings: columns of characters fall cell by cell. The head comes down almost white, like freshly lit phosphor, and the trail turns green and fades. By default it uses the film's classic glyphs (1999, *Reloaded*, *Revolutions*) as reconstructed by Jeremy Sachs in [Rezmason/matrix](https://github.com/Rezmason/matrix) (MIT); it also has half-width katakana and digits from [Noto Sans JP](https://fonts.google.com/noto/specimen/Noto+Sans+JP) (OFL) and a *Random strokes* set of made-up symbols. All of them are stored in the shader as bitmaps by [`tools/rain_glyphs.py`](tools/rain_glyphs.py), so no extra files are needed. They change now and then, faster at the head. Up to three depth layers: the ones at the back are smaller, slower, dimmer and blurred. *Classic rain* draws green characters over black: on a black color source you only see the rain, *Transparent background* lets you put it over something else, and *Background image* shows the source dimmed behind it. *Reveal the image* builds the image out of characters: each one takes the image's color and brightness in its cell (*Characters always visible* sets the minimum), and the rain lights them up as it passes. With *Reveal* at 0 the image shows only inside the characters; at 1 the trail shows the whole image. On a source with transparency (a logo, a text) the rain only falls on the source.

### macOS and Linux

On macOS and Linux, OBS draws with OpenGL instead of Direct3D, and obs-shaderfilter translates each shader to GLSL when it loads it. Some things Direct3D accepts fail in that translation, such as C-style casts like `(float)x` or `pow` of a vector with a non-vector exponent.

So every shader in this repo was checked without opening OBS, both ways: with the same libobs effect parser and the same GLSL translation OBS performs, compiling the result with glslang (the OpenGL reference compiler), and with Microsoft's Direct3D compiler. They all compile on both. The check found vector `pow` calls in Gargantua that kept it from loading on OpenGL; they are fixed. They were also loaded in real OBS 33 without opening its window: a small program uses the same libobs as OBS, loads obs-shaderfilter and creates the filter with each shader. This ran on OpenGL and Direct3D on Windows (NVIDIA card) and on OpenGL with Mesa on Ubuntu 26.04 (WSL). All of them load without errors on all three. As a control, versions with the mistakes above (`(float)x`, vector `pow`) fail on all three, so the check without OBS gives the same result as OBS.

They still need a try on a Mac; if something looks different there, please open an issue.

## License

MIT
