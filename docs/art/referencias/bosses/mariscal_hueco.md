# Referencia — El Mariscal Hueco

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Mariscal Hueco (Jefe de Área de la zona $100$, Bioma I, `docs/art/m3_jefes_y_defensa.md` §2). A partir de ellas se hace el sprite de $128 \times 128$ en `assets/bosses/mariscal_hueco.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma I (el que trae por defecto).

## Decisiones de diseño ya tomadas

* **Concepto:** el antiguo comandante de la legión caída del Guerrero, alzado como no-muerto junto a su caballo. Juró no retirarse nunca y rompió ese juramento al morir. Es el cierre del Bioma I.
* **Silueta:** un **jinete esqueleto sobre un caballo esquelético**, ancho y alto. El caballo es su rasgo de lectura y lo separa de todos los enemigos anteriores. Por encima asoman el yelmo con penacho y la espada.
* **Jinete:** esqueleto con la **armadura de mariscal** de la legión (coraza, hombreras grandes y yelmo con penacho de crin), todo abollado y quemado. Lleva una **capa carmesí en jirones**, el color de la legión. Por la rendija del yelmo y entre las costillas brillan brasas.
* **Caballo:** esqueleto de caballo de guerra con restos de una gualdrapa carmesí rota y una testera de hierro. Le brillan brasas en las cuencas de los ojos.
* **Arma:** espada larga de caballería, de una mano. Con la otra sujeta las riendas.
* **Ataque (golpe pesado):** el caballo se encabrita, el mariscal alza la espada bien alta (telegrafiado) y el tajo baja desde arriba cuando el caballo apoya las patas delanteras.
* **`channel` (barrera rúnica de juramentos rotos):** el caballo queda quieto y piafa. El mariscal sostiene la espada en vertical delante del yelmo, como en un saludo o un juramento. Las brasas brillan más. Las runas y la barrera son un efecto aparte (VFX), no van en el sprite.
* **Muerte:** el caballo se desploma, el mariscal sale despedido y cae al suelo. Las brasas se apagan y quedan dos montones de huesos y armadura, con la espada clavada en el suelo.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Tamaño:** lienzo de $128 \times 128$, con los cascos en la fila $122$. Mide unos $112$ px de largo y unos $104$ px de los cascos a lo alto del penacho.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Huesos (jinete y caballo) | `#966c6c` / `#ab947a` / `#c7dcd0` |
  | Armadura y testera | `#3e3546` / `#484a77` / `#7f708a` / `#9babb2` |
  | Capa, gualdrapa y penacho | `#6e2727` / `#ae2334` / `#e83b3b` |
  | Cuero (riendas, cinchas) | `#4c3e24` / `#694f62` |
  | Brasas (ojos, rendija, costillas) | `#fb6b1d` / `#f79617` / `#f9c22b` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of the Hollow
