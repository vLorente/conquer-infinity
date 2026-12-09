# Referencia — El Rey Ahogado

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Rey Ahogado (Jefe de Área de la zona $200$, Bioma II, `docs/art/m3_jefes_y_defensa.md` §2). A partir de ellas se hace el sprite de $128 \times 128$ en `assets/bosses/rey_ahogado.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma II.

## Decisiones de diseño ya tomadas

* **Concepto:** el rey del reino que se tragó la gran crecida. Se ahogó en su trono y ahora gobierna el Bosque Ahogado y su marea. Es el último jefe del *vertical slice*.
* **Silueta:** **alta, vertical y regia**. Lleva una **corona de coral y raíces** que se ramifica hacia arriba y un **tridente oxidado** más alto que él. La corona y el tridente son sus rasgos de lectura. Lo distinguen del Ahogado, que es bajo y encorvado, y del Barquero, que va encapuchado.
* **Cuerpo:** cadáver alto e hinchado de piel verdosa y pálida, con restos de una armadura real dorada ya ennegrecida. Lleva un **manto largo de algas** y tela podrida que arrastra por el suelo, con raíces y conchas enredadas. Le gotea agua negra. Los ojos brillan en turquesa.
* **Ataque (golpe pesado):** alza el tridente con las dos manos por encima de la cabeza, se queda un instante arriba (telegrafiado) y lo clava en el suelo delante de él.
* **`channel` (canalización de la marea):** levanta el tridente en alto con una mano y abre la otra. El manto se hincha como si lo empujara una corriente. La corona y los ojos brillan más. La marea y la barrera son un efecto aparte (VFX), no van en el sprite.
* **Muerte:** cae de rodillas apoyado en el tridente, la corona se le cae y el cuerpo se deshace en algas, raíces y agua. Queda el tridente clavado en pie y la corona en el suelo.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Tamaño:** lienzo de $128 \times 128$, con los pies en la fila $122$. Mide unos $104$ px de los pies a lo alto de la corona. El tridente llega a unos $116$ px.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Piel | `#374e4a` / `#547e64` / `#92a984` |
  | Manto de algas | `#313638` / `#374e4a` / `#676633` |
  | Armadura ennegrecida | `#4c3e24` / `#676633` / `#a2a947` |
  | Coral de la corona | `#753c54` / `#cf657f` / `#ed8099` |
  | Raíces | `#45293f` / `#694f62` |
  | Tridente oxidado | `#9e4539` / `#cd683d` / `#7f708a` |
  | Ojos y brillo | `#0eaf9b` / `#30e1b9` / `#8ff8e2` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of the Drowned King:
the undead king of a realm swallowed by a great flood, who drowned on his throne and now
rules the drowned forest and its tide, shown in strict side profile, full body, facing
LEFT.
Body: a tall, regal, bloated corpse with pale greenish skin, wearing the remains of a
royal golden armour now blackened and tarnished, and a long heavy mantle of seaweed and
rotten cloth dragging on the ground, tangled with roots and shells. Black water drips
from him.
Head: a gaunt, swollen face with a long wet beard of algae; eyes glowing turquoise
(#30e1b9); a tall crown of branching pink coral and twisted roots rising upward.
Weapon: a rusted trident taller than him, held upright in the near hand, its butt on the
ground in front of him.
Pose: standing upright and proud, chin up, the trident planted forward.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
crown, the shoulders and the trident, core shadows to the lower right. Mood: dark
fantasy, a drowned forest at night.
Composition: the whole figure, the whole crown and the whole trident inside the frame with
margin, nothing cropped, clean readable silhouette, plain flat neutral mid-grey
background, no water, no throne, no ground texture, no scenery, no cast shadow, no text,
no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el jefe sea el mismo.

```text
Character sheet, same Drowned King as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Eight poses in a single row, evenly spaced with wide gaps, the same scale, all
standing on one shared ground line. This is a slow, heavy, clearly telegraphed blow:
1) attack start: gripping the trident with both hands, lifting it off the ground;
2) attack wind-up: the trident raised high above the crown, points forward, body leaning
   back;
3) attack hold: the trident at its highest, the whole body stretched upward, eyes
   blazing (the telegraph, held for a moment);
4) attack strike: driving the trident down and forward into the ground in front of him,
   body bent over it;
5) attack impact: the trident buried in the ground, leaning his weight on it;
6) attack recovery: pulling the trident out, straightening up;
7) back in the base pose;
8) hit flinch: knocked back, head thrown back, the crown tilted, the mantle swinging.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including tridents, crowns and mantles; if a
pose is tall or long, make the whole row wider instead of squeezing or overlapping.
```

## Prompt de la hoja de poses: `channel`

```text
Character sheet, same Drowned King as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Four poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line. A looping channelling animation: he
calls the tide (no water or magic effects outside the body).
1) the trident raised high in one hand, the other hand open and stretched forward;
2) the mantle billowing back as if pushed by a current, the crown and eyes glowing
   brighter;
3) the mantle at its widest, the trident at its highest, the eyes blazing;
4) the mantle settling, the arms lowering back toward pose 1.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including tridents and mantles.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same Drowned King as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Seven poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: reeling back, arms flung out, the trident still in one hand;
2) staggering, leaning on the trident planted in the ground;
3) dropping to his knees, holding the trident, head bowed;
4) the crown slipping off and falling to the ground in front of him;
5) the body collapsing, coming apart into seaweed, roots and water;
6) a low heap of seaweed and roots at the foot of the trident, the crown on the ground;
7) final rest: the trident standing alone in the ground above the heap, all glow gone,
   the crown lying in front.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including tridents and crowns; make the
whole row as wide as needed.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (el tridente o el manto), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $128 \times 128$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* El tridente es fino: el asta se conserva como una línea de $1$–$2$ px y las tres puntas tienen que leerse separadas.
* En la pose 3 del ataque el tridente sube mucho: hay que dejar margen arriba. Si no cabe, las puntas pueden salir un poco del cuadro en ese frame.
* Las animaciones son `idle` (6, respira y el manto ondea), `attack` (8: las poses 1–7 y la vuelta a la base), `hit` (2: la pose 8 y la base), `channel` (4, en bucle) y `death` (8: las 7 poses y la última sostenida).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/bosses/img/rey_ahogado/` (créala si no existe) con estos nombres:
   * Pose base: `rey_ahogado_base.png`.
   * Hoja de `attack` + `hit`: `rey_ahogado_poses_attack.png`.
   * Hoja de `channel`: `rey_ahogado_poses_channel.png`.
   * Hoja de `death`: `rey_ahogado_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `rey_ahogado_base_a.png`, `rey_ahogado_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del Rey Ahogado lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
