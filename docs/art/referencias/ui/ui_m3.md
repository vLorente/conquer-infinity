# Referencia — Interfaz de jefe del M3 (barras y botón *Desafiar Jefe*)

> **Uso:** prompts para generar con Gemini las hojas de referencia de la interfaz de jefe del M3 (`docs/art/m3_jefes_y_defensa.md` §5). A partir de ellas se dibujan las piezas en `assets/ui/` y se añaden al `Theme` de Godot. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Material:** el de la interfaz base del M2 (`ui_m2.md`): hierro forjado remachado y cuero oscuro. Las piezas nuevas reutilizan el marco de barra del M2 ($96 \times 11$, extremos de $4$) siempre que se pueda.

| Pieza | Diseño | Tamaño del sprite |
| :--- | :--- | :--- |
| Barra de Ira | Marco de barra del M2; relleno de brasa que va del rojo oscuro al naranja. Al llenarse (Frenesí) se dibuja una variante con el borde encendido | $96 \times 11$ (relleno y variante llena) |
| Temporizador de jefe ($30\text{ s}$) | Marco de barra del M2 con un pequeño reloj de arena de hierro en el extremo izquierdo; relleno de hueso pálido que se vacía | $96 \times 11$ más el reloj |
| Barra de barrera ($20$ clics) | Marco con **$20$ segmentos** que se apagan con cada clic, como el progreso de zona. Un relleno por variante de barrera: azul pálido (canalización), violeta (rúnica) y turquesa (cristales) | Marco $96 \times 11$; tiras de $20$ segmentos redibujadas exactas |
| Botón *Desafiar Jefe* | Placa de hierro del botón base con **borde carmesí** y una **calavera coronada** a la izquierda (el texto lo pone la fuente); estados normal, *hover* (borde de brasa), pulsado y deshabilitado | $64 \times 22$ por estado (*9-slice* en la parte derecha) |

* **Números de daño de Sangrado:** van con la fuente `m6x11plus`, sin referencia: `#ae2334` con contorno `#2e222f`, al tamaño del número normal.
* **Paleta del sprite:** Resurrect 64. Hierro `#3e3546` / `#625565` / `#7f708a` / `#9babb2`, cuero `#2e222f` / `#45293f` / `#694f62`, carmesí `#6e2727` / `#ae2334` / `#e83b3b`, brasa `#9e4539` / `#fb6b1d` / `#f79617` / `#f9c22b`, hueso `#ab947a` / `#c7dcd0`, barreras `#4d9be6` / `#8fd3ff`, `#6b3e75` / `#a884f3`, `#0eaf9b` / `#30e1b9`.

## Prompt 1: barras de jefe

```text
User interface kit for a dark-fantasy RPG, the same style as the attached bars,
high-definition painted illustration with crisp, hard edges (no soft glow, no blur), seen
straight from the front, designed to be redrawn as thin pixel-art bars that stretch
horizontally, so the two end caps carry the detail and the middle is a plain repeating
section.
Long thin horizontal bars stacked vertically, all the same size (about eight times as wide
as tall), each in a hollow frame of dark forged iron (#3e3546, #625565, #7f708a):
1) RAGE: the frame filled with smouldering ember light, dark red at the left turning to
   bright orange at the right (#6e2727, #9e4539, #fb6b1d, #f79617);
2) RAGE FULL (frenzy): the same bar completely full, bright orange, and the iron frame
   itself glowing ember orange along its edges (#fb6b1d, #f9c22b);
3) BOSS TIMER: the frame with a small iron hourglass set into its left end cap, filled with
   pale bone-white light (#ab947a, #c7dcd0), the right third empty and dark;
4) BARRIER, CHANNELLING: the frame divided into TWENTY equal segments by thin iron
   dividers, the first twelve lit pale spectral blue (#4d9be6, #8fd3ff), the rest empty;
5) BARRIER, RUNIC: the same twenty segments, the first twelve lit violet (#6b3e75,
   #a884f3);
6) BARRIER, CRYSTALS: the same twenty segments, the first twelve lit turquoise (#0eaf9b,
   #30e1b9).
Lighting from the upper left. Plain flat neutral mid-grey background, no text, no numbers,
no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring bars. No two
bars may touch or overlap.
```

Se adjunta la hoja de barras del M2 (`docs/art/referencias/ui/img/ui_m2/ui_m2_barras.jpeg`) para que el marco sea el mismo.

## Prompt 2: botón *Desafiar Jefe*

```text
User interface kit for a dark-fantasy RPG, the same style as the attached buttons,
high-definition painted illustration with crisp, hard edges (no soft glow, no blur), seen
straight from the front, designed to be redrawn as small pixel art: a wide, short shape with
a clear bevel, no fine detail, NO text (the label is added later).
The same rectangular button in four states, in one row (about three times as wide as tall),
a plate of dark forged iron with a bevelled edge (#3e3546, #625565, #7f708a) and a thick
deep crimson border (#6e2727, #ae2334), with a small emblem at its left end: a horned skull
wearing a crown, in bone (#ab947a, #c7dcd0); the rest of the plate is plain and empty:
1) NORMAL;
2) HOVER: the crimson border glowing ember orange (#fb6b1d, #f9c22b), the skull's eyes lit;
3) PRESSED: the plate sunk in, darker, the bevel inverted (light on the lower right);
4) DISABLED: flat dull grey, low contrast, no crimson, no glow.
Lighting from the upper left. Plain flat neutral mid-grey background, no text, no
watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring buttons; they
may not touch or overlap.
```

Se adjunta la hoja de botones del M2 (`docs/art/referencias/ui/img/ui_m2/ui_m2_botones.jpeg`) para que la placa sea la misma.

## Notas para pasar a pixel art

* Las tiras de segmentos de la barrera se redibujan exactas ($20$ segmentos iguales) para que cada clic apague uno, como el progreso de zona.
* El botón se estira solo por la parte lisa de la derecha: la calavera queda en la esquina izquierda del *9-slice*.
* El aturdimiento de canalización (VFX P2) es un destello blanco sobre la barra de barrera, dibujado a mano desde esta barra.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/ui/img/ui_m3/` (créala si no existe) con estos nombres:
   * Barras: `ui_m3_barras.png`.
   * Botón *Desafiar Jefe*: `ui_m3_boton_jefe.png`.
   * Si hay variantes para elegir, añade un sufijo: `ui_m3_barras_a.png`, `ui_m3_barras_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta de referencias (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de la UI del M3 lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art, te enseño las piezas para aprobar y las añado al `Theme`.
