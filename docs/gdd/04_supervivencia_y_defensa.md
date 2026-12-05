# Game Design Document (GDD): Supervivencia, Defensa y Precisión

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Referencias Clave:** *Path of Exile* (capas defensivas, fórmula de Armadura dependiente del tamaño del golpe, Escudo de Energía con recarga, límite de Robo de Vida) + Escalado Incremental (defensas relativas a la zona).

**Documentos relacionados:** Core Loop (`01_core_loop.md`, §5 Derrota), Loot (`05_loot_y_equipamiento.md`, §3 Simplificación Defensiva), Árbol Pasivo (`03_arbol_de_habilidades_pasivas.md`), Progresión (`07_progresion_y_curvas.md`).

## 1. Principios de Diseño

1. **Defensa relativa a la zona:** Como el daño enemigo crece de forma exponencial, ninguna defensa se evalúa en valor absoluto. Todas las fórmulas comparan la estadística del jugador con una **Referencia de Zona `Ref(z)`** que escala al mismo ritmo que las estadísticas base de las piezas defensivas de esa zona.
2. **El muro tiene dos ejes:** El avance se frena por **tiempo para matar** (DPS insuficiente) o por **tiempo para morir** (defensa insuficiente). Como las estadísticas defensivas solo provienen de las bases de equipo (Loot §3), no renovar bases hace caer el porcentaje de mitigación al avanzar de zona.
3. **Defensa mejorable por clase:** El equipo aporta los valores base; los **nodos del Árbol Pasivo de Clase** aportan multiplicadores porcentuales (`+X %`) que escalan de forma estable con cualquier zona.
4. **Simplicidad inicial:** Todo el daño enemigo es **físico** en la primera versión. Las **resistencias elementales quedan fuera del alcance** y podrán añadirse como capa futura.

## 2. Modelo de Ataque Enemigo

| Encuentro | Patrón de Daño | Defensa que más premia |
| :--- | :--- | :--- |
| **Oleadas Estándar** | Golpes pequeños, frecuentes y continuos (presión constante). | Armadura y Regeneración. |
| **Minijefes Intermedios** | Golpes medianos y más espaciados. | Equilibrado. |
| **Jefes de Área / Maestros** | Golpes pesados y lentos + **Golpe Devastador** telegrafiado. | Vida, Escudo de Energía y Bloqueo. |

* **Daño enemigo por zona:** `DPS_enemigo(z)` y `Golpe_enemigo(z)` crecen con la misma base exponencial que la vida enemiga (Progresión §2.1).
* **Ritmo de golpes de los Jefes de Área:** infligen el mismo daño por segundo que los enemigos de su zona, concentrado en **un golpe cada $3\text{ s}$** (golpes grandes: la Armadura mitiga menos y el Bloqueo se tira por golpe). Las oleadas y Minijefes se modelan como un golpe por segundo.
* **Golpe Devastador (Jefes Maestros):** Llega con los Jefes Maestros (fuera de la *vertical slice*). Ataque cargado con barra de canalización visible. En los Jefes Maestros coincide con la transición de **Fase 2 → 3** (*interrupción de habilidad devastadora*): si la mecánica de clic no lo interrumpe, impacta con su daño completo.
* **Evasión enemiga:** **Solo los Jefes** (de Área y Maestros) poseen evasión. Oleadas y Minijefes son siempre impactados.

## 3. Capas Defensivas del Jugador

Cada golpe enemigo se resuelve atravesando las capas en este orden:

| Orden | Capa | Fórmula / Regla | Tope | Fuente principal |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **Evasión** | `P_esquivar = Eva / (Eva + K_eva · Ref(z))` — esquiva el golpe completo. | $75\%$ | Bases de Destreza/Agilidad, nodos de Explorador y Bandido. |
| **2** | **Bloqueo** | Probabilidad de bloquear; un golpe bloqueado se reduce un $70\%$ (valor ajustable). | $75\%$ | Escudos, nodos de Guerrero. |
| **3** | **Armadura** | `Reducción = Arm / (Arm + 5 · Golpe)` — solo daño físico. | $90\%$ | Bases de Fuerza, nodos de Guerrero. |
| **4** | **Escudo de Energía (ES)** | Absorbe el daño antes que la Vida. Recarga rápida tras $2\text{ s}$ sin recibir daño. | — | Bases de Inteligencia, nodos de Hechicera. |
| **5** | **Vida** | Reserva final. Al llegar a $0$ se aplica el Sistema de Muerte (§6). | — | Fuerza, todas las bases defensivas. |

