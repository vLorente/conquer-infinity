# Referencia — Iconos del M4 (equipo y Cofre de Área)

> **Uso:** prompts para generar con Gemini las imágenes de referencia de los iconos del M4 (`docs/art/m4_loot.md` §1, §2 y §4). Con ellas se dibujan los iconos de $32 \times 32$ en `assets/icons/`. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Estilo:** el de los iconos del M2 (`iconos_m2.md`): **un objeto** grande y centrado, pocas formas, silueta clara, luz desde arriba a la izquierda.
* **Fondo transparente** en el sprite final. En la referencia, fondo gris neutro liso para poder recortarlo.
* **La rareza no se dibuja en el icono:** la marca el marco de la interfaz (`ui_m4.md`). Los iconos no llevan brillos de color ni auras.
* **Dos tramos de iLvl con formas distintas**, no solo otro material:
  * **Tramo 1** (iLvl $1$–$100$, Bioma I) es equipo de soldado: hierro oscuro gastado, cuero y madera.
  * **Tramo 2** (iLvl $101$–$200$, Bioma II) es otro diseño de la misma pieza, más elaborado: acero claro con ribetes de bronce. Solo el amuleto y el anillo llevan una piedra turquesa, que es el único guiño a *El Bosque Ahogado*.

| Base | Tramo 1 (iLvl 1–100) | Tramo 2 (iLvl 101–200) |
| :--- | :--- | :--- |
| Espada de Guerrero | Espada de armas recta, guarda en cruz simple, puño de cuero | Espada bastarda más larga con acanaladura, guarda curvada hacia abajo y pomo de bronce |
| Escudo de Cometa | Escudo de cometa de madera con borde de hierro y pintura carmesí desvaída | Escudo de cometa alto de acero con bandas de bronce en cruz y umbo en relieve |
| Yelmo de Hierro | Yelmo cónico con nasal | Yelmo cerrado (*great helm*) con rendija para los ojos y cresta de bronce |
| Coraza de Hierro | Peto de hierro liso con correas de cuero | Coraza articulada con hombreras y ribete de bronce |
| Guanteletes de Hierro | Guantes de cuero con placas de hierro en el dorso | Guanteletes de placas articuladas con dedos y puños acampanados |
| Grebas de Hierro | Botas de cuero con espinilleras de hierro | Escarpes de placas con rodilleras |
| Amuleto de Hueso | Colgante de hueso tallado con un cordón | Amuleto de hueso engastado en bronce con una piedra turquesa |
| Anillo de Hierro | Aro de hierro grueso y liso | Anillo de sello de bronce con una piedra turquesa |

* **Cofre de Área:** cofre de madera reforzado con hierro y una calavera coronada en la cerradura, la misma del botón *Desafiar Jefe*. Hay dos estados, **cerrado** y **abierto**. Abierto, sale de dentro una luz dorada y se ven monedas.
* **Únicos:** se piden aparte cuando el #21 confirme la lista en `docs/gdd/05_loot_y_equipamiento.md` §5. Este documento recibirá entonces un Prompt 4.
* **Paleta del sprite:** Resurrect 64.
  * Hierro `#3e3546` / `#625565` / `#7f708a`.
  * Acero `#9babb2` / `#c7dcd0`.
  * Bronce `#9e4539` / `#cd683d` / `#e6904e`.
  * Cuero `#45293f` / `#694f62`.
  * Madera `#4c3e24` / `#9e4539`.
  * Hueso `#ab947a` / `#c7dcd0`.
  * Carmesí `#6e2727` / `#ae2334`.
  * Turquesa `#0eaf9b` / `#30e1b9`.
  * Oro `#f79617` / `#f9c22b`.
  * Contorno `#2e222f`.

## Prompt 1: equipo del tramo 1 (8 iconos)

