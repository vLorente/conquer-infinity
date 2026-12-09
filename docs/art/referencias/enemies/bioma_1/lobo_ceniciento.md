# Referencia — Lobo Ceniciento

> **Uso:** prompt para generar con Gemini la imagen de referencia del Lobo Ceniciento (enemigo básico del Bioma I, `docs/art/m2_combate_de_oleadas.md` §3.2). La imagen se refina y, a partir de ella, se dibuja el sprite de $64 \times 64$ en `assets/enemies/bioma_1/lobo_ceniciento.aseprite`. El prompt va en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** lobo famélico con el pelaje quemado. Silueta horizontal y alargada.
* **Pose base (`idle`):** acechando, con el lomo alto, la cabeza baja a la altura de los hombros y gruñendo con los colmillos a la vista.
* **Ataque:** embestida hacia delante con mordisco.
* **Pelaje:** gris ceniza con calvas quemadas rojizas y puntas de brasa en el lomo y la cola. Costillas marcadas. Ojo amarillo.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son ceniza `#625565` / `#7f708a` / `#9babb2`, quemado `#6e2727`, brasa `#fb6b1d`, ojo `#f9c22b` y contorno `#2e222f`.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a starved wolf
whose fur has been scorched by fire, shown in strict side profile, full body, facing LEFT.
Stalking pose: back and shoulders high, head lowered to shoulder height, ears pinned back,
lips pulled back in a snarl showing long fangs, one yellow eye glaring forward. Gaunt body
with the ribs visible under the skin, tucked belly, thin legs, all four paws planted on the
ground, bushy tail hanging low.
Fur: ash grey with violet undertones (#625565, #7f708a, #9babb2), patches of burnt,
reddish-brown singed skin (#6e2727), and glowing ember-orange tips (#fb6b1d) smouldering
along the spine and at the tip of the tail, with a few tiny sparks.
Lighting: single warm light from the upper left, soft shadow on the lower right of the body,
clear rim of light along the back. Mood: dark fantasy, a battlefield at dusk.
Composition: the whole animal inside the frame with margin, nothing cropped, clean readable
silhouette, plain flat neutral mid-grey background, no ground texture, no scenery,
no text, no watermark. Aspect ratio 1:1.
```

## Prompt opcional (hoja de poses para animar)

Sirve para las animaciones `attack` (5 fotogramas), `hit` (2) y `death` (5). Se genera cuando la pose base esté aprobada, a ser posible usando la imagen aprobada como referencia para que el lobo sea el mismo.

```text
Character sheet, same scorched ash-grey starved wolf as the reference image, high-definition
realistic drawing, strict side profile facing LEFT, identical design, colours and lighting
(light from the upper left), plain flat neutral mid-grey background, no text.
Six poses in a single row, evenly spaced, the same scale, all paws on one shared ground line:
1) anticipation: crouched low on the haunches, weight back, head down, about to spring;
2) lunge: body fully stretched forward and off the ground, front legs reaching forward,
   hind legs trailing, jaws wide open;
3) bite: jaws snapping shut at full reach, head thrust forward;
4) hit reaction: head and shoulders thrown back, eyes squeezed, recoiling from a blow;
5) collapse: legs buckling, falling onto its side;
6) dead: lying on its side on the ground, legs limp, embers fading.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la segunda hoja de poses (intermedios)

La primera hoja (`lobo_ceniciento_poses.jpeg`) no tiene un mordisco que se distinga del idle, ni un segundo frame en el aire, ni la caída a medias, ni un retroceso corto para `hit`. Esta hoja añade esas poses. Se pega en la misma sesión de Gemini y se adjunta la primera hoja como referencia.

```text
Second character sheet of the same scorched ash-grey starved wolf as the attached sheet,
identical design, scale, colours and lighting (light from the upper left), high-definition
realistic drawing, strict side profile facing LEFT, plain flat neutral mid-grey background,
no shadows on the ground, no text. Six poses in a single row, evenly spaced, the same scale
as the attached sheet, all grounded paws on one shared ground line:
1) mid-leap: airborne at the top of the jump, body level and stretched, front legs folded
   under the chest, hind legs pushing back, head forward, mouth opening;
2) bite contact: just landed, front legs braced and splayed wide, neck fully extended forward
   and slightly up, jaws WIDE open at full gape with all fangs visible, about to snap;
3) bite follow-through: jaws clamped shut, head jerked down and to the side as if tearing,
   paws in the same place as pose 2;
4) small hit flinch: both hind paws planted where they stand, head and shoulders snapped back
   and up only a little, ears flat, eyes squeezed, mouth half open in a yelp;
5) knees buckling: still upright but the front legs folding at the wrists and the hind legs
   sagging, head dropping, body halfway down to the ground;
6) falling: the body tipping onto its side, legs giving way, a moment before lying flat;
   the embers along the back already fading to dull red.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

Guárdala como `docs/art/referencias/enemies/bioma_1/img/lobo_ceniciento/lobo_ceniciento_poses_b.png` (o `.jpeg`).

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (una cola, un arma, una pata), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py`, que recorta la figura, la reduce a $64 \times 64$ y ajusta cada píxel al color más cercano de Resurrect 64. Después solo se hacen retoques puntuales, como las brasas. Esta versión fue la preferida frente a la cabeza y el cuerpo redibujados a mano.
* Las proporciones tienen que encajar en el lienzo. El lobo ocupa unos $54 \times 30$ px, tiene las patas apoyadas en la fila 59 y deja margen a la izquierda para la embestida.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini la versión refinada en **PNG** (si sale en JPG o WebP, conviértela a PNG). Mantén la resolución original: no la reduzcas ni la pixelices.
2. **Guárdala** en la carpeta `docs/art/referencias/enemies/bioma_1/img/lobo_ceniciento/` (créala si no existe) con estos nombres:
   * Pose base: `lobo_ceniciento_base.png`.
   * Hoja de poses (opcional): `lobo_ceniciento_poses.png`.
   * Si hay más de una variante para elegir, añade un sufijo: `lobo_ceniciento_base_a.png`, `lobo_ceniciento_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Los `.png` ya van por Git LFS (`.gitattributes`). Godot no importa esa carpeta, porque `docs/art/referencias/` tiene un `.gdignore`.
4. **Avísame** en Claude Code con "referencia del lobo lista", con la ruta o arrastrando la imagen al chat. Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí, yo leo la imagen, la cargo como capa de referencia en `assets/enemies/bioma_1/lobo_ceniciento.aseprite`, te enseño la silueta y el idle para aprobar, y la imagen entra en el commit del bloque c).
