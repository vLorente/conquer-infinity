# Referencia — Interfaz base del M2 (paneles, botones, interruptor y barras)

> **Uso:** prompts para generar con Gemini las hojas de referencia de la interfaz base del M2 (`docs/art/m2_combate_de_oleadas.md` §6). A partir de ellas se dibujan las piezas en `assets/ui/` y se monta el `Theme` de Godot. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Material:** cuero oscuro dentro de un marco de **hierro forjado remachado**, el mismo que los marcos de nodo. Brasa (`#fb6b1d` / `#f9c22b`) solo para el estado activo: *hover*, interruptor encendido.
* **Piezas *9-slice*:** esquinas y bordes que se repiten bien al estirar; el centro es liso (cuero sin dibujo), sin nada que se note al estirarlo.

| Pieza | Diseño | Tamaño del sprite |
| :--- | :--- | :--- |
| Panel principal | Cuero oscuro con marco de hierro grueso y remaches en las esquinas | $48 \times 48$ (*9-slice*, esquina de $8$) |
| *Tooltip* | Más ligero: cuero oscuro con borde de hierro fino, sin remaches | $36 \times 24$ (*9-slice*, esquina de $4$) |
| Botón | Placa de hierro con borde biselado: normal, *hover* (borde de brasa), pulsado (hundido, más oscuro) y deshabilitado (gris apagado) | $48 \times 22$ por estado (*9-slice*, borde de $5$–$6$) |
| Interruptor de Auto-Avance | Palanca de hierro: apagado (palanca a la izquierda, piedra fría) y encendido (palanca a la derecha, brasa) | $48 \times 17$ por estado |
| Barras | Marco de hierro hueco; relleno por barra: vida del héroe carmesí, vida del enemigo rojo apagado, XP turquesa | $96 \times 11$ (se estira a lo ancho, extremos de $4$) |
| Progreso de zona | Marco con $10$ segmentos vacíos y una tira ámbar de $10$ segmentos; se redibujan exactos ($9$ px cada uno) para que cada enemigo llene un segmento | Marco $96 \times 11$; tira $90 \times 5$, colocada a $(3, 3)$ |

* **Tamaños finales:** salen de la referencia manteniendo su proporción, por eso difieren del plan inicial. En Godot se importan a $\times 3$ (Aseprite Wizard, textura estática) y los márgenes del `Theme` son los del sprite por $3$. El centro de paneles y botones y las filas de las barras se aplanan a un color para que estiren limpio. El `Theme` (`src/ui/theme/main_theme.tres`) lo genera `tools/art/build_ui_theme.py`.
* **Fuentes:** `monogram-extended` (CC0) para el texto a $32$ px ($\times 2$ de su tamaño nativo de $16$) y `m6x11plus` (Daniel Linssen, gratis con atribución) para los números de daño a $36$ / $54$ px ($\times 2$ / $\times 3$ de $18$). Las dos tienen `á é í ó ú ü ñ ¿ ¡`.

* **Números de daño:** van con la fuente (no llevan referencia). Normal `#c7dcd0`, crítico `#f9c22b` más grande, clic `#30e1b9`, con contorno `#2e222f`. Sangrado (M3) en rojo oscuro.
* **Paleta del sprite:** Resurrect 64. Hierro `#3e3546` / `#625565` / `#7f708a` / `#9babb2`, cuero `#2e222f` / `#45293f` / `#694f62`, brasa `#fb6b1d` / `#f79617` / `#f9c22b`, carmesí `#6e2727` / `#ae2334` / `#e83b3b`, XP `#0b8a8f` / `#0eaf9b` / `#30e1b9`, ámbar `#f79617` / `#f9c22b`.

## Prompt 1: paneles

