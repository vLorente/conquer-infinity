# Game Design Document (GDD): Dirección de Arte y Personajes

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Alcance:** Estética, herramientas y fichas visuales de los 4 personajes jugables. Primer personaje en producción: **Guerrero**.

**Documentos relacionados:** Clases y Ascendencias, Core Loop, Supervivencia y Defensa, Loot y Equipamiento, Arquitectura Técnica (§1 Arte, §11 Interfaz).

## 0. Decisiones Cerradas

| Área | Decisión |
| :--- | :--- |
| **Estilo** | **Pixel art 2D en vista lateral**: héroe a la izquierda mirando a la derecha y enemigos a la derecha mirando a la izquierda. |
| **Tono** | **Oscuro con color**: base sombría y desaturada, con acentos vivos reservados para lo que importa (referencias: *Darkest Dungeon*, *Loop Hero*). |
| **Herramientas** | **Aseprite con licencia** (comprada) + resto **gratuito** durante la primera versión (§4). Claude dibuja en Aseprite desde **Claude Code** con el plugin **Aseprite AI Artist** (MCP + skills + agentes). |
| **Experiencia artística** | Ninguna previa. El flujo (§5) se apoya en siluetas, paleta cerrada, reutilización de poses y ayuda de IA en su tramo gratuito. |
| **Arma del Guerrero** | **Espada larga + escudo.** El clic *Golpe Aplastante* es un golpe de escudo. |
| **Calendario** | Se define la dirección de arte y se hace una **prueba de estilo** en paralelo al desarrollo. La **producción en serie** empieza cuando la *vertical slice* demuestre que el juego es divertido. |

## 1. Principios de Producción

1. **El volumen manda.** Un ARPG con *loot* necesita cientos de iconos, decenas de enemigos y jefes. Cada decisión de estilo se valora por cuánto cuesta repetirla 100 veces.
2. **Una sola dirección.** Cada animación se dibuja una vez, sin 4 u 8 direcciones.
3. **El sprite del personaje no cambia con el equipo.** El equipo se ve en iconos, inventario y rareza. Mostrarlo sobre el personaje multiplicaría el trabajo por cada animación.
4. **El sprite evoluciona con la Ascendencia** en 3 niveles: base, Ascendencia Base y Primigenia. Se reutilizan las mismas poses con capas y recoloreado, sin animaciones nuevas.
5. **Paleta cerrada, sin excepciones.** Todo el arte usa la misma paleta. Es la herramienta de coherencia más potente para alguien sin experiencia.
6. **Placeholders sustituibles.** Mientras no exista el arte definitivo se usan assets libres (Kenney, CC0) sin tocar la lógica (doc. Arquitectura §11).

## 2. Tono Visual: "Oscuro con Color"

* **Escenarios:** fríos, desaturados y de bajo contraste (azules, grises y verdes apagados). Son el telón de fondo. Excepción: el cielo cálido del Bioma I (`docs/art/m2_combate_de_oleadas.md` §3).
* **Personajes y enemigos:** más contraste que el fondo y contorno oscuro selectivo para que se lean siempre.
* **Color saturado reservado** a cuatro usos:
  1. Color de identidad de cada clase (§6).
  2. Efectos de combate y estados (Ira/Frenesí, Sangrado, elementos, veneno).
  3. Rareza del *loot* (los colores se fijan junto al doc. Loot y Equipamiento).
  4. Información crítica de la interfaz (vida, barreras de jefe, temporizadores).
* **Luz:** siempre desde **arriba a la izquierda**.
* **Contorno:** oscuro selectivo (un tono oscuro de la paleta, nunca negro puro), que se aclara donde le da la luz.

## 3. Especificaciones Técnicas

| Elemento | Lienzo | Notas |
| :--- | :--- | :--- |
| **Personajes jugables** | $80 \times 80$ px | El cuerpo mide $\sim 48$ px (casco a pies) con los pies en la fila $75$. El lienzo deja sitio a las armas alzadas y a las estocadas largas. Se subió desde $48 \times 48$ para ganar detalle en caras, armas y anatomía. |
| **Enemigos estándar** | $64 \times 64$ px | Misma escala que el héroe. |
| **Minijefes** | $96 \times 96$ px | |
| **Jefes de Área** | $128 \times 128$ px | |
| **Jefes Maestros** | $192 \times 192$ px | |
| **Iconos de objeto** | $32 \times 32$ px | Fondo transparente; el marco de rareza lo pinta la interfaz. |
| **Efectos (VFX)** | $32$–$64$ px | Sobre la misma rejilla de píxel. |

