# Referencia — Efectos visuales del M2 (impactos, muerte y recompensas)

> **Uso:** prompts para generar con Gemini las hojas de referencia de los VFX del M2 (`docs/art/m2_combate_de_oleadas.md` §4). A partir de ellas se dibujan las animaciones en `assets/vfx/`. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

| Efecto | Diseño | Tamaño | Frames |
| :--- | :--- | :--- | :--- |
| Impacto normal | Tajo en arco blanco-acero con chispas naranja (golpe automático y clic) | $32 \times 32$ | $4$ ($\sim 200$ ms) |
| Impacto crítico | El mismo tajo, doble y más grande, con un destello en estrella amarillo-blanco y más chispas | $48 \times 48$ | $5$ |
| Muerte genérica | Chispas y ascuas que suben; la disolución la hace un *shader* con borde de brasa | $64 \times 64$ (cubre la altura de un enemigo; a $32$ las ascuas quedaban en $1$ px) | $6$ |
| Oro | Moneda pequeña girando | $12 \times 12$ | $4$ |
| XP | Orbe turquesa pequeño latiendo | $12 \times 12$ | $4$ |

* El código lanza la moneda y el orbe desde el enemigo y los vuela al contador de la interfaz.
* La **textura de ruido** del *shader* de disolución ($64 \times 64$, en paleta) no lleva referencia: se genera por script (`tools/art/vfx_to_sprite.py ruido`), porque es ruido y no un dibujo. Es *tileable* y usa $7$ grises de la paleta, de oscuro a claro, con la misma área por tono para que la disolución avance pareja.
* **Colores:** acero `#c7dcd0` / `#9babb2`, chispas `#fb6b1d` / `#f79617` / `#f9c22b`, destello crítico `#f9c22b` / `#fbff86`, ascuas `#6e2727` / `#9e4539`, oro `#f9c22b` / `#fbb954` / `#9e4539`, XP `#0b8a8f` / `#0eaf9b` / `#30e1b9` / `#8ff8e2`.
* **Formas nítidas**, sin bruma ni brillo difuso: a $32$ px un halo suave se convierte en una mancha.

## Prompt 1: impacto normal (4 frames)

```text
Animation sheet of a melee hit effect for a 2D side-view dark-fantasy game, high-definition
painted illustration with crisp, hard-edged shapes (no soft glow, no haze, no blur), designed
to be redrawn as 32x32 pixel art. The effect: a sword slash striking an enemy.
Four frames in a single row, evenly spaced, the same scale and the same centre point:
1) a thin bright steel-white crescent slash appearing (#c7dcd0, #9babb2), short;
2) the crescent at full length and thickness, a small burst of orange sparks (#fb6b1d,
   #f79617, #f9c22b) flying out from its middle;
3) the crescent thinning and breaking into pieces, sparks spreading further out;
4) only a few small fading sparks left.
Plain flat neutral mid-grey background, no character, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames. No two
frames may touch or overlap anywhere, sparks included; if needed, make the row wider.
```

## Prompt 2: impacto crítico (5 frames)

```text
Animation sheet of a CRITICAL melee hit effect for a 2D side-view dark-fantasy game, the
stronger version of a normal sword-slash hit, high-definition painted illustration with crisp,
hard-edged shapes (no soft glow, no haze, no blur), designed to be redrawn as 48x48 pixel art.
Five frames in a single row, evenly spaced, the same scale and the same centre point:
1) a bright four-pointed star flash appearing at the centre, yellow-white (#f9c22b, #fbff86);
2) two crossing steel-white crescent slashes (#c7dcd0, #9babb2) through the big star flash,
   a large burst of orange and yellow sparks (#fb6b1d, #f79617, #f9c22b);
3) the slashes at full size, the star flash shrinking, sparks flying far out;
4) the slashes breaking into pieces, sparks spreading;
5) only a few fading sparks and a tiny star glint left.
Plain flat neutral mid-grey background, no character, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames. No two
frames may touch or overlap anywhere, sparks included; if needed, make the row wider.
```

## Prompt 3: chispas de muerte (6 frames)

```text
Animation sheet of embers rising from a dissolving creature for a 2D side-view dark-fantasy
game, high-definition painted illustration with crisp, hard-edged shapes (no soft glow, no
haze, no blur), designed to be redrawn as 32x32 pixel art. Only the embers, no creature.
Six frames in a single row, evenly spaced, the same scale, the same ground line at the bottom:
1) a low cluster of bright orange and yellow sparks (#fb6b1d, #f79617, #f9c22b) bursting up
   from the ground line;
2) the sparks rising and spreading, some turning into small glowing embers;
3) embers higher, drifting slightly, fewer bright ones, some dull red (#9e4539);
4) embers near the top, mostly dull red (#9e4539, #6e2727), a few still orange;
5) a handful of dim red embers at the top;
6) two or three tiny dying embers.
Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames. No two
frames may touch or overlap anywhere; if needed, make the row wider.
```

## Prompt 4: moneda y orbe de recompensa (4 + 4 frames)

```text
Two small looping animations for the loot rewards of a dark-fantasy game, high-definition
painted illustration with crisp, hard-edged shapes (no soft glow, no haze, no blur), designed
to be redrawn as tiny 12x12 pixel art, so keep each object one bold simple shape.
Top row, four frames: one thick ancient gold coin spinning on its vertical axis (#f9c22b,
#fbb954, dark edge #9e4539): 1) seen face on, round; 2) turned a quarter, a narrower oval;
3) seen edge on, a thin vertical bar; 4) turned back, a narrower oval.
Bottom row, four frames: a small turquoise soul orb pulsing (#0b8a8f, #0eaf9b, #30e1b9,
almost white core #8ff8e2): 1) normal size; 2) slightly bigger and brighter; 3) biggest and
brightest, core almost white; 4) slightly bigger than normal, dimming.
All frames the same scale. Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames and
between the two rows. No two frames may touch or overlap anywhere.
```

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/vfx/img/vfx_m2/` (créala si no existe) con estos nombres:
   * Impacto normal: `vfx_m2_impacto.png`.
   * Impacto crítico: `vfx_m2_critico.png`.
   * Chispas de muerte: `vfx_m2_muerte.png`.
   * Moneda y orbe: `vfx_m2_recompensas.png`.
   * Si hay variantes para elegir, añade un sufijo: `vfx_m2_critico_a.png`, `vfx_m2_critico_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los VFX lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art y te enseño las animaciones para aprobar.
