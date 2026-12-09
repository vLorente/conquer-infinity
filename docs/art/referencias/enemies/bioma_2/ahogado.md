# Referencia — Ahogado

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Ahogado (enemigo básico del Bioma II, `docs/art/m3_jefes_y_defensa.md` §1.2). A partir de ellas se hace el sprite de $64 \times 64$ en `assets/enemies/bioma_2/ahogado.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** cadáver hinchado de alguien que se ahogó en la crecida. Silueta humanoide **encorvada y ancha**, con los brazos largos colgando por delante.
* **Cuerpo:** piel gris azulada, hinchada y brillante de humedad, con manchas verdosas. Ropa de aldeano hecha jirones, pegada al cuerpo, con algas enredadas. **Sin hongos**, para que no se confunda con el Portador de Esporas.
* **Agua negra:** le gotea de la boca, de los dedos y de la ropa. Es su rasgo de lectura a $64$ px.
* **Ojos:** blancos lechosos, sin pupila, con un brillo turquesa tenue.
* **Ataque:** se echa atrás, se abalanza con un zarpazo y escupe un chorro corto de agua negra hacia delante.
* **Muerte:** se desploma y se deshace en un charco de agua negra.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Piel | `#547e64` / `#92a984` / `#b2ba90` |
  | Sombra de la piel | `#374e4a` |
  | Ropa y algas | `#313638` / `#4c3e24` / `#676633` |
  | Agua negra | `#2e222f` / `#323353` |
  | Ojos | `#8ff8e2` / `#30e1b9` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a drowned undead
villager, shown in strict side profile, full body, facing LEFT.
Body: a bloated, swollen corpse, hunched forward with rounded heavy shoulders, long arms
hanging in front of the body almost to the knees, fingers swollen and webbed with slime.
Grey-blue skin, wet and glossy, with greenish blotches. Torn peasant clothes stuck to the
body, tangled with strands of dark green waterweed. Milky white eyes without pupils with a
faint turquoise glow. Black water dripping from the open mouth, the fingertips and the
hem of the clothes. Bare feet planted apart, knees bent.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
top edges, core shadows to the lower right, a faint turquoise glow from below. Mood: dark
fantasy, a drowned forest at night.
Composition: the whole figure inside the frame with margin, nothing cropped, clean
readable silhouette, plain flat neutral mid-grey background, no ground texture, no
scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el Ahogado sea el mismo.

```text
Character sheet, same drowned villager as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Six poses in a single row, evenly spaced with wide gaps, the same scale, feet on
one shared ground line:
1) attack anticipation: leaning back, chest puffed out, one arm raised behind the head,
   cheeks swollen;
2) attack lunge: lurching forward, the raised arm swinging down in a wide claw swipe;
3) attack spit: bent forward at the waist, mouth wide open, a short thick jet of black
   water gushing forward from the mouth (the jet no longer than the arm);
4) attack follow-through: arms hanging low in front, black water dripping from the chin;
5) attack recovery: back in the hunched base pose;
6) hit flinch: knocked back, head thrown back, arms flung out, water splashing off the
   body.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including arms, fingers and water jets;
if a pose is long, make the whole row wider instead of squeezing or overlapping the
figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same drowned villager as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Five poses in a single row, evenly spaced with wide
gaps, the same scale:
1) struck: doubled over, black water bursting from the mouth;
2) knees buckling, sinking down, arms limp;
3) collapsed on its knees and hands, body sagging and melting, water pouring out;
4) slumped flat on the ground, half dissolved into a spreading black puddle;
5) final rest: only a wide black puddle with torn clothes and waterweed in it, the eye
   glow gone.
All poses rest on one shared ground line.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures or puddles may touch or overlap anywhere; if a pose is long, make the
whole row wider instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (un brazo, un chorro de agua), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* La figura mide unos $42$ px de alto (encorvada, más baja que el Guerrero pero más ancha), con los pies en la fila 59. Se deja margen a la izquierda para el chorro de agua.
* Las gotas de agua negra se conservan como $1$–$2$ px sueltos bajo la boca y los dedos; si la reducción las borra, se repone una gota por mano.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/ahogado/` (créala si no existe) con estos nombres:
   * Pose base: `ahogado_base.png`.
   * Hoja de `attack` + `hit`: `ahogado_poses_attack.png`.
   * Hoja de `death`: `ahogado_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `ahogado_base_a.png`, `ahogado_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del ahogado lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
