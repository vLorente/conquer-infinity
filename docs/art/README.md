# Arte de la *Vertical Slice* — Índice y Criterios

**Alcance:** Todo el arte necesario para la *vertical slice* (Guerrero, zonas $1$–$200$; `docs/gdd/07_progresion_y_curvas.md` §9.1).

**Seguimiento:** épica **#10** con una issue por hito (#11–#17).

> **Estado:** Propuesta inicial. Los temas de los biomas, los nombres de enemigos y jefes y la selección de Únicos son **provisionales** y pueden cambiarse sin afectar al resto del inventario.

## Documentos

| Documento | Contenido | Issue |
| :--- | :--- | :--- |
| `00_direccion_de_arte.md` | Estilo, tono, especificaciones técnicas, herramientas, flujo de trabajo y fichas de personaje | — |
| `m2_combate_de_oleadas.md` | Encuadre de combate, Bioma I, enemigos básicos y minijefes del Bioma I, VFX de combate básico, iconos de recursos y Nodos Menores, interfaz base | #11 |
| `m3_jefes_y_defensa.md` | Bioma II completo, Jefes de Área, VFX de jefe y del Guerrero, iconos de estado, Notables y *Keystone*, interfaz de jefe | #12 |
| `m4_loot.md` | Iconos de bases y Únicos, marcos de rareza, ranuras, VFX de botín, Cofre de Área, Nodos Generales | #13 |
| `m5_forja.md` | Materiales, Catalizadores e interfaz de la Forja Básica | #14 |
| `m6_prestigio.md` | Ascendencia Base, Puntos de Clase, *Marcha del Conquistador*, Maestrías y variantes visuales del Guerrero | #15 |
| `m7_offline.md` | Pantalla *Mientras estabas fuera* | #16 |
| `m8_pulido.md` | Pendientes P2, arenas de jefe, partículas, cursores, logo, icono de la aplicación y portada de itch.io | #17 |

## 1. Criterios Comunes

* **Regla de biomas:** los **fondos y los enemigos básicos cambian cada $100$ zonas**. La *slice* necesita **$2$ sets**: Bioma I (zonas $1$–$100$, *Las Marcas de Ceniza*) y Bioma II (zonas $101$–$200$, *El Bosque Ahogado*).
* **Prioridades:**
  * **P1:** imprescindible para jugar la *slice* de principio a fin.
  * **P2:** pulido que mejora mucho la sensación de juego (se agrupa en M8 si no da tiempo en su hito).
  * **P3:** opcional; solo si sobra tiempo.
* **Placeholders primero:** mientras no se valide la diversión de la *slice*, cualquier asset P1 puede ser un *placeholder* (`00_direccion_de_arte.md` §1.6). Este inventario es el **objetivo de producción**, no un requisito para cerrar los hitos de código.
* **Especificaciones comunes** (`00_direccion_de_arte.md` §3): una sola dirección (héroe mirando a la derecha y enemigos mirando a la izquierda), paleta cerrada **Resurrect 64** (`assets/palettes/resurrect-64.hex`), luz arriba-izquierda, contorno oscuro selectivo y escalado $\times 4$.
* **Fuentes:** cada asset se versiona como `.aseprite` en `assets/` (Git LFS) y se importa a Godot con Aseprite Wizard.
* **Referencias:** antes de empezar el pixel art de un asset nuevo se escribe en `docs/art/referencias/<categoría>/<asset>.md` (mismas carpetas que `assets/`) un prompt para generar con Gemini una ilustración realista en alta definición; cada sesión de Gemini empieza con el contexto de `docs/art/referencias/00_contexto_gemini.md`. Esa imagen, ya refinada, es la referencia para la silueta y las poses.
* **Ubicación propuesta en `assets/`:** `characters/` (héroe), `enemies/bioma_1/`, `enemies/bioma_2/`, `bosses/`, `backgrounds/bioma_1/`, `backgrounds/bioma_2/`, `vfx/`, `icons/items/`, `icons/uniques/`, `icons/resources/`, `icons/tree/`, `icons/status/`, `ui/`, `fonts/`.

## 2. Especificación de Animaciones por Tipo de Criatura

| Tipo | Lienzo | `idle` | `attack` | `hit` | `death` | Extra | Frames por criatura |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Enemigo básico** | $64 \times 64$ | $4$ | $5$ | $2$ | $5$ | — | $\sim 16$ |
| **Minijefe** | $96 \times 96$ | $4$ | $6$ | $2$ | $6$ | — | $\sim 18$ |
| **Jefe de Área** | $128 \times 128$ | $6$ | $8$ (golpe pesado cada $3\text{ s}$) | $2$ | $8$ | `channel` ($4$, en bucle durante la barrera) | $\sim 28$ |

* **Entrada en escena:** los enemigos entran deslizándose desde la derecha con su `idle`, sin animación de caminar.
* **Destello de golpe** (`hit`) y **disolución al morir:** se hacen con *shaders* compartidos, sin dibujar frames adicionales.
* **Minijefes:** cada diseño aparece $2$ veces por bioma; la segunda aparición reutiliza el sprite con una **variante de paleta** más intensa (*palette swap*), sin dibujo nuevo.

## 3. Volumen Total

| Categoría | Cantidad | Hito |
| :--- | :--- | :--- |
| Guerrero | $8$ animaciones, $39$ frames | Rehecho a $80 \times 80$ (cuerpo $\sim 48$ px) desde `referencias/characters/guerrero.md` con `tools/art/ref_to_sprite.py` |
| Fondos | $2$ biomas × $3$ capas (+ $2$ arenas de jefe P2) | M2, M3, M8 |
| Criaturas | $8$ enemigos básicos + $8$ minijefes + $4$ jefes = **$20$ diseños**, $\sim 384$ frames | M2, M3 |
| VFX | $\sim 15$ efectos | M2, M3, M4, M8 |
| Iconos | $\sim 70$ | M2–M6 |
| Interfaz | Tema completo + fuente + logo | M2–M8 |

## 4. Pendiente
* Confirmar los temas de los biomas, los nombres y los conceptos de enemigos y jefes.
* Confirmar los $10$ Únicos de la *slice* en `docs/gdd/05_loot_y_equipamiento.md`.
* Definir los Notables del árbol reducido del Guerrero (afecta al número de iconos de `m3_jefes_y_defensa.md`).
