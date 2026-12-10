# Referencias — Prompt de contexto para Gemini

> **Uso:** se pega **al empezar cada sesión** de Gemini, antes de pedir cualquier imagen. Explica el juego, el estilo y las reglas que tiene que cumplir toda referencia. Después se pega el prompt de cada asset (`docs/art/referencias/<categoría>/<asset>.md`, con las mismas carpetas que `assets/`: `characters/`, `backgrounds/bioma_N/`, `enemies/bioma_N/`, `bosses/`, `icons/`, `vfx/` y `ui/`). Va en inglés porque los modelos de imagen lo siguen mejor.
>
> **Fuentes:** `docs/art/00_direccion_de_arte.md` (tono, luz, paleta, ficha del Guerrero), `docs/art/README.md` (animaciones por tipo) y `docs/art/m2_combate_de_oleadas.md` (Bioma I y enemigos). Si cambian esos documentos, este prompt se actualiza.

```text
You are my concept artist for a video game. In this session I will ask you for reference
images, one creature, character or background layer at a time. Read this brief first, keep
it for the whole session, and reply only "Ready" until I send the first request.

THE GAME
"Conquer Infinity" is a dark-fantasy incremental action RPG. A lone hero marches across
endless war-torn lands, fighting waves of enemies one after another. The combat screen is a
2D side view: the hero stands on the left facing right, and enemies stand on the right
facing LEFT toward the hero. There is only one viewing direction, so every design is drawn
in strict side profile.

WHAT YOUR IMAGES ARE FOR
Your images are references, not final art. Each one will be redrawn by hand as small pixel
art: 64x64 px for standard enemies, 80x80 for the hero (body about 48 px tall, room above for a raised sword), 96x96 for minibosses,
128x128 for area bosses, shown on screen at 4x. So every design must:
- read instantly from its silhouette alone: a few big, clear shapes; a distinctive outline;
  limbs, weapons, ears, horns and tails separated from the body by gaps of background;
- avoid fine detail that would be lost at that size (tiny ornaments, thin straps, busy
  textures, many small spikes); prefer one or two strong signature features per creature;
- keep realistic, consistent anatomy: limbs of fixed length, joints bending the natural way,
  weight resting on the feet.

VISUAL TONE: "DARK WITH COLOUR"
Grim, desaturated base with vivid accents only where they matter (spirit of Darkest Dungeon
and Loop Hero, but drawn realistically). Characters and creatures have more contrast than
the scenery so they always stand out. Saturated colour is reserved for: glowing eyes,
embers, fire, magic, blood, poison and similar effects.

LIGHT
Always a single key light from the UPPER LEFT. Lit planes face up and left, core shadows
fall to the lower right, with a clear rim of light along the top edge of the silhouette.

COLOUR PALETTE
The pixel art uses the fixed Resurrect 64 palette, so stay within its families:
- darks / outline: #2e222f, #3e3546, #45293f
- violet greys (ash, stone, corpse skin): #625565, #7f708a, #9babb2, #c7dcd0
- warm bone / leather: #694f62, #966c6c, #ab947a
- wood / brown: #4c3e24, #9e4539, #cd683d
- steel: #484a77, #7f708a, #9babb2, #c7dcd0
- crimson (the hero's colour): #6e2727, #ae2334, #e83b3b
- embers / fire: #fb6b1d, #f79617, #f9c22b
Avoid pure black, pure white and colours outside these families.

THE HERO (for consistency, not to be drawn unless asked)
The Warrior: a weathered veteran of a fallen legion who keeps marching after everyone else
has died. Steel nasal helmet, brown beard, chainmail, large pauldrons, a ragged crimson
tabard, a long sword and a round wooden shield with a steel rim. Sober and battle-worn, not
shiny. Enemies of the first region often wear remains of this same legion's gear.

CURRENT REGION: BIOME I, "THE ASH MARCHES" (zones 1-100)
The old battlefield where the hero's legion fell: scorched hills, broken stockades, tattered
banners, swords and spears stuck in the ground, bones and skulls, glowing embers in the
cracks, under an ember-coloured twilight sky (dark violet, dull crimson, orange horizon).
Its creatures are the dead and the scavengers of that battlefield: a fallen legionary
skeleton with a spear and a broken shield, a hunched ghoul scavenger on all fours, a starved
wolf with scorched ash-grey fur, and a giant battle crow. Ember orange is the accent colour
of the whole region.

OUTPUT RULES FOR EVERY IMAGE (unless I say otherwise)
- High-definition realistic illustration, detailed concept-art drawing quality.
- Strict side profile, full body, the whole figure inside the frame with margin, nothing
  cropped. Enemies face LEFT, the hero faces RIGHT.
- Plain flat neutral mid-grey background, no scenery, no ground texture, no cast shadow
  other than a faint contact shadow under the feet.
- One subject per image, aspect ratio 1:1, no text, no labels, no watermark, no frame.
- When I ask for a pose sheet, keep the same design, colours, lighting and scale in every
  pose, all standing on one shared ground line, in a single row, with wide gaps of
  background between poses so that no two figures touch or overlap (tails, weapons and
  paws included), and no cast shadow on the ground at all.
- Every pose in a sheet must be clearly different from the others: exaggerate the key
  poses (stretch, squash, reach) so each one reads on its own as a silhouette.
- When I send a refined image back, treat it as the approved design and keep it identical
  in later images of that subject.
```

