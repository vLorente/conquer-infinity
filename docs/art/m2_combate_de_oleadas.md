# Arte — M2: Combate de Oleadas

**Issue:** #11 (épica #10). **Código del hito:** hecho (#2).

**Objetivo:** que una *run* de las zonas $1$–$100$ se juegue con arte definitivo: escena de combate, Bioma I con sus enemigos y minijefes, efectos de combate básico, iconos de recursos y del árbol, e interfaz base.

**Referencias:** `README.md` (criterios y animaciones por tipo), `00_direccion_de_arte.md` (§2–§3).

## 1. Escena de Combate (Encuadre de Referencia)

| Parámetro | Valor propuesto |
| :--- | :--- |
| **Resolución nativa del `SubViewport`** | $480 \times 270$ px ($\times 4$ = $1920 \times 1080$, pantalla completa). La interfaz (controles de combate, árbol, inventario) se superpone al combate en alta resolución. |
| **Escala entera** | La interfaz escala con la ventana (`canvas_items`), así que el combate usa la mayor escala **entera** que cabe ($\times 4$ a 1080p, $\times 3$ a 900p, $\times 2$ a 720p, $\times 8$ en 4K) y se centra en su hueco. Nunca hay píxeles de tamaño irregular. |
| **Línea de suelo** | $y \approx 225$ px |
| **Posición del héroe** | $x \approx 105$ px (centro del sprite) |
| **Posición del enemigo** | $x \approx 240$ px; los jefes se anclan al borde derecho |
| **Avance entre oleadas** | El héroe usa la animación `walk` en su sitio mientras se desplazan las capas del fondo (*parallax*) |

## 2. Guerrero

**Hecho** (#8, #9; rehecho en #11): `idle`, `attack`, `click`, `hit`, `death`, `walk`, `block` y `victory` en `assets/characters/warrior.aseprite`, lienzo de $80 \times 80$ con el cuerpo de $\sim 48$ px y los pies en la fila $75$. Sale de las referencias de `referencias/characters/guerrero.md` con `tools/art/ref_to_sprite.py guerrero`. Falta colocarlo en la escena con el encuadre del §1.

## 3. Bioma I — *Las Marcas de Ceniza* (zonas $1$–$100$)

Antiguo campo de batalla donde cayó la legión del Guerrero: colinas quemadas, empalizadas rotas y estandartes hechos jirones bajo un cielo crepuscular.

* **Acento de color:** naranja brasa del crepúsculo y de los rescoldos, sobre grises y pardos apagados.
* **Excepción a `00_direccion_de_arte.md` §2:** el cielo de este bioma es **cálido** (crepúsculo brasa: violeta oscuro, carmesí apagado y naranja en el horizonte). Para que el Guerrero y los enemigos sigan destacando, la capa media y la de suelo se mantienen **oscuras y desaturadas**, casi siluetas violáceas. Los demás biomas siguen la regla general.

### 3.1. Fondos

| Asset | Tamaño | Contenido | Prioridad |
| :--- | :--- | :--- | :--- |
| Capa lejana: cielo crepuscular y montañas | $480 \times 270$ | Degradado de `#2e222f` a `#e6904e` en el horizonte, con montañas en silueta oscura. **Quieta** (no hace *parallax*). | P1 |
| Capa media: colinas, empalizadas y estandartes | $960 \times 270$, encadenable | Colinas bajas, tramos de empalizada rota, 2–3 estandartes raídos y **un hito**: una torre de vigía en ruinas. Deja mucho cielo libre para que se lean las criaturas voladoras. *Parallax* lento. | P1 |
| Capa de suelo: tierra quemada con restos de armas | $480 \times 60$, encadenable | Espadas y lanzas clavadas, huesos y cráneos, y rescoldos naranjas en las grietas (estáticos). Se mueve a la velocidad del paso del Guerrero. | P1 |

La variante de arena de jefe y las partículas de ambiente del bioma están en `m8_pulido.md`.

### 3.2. Enemigos Básicos ($64 \times 64$)

| Enemigo | Concepto | Silueta | Prioridad |
| :--- | :--- | :--- | :--- |
| **Legionario Caído** | Esqueleto con restos de la armadura de la legión del Guerrero | Humanoide erguido con lanza | P1 |
| **Necrófago** | Carroñero humanoide encorvado | Bajo y a cuatro patas | P1 |
| **Lobo Ceniciento** | Lobo famélico con el pelaje quemado | Horizontal y alargada | P1 |
| **Cuervo de Batalla** | Cuervo gigante (en vuelo) | Flotante; rompe la línea del suelo | P1 |

### 3.3. Minijefes ($96 \times 96$)

| Minijefe | Zonas | Concepto | Prioridad |
| :--- | :--- | :--- | :--- |
| **Centurión Hueco** | $10$ y $60$ | Oficial no-muerto con escudo torre | P1 |
| **Matriarca de la Manada** | $20$ y $70$ | Loba enorme cubierta de brasas | P1 |
| **Abominación de Carroña** | $30$ y $80$ | Masa de cadáveres cosidos | P1 |
| **Portaestandarte Maldito** | $40$ y $90$ | Esqueleto que alza un estandarte en llamas | P1 |

Cada minijefe lleva su variante de paleta para la segunda aparición (zonas $60$–$90$).

## 4. Efectos Visuales

| Efecto | Uso | Prioridad |
| :--- | :--- | :--- |
| Impacto físico normal | Golpe automático y clic sobre oleadas | P1 |
| Impacto crítico | Golpe crítico (más grande y con destello) | P1 |
| Muerte genérica | Disolución con *shader* y chispas | P1 |
| Oro y orbe de XP | Recompensa al morir el enemigo | P1 |
| Subida de nivel | Destello sobre el Guerrero | P2 |

## 5. Iconos

| Grupo | Iconos | Tamaño | Prioridad |
| :--- | :--- | :--- | :--- |
| **Recursos** | Oro y Experiencia (XP) | $32 \times 32$ | P1 |
| **Nodos Menores del árbol** | Fuerza, `%` Daño físico, `%` Velocidad de ataque, `%` DPS al clic, `%` Precisión, `%` Armadura, `%` Bloqueo, `%` Vida máxima, `%` Regeneración, `%` Límite de Robo de Vida, *Embestida* ($11$) | $32 \times 32$ | P1 |
| **Marcos de nodo** | Menor, Notable, *Keystone* y Maestría (el icono va dentro) | $40 \times 40$ | P1 |

## 6. Interfaz Base

| Asset | Detalle | Prioridad |
| :--- | :--- | :--- |
| **Fuente pixel** | Licencia libre (p. ej. OFL) con `á é í ó ú ü ñ ¿ ¡`; una para texto y otra para números de daño | P1 |
| **Números de daño** | Colores: normal, crítico y clic (Sangrado se añade en M3) | P1 |
| **Paneles** | *9-slice*: panel principal y *tooltip* | P1 |
| **Botones** | Normal, *hover*, pulsado y deshabilitado | P1 |
| **Interruptor de Auto-Avance** | Encendido / apagado | P1 |
| **Barras** | Vida del héroe, vida del enemigo, XP y progreso de zona ($10$ enemigos) | P1 |

## 7. Criterios de Cierre
* Todos los assets P1 en `assets/` como fuentes `.aseprite`, con la paleta cerrada, luz arriba-izquierda y contorno selectivo.
* Enemigos mirando a la izquierda y animaciones etiquetadas según `README.md` §2.
* Importados en Godot y revisados a $\times 4$ en la escena de combate junto al Guerrero.
* Los *placeholders* se sustituyen sin tocar el código de simulación.