Marshal: the undead former commander of a fallen legion, a skeleton knight riding a
skeletal warhorse, shown in strict side profile, full body, facing LEFT.
Rider: a tall skeleton in a battered, scorched marshal's armour: breastplate, large
pauldrons and a helmet with a horsehair crest; a long tattered crimson cape (#ae2334)
flowing behind; ember glow (#f79617) inside the helmet's eye slit and between the ribs.
He holds a long cavalry sword in the near hand, pointed down and forward, and the reins in
the other hand.
Horse: the skeleton of a big warhorse, with remains of a torn crimson caparison and an
iron chamfron on its skull, embers glowing in its eye sockets; standing still, head high.
Lighting: single key light from the upper left, rim of light along the crest, the cape,
the sword and the horse's spine, core shadows to the lower right. Mood: dark fantasy, an
ember-lit battlefield at dusk.
Composition: the whole rider and horse, including the crest, the sword tip, the tail and
all four hooves, inside the frame with margin, nothing cropped, clean readable silhouette
with gaps of background between the horse's legs, plain flat neutral mid-grey background,
no ground texture, no scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el jefe sea el mismo.

```text
Character sheet, same Hollow Marshal and skeletal horse as the attached image, identical
design, colours, scale and lighting (light from the upper left), high-definition
realistic drawing, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Eight poses in a single row, evenly spaced with
wide gaps, the same scale, all on one shared ground line. This is a slow, heavy, clearly
telegraphed blow:
1) attack start: the horse lowering its head, the marshal lifting the sword;
2) attack wind-up: the horse rearing up on its hind legs, front hooves in the air, the
   sword raised high above the helmet;
3) attack hold: the horse at the top of the rear, the sword at its highest, embers
   blazing (the telegraph, held for a moment);
4) attack slam: the horse's front hooves crashing down, the sword slashing down and
   forward in a wide arc in front of the horse's head;
5) attack impact: the sword low and forward at full reach, the horse braced;
6) attack recovery: the horse settling, the marshal lifting the sword back;
7) back in the base pose;
8) hit flinch: the horse shying back, the rider jolted backward, the cape thrown up.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including swords, hooves, tails and capes;
make the whole row as wide as needed instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `channel`

```text
Character sheet, same Hollow Marshal and skeletal horse as the attached image, identical
design, colours, scale and lighting, strict side profile facing LEFT, plain flat neutral
mid-grey background, no cast shadows, no text. Four poses in a single row, evenly spaced
with wide gaps, the same scale, on one shared ground line. A looping channelling
animation: he renews a broken oath (no runes or magic effects outside the bodies).
1) the horse standing still, the marshal holding the sword upright in front of his
   helmet, like a salute;
2) the horse pawing the ground with a front hoof, the embers glowing brighter;
3) the sword raised a little higher, the cape lifting, the embers at their brightest;
4) the hoof back down, the sword lowering back toward pose 1.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including swords, hooves, tails and capes.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same Hollow Marshal and skeletal horse as the attached image, identical
design, colours, scale and lighting, strict side profile facing LEFT, plain flat neutral
mid-grey background, no cast shadows, no text. Seven poses in a single row, evenly spaced
with wide gaps, the same scale, on one shared ground line:
1) struck: the horse rearing in pain, the rider thrown back, the sword arm flung out;
2) the horse's front legs buckling, the rider slipping from the saddle;
3) the horse collapsing onto its chest, the rider falling forward over its neck;
4) the horse on its side, the rider on the ground in front of it, the sword stuck upright
   in the ground;
5) the bones coming apart, the embers dimming;
6) two heaps of bones and armour, the crimson cape spread over them, the sword upright;
7) final rest: still heaps, all embers out, the sword still standing in the ground.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere; make the whole row as wide as needed.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (la espada, la cola o la capa), las toma como una sola y la hoja no sirve. Con un caballo la hoja sale muy larga: si Gemini aprieta las poses, se le pide la hoja en dos filas o más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $128 \times 128$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* Las patas del caballo son huesos finos: se conservan como líneas de $1$–$2$ px con hueco de fondo entre ellas, y se repintan continuas si la reducción las corta.
* Al encabritarse (poses 2 y 3) gana mucha altura: el jinete se mide en la pose base, y en esos frames la espada puede rozar el borde superior.
* Las animaciones son `idle` (6, el caballo respira y mueve la cabeza, la capa ondea), `attack` (8: las poses 1–7 y la vuelta a la base), `hit` (2: la pose 8 y la base), `channel` (4, en bucle) y `death` (8: las 7 poses y la última sostenida).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/bosses/img/mariscal_hueco/` (créala si no existe) con estos nombres:
   * Pose base: `mariscal_hueco_base.png`.
   * Hoja de `attack` + `hit`: `mariscal_hueco_poses_attack.png`.
   * Hoja de `channel`: `mariscal_hueco_poses_channel.png`.
   * Hoja de `death`: `mariscal_hueco_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `mariscal_hueco_base_a.png`, `mariscal_hueco_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del Mariscal Hueco lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