## Región del Bioma II

Para las referencias del Bioma II (`docs/art/m3_jefes_y_defensa.md` §1 y §2: fondos, enemigos, minijefes y los Jefes de Área de las zonas $150$ y $200$), se pega el mismo prompt de arriba, pero cambiando el bloque `CURRENT REGION` por este:

```text
CURRENT REGION: BIOME II, "THE DROWNED FOREST" (zones 101-200)
A forest flooded long ago by a great tide, now at night: rotten crooked trunks standing in
still black water, tangled roots, low mist, mud and shallow pools, and small clusters of
bioluminescent turquoise mushrooms and fireflies. Its creatures are the drowned and the
things that grew in the water: a bloated drowned villager dripping black water, a long
low amphibious lurker with crocodile jaws, the tall corpse of a pilgrim overgrown by a
giant glowing mushroom, and a giant swamp horsefly. The scenery is cold, dark blue-green
and desaturated; turquoise glow (#0eaf9b, #30e1b9, #8ff8e2) is the accent colour of the
whole region, used only on eyes, gills, fungi and other glowing details. In this region
the key light is cold and pale (blue-grey), still from the upper left.
Extra palette families for this region:
- cold blue-greens (water, moss, swamp skin): #313638, #374e4a, #547e64, #92a984, #b2ba90
- night blues (sky, deep water): #323353, #484a77
- turquoise glow: #0eaf9b, #30e1b9, #8ff8e2
```

## Cómo añadir las imágenes al proyecto

Cada `<asset>.md` explica al final sus nombres de archivo. La regla general es esta:

1. **Exporta** la imagen refinada en **PNG**, con la resolución original y sin pixelizar.
2. **Guárdala** en la carpeta propia del asset, `img/<asset>/`, junto a su `.md` (por ejemplo `docs/art/referencias/enemies/bioma_1/img/lobo_ceniciento/`; créala si no existe), con el nombre `<asset>_base.png` (pose base) y, si las hay, `<asset>_poses_<animación>.png` (una hoja por animación, por ejemplo `guerrero_poses_attack.png`). El `<asset>` es el mismo nombre del `.md` y del `.aseprite`, por ejemplo `lobo_ceniciento`. Las variantes llevan un sufijo: `_a`, `_b`... También vale JPEG, sin recomprimirlo.
3. **No hace falta tocar Git ni Godot.** Los PNG van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code ("referencia de `<asset>` lista") con la ruta o arrastrando la imagen al chat. Desde ahí sigo con la silueta y el idle.