```text
User interface kit for a dark-fantasy RPG, high-definition painted illustration with crisp,
hard edges (no soft glow, no blur), seen straight from the front, designed to be redrawn as
small pixel art and stretched as 9-slice panels, so: the border carries all the detail, the
centre is a plain flat surface with no pattern, and the corners are square-ish.
Two empty panels side by side:
1) MAIN PANEL: a square slab of dark leather (#2e222f, #45293f) inside a thick frame of dark
   forged iron (#3e3546, #625565, #7f708a), with one round rivet in each corner and a thin
   bevel highlight on the top-left edges.
2) TOOLTIP: a smaller, lighter panel: dark leather with a thin plain iron border, no rivets.
Lighting from the upper left. Plain flat neutral mid-grey background, no text, no icons,
no watermark.
Spacing rule: leave a wide empty gap of plain background between the two panels; they may
not touch or overlap.
```

## Prompt 2: botones e interruptor

```text
User interface kit for a dark-fantasy RPG, high-definition painted illustration with crisp,
hard edges (no soft glow, no blur), seen straight from the front, designed to be redrawn as
small pixel art: wide, short shapes with a clear bevel, no fine detail, no text.
Top row, the same rectangular button in four states (about three times as wide as tall),
a plate of dark forged iron with a bevelled edge (#3e3546, #625565, #7f708a, #9babb2):
1) NORMAL; 2) HOVER: the same plate with its border glowing ember orange (#fb6b1d, #f9c22b);
3) PRESSED: the plate sunk in, darker, the bevel inverted (light on the lower right);
4) DISABLED: flat dull grey, low contrast, no glow.
Bottom row, a small iron lever switch in a short horizontal slot, two states:
5) OFF: the lever pushed to the LEFT, the slot cold dark stone;
6) ON: the lever pushed to the RIGHT, the slot glowing with embers (#fb6b1d, #f9c22b).
Lighting from the upper left. Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring pieces and
between the rows. No two pieces may touch or overlap.
```

## Prompt 3: barras

```text
User interface kit for a dark-fantasy RPG, high-definition painted illustration with crisp,
hard edges (no soft glow, no blur), seen straight from the front, designed to be redrawn as
thin pixel-art bars that stretch horizontally, so the two end caps carry the detail and the
middle is a plain repeating section.
Five long thin horizontal bars stacked vertically, all the same size (about eight times as
wide as tall):
1) an EMPTY frame: a hollow bar of dark forged iron (#3e3546, #625565, #7f708a) with small
   end caps, the inside a dark empty groove (#2e222f);
2) the same frame FULL of hero life: deep crimson liquid (#6e2727, #ae2334, #e83b3b) with a
   thin highlight along its top;
3) the same frame FULL of enemy life: dull dark red (#6e2727, #9e4539);
4) the same frame FULL of experience: turquoise soul light (#0b8a8f, #0eaf9b, #30e1b9);
5) the same frame divided into TEN equal segments by thin iron dividers, the first six lit
   amber (#f79617, #f9c22b), the last four empty and dark.
Lighting from the upper left. Plain flat neutral mid-grey background, no text, no numbers,
no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring bars. No two
bars may touch or overlap.
```

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/ui/img/ui_m2/` (créala si no existe) con estos nombres:
   * Paneles: `ui_m2_paneles.png`.
   * Botones e interruptor: `ui_m2_botones.png`.
   * Barras: `ui_m2_barras.png`.
   * Si hay variantes para elegir, añade un sufijo: `ui_m2_botones_a.png`, `ui_m2_botones_b.png`...
3. **Fuentes:** descarga `monogram-extended.ttf` (datagoblin.itch.io/monogram, CC0) y `m6x11plus.ttf` (managore.itch.io/m6x11, gratis con atribución) y guárdalas en `assets/fonts/`.
4. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta de referencias (`.gdignore`).
5. **Avísame** en Claude Code con "referencia de la UI lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
6. A partir de ahí compruebo los caracteres de las fuentes, paso las referencias a pixel art, te enseño las piezas para aprobar y monto el `Theme`.