* **Comportamiento de la Armadura:** Muy eficaz contra golpes pequeños (oleadas) y menos contra golpes grandes (jefes), diferenciando ambos encuentros sin sistemas adicionales.
* **Escudo de Energía:** Especialmente valioso contra el ritmo lento de los jefes, donde se recarga entre golpes.

## 4. Sostenimiento

| Mecanismo | Regla | Límite |
| :--- | :--- | :--- |
| **Regeneración de Vida** | Porcentaje de la **Vida máxima** por segundo (nunca valor plano). | — |
| **Robo de Vida (*Leech*)** | Porcentaje del daño infligido recuperado como Vida. | **Máximo X % de la Vida máxima por segundo** (ampliable con nodos). Evita que el crecimiento del daño anule la dificultad. |
| **Recarga de Escudo de Energía** | Porcentaje del ES máximo por segundo tras el retraso de recarga. | Retraso base de $2\text{ s}$ (reducible con nodos). |

## 5. Resolución del Combate

### 5.1. Oleadas Estándar y Minijefes (Modelo Agregado)
No se simula cada golpe; se comparan flujos:

```
DPS_entrante_efectivo = DPS_enemigo(z) × (1 − P_esquivar) × (1 − mitigación_media)
Sostenimiento         = Regeneración + Robo_de_vida + Recarga_de_ES
```

* Si `Sostenimiento ≥ DPS_entrante_efectivo`, el personaje **no puede morir** en esa zona.
* Si es menor, el **tiempo hasta morir** se calcula directamente.
* Este modelo es el mismo que utiliza el cálculo de **progreso offline**.

### 5.2. Jefes (Simulación Golpe a Golpe)
En los encuentros de jefe cada golpe se simula individualmente atravesando las capas del §3, ya que el momento de cada impacto, la recarga del ES y el Golpe Devastador son determinantes.

## 6. Sistema de Muerte

Existe un **único flujo de derrota** para todo el juego, sin pérdida de experiencia, oro ni materiales:

* **Muerte en zona estándar o Minijefe:**
  1. El personaje retrocede **automáticamente a la zona inmediatamente anterior** y sigue farmeando.
  2. El interruptor de **Auto-Avance** se desactiva; el jugador decide cuándo reactivarlo.
* **Muerte o fallo contra un Jefe:** Se mantiene la regla del Core Loop §5 (retroceso a la zona anterior y reintento manual con **Desafiar Jefe**).
* **Vida tras la derrota:** El personaje vuelve con la Vida al máximo.
* **Combate de jefe al cerrar el juego:** No se guarda; al volver, el jefe empieza de nuevo con la vida completa (también si la barrera estaba activa).

> **Nota de diseño:** La penalización de la muerte es exclusivamente de ritmo (retroceso de zona y pausa del avance automático). Ningún recurso se pierde.

### 6.1. Defensas Provisionales (hasta el Loot)

Hasta que existan las bases de equipo (M4), la Vida máxima y la Armadura del personaje siguen la curva de defensas de la hoja de balance con un **retraso de $3$ zonas** respecto a la zona actual (igual que el arma provisional), con Bloqueo $20\%$ y Regeneración $3\%$ de la Vida máx./s.

## 7. Precisión, Evasión de Jefes y Exposición