```text
Sheet of eight equipment icons for a dark-fantasy RPG inventory, the same style as the
attached icon sheet, high-definition painted illustration, each a single bold object
centred in its own square cell, designed to stay readable when shrunk to 32x32 pixels: few
big shapes, chunky proportions, strong clear silhouette, no fine detail. Plain soldier's
gear, battle-worn: dark worn iron, brown leather, old wood. No glow, no magic, no aura.
Layout: a grid of 4 columns and 2 rows, all icons the same size.
1) SWORD: a straight arming sword, point up, simple cross guard, leather-wrapped grip.
2) KITE SHIELD: a wooden kite shield with an iron rim and faded crimson paint.
3) HELMET: a conical iron helmet with a nose guard.
4) CHEST: a plain iron breastplate with leather straps.
5) GLOVES: leather gloves with iron plates on the back of the hand.
6) BOOTS: leather boots with iron shin guards.
7) AMULET: a carved bone pendant hanging from a cord.
8) RING: a thick plain iron ring seen at an angle.
Lighting: single light from the upper left, highlight on the upper-left edges, shadow on the
lower right. Plain flat neutral mid-grey background, no frames, no borders, no text, no
watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons; they
may not touch or overlap anywhere.
```

Se adjunta la hoja de Nodos Menores del M2 (`docs/art/referencias/icons/img/iconos_m2/iconos_m2_nodos.jpeg`) para que el estilo sea el mismo.

## Prompt 2: equipo del tramo 2 (8 iconos)

```text
Sheet of eight equipment icons for a dark-fantasy RPG inventory, the same style as the
attached icon sheet, high-definition painted illustration, each a single bold object
centred in its own square cell, designed to stay readable when shrunk to 32x32 pixels: few
big shapes, chunky proportions, strong clear silhouette, no fine detail. Veteran
knight's gear, a different and more elaborate design than plain soldier's gear: bright
steel with bronze trim. No glow, no magic, no aura.
Layout: a grid of 4 columns and 2 rows, all icons the same size.
1) SWORD: a longer bastard sword, point up, with a fuller down the blade, a guard curving
   down at both ends and a bronze pommel.
2) KITE SHIELD: a tall steel-faced kite shield with bronze bands in a cross and a raised
   central boss.
3) HELMET: a closed great helm with a narrow eye slit and a bronze crest ridge on top.
4) CHEST: an articulated plate cuirass with shoulder plates and bronze trim.
5) GLOVES: articulated steel plate gauntlets with separate fingers and flared cuffs.
6) BOOTS: steel plate sabatons with knee guards.
7) AMULET: a carved bone amulet set in a bronze mount with a small turquoise stone (#30e1b9).
8) RING: a bronze signet ring with a small turquoise stone (#30e1b9).
Lighting: single light from the upper left, highlight on the upper-left edges, shadow on the
lower right. Plain flat neutral mid-grey background, no frames, no borders, no text, no
watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons; they
may not touch or overlap anywhere.
```

Se adjunta la hoja del tramo 1 para que el estilo sea el mismo y para que el modelo cambie las formas, no solo el material.

## Prompt 3: Cofre de Área (cerrado y abierto)

```text
Two game icons for a dark-fantasy RPG, the same style as the attached icon sheet,
high-definition painted illustration, each centred in its own square cell, designed to stay
readable when shrunk to 32x32 pixels: few big shapes, chunky proportions, strong clear
silhouette, no fine detail. The same treasure chest in two states, seen from the front and
slightly above: dark wood planks with heavy iron bands and corner plates, and a lock plate
shaped like a small horned skull wearing a crown, in bone (#ab947a, #c7dcd0).
1) CLOSED: the lid shut.
2) OPEN: the lid thrown back, warm golden light (#f79617, #f9c22b) spilling out of the
   chest and a few gold coins visible at the rim.
Lighting: single light from the upper left. Plain flat neutral mid-grey background, no
frames, no borders, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between the two icons; they may
not touch or overlap anywhere, light included.
```

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/icons/img/iconos_m4/` (créala si no existe) con estos nombres:
   * Tramo 1: `iconos_m4_equipo_t1.png`.
   * Tramo 2: `iconos_m4_equipo_t2.png`.
   * Cofre: `iconos_m4_cofre.png`.
   * Si hay variantes para elegir, añade un sufijo: `iconos_m4_equipo_t1_a.png`, `iconos_m4_equipo_t1_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los iconos del M4 lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art y te enseño los iconos para aprobar. Las **siluetas de ranura vacía** (`ui_m4.md`) salen de los iconos del tramo 1, sin referencia propia.
