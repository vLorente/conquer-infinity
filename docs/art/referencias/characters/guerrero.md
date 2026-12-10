# Referencia — Guerrero

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Guerrero (primer personaje jugable, `docs/art/00_direccion_de_arte.md` §7). A partir de ellas se rehace el sprite de $80 \times 80$ (cuerpo de $\sim 48$ px) en `assets/characters/warrior.aseprite` (la versión actual es de $48 \times 48$ y se hizo sin referencia). Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** veterano de una legión caída que sigue marchando cuando todos los demás han caído. Sobrio y curtido: un superviviente, no un héroe reluciente.
* **Proporciones:** unas $6$ cabezas de alto, con anatomía realista. Hombros y escudo algo exagerados para dar peso a la silueta (cuadrada, ancha y pesada).
* **Cabeza:** casco de acero con nasal, barba castaño oscuro, una cicatriz y piel curtida de tono medio.
* **Cuerpo:** cota de malla, hombreras grandes y un **tabardo carmesí raído** con el color de clase.
* **Armas:** espada larga en la mano derecha (lado del espectador) y escudo redondo de madera con borde y umbo de acero en la izquierda, siempre visible.
* **Pose base (`idle`):** guardia alta, con la espada levantada hacia arriba y adelante y la mano por delante del escudo.
* **Vista:** perfil lateral, mirando a la **derecha** (hacia los enemigos). Luz desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son acero `#484a77` / `#7f708a` / `#9babb2` / `#c7dcd0`, carmesí `#6e2727` / `#ae2334` / `#e83b3b`, cuero y madera `#4c3e24` / `#9e4539`, piel `#9e4539` / `#cd683d` / `#e6904e`, barba `#45293f` / `#694f62` y contorno `#2e222f`. El naranja brasa (`#fb6b1d`) se reserva para la Ira.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of the hero: a
weathered veteran warrior of a fallen legion, shown in strict side profile, full body,
facing RIGHT.
Look: realistic human anatomy about six heads tall, broad heavy build, slightly
oversized shoulders and shield for a strong square silhouette. A steel helmet with a nasal
guard leaving the face visible, a dark brown beard, a scar across the cheek, weathered skin
of medium tone. Chainmail shirt, large steel pauldrons, leather belt and boots, and a ragged,
torn crimson tabard hanging to the knees. A long sword in the right hand (the hand nearest
the viewer) and a round wooden shield with a steel rim and central steel boss on the left
arm, always visible.
Pose: high guard, feet planted apart, knees slightly bent, the sword raised up and forward
with the blade angled toward the upper right, the sword hand in front of the shield, the
shield held in front of the chest.
Lighting: single warm light from the upper left, rim of light along the helmet, shoulders
and blade, core shadows to the lower right. Mood: dark fantasy, sober and battle-worn,
not shiny.
Composition: the whole figure, the whole sword and the shield inside the frame with margin,
nothing cropped, clean readable silhouette, plain flat neutral mid-grey background, no
ground texture, no scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompts de las hojas de poses

Para cada hoja se adjunta la imagen base aprobada y se pega este encabezado delante de la lista de poses:

```text
Character sheet, same warrior as the attached image, identical design, armour, colours,
scale and lighting (light from the upper left), high-definition realistic drawing, strict
side profile facing RIGHT, plain flat neutral mid-grey background, no cast shadows, no text.
All poses in a single row, evenly spaced with wide gaps so that swords and shields never
touch the next figure, the same scale, all feet on one shared ground line.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

### `attack` (tajo horizontal, 6 poses)

```text
Six poses of a powerful horizontal sword slash:
1) wind-up: sword pulled far back over the right shoulder, torso twisted away, weight on
   the back foot, shield tucked in;
2) start of the swing: stepping forward, hips turning, sword coming around at shoulder
   height;
3) impact: sword fully extended forward to the right at chest height, arm straight, front
   knee bent, the shield swung behind the back;
4) follow-through: the blade continuing past the front, the body turned, sword low on the
   left side;
5) recoil: pulling the sword back, weight shifting back;
6) recovery: returning to the high guard stance.
```

### `click` (Golpe Aplastante con el escudo, 6 poses)

```text
Six poses of a crushing shield bash:
1) anticipation: crouched, shield pulled back to the chest, shoulder lowered, sword held
   back and low;
2) charge: driving forward off the back foot, shield leading;
3) impact: shield slammed forward at full arm's length to the right, whole body weight
   behind it, front knee deeply bent;