* **Escalado:** entero **$\times 4$** de un `SubViewport` de combate de $480 \times 270$ que ocupa toda la pantalla a $1920 \times 1080$ (un héroe de $48$ px ocupa $\sim 192$ px). La interfaz va en alta resolución, superpuesta al combate.
* **Godot:** filtro de textura `Nearest`, *snap* 2D de transformaciones y vértices a píxel, sin rotaciones ni escalados no enteros en los sprites.
* **Paleta:** una sola paleta de Lospec de $32$–$64$ colores. Candidatas para probar sobre el Guerrero: *Resurrect 64*, *Apollo* y *Endesga 32*. Se elige una tras la prueba de estilo y se congela.
* **Velocidad de animación:** $8$–$12$ fps con duraciones por frame (los frames clave del golpe duran más).

## 4. Herramientas

| Herramienta | Uso | Notas |
| :--- | :--- | :--- |
| **Aseprite** (licencia comprada, Windows) | Editor principal de sprites y animación | Única herramienta de pago del flujo. |
| **Aseprite AI Artist** (MIT, github.com/with-pebbly/aseprite-ai-artist) | Plugin de Claude Code: el agente dibuja en la ventana abierta de Aseprite (cada acción es un paso de deshacer) y revisa su resultado | Incluye extensión de Aseprite, servidor MCP local (solo `127.0.0.1`), skills `/aseprite:*` (`studio`, `brief`, `concept`, `draw`, `animate`, `review`, `palette`, `export`...), agentes `palette-smith`, `rig-builder`, `animation-director` y `pixel-critic`, y una base de reglas y paletas. Requiere Node $\geq 22.6$ y Aseprite abierto. Lua arbitrario desactivado por defecto. **No usar el skill `submit`** (publica en su galería). Sustituye a `aseprite-mcp` (diivi), descartado. |
| **Aseprite Wizard** (addon de Godot, MIT) | Importa los `.aseprite` a `SpriteFrames` / `AnimationPlayer` | Necesita la ruta del ejecutable de Aseprite. Verificado: la versión 9.8.0 importa `warrior.aseprite` como `SpriteFrames` en Godot 4.7.2 (#11). Con *bake files* activados (`aseprite/import/import_plugin/generate_bake_files`), cada importación deja junto al fuente un `.<nombre>.aseprite.ase_bake.res` que se usa donde no hay Aseprite (CI, builds de release) (#38). |
| **Pixelorama** (MIT) | Plan B (ya no previsto) | Importación a Godot 4 con *Importality* o *Pixelorama Importer*. |
| **PixelLab** (tramo gratuito) | Generar bases de personajes y poses de animación para retocar | Cupo gratuito limitado (fuentes de terceros: $\sim 40$ generaciones iniciales y algunas diarias después). **Antes de publicar, revisar los derechos comerciales del plan gratuito y declarar el uso de IA en Steam.** |
| **Lospec** | Paletas y tutoriales | Gratis. |
| **Krita** (opcional) | Bocetos de concepto y *moodboard* | Gratis y de código abierto. |

**Formación gratuita recomendada:** tutoriales de Pedro Medeiros (*Saint11*), tutoriales de Lospec y vídeos de Brandon James Greer y MortMort.

**Git LFS:** `*.aseprite` ya está incluido en `.gitattributes` (doc. Arquitectura §9). Si se usa Pixelorama, hay que añadir `*.pxo`.

## 5. Flujo de Trabajo de un Sprite (sin experiencia previa)

El flujo se ejecuta desde Claude Code con Aseprite abierto, normalmente con `/aseprite:studio` o con los skills sueltos (`brief` $\rightarrow$ `concept` $\rightarrow$ `draw` $\rightarrow$ `animate` $\rightarrow$ `review` $\rightarrow$ `export`). Al agente se le da siempre este documento como encargo (lienzo, paleta, luz, contorno y ficha del personaje), y el jugador corrige a mano en Aseprite lo que haga falta.

1. **Referencias:** *moodboard* de 5–10 imágenes del tono buscado y de la clase.
2. **Silueta:** la figura en un solo color a su lienzo ($80 \times 80$ el héroe, $64 \times 64$ un enemigo estándar). Tiene que reconocerse la clase solo por la forma; si no se reconoce, se corrige aquí.
3. **Base:** se rellena la silueta con la paleta cerrada, a mano o partiendo de una generación de PixelLab llevada a la paleta.
4. **Limpieza:** modo indexado con la paleta, contorno selectivo, luz arriba-izquierda y eliminación de píxeles sueltos.
5. **Animación:** etiquetas de Aseprite por animación (`idle`, `attack`, `click`, `hit`, `death`, `walk`, `block`, `victory`). Se reutilizan poses y se usan *smear frames* en los golpes.
6. **Validación en el juego:** se importa con Aseprite Wizard y se revisa a $\times 4$ en la escena de combate, junto a un enemigo y sobre el fondo.
7. **Bake y commit:** cada vez que se edita un `.aseprite` ya conectado (importador distinto de `noop`), se reimporta con Aseprite disponible (editor de Godot o `$GODOT_BIN --headless --path . --import`) y se hace commit del `.aseprite` **junto con su bake** regenerado. El test `tests/unit/assets/test_aseprite_bakes.gd` falla en CI si un bake falta o no coincide con el MD5 de su fuente, y `tools/ci/check_packed_art.sh` comprueba que el arte entra en el paquete exportado. Los bakes no se editan a mano ni se incluyen en la exportación (`exclude_filter`).

## 6. Identidad Visual de las Clases

| Clase | Forma de la silueta | Color de clase | Arma / Foco | Firma visual |
| :--- | :--- | :--- | :--- | :--- |
| **Guerrero** | Cuadrada, ancha y pesada | **Carmesí** + acero | Espada larga + escudo | Brasas de Ira y aura de Frenesí |
| **Hechicera** | Vertical, en triángulo | **Azul arcano** + oro | Catalizador flotante | Tres colores elementales en sus hechizos |
| **Explorador** | Diagonal, con capa al viento | **Verde musgo** + ocre | Arco largo | Compañero (lobo espiritual) y trampas |
| **Bandido** | Baja, agazapada y asimétrica | **Negro violáceo** + verde tóxico | Dos dagas | Sigilo y clones de sombra (*shader*) |

## 7. Ficha del Guerrero (primer personaje jugable)

### 7.1. Concepto
Veterano de una legión caída que sigue marchando cuando todos los demás han caído. Conecta con la *Marcha del Conquistador* y con el "infinito" del título. Es sobrio y está curtido: un superviviente, no un héroe reluciente.

### 7.2. Diseño
* **Proporciones:** unas $6$ cabezas de alto (cabeza de $\sim 8$–$9$ px, piernas de $\sim 22$ px sobre una figura de $\sim 48$ px), con anatomía realista: longitudes fijas de brazo y pierna en todas las poses, rodillas y codos que se doblan en su sentido natural y la muñeca a la altura del medio muslo con el brazo caído. Hombros y escudo algo exagerados para dar peso a la silueta.
* **Cabeza:** casco con nasal que deja ver barba y una cicatriz. Los ojos pueden brillar en naranja brasa con la Ira alta.
* **Cuerpo:** cota de malla, hombreras grandes y un **tabardo carmesí raído** que lleva el color de clase.
* **Armas:** espada larga en la mano derecha (lado del espectador) y escudo redondo o de lágrima en la izquierda, siempre visible.
* **Paleta:** acero gris azulado, cuero marrón y carmesí. El **naranja brasa** se reserva para la Ira.

### 7.3. Mecánicas Representadas

| Mecánica (doc. Clases §2) | Representación visual |
| :--- | :--- |
| **Ira** acumulándose | Barra en la interfaz y brasas en ojos y espada que crecen por tramos (25 / 50 / 75 %). |
| **Frenesí** | Aura roja que late, estela de imágenes y la animación `attack` al doble de velocidad (sin animación nueva). |
| **Sangrado** | Goteo sobre el enemigo (un VFX por carga, hasta el tope) y números de daño en rojo oscuro. |
| **Bloqueo** | Frame de bloqueo con chispa en el escudo. |
| **Golpe Aplastante** (clic en jefes) | Golpe de escudo con frames de impacto congelados, sacudida de pantalla y destello en la barra de canalización del jefe cuando aturde. |
| **Muerte / Derrota** | Cae de rodillas apoyado en la espada; vuelve a la zona anterior (doc. Core Loop §5). |

### 7.4. Animaciones

| Etiqueta | Frames | Prioridad | Notas |
| :--- | :--- | :--- | :--- |
| `idle` | 4 | **P1** | Respiración; el tabardo se mueve un poco. |
| `attack` | 5–6 | **P1** | Tajo horizontal. En Frenesí se reproduce al doble de velocidad. |
| `click` | 6 | **P1** | Golpe Aplastante con el escudo. |
| `hit` | 2 | **P1** | Retroceso con destello blanco (*shader*). |
| `death` | 6 | **P1** | |
| `walk` | 6–8 | **P1** | Marcha entre oleadas y al avanzar de zona. |
| `block` | 2–3 | P2 | |
| `victory` | 4 | P2 | Tras derrotar a un jefe. |

### 7.5. Evolución por Ascendencia

| Nivel | Aspecto |
| :--- | :--- |
| **Base** | Malla, cuero y tabardo raído. |
| **Coloso** (Ascendencia Base) | Placas pesadas y escudo torre. |
| **Berserker** (Ascendencia Base) | Menos armadura, pieles y pintura de guerra. |
| **Avatar de la Guerra** (Primigenia) | Armadura agrietada con brasas que brillan en su interior. |

Las variantes se hacen como capas y recoloreado sobre las mismas poses. **En la *slice* solo se produce el nivel Base.**

## 8. Fichas Breves del Resto de Clases

### 8.1. Hechicera
* **Concepto:** erudita que canaliza los tres elementos a la vez.
* **Silueta:** alta, con tocado o capucha alargada y túnica larga que forma un triángulo.
* **Foco:** **catalizador flotante** (orbe o tomo) en lugar de bastón, para que el lanzamiento se lea mejor a baja resolución.
* **Paleta:** ropa neutra azul y oro, para no competir con el fuego, el hielo y el rayo de sus hechizos.
* **Firmas:** el Escudo de Energía es una burbuja que se agrieta; la *Descarga Arcana* (clic) es un proyectil dorado.
* **Animaciones clave:** `idle`, `cast`, `click`, `hit`, `death`, `walk`.

### 8.2. Explorador
* **Concepto:** cazador de los bosques que nunca lucha solo.
* **Silueta:** postura en diagonal, capa al viento y arco largo que sobresale.
* **Paleta:** verde musgo, ocre y cuero.
* **Firmas:** la *Marca de Presa* (clic) es una diana luminosa sobre el jefe. Es la clase con **más arte extra**: compañero (lobo espiritual, con sus propias animaciones), trampas y flechas.
* **Animaciones clave:** `idle`, `shoot`, `click`, `dodge`, `hit`, `death`, `walk`.

### 8.3. Bandido
* **Concepto:** asesino a sueldo que mata con paciencia y veneno.
* **Silueta:** baja, encapuchada, asimétrica, con dos dagas.
* **Paleta:** negro violáceo con acentos **verde tóxico**.
* **Firmas:** el Sigilo es una transparencia con contorno brillante y los clones de sombra usan el mismo sprite con un *shader*, sin arte nuevo. La *Ruptura Tóxica* (clic) detona el veneno en una nube verde.
* **Animaciones clave:** `idle`, `attack` (la más rápida del juego), `click`, `stealth`, `hit`, `death`, `walk`.

## 9. Alcance

### 9.1. Prueba de Estilo (en paralelo al desarrollo)
1. Guerrero: silueta, sprite base e `idle`.
2. Un enemigo estándar de la zona 1.
3. Un fondo de combate sencillo.
4. Cinco iconos de objeto (espada, escudo, casco, anillo y poción o material).
5. Prueba de las tres paletas candidatas y elección final.

**Criterio de cierre:** las piezas se ven coherentes juntas a $\times 4$ en la escena de combate de Godot.

### 9.2. *Vertical Slice* (tras validar la diversión)
Guerrero completo (animaciones P1 + VFX de Ira, Frenesí, Sangrado y Golpe Aplastante), enemigos y jefes de las zonas $1$–$200$ e iconos del *loot* de la *slice*. El inventario completo (biomas cada $100$ zonas, enemigos, jefes, VFX, iconos e interfaz) está desglosado por hito en `docs/art/` (índice en `docs/art/README.md`).

## 10. Pendiente
* Elegir la paleta definitiva (prueba de estilo).
* Fijar los colores de rareza junto al doc. Loot y Equipamiento.
* Confirmar biomas, enemigos y jefes propuestos en `docs/art/` (épica #10).
* Revisar los términos de PixelLab (plan gratuito, uso comercial) y la declaración de IA en Steam antes de publicar.
