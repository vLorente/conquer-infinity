# Referencia — El Señor de la Carroña

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Señor de la Carroña (Jefe de Área de la zona $50$, Bioma I, `docs/art/m3_jefes_y_defensa.md` §2). A partir de ellas se hace el sprite de $128 \times 128$ en `assets/bosses/senor_de_la_carrona.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma I (el que trae por defecto).

## Decisiones de diseño ya tomadas

* **Concepto:** el gigante necrófago que reina sobre los cadáveres del campo de batalla. Es el primer jefe que ve el jugador: tiene que imponer.
* **Silueta:** gigante erguido pero encorvado, con hombros enormes y brazos largos. Lleva una **corona de costillas y cráneos** y arrastra un **garrote hecho de un fémur gigantesco**. La corona y el fémur son sus rasgos de lectura. No se parece al Necrófago, que va a cuatro patas, ni a la Abominación, que es una masa de cuerpos cosidos.
* **Cuerpo:** piel cenicienta y tirante pegada a los huesos, vientre hinchado, garras largas. Lleva jirones de tela y un cinturón con huesos colgando. Los ojos brillan como brasas.
* **Ataque (golpe pesado):** alza el fémur por encima de la cabeza con las dos manos, se queda un instante arriba (telegrafiado) y lo descarga contra el suelo delante de él.
* **`channel` (barrera de canalización):** abre los brazos, echa la cabeza atrás y aspira con la boca abierta. Absorbe las almas de los cadáveres del campo. La corona y los ojos brillan más. Las almas y la barrera son un efecto aparte (VFX), no van en el sprite.
* **Muerte:** se tambalea, cae de rodillas apoyado en el fémur, se desploma de bruces y la corona rueda por el suelo. Queda un montón de piel y huesos.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Tamaño:** lienzo de $128 \times 128$, con los pies en la fila $122$. Mide unos $100$ px de los pies a lo alto de la corona, el doble que el Guerrero ($\sim 48$ px).
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Piel | `#45293f` / `#625565` / `#7f708a` / `#9babb2` |
  | Huesos (corona, fémur, cinturón) | `#966c6c` / `#ab947a` / `#c7dcd0` |
  | Jirones y cuero | `#4c3e24` / `#694f62` |
  | Sangre seca y boca | `#6e2727` / `#ae2334` |
  | Ojos y brasas | `#fb6b1d` / `#f79617` / `#f9c22b` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of the Carrion Lord:
a giant ghoul king who rules over the corpses of an old battlefield, shown in strict side
profile, full body, facing LEFT.
Body: a towering, stooped giant with huge shoulders, long arms and long clawed fingers;
tight ash-grey skin stretched over the bones, a swollen belly, ribs showing on the sides.
Rags of old cloth and a belt hung with bones around the waist.
Head: a gaunt ghoul face with a wide jaw, eyes glowing like embers (#f79617), wearing a
tall crown made of ribs and small skulls.
Weapon: a club made from a single gigantic thigh bone (femur), held in the near hand, its
heavy end resting on the ground in front of him.
Pose: standing, hunched forward, the femur club dragged at his side, menacing.
Lighting: single key light from the upper left, rim of light along the crown, the
shoulders and the club, core shadows to the lower right. Mood: dark fantasy, an ember-lit
battlefield at dusk.
Composition: the whole figure, the crown and the whole club inside the frame with margin,
nothing cropped, clean readable silhouette, plain flat neutral mid-grey background, no
ground texture, no corpses, no scenery, no cast shadow, no text, no watermark. Aspect
ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el jefe sea el mismo.

```text
Character sheet, same Carrion Lord as the attached image, identical design, colours,
scale and lighting (light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no
text. Eight poses in a single row, evenly spaced with wide gaps, the same scale, all
standing on one shared ground line. This is a slow, heavy, clearly telegraphed blow:
1) attack start: gripping the femur club with both hands, beginning to lift it;
2) attack wind-up: the club raised high above the crown, body leaning back, chest open;
3) attack hold: the club at the very top, the whole body stretched upward, eyes blazing
   (the telegraph, held for a moment);
4) attack slam: the club smashed down into the ground in front of him, body bent forward,
   knees bent;
5) attack impact: the club still on the ground, shoulders down, cracks under the club;
6) attack recovery: lifting the club back up, straightening;
7) back in the base pose, the club dragged at his side;
8) hit flinch: knocked back, head thrown back, crown tilted, a free hand raised.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including the club and the crown; if a pose
is tall or long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `channel`

```text
Character sheet, same Carrion Lord as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Four poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line. A looping channelling animation: he
draws the souls of the dead into himself (the souls themselves are NOT drawn, no magic
effects outside the body).
1) arms spread wide, the club hanging from one hand, head thrown back, mouth wide open;
2) the chest swelling as he inhales, arms rising a little, crown and eyes glowing brighter;
3) at the peak of the breath, chest at its widest, arms highest, eyes blazing;
4) exhaling, chest sinking, arms lowering back toward pose 1.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including the arms, the club and the crown.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same Carrion Lord as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Seven poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: reeling back, arms flung out, the club slipping from his hand;
2) staggering, leaning on the femur club planted in the ground;
3) dropping to his knees, still holding the club, head bowed;
4) falling forward, the crown sliding off his head;
5) face down on the ground, the crown rolling away in front of him;
6) the body sagging, collapsing into a heap of skin and bones, the eyes dimming;
7) final rest: a still heap of bones and rags, the club beside it, the crown lying apart.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including the club and the crown; if a pose
is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (el garrote o la corona), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $128 \times 128$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* En la pose 3 del ataque el garrote sube mucho: hay que dejar margen arriba. Si no cabe, el garrote puede salir un poco del cuadro en ese frame.
* Las animaciones son `idle` (6, respira y el garrote se balancea), `attack` (8: las poses 1–7 y la vuelta a la base), `hit` (2: la pose 8 y la base), `channel` (4, en bucle) y `death` (8: las 7 poses y la última sostenida).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/bosses/img/senor_de_la_carrona/` (créala si no existe) con estos nombres:
   * Pose base: `senor_de_la_carrona_base.png`.
   * Hoja de `attack` + `hit`: `senor_de_la_carrona_poses_attack.png`.
   * Hoja de `channel`: `senor_de_la_carrona_poses_channel.png`.
   * Hoja de `death`: `senor_de_la_carrona_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `senor_de_la_carrona_base_a.png`, `senor_de_la_carrona_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del Señor de la Carroña lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
