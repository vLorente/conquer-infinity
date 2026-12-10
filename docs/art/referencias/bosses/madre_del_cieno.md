# Referencia — La Madre del Cieno

> **Uso:** prompts para generar con Gemini las imágenes de referencia de la Madre del Cieno (Jefa de Área de la zona $150$, Bioma II, `docs/art/m3_jefes_y_defensa.md` §2). A partir de ellas se hace el sprite de $128 \times 128$ en `assets/bosses/madre_del_cieno.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma II.

## Decisiones de diseño ya tomadas

* **Concepto:** la madre de todo lo que nace en el agua del Bosque Ahogado. Es un anfibio colosal, mitad sapo y mitad salamandra, que lleva la puesta encima.
* **Silueta:** **ancha, baja y achaparrada**, como una colina viva. Tiene una **boca gigantesca** que ocupa todo el frente de la cabeza, unas patas delanteras gruesas y una cola corta de salamandra. Sobre el lomo lleva un **manto de huevos y brotes turquesa luminosos**. La boca y el lomo brillante son sus rasgos de lectura. No se parece al Acechador del Cieno, que es largo y de mandíbulas finas.
* **Piel:** verde oscura, húmeda y verrugosa, con manchas de cieno y algas colgando. El vientre es pálido. Los ojos son pequeños y saltones, de color turquesa.
* **Ataque (golpe pesado):** se alza sobre las patas traseras con la boca abierta, se queda un instante arriba (telegrafiado) y se deja caer con todo el cuerpo delante de ella. El cieno salpica.
* **`channel` (barrera de cristales de curación):** se agacha y se aplasta contra el suelo. La garganta palpita y los brotes del lomo brillan cada vez más. Los cristales de curación y la barrera son un efecto aparte (VFX), no van en el sprite.
* **Muerte:** se desinfla, los brotes se apagan y se marchitan, y se hunde en el cieno hasta quedar como un montículo con algún brote apagado.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Tamaño:** lienzo de $128 \times 128$, con las patas en la fila $122$. Mide unos $116$ px de largo y unos $76$ px de alto en la pose base. Al alzarse en el ataque llega a unos $110$ px.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Piel | `#313638` / `#374e4a` / `#547e64` |
  | Vientre | `#92a984` / `#b2ba90` |
  | Cieno y algas | `#4c3e24` / `#676633` |
  | Boca | `#45293f` / `#753c54` / `#a24b6f` |
  | Huevos, brotes y ojos | `#0eaf9b` / `#30e1b9` / `#8ff8e2` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of the Mire Mother:
a colossal amphibian, half toad and half salamander, the mother of everything born in the
drowned forest's water, shown in strict side profile, full body, facing LEFT.
Body: huge, wide, low and squat like a living hill, with thick front legs, strong bent
hind legs and a short salamander tail. Dark green, wet, warty skin with patches of mud and
hanging algae; a pale belly.
Head: a broad flat head with a gigantic mouth across its whole front, lips closed in a
wide grim line; small bulging turquoise eyes.
Back: a mantle of clustered eggs and small crystal-like sprouts growing from the back,
glowing turquoise (#30e1b9).
Pose: crouched, heavy, the head low and facing forward.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
back and the head, core shadows to the lower right; the eggs and sprouts glow faintly on
the skin around them. Mood: dark fantasy, a drowned forest at night.
Composition: the whole creature, including the tail and the sprouts on its back, inside
the frame with margin, nothing cropped, clean readable silhouette, plain flat neutral
mid-grey background, no water, no ground texture, no scenery, no cast shadow, no text, no
watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que la jefa sea la misma.

```text
Character sheet, same Mire Mother as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Eight poses in a single row, evenly spaced with wide gaps, the same scale, all
on one shared ground line. This is a slow, heavy, clearly telegraphed body slam:
1) attack start: crouching lower, the hind legs bunching up;
2) attack wind-up: rearing up on the hind legs, front legs lifted, belly shown, the mouth
   opening wide;
3) attack hold: at the top, standing tall on the hind legs, the huge mouth fully open, the
   sprouts glowing brighter (the telegraph, held for a moment);
4) attack slam: crashing down forward with the whole body, the front legs and the chin
   hitting the ground ahead of her, a low splash of mud at the front;
5) attack impact: flattened on the ground, spread wide, the mouth closing;
6) attack recovery: pushing herself back up onto her legs;
7) back in the base pose;
8) hit flinch: recoiling, the head pulled back, eyes shut, the mouth twisted.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including tails and mud splashes; make the
whole row as wide as needed instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `channel`

```text
Character sheet, same Mire Mother as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Four poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line. A looping healing animation (no magic
effects or crystals outside the body):
1) pressed flat against the ground, eyes half closed, the throat pouch small;
2) the throat pouch swelling, the back rising, the sprouts glowing brighter;
3) the throat pouch at its biggest, the body slightly lifted, the sprouts at their
   brightest;
4) the throat pouch deflating, the body sinking back toward pose 1.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same Mire Mother as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Seven poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: rearing back with the mouth open in a roar, the legs splayed;
2) slumping down, the front legs giving way, the head dropping;
3) collapsing flat, the body starting to deflate, the sprouts flickering;
4) deflating further, the skin sagging and wrinkling, the sprouts wilting;
5) sinking into a spreading pool of mud, half buried;
6) a low mound of mud and wrinkled skin, a few dead grey sprouts sticking out;
7) final rest: a still mound, all glow gone.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including the mud; make the whole row as
wide as needed.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (la cola o el barro), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $128 \times 128$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* El resplandor de los brotes no es parte de la figura: si sale un halo, se recorta (opción `cut_halo`, como con el Druida Podrido).
* Es muy ancha: la cola puede tocar el borde derecho, pero se deja margen a la izquierda para la caída del ataque. El salpicón de barro de la pose 4 va pegado a la figura o se quita.
* Las animaciones son `idle` (6, la garganta y el lomo respiran), `attack` (8: las poses 1–7 y la vuelta a la base), `hit` (2: la pose 8 y la base), `channel` (4, en bucle) y `death` (8: las 7 poses y la última sostenida).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/bosses/img/madre_del_cieno/` (créala si no existe) con estos nombres:
   * Pose base: `madre_del_cieno_base.png`.
   * Hoja de `attack` + `hit`: `madre_del_cieno_poses_attack.png`.
   * Hoja de `channel`: `madre_del_cieno_poses_channel.png`.
   * Hoja de `death`: `madre_del_cieno_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `madre_del_cieno_base_a.png`, `madre_del_cieno_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de la Madre del Cieno lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