4) impact hold: same as 3 with the body compressed on the impact, a frozen moment;
5) push off: shield pulling back, body straightening;
6) recovery: back toward the high guard stance.
```

### `hit` + `block` (5 poses)

```text
Five poses:
1) hit: struck by a blow, head and torso snapped back, shield arm flung out, one foot
   stepping back;
2) hit recovery: halfway back to the guard stance, wincing;
3) block start: shield raised in front of the face, bracing;
4) block impact: shield jolted back by an incoming blow, knees bent, body braced behind the
   shield;
5) block recover: shield lowering back to the guard position.
```

### `death` (6 poses)

Segunda versión: en la primera hoja las poses arrodilladas eran pequeñas y oscuras y, reducidas a píxeles, se volvían una mancha. Esta pide perfil estricto, miembros separados y luz clara sobre el acero.

```text
Six poses of a defeat that ends with the warrior kneeling, leaning on his sword. Keep the
figure exactly as large as in the attached image: the head stays the same size in every
pose, and the kneeling poses are only lower, never smaller. Strict side profile facing
right in every pose, never turned towards the viewer. Keep the limbs clearly separated
from the torso, with background visible between the arms, the sword and the body, and
keep the steel brightly lit from the upper left so the armour reads light against a dark
background:
1) struck hard: staggering back, head thrown back, shield arm flung out;
2) knees buckling, shield arm dropping away from the body, the shield slipping off;
3) dropping onto one knee, the sword point driven into the ground in front of him, the
   sword arm straight and clearly visible;
4) kneeling on the back knee, the front foot flat, both hands on the sword hilt at chest
   height, the long blade clearly visible down to the ground, head bowed;
5) sagging further, his weight on the sword, the shoulders slumped, the helmet still in
   profile;
6) final rest: kneeling motionless, head down, leaning on the planted sword with the
   whole blade visible, the shield lying flat on the ground behind him, not overlapping
   the body.
```

### `walk` (ciclo de marcha, 8 poses)

Segunda versión: en la primera hoja las alturas variaban entre poses, el torso se giraba hacia el espectador y el escudo tapaba el cuerpo. Esta pide la misma altura, perfil estricto y el escudo de lado.

```text
Eight poses of one full walking cycle, a steady determined march. Strict side profile
facing right in every pose, the same as the attached image: the helmet, the face and the
chest always point right, never towards the viewer. Every pose has the same size: the
helmet top differs by at most a few pixels between poses (only the small up and down of
the step), and both feet stay on the shared ground line. The sword is held upright in
front of the right shoulder with the hand and the hilt clearly visible; the round shield
is seen edge-on from the side, on the far arm, so it never hides the torso or the legs.
Keep the legs clearly separated from each other and from the tabard, and keep the steel
brightly lit from the upper left:
1) contact: right foot forward touching the ground with the heel, left foot back;
2) down: weight landing on the right leg, body slightly lower;
3) passing: left leg swinging past the right, body rising;
4) up: body slightly higher, left foot about to step;
5) contact: left foot forward touching the ground with the heel, right foot back;
6) down: weight landing on the left leg, body slightly lower;
7) passing: right leg swinging past the left, body rising;
8) up: body slightly higher, right foot about to step.
The arms and the tabard swing slightly with the step.
```

### `victory` (4 poses)

```text
Four poses of a weary victory after defeating a boss:
1) lowering the guard, breathing hard;
2) raising the sword up high above the head with the right arm, shield arm lowered;
3) holding the sword high, head lifted, the tabard moving in the wind;
4) lowering the sword to rest the point on the ground, both hands on the hilt.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (una cola, un arma, una pata), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo: brillos del acero, ojo y color de clase.
* La figura mide unos $48$ px de alto, con los pies en la fila 59. El Guerrero ocupa el centro del lienzo y deja margen a la derecha para el tajo y el golpe de escudo.
* Las animaciones son las de `00_direccion_de_arte.md` §7.4: `idle` 4 (respiración sobre la pose base), `attack` 6, `click` 6, `hit` 2, `death` 6, `walk` 8, `block` 3 y `victory` 4.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/characters/img/guerrero/` (créala si no existe) con estos nombres:
   * Pose base: `guerrero_base.png`.
   * Hojas: `guerrero_poses_attack.png`, `guerrero_poses_click.png`, `guerrero_poses_hit_block.png`, `guerrero_poses_death.png`, `guerrero_poses_walk.png` y `guerrero_poses_victory.png`.
   * Si hay variantes para elegir, añade un sufijo: `guerrero_base_a.png`, `guerrero_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del guerrero lista" (no hace falta tener todas las hojas: con la base ya empiezo el idle). Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones hoja por hoja.
