# Referencia — Efectos visuales del M3 (jefes, barreras y estados del Guerrero)

> **Uso:** prompts para generar con Gemini las hojas de referencia de los VFX del M3 (`docs/art/m3_jefes_y_defensa.md` §3). A partir de ellas se dibujan las animaciones en `assets/vfx/`. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

| Efecto | Diseño | Tamaño | Frames | Prioridad |
| :--- | :--- | :--- | :--- | :--- |
| Golpe Aplastante | Destello en estrella blanco-acero donde golpea el escudo y una onda de choque en anillo que se abre. El *hitstop* y la sacudida de pantalla los hace el código | $64 \times 64$ | $5$ | P1 |
| Barrera de jefe | **Cúpula translúcida** alrededor del jefe, en bucle. Cada variante cambia el color y el motivo dibujado en la cúpula (ver abajo) | $128 \times 128$ | $4$ por variante | P1 |
| Rotura de barrera | La cúpula se agrieta y estalla en esquirlas que salen despedidas y se apagan. Una hoja por variante, con su color | $128 \times 128$ | $6$ por variante | P1 |
| Aura de Frenesí | Llamas rojas que laten detrás del Guerrero, en bucle. La estela de imágenes la hace un *shader* (sin referencia) | $80 \times 80$ | $4$ | P1 |
| Goteo de Sangrado | Una gota de sangre que cae y salpica. El código pone una por carga sobre el enemigo | $12 \times 16$ | $4$ | P1 |
| Brasas de Ira | Ascuas que suben alrededor del Guerrero, en bucle; $3$ niveles ($25$ / $50$ / $75$ %) con más ascuas y más vivas | $80 \times 80$ | $4$ por nivel | P2 |
| Chispa de Bloqueo | Chispazo naranja contra el escudo | $24 \times 24$ | $4$ | P2 |

* **Variantes de barrera:**

| Variante | Jefes | Color | Motivo |
| :--- | :--- | :--- | :--- |
| Canalización | Señor de la Carroña (almas), Rey Ahogado (marea) | Azul pálido espectral (`#323353` / `#4d9be6` / `#8fd3ff`, brillo `#c7dcd0`) | Espirales de almas y corrientes que giran por la superficie de la cúpula |
| Rúnica | Mariscal Hueco | Violeta (`#45293f` / `#6b3e75` / `#905ea9` / `#a884f3`) | Anillos de runas grabadas que flotan sobre la cúpula |
| Cristales de curación | Madre del Cieno | Turquesa del Bioma II (`#0b5e65` / `#0eaf9b` / `#30e1b9` / `#8ff8e2`) | Cúpula facetada como cristal, con cristales que brotan en la base |

* La cúpula deja ver al jefe: solo se dibujan el **borde**, el **motivo** y unos pocos brillos. El interior queda vacío y el código le da la transparencia.
* El **aturdimiento de canalización** (P2) es un destello sobre la barra del jefe: se dibuja a mano desde la barra (`docs/art/referencias/ui/ui_m3.md`), sin referencia.
* **Colores:** acero `#c7dcd0` / `#9babb2`, chispas `#fb6b1d` / `#f79617` / `#f9c22b`, Frenesí `#6e2727` / `#ae2334` / `#e83b3b` / `#f68181`, sangre `#6e2727` / `#ae2334`, ascuas de Ira `#9e4539` / `#fb6b1d` / `#f9c22b`.
* **Formas nítidas**, sin bruma ni brillo difuso: a escala de *pixel art* un halo suave se convierte en una mancha.

## Prompt 1: Golpe Aplastante (5 frames)

```text
Animation sheet of a heavy shield-bash impact effect for a 2D side-view dark-fantasy game,
high-definition painted illustration with crisp, hard-edged shapes (no soft glow, no haze, no
blur), designed to be redrawn as 64x64 pixel art. Only the effect, no character, no shield.
Five frames in a single row, evenly spaced, the same scale and the same centre point:
1) a small bright steel-white four-pointed star flash at the centre (#c7dcd0, #9babb2);
2) the star flash at full size, a thick shockwave ring starting to open around it, a burst of
   short orange sparks (#fb6b1d, #f79617, #f9c22b);
3) the ring wider and thinner, the flash shrinking, sparks flying out;
4) the ring at its widest, broken into arcs, a few sparks;
5) faint broken arcs and two or three dying sparks.
Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames. No two
frames may touch or overlap anywhere, rings and sparks included; if needed, make the row
wider.
```

## Prompt 2: barreras de jefe (3 variantes × 4 frames)

