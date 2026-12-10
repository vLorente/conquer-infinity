# Referencia — Interfaz de inventario del M4 (marcos de rareza, ranuras vacías y *tooltip* de objeto)

> **Uso:** prompt para generar con Gemini la hoja de referencia de la interfaz de inventario del M4 (`docs/art/m4_loot.md` §3). Con ella se dibujan las piezas en `assets/ui/`, que luego se añaden al `Theme` de Godot. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Material:** el de la interfaz base del M2 (`ui_m2.md`): hierro forjado y cuero oscuro.
* **Marcos de rareza: fondo tintado.** Cada celda del inventario es un marco fino de hierro con un filo interior del color de la rareza y el **fondo tintado** con un tono oscuro de esa misma rareza. El icono del objeto ($32 \times 32$) va encima, sin color propio de rareza.

| Rareza | Filo | Fondo tintado |
| :--- | :--- | :--- |
| Común | Blanco hueso `#c7dcd0` | Gris hierro `#3e3546` |
| Mágico | Azul `#4d9be6` | Azul noche `#323353` |
| Raro | Amarillo `#f9c22b` | Ocre oscuro `#4c3e24` |
| Único | Naranja `#fb6b1d` | Óxido `#6e2727` |

* **Tamaños:**
  * Celda de $36 \times 36$, con $2$ px de marco alrededor del icono.
  * Las cuatro rarezas salen de **un solo marco dibujado**: el script cambia el filo y el fondo a cada color, así que las cuatro son idénticas en forma.
* **Siluetas de ranura vacía** (arma, mano secundaria, casco, pechera, guantes, botas, amuleto y anillo): **silueta grabada oscura**. Es la forma del icono del tramo 1 (`iconos_m4.md`) rellena de `#2e222f` sobre el fondo común, con $1$ px más claro (`#45293f`) en el borde inferior derecho, como si estuviera hundida. No llevan referencia: salen por script de los iconos del tramo 1.
* ***Tooltip* de objeto:** el *tooltip* del M2 con una **cabecera** de $10$ px de alto para el nombre. La cabecera va pintada del color de la rareza, en tono oscuro para que el texto claro se lea encima. El cuerpo es cuero liso (*9-slice*). Igual que los marcos, se dibuja una vez y el script hace las cuatro rarezas.
* **Paleta del sprite:** Resurrect 64. Hierro `#3e3546` / `#625565` / `#7f708a` / `#9babb2`, cuero `#2e222f` / `#45293f` / `#694f62`, más los colores de rareza de la tabla.

## Prompt 1: marco de celda y *tooltip* de objeto

```text
User interface kit for a dark-fantasy RPG inventory, the same style as the attached panels,
high-definition painted illustration with crisp, hard edges (no soft glow, no blur), seen
straight from the front, designed to be redrawn as small pixel art: thin borders, flat
centres, no fine detail, no text.
1) INVENTORY CELLS: four identical small square item slots in a row, each a thin frame of
   dark forged iron (#3e3546, #625565, #7f708a) with a one-pixel inner edge and a flat
   tinted background inside, one per rarity:
   COMMON: bone-white edge (#c7dcd0), dark iron-grey background (#3e3546);
   MAGIC: blue edge (#4d9be6), deep night-blue background (#323353);
   RARE: yellow edge (#f9c22b), dark ochre background (#4c3e24);
   UNIQUE: orange edge (#fb6b1d), dark rust background (#6e2727).
   The cells are empty: no item inside.
2) ITEM TOOLTIP: a wider rectangular tooltip panel of plain dark leather (#2e222f, #45293f)
   inside a thin iron border, with a separate header band across the top for the item name,
   the header painted dark orange (#9e4539) and split from the body by a thin iron line. The
   body is completely plain and empty.
Lighting from the upper left. Plain flat neutral mid-grey background, no text, no numbers,
no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring pieces; they
may not touch or overlap.
```

Se adjunta la hoja de paneles del M2 (`docs/art/referencias/ui/img/ui_m2/ui_m2_paneles.jpeg`) para que el hierro y el cuero sean los mismos.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini la versión refinada en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no la pixelices.
2. **Guárdala** en la carpeta `docs/art/referencias/ui/img/ui_m4/` (créala si no existe) como `ui_m4_inventario.png`. Si hay variantes para elegir, añade un sufijo: `ui_m4_inventario_a.png`, `ui_m4_inventario_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta de referencias (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de la UI del M4 lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño las piezas para aprobar y las añado al `Theme`.
