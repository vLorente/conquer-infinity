# Referencia — Efectos visuales del M4 (haz de botín y apertura del Cofre de Área)

> **Uso:** prompts para generar con Gemini las hojas de referencia de los VFX del M4 (`docs/art/m4_loot.md` §4). Con ellas se dibujan las animaciones en `assets/vfx/`. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

| Efecto | Diseño | Tamaño | Frames | Prioridad |
| :--- | :--- | :--- | :--- | :--- |
| Haz de botín | **Columna de luz** vertical que sube desde el suelo donde cae el objeto y late, con chispas que suben por ella. Una por rareza | $16 \times 64$ | $4$, en bucle | P1 |
| Apertura del Cofre de Área | El cofre (`iconos_m4.md`) se abre: tapa que salta, estallido de luz dorada y monedas que saltan y caen | $64 \times 64$ (el cofre, del tamaño de su icono; con $48$ el estallido y el arco de monedas lo dejaban en $20$ px) | $6$ | P2 |

* **Colores del haz** (los de la rareza, `ui_m4.md`):

| Rareza | Núcleo | Cuerpo | Borde |
| :--- | :--- | :--- | :--- |
| Común | `#ffffff` | `#c7dcd0` | `#9babb2` |
| Mágico | `#8fd3ff` | `#4d9be6` | `#4d65b4` |
| Raro | `#fbff86` | `#f9c22b` | `#f79617` |
| Único | `#f9c22b` | `#fb6b1d` | `#9e4539` |

* **Un solo haz dibujado**: la referencia trae las cuatro columnas para ver los colores, pero el sprite sale de una sola y el script la pasa a los colores de cada rareza. Así las cuatro laten igual.
* **Formas nítidas**, sin bruma ni brillo difuso: la columna es una banda de bordes duros con un núcleo más claro. La transparencia la da el borde, no un degradado suave.
* El objeto que cae y su rebote los anima el código. El haz se coloca encima.

## Prompt 1: haz de botín (4 frames × 4 rarezas)

```text
Animation sheet of a loot drop beam for a 2D side-view dark-fantasy game, high-definition
painted illustration with crisp, hard-edged shapes (no soft glow, no haze, no blur),
designed to be redrawn as a thin 16x64 pixel-art loop. The effect: a narrow vertical column
of light rising from a small bright spot on the ground and fading out towards the top, with
a brighter core line down its middle and a few small square sparks drifting up inside it.
Four frames of a pulsing loop, left to right: the column slightly narrower, wider, widest,
narrower again; the sparks move up a little in each frame.
Four rows, one per rarity colour, the same animation in each:
1) COMMON: core #ffffff, body #c7dcd0, edge #9babb2;
2) MAGIC: core #8fd3ff, body #4d9be6, edge #4d65b4;
3) RARE: core #fbff86, body #f9c22b, edge #f79617;
4) UNIQUE: core #f9c22b, body #fb6b1d, edge #9e4539.
Layout: a grid of 4 columns and 4 rows, every column the same size and standing on the
same ground line in its cell. Plain flat neutral mid-grey background, no ground drawn, no
text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames; they
may not touch or overlap anywhere.
```

## Prompt 2: apertura del Cofre de Área (6 frames, P2)

```text
Animation sheet of a treasure chest opening for a 2D side-view dark-fantasy game, the same
chest as in the attached icons, high-definition painted illustration with crisp,
hard-edged shapes (no soft glow, no haze, no blur), designed to be redrawn as 48x48 pixel
art. Six frames in one row, left to right:
1) the chest closed, shaking slightly;
2) the lid lifting a crack, golden light (#f79617, #f9c22b) leaking out;
3) the lid flung open, a burst of golden light shaped like a fan of hard rays;
4) gold coins leaping up out of the chest;
5) the coins at the top of their arc, the rays shrinking;
6) the chest open and still, a soft golden glow inside, coins scattered on the rim.
The chest stays in the same place in every frame. Plain flat neutral mid-grey background,
no ground drawn, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames; they
may not touch or overlap anywhere, rays and coins included.
```

Se adjunta la hoja del Cofre de Área (`docs/art/referencias/icons/img/iconos_m4/iconos_m4_cofre.png`) para que el cofre sea el mismo.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/vfx/img/vfx_m4/` (créala si no existe) con estos nombres:
   * Haz de botín: `vfx_m4_haz.png`.
   * Apertura del cofre: `vfx_m4_cofre.png`.
   * Si hay variantes para elegir, añade un sufijo: `vfx_m4_haz_a.png`, `vfx_m4_haz_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los VFX del M4 lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art y te enseño las animaciones para aprobar.