```text
Animation sheet of three magical barrier domes for the bosses of a 2D side-view dark-fantasy
game, high-definition painted illustration with crisp, hard-edged shapes (no soft glow, no
haze, no blur), designed to be redrawn as 128x128 pixel art. Each dome is a translucent
half-sphere standing on the ground line, wide enough to cover a large boss; draw ONLY its
bright rim, the pattern on its surface and a few highlights: the inside stays EMPTY (plain
background), no boss inside.
Three rows, one per barrier, each a looping animation of four frames, evenly spaced, the same
size and the same ground line:
Row 1, CHANNELLING: pale spectral blue (#323353, #4d9be6, #8fd3ff, highlights #c7dcd0),
   ghostly soul wisps and currents spiralling around the dome surface; from frame to frame
   the spirals turn a quarter of the way round.
Row 2, RUNIC: violet (#45293f, #6b3e75, #905ea9, #a884f3), two bands of engraved glowing
   runes floating around the dome; from frame to frame the bands slide sideways and the
   runes pulse.
Row 3, HEALING CRYSTALS: turquoise (#0b5e65, #0eaf9b, #30e1b9, #8ff8e2), a faceted
   crystal-like dome with sharp crystals sprouting around its base; from frame to frame a
   gleam travels across the facets.
Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames and
between the rows. No two frames may touch or overlap anywhere.
```

## Prompt 3: rotura de barrera (3 variantes × 6 frames)

```text
Animation sheet of three magical barrier domes shattering, for a 2D side-view dark-fantasy
game, high-definition painted illustration with crisp, hard-edged shapes (no soft glow, no
haze, no blur), designed to be redrawn as 128x128 pixel art. The same translucent domes as
the attached image (only rim, pattern and highlights, empty inside, no boss).
Three rows, one per barrier, the same colours as before (row 1 pale spectral blue, row 2
violet runes, row 3 turquoise crystals). Six frames per row, evenly spaced, the same size
and the same ground line:
1) the intact dome, a bright crack starting at its top;
2) cracks spreading over the whole dome;
3) the dome bursting: big sharp shards flying outwards, a bright flash at the centre;
4) the shards further out and smaller, the flash gone;
5) a few small shards falling and fading;
6) two or three tiny fading glints near the ground.
Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames and
between the rows. No two frames may touch or overlap anywhere, shards included; if needed,
make the sheet larger.
```

## Prompt 4: Frenesí, Sangrado, Ira y Bloqueo

```text
Sheet of small looping status effects for a warrior hero in a 2D side-view dark-fantasy
game, high-definition painted illustration with crisp, hard-edged shapes (no soft glow, no
haze, no blur), designed to be redrawn as small pixel art. Only the effects, no character:
leave an empty human-sized space where the hero would stand.
Row 1, FRENZY AURA (80x80), four frames: tall jagged blood-red flames (#6e2727, #ae2334,
   #e83b3b, tips #f68181) rising around an empty human-sized space, pulsing: small, bigger,
   biggest, bigger.
Row 2, BLEED DRIP (12x16), four frames: a single drop of dark blood (#6e2727, #ae2334)
   forming, falling, hitting the ground, a tiny splash.
Row 3, RAGE EMBERS, three levels side by side (80x80 each, one frame each): a few small
   embers rising around an empty human-sized space (#9e4539, #fb6b1d); more embers, brighter;
   many bright embers and sparks (#fb6b1d, #f79617, #f9c22b).
Row 4, BLOCK SPARK (24x24), four frames: a bright orange spark burst against an invisible
   surface on its left: flash, burst, spreading sparks, two dying sparks.
Plain flat neutral mid-grey background, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames and
between the rows. No two frames may touch or overlap anywhere; if needed, make the sheet
larger.
```

## Notas para pasar a pixel art

* Las animaciones en bucle (barreras, Frenesí, Ira) tienen que cerrar: el último frame enlaza con el primero.
* La cúpula de barrera se ajusta a la caja de cada jefe ($128 \times 128$, suelo en la fila $122$): sin tapar la cara del jefe con brillos opacos.
* Los $3$ niveles de Ira son una sola imagen cada uno en la referencia: el bucle de $4$ frames se hace moviendo las ascuas hacia arriba.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/vfx/img/vfx_m3/` (créala si no existe) con estos nombres:
   * Golpe Aplastante: `vfx_m3_golpe_aplastante.png`.
   * Barreras: `vfx_m3_barreras.png`.
   * Rotura de barrera: `vfx_m3_rotura.png`.
   * Frenesí, Sangrado, Ira y Bloqueo: `vfx_m3_estados.png`.
   * Si hay variantes para elegir, añade un sufijo: `vfx_m3_barreras_a.png`, `vfx_m3_barreras_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los VFX del M3 lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art y te enseño las animaciones para aprobar.