* **Precisión del jugador:** Deriva del **nivel de personaje** y de la **Destreza**, ampliable mediante nodos. En la *vertical slice*: `Prec = 10 × Nivel`.
* **Evasión de los jefes:** `EvaJefe(z) = 2,6 × z`. Como el nivel crece de forma aproximadamente lineal con la zona (~$1,5$ niveles por zona), el acierto base se mantiene **estable en torno al $85\%$**; con Exposición al máximo ($-50\%$ de evasión) sube a ~$92\%$. Un personaje por debajo del nivel esperado acierta menos.
* **Probabilidad de acierto contra Jefes:** `P_acierto = Prec / (Prec + K_prec · EvaJefe(z))`, con un **mínimo del $5\%$**. Solo afecta a ataques pasivos, hechizos, proyectiles, compañeros y trampas. Como el DPS pasivo es continuo, se aplica como **valor esperado** (daño × `P_acierto`), sin tiradas por ataque.
* **Los clics nunca fallan.**
* **Exposición:** Cada clic sobre un jefe aplica $1$ carga de *Exposición* que reduce temporalmente su evasión (valores iniciales propuestos: $-2\%$ de evasión por carga, máximo $25$ cargas, duración $4\text{ s}$ renovable). Mantiene el clic relevante en el *endgame* incluso cuando las fases de clic ya no se activan (Core Loop §4, Regla de Primer Encuentro), porque clicar mejora el DPS pasivo contra jefes.
* **Interacciones con sistemas existentes:**
  * **Técnica Resuelta (*Keystone* Guerrero):** "Nunca fallan" ignora por completo la evasión de los jefes, a cambio de renunciar a los críticos.
  * **Marca de Presa (Explorador):** Además de garantizar críticos, aplica Exposición máxima mientras está activa.

## 8. Identidad Defensiva por Clase

| Clase | Capa Principal | Nodos Menores Defensivos (Multirango) | Notable Defensivo |
| :--- | :--- | :--- | :--- |
| **Guerrero** | Armadura + Bloqueo + Vida | `+% Armadura`, `+% Probabilidad de Bloqueo`, `+% Vida máxima` | ***Piel de Hierro:*** el Bloqueo también puede reducir el Golpe Devastador de los jefes. |
| **Hechicera** | Escudo de Energía | `+% Escudo de Energía`, `−% retraso de recarga`, `+% velocidad de recarga` | ***Barrera Arcana:*** cada hechizo pasivo lanzado recarga un $2\%$ del ES máximo. |
| **Explorador** | Evasión + Compañeros | `+% Evasión`, `+% Vida de compañeros`, `+% Precisión` | ***Señuelo:*** compañeros y trampas atraen un porcentaje de los golpes enemigos. |
| **Bandido** | Evasión + Sigilo | `+% Evasión`, `+% duración de Sigilo`, `+% Robo de Vida` | ***Entre Sombras:*** no recibe daño durante el *Sigilo*; el daño de Veneno aplica Robo de Vida reducido. |

* **Nodos defensivos comunes a todas las clases:** `+% Vida máxima`, `+% Regeneración de Vida`, `+% límite de Robo de Vida por segundo`.
* **Distribución en el árbol:** Una de las $3$ ramas temáticas de cada clase dedica aproximadamente **un tercio de sus nodos a defensa**, obligando a repartir puntos entre matar rápido y sobrevivir.

## 9. Parámetros Ajustables (Balance)

| Parámetro | Valor inicial propuesto |
| :--- | :--- |
| `K_eva` (escala de Evasión) | Por definir en hoja de balance |
| `K_prec` (escala de Precisión) | $1$ (Precisión $10$/nivel; evasión de jefe $2,6$/zona) |
| Golpes de Jefe de Área | $1$ cada $3\text{ s}$ (mismo DPS que la zona) |
| Fase de clic (Jefe de Área) | Barrera al $50\%$ de vida: $20$ clics en $10\text{ s}$, temporizador en pausa |
| Reducción por Bloqueo | $70\%$ |
| Topes Evasión / Bloqueo / Armadura | $75\%$ / $75\%$ / $90\%$ |
| Retraso de recarga de ES | $2\text{ s}$ |
| Límite de Robo de Vida | Por definir ($\%$ Vida máx./s) |
| Exposición | $-2\%$ evasión/carga, $25$ cargas, $4\text{ s}$ |
| Acierto mínimo contra Jefes | $5\%$ |
| Daño enemigo (calibración de la hoja) | $7\%$ de su vida por segundo; regeneración $3\%$ Vida máx./s; Bloqueo $20\%$ |
