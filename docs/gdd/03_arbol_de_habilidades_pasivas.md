# Game Design Document (GDD): Árbol de Habilidades Pasivas

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Referencias Clave:** *Path of Exile* (tablero radial, nodos notables y Piedras Angulares / *Keystones* con intercambio de poder) + Automatización Incremental (plantillas de auto-asignación tras prestigio).

**Documentos relacionados:** Clases y Ascendencias, Supervivencia y Defensa (§8), Progresión y Curvas (§2.4 y §3).

## 1. Arquitectura General del Tablero

El sistema de progresión pasiva se organiza en un **tablero radial unificado** dividido en tres capas funcionales según el recurso que consumen y su comportamiento al ejecutar un **Prestigio**, más una capa de **progresión de cuenta automática**:

| Capa / Constelación | Recurso de Inversión | Persistencia al Prestigiar | Función Principal |
| :--- | :--- | :--- | :--- |
| **Árbol Pasivo de Clase** (incluye Nodos de Maestría) | Experiencia (**XP**) | Se reinicia (con auto-asignación por plantilla) | Escalar estadísticas de combate y defensa, ritmo de avance, nivel de personaje y reglas de *build*. |
| **Anillo Interior de Ascendencia** | **Puntos de Clase** | **Permanente** (guardado por arquetipo) | Ampliar los topes mecánicos de clase (Pre-500) y activar la Ascendencia Primigenia (Post-500). |
| **Constelación Transversal (Nodos Generales)** | **Oro + XP** simultáneos | Se reinicia en cada *run* | Potenciar mecánicas globales (drop de botín, oro, XP, *Magic Find*, escalado de clic y eficiencia offline). |
| **Progresión de Cuenta** (*Marcha del Conquistador*) | Ninguno (automática por hitos) | **Permanente, de cuenta** (compartida por las 4 clases) | Adelantar la zona de inicio de cada *run*. |

## 2. Vinculación entre XP y Nivel de Personaje

* **Subida de Nivel:** Cada vez que el jugador invierte **Experiencia (XP)** para desbloquear un nodo o subir un rango en el Árbol Pasivo de Clase (incluidos los Nodos de Maestría), su **Nivel de Personaje aumenta en $+1$**. El nivel **no tiene tope**.
* **Usos del Nivel:** Indica los rangos asignados en la *run*, aporta **Precisión** base (doc. Supervivencia §7) y determina el coste exponencial del siguiente rango. **El equipo no tiene requisito de nivel**: todo el Alijo es equipable desde el inicio de cada *run*.
* **Escalado de Coste:** El coste en XP crece de forma exponencial en función de los puntos totales ya asignados en la partida (`Coste_XP(n) = C0 · r^n`, doc. Progresión §3), obligando a trazar rutas eficientes hacia las Piedras Angulares en lugar de rellenar todo el mapa.
* **Plantillas de Auto-Asignación (*Loadouts*):** Para evitar la repetición manual tras prestigiar, el jugador puede guardar rutas predefinidas; a medida que el personaje acumula XP en una nueva *run* (también durante el progreso offline), el sistema asigna automáticamente los puntos siguiendo el orden marcado en la plantilla.

## 3. Jerarquía de Nodos del Árbol de Clase (Coste: XP)

Cada una de las cuatro clases cuenta con su propia constelación dividida en **3 ramas temáticas** y compuesta por **3 niveles de jerarquía**, más los **Nodos de Maestría** al completar una rama. **Una de las 3 ramas** de cada clase dedica aproximadamente **un tercio de sus nodos a defensa**, obligando a repartir puntos entre matar rápido y sobrevivir.

### 3.1. Nodos Menores (Conexión y Escalado Multirango)
* **Estructura:** Forman los caminos principales del tablero. A diferencia de los ARPG tradicionales, admiten **hasta $10$ rangos por nodo** para acompañar la escala matemática del juego incremental.
* **Bonificaciones Ofensivas:** Atributo principal (`+Fuerza`, `+Inteligencia`, `+Destreza`, `+Agilidad`), `%` de Daño de clase, `%` de Velocidad de Ataque/Lanzamiento, `%` de DPS añadido al Clic y `%` de Precisión.
* **Bonificaciones Defensivas por Clase:**
  * **Guerrero:** `+% Armadura`, `+% Probabilidad de Bloqueo`, `+% Vida máxima`.
  * **Hechicera:** `+% Escudo de Energía`, `−% retraso de recarga`, `+% velocidad de recarga`.
  * **Explorador:** `+% Evasión`, `+% Vida de compañeros`, `+% Precisión`.
  * **Bandido:** `+% Evasión`, `+% duración de Sigilo`, `+% Robo de Vida`.
  * **Comunes a todas las clases:** `+% Vida máxima`, `+% Regeneración de Vida`, `+% límite de Robo de Vida por segundo`.

#### 3.1.1. Nodo de Avance: *Embestida* (común a las cuatro clases)
Nodo Menor presente en el árbol de las cuatro clases, diseñado para acelerar el recorrido de las zonas **ya conocidas** y romper el techo de velocidad que impone el tiempo mínimo de aparición de enemigos (doc. Progresión §2.4).

* **Rangos:** $10$.
* **Efecto:** Cada **$2$ rangos** reducen en **$1$** el número de enemigos necesarios para completar una zona: de $10$ (base) a un **mínimo de $5$** con los $10$ rangos.
* **Ámbito:** **Solo actúa en zonas iguales o inferiores a la zona máxima histórica de la cuenta.** En la primera *run* no tiene efecto; en las siguientes acelera el tramo repetido y deja intacto el ritmo de las zonas nuevas.
* **Minijefes:** El Minijefe sigue apareciendo como último enemigo de su zona (cada $10$ zonas).
* **Recompensas:** Oro, XP y probabilidad de botín siguen siendo **por enemigo derrotado**; menos enemigos por zona significa menos recompensa por zona, pero la misma por unidad de tiempo. La ganancia es de **velocidad de avance**, no de recursos.
* **Plantillas:** Puede incluirse en las plantillas de auto-asignación para priorizarla al inicio de cada *run* (los rangos invertidos en ella no aportan daño).

### 3.2. Nodos Notables (Sinergias Activo-Pasivo — 1 Rango)
* **Estructura:** Situados al final de cada sub-rama; exigen haber invertido al menos $5$ puntos en los nodos menores previos.
* **Notables Ofensivos** (conectan el daño automático con las fases activas de clic contra jefes):
  * **Guerrero (*Impacto Sísmico*):** Los clics en jefes tienen un $25\%$ de probabilidad de aplicar $1$ carga de Sangrado y generar $+5$ de Ira.
  * **Hechicera (*Eco Arcano*):** Cada tercer hechizo pasivo lanzado reduce en $0,5\text{ segundos}$ el tiempo de reutilización del resto de habilidades.
  * **Explorador (*Viento Cortante*):** Cada proyectil que perfora a un objetivo gana un $+15\%$ de daño acumulable por impacto.
  * **Bandido (*Mordedura Rápida*):** Las acumulaciones de Veneno infligen su daño un $15\%$ más rápido por cada Punto de Combo activo.
* **Notables Defensivos:**
  * **Guerrero (*Piel de Hierro*):** El Bloqueo también puede reducir el Golpe Devastador de los jefes.
  * **Hechicera (*Barrera Arcana*):** Cada hechizo pasivo lanzado recarga un $2\%$ del Escudo de Energía máximo.
  * **Explorador (*Señuelo*):** Compañeros y trampas atraen un porcentaje de los golpes enemigos.
  * **Bandido (*Entre Sombras*):** No recibe daño durante el *Sigilo*; el daño de Veneno aplica Robo de Vida reducido.

### 3.3. Piedras Angulares / *Keystones* (Cambios de Reglas — 1 Rango)
Ubicadas en los extremos exteriores del tablero. Ofrecen una **ventaja transformadora a cambio de una penalización severa** que condiciona toda la construcción del equipo y los afijos buscados:

| Clase | Piedra Angular (*Keystone*) | Beneficio Extremo | Penalización / Restricción |
| :--- | :--- | :--- | :--- |
| **Guerrero** | **Técnica Resuelta** | Tus ataques pasivos y clics **nunca fallan** (ignoran por completo la evasión de los jefes) y obtienen un **$+60\%$ de Daño Físico Multiplicativo**. | **No puedes asestar Golpes Críticos** (Probabilidad Crítica $= 0\%$). |
| **Hechicera** | **Conducto Sobrecargado** | El Daño Elemental total y la Velocidad de Lanzamiento se **duplican**. | Cada hechizo pasivo consume un $5\%$ de tu escudo/vida al lanzarse; al llegar al $1\%$, se bloquean durante $3\text{ segundos}$. |
| **Explorador** | **Lobo Solitario** | Por cada ranura de compañero o trampa vacía, ganas un **$+40\%$ de Daño de Proyectiles** y **$+1$ Proyectil adicional**. | **No puedes invocar compañeros ni desplegar trampas.** |
| **Bandido** | **Toxina Letal** | El daño en el tiempo del Veneno escala también con el **$50\%$ de tu Multiplicador de Daño Crítico**. | El daño directo de tus golpes con daga y clics se reduce en un **$80\%$** (todo el daño pasa a depender del veneno). |

### 3.4. Nodos de Maestría (Rangos Ilimitados)
* **Desbloqueo:** Al asignar todos los rangos de una de las $3$ ramas de clase.
* **Efecto:** Rangos ilimitados de bonificación pequeña y temática de la rama (ej. `+1 % Daño Físico`, `+1 % Escudo de Energía`, `+0,5 % DPS al Clic`).
* **Coste y persistencia:** Siguen la misma curva de coste exponencial del árbol y se reinician con el Prestigio (incluidos en las plantillas de auto-asignación).

### 3.5. Árbol del Guerrero en la *Vertical Slice* (M4b)
Árbol reducido de la *slice*, con $2$ ramas. Los valores viven en `data/source/passive_nodes.csv`.

| Rama | Nodo | Tipo | Rangos | Efecto por rango | Requisito |
| :--- | :--- | :--- | :--- | :--- | :--- |
| *might* | Fuerza Bruta | Menor | $10$ | $+4\%$ de daño | — |
| *might* | Ritmo de Batalla | Menor | $10$ | $+4\%$ de velocidad de ataque | — |
| *might* | Manos Pesadas | Menor | $10$ | $+10\%$ de daño de clic | — |
| *might* | **Técnica Resuelta** | *Keystone* | $1$ | Nunca falla contra jefes y $+60\%$ de daño multiplicativo; probabilidad crítica $0\%$ | $5$ puntos en *might* |
| *might* | Maestría del Poderío | Maestría | ∞ | $+4\%$ de daño | Rama *might* completa |
| *carnage* | Ojo del Carnicero | Menor | $10$ | $+0,5$ puntos de probabilidad crítica | — |
| *carnage* | Golpe Brutal | Menor | $10$ | $+5\%$ al multiplicador crítico | — |
| *carnage* | Heridas Abiertas | Menor | $10$ | $+8\%$ de daño de Sangrado | — |
| *carnage* | Sed de Batalla | Menor | $10$ | $+5\%$ de Ira por golpe | — |
| *carnage* | **Impacto Sísmico** | Notable | $1$ | Los clics en jefes tienen un $25\%$ de probabilidad de aplicar $1$ carga de Sangrado y generan $+5$ de Ira | $5$ puntos en *carnage* |
| *carnage* | Maestría de la Carnicería | Maestría | ∞ | $+2\%$ al multiplicador crítico | Rama *carnage* completa |

* Los requisitos de Notables y *Keystones* cuentan los rangos asignados en los Nodos Menores de su rama.
* La Maestría exige todos los Nodos Menores de su rama al máximo; las Notables y las *Keystones* no cuentan.
* La plantilla de auto-asignación por defecto incluye los Nodos Menores, *Impacto Sísmico* y las Maestrías, pero **no** las *Keystones*: renunciar a los críticos es decisión del jugador.
* *Piel de Hierro* (Notable defensiva) llega con los Jefes Maestros y el Golpe Devastador, fuera de la *slice*.

## 4. Anillo Interior: Especializaciones y Ascendencias (Coste: Puntos de Clase)

Situado en el núcleo central del tablero y **persistente entre prestigios** (guardado de forma independiente para cada arquetipo):

* **Ramas de Especialización (Zonas 1–499):** Permiten invertir Puntos de Clase para elevar los topes duros de cada arquetipo (`+X` cargas máximas de Veneno, `+X` Ira máxima, `+X` estados elementales simultáneos o `+X` trampas/compañeros activos).
* **Núcleo Primigenio (Post-Zona 500):** Se desbloquea de forma permanente al derrotar al Primer Jefe Maestro en la zona $500$, permitiendo activar la **Ascendencia Primigenia** del arquetipo y eliminar por completo sus restricciones mecánicas.

## 5. Constelación Transversal: Nodos Generales (Coste: Oro + XP)

Rama secundaria idéntica para las cuatro clases. Cada nivel requiere gastar **Oro** y **Experiencia (XP)** de forma simultánea y regula el ritmo económico y de botín de la *run* actual:

1. **Veta de Fortuna (*Drop Chance*):** Aumenta de forma multiplicativa la probabilidad base de caída de equipo (`P_normal` en zonas estándar), escalando proporcionalmente la de Minijefes ($\times 6,67$, tope $50\%$) y la de farmeo de Jefes de Área ($\times 3$) y Jefes Maestros ($\times 5$).
2. **Ojo del Tasador (*Magic Find*):** Mejora las tiradas de rareza para incrementar la aparición de piezas Raras, Únicas y Primigenias.
3. **Instinto Mercantil (*Gold Gain*):** Multiplica el oro obtenido por enemigo y reduce el coste de las apuestas en la **Tienda de Apuestas (*Gambling*)**.
4. **Erudición Arcana (*XP Gain*):** Aumenta la ganancia de experiencia para acelerar la subida de nivel de personaje y la asignación de rangos del árbol.
5. **Golpe Maestro (*Click Authority*):** Incrementa el porcentaje base de DPS total que se transfiere al clic activo en todos los arquetipos durante los encuentros contra jefes.
6. **Vigilia (*Offline Efficiency*):** Aumenta la eficiencia del progreso offline desde el $50\%$ base hasta un máximo del $100\%$ (doc. Progreso Offline §2.2).

## 6. Progresión de Cuenta: *Marcha del Conquistador* (Salto de Zona Inicial)

Progresión **automática y de cuenta**, compartida por las cuatro clases. Permite **comenzar cada *run* varias zonas más adelante**, evitando repetir el tramo inicial tras cada Prestigio.

* **Rangos:** Se obtienen **automáticamente**: **$+1$ rango por cada $50$ zonas** de zona máxima histórica de la cuenta. No tienen coste ni requieren decisión.
* **Efecto:** Cada rango adelanta **$+10$ zonas** la zona de inicio de la *run* (siempre la primera zona tras un Minijefe: $11, 21, 31\dots$).
* **Tope de seguridad:** La zona de inicio nunca supera el **$50\%$ de la zona máxima histórica**. Con el ritmo de $1$ rango cada $50$ zonas, el salto efectivo ronda el $20\%$ de la zona máxima, por lo que el tope solo actúa si se modifican esos valores.
* **Jefes de Área dentro del salto:**
  * Solo se pueden saltar Jefes de Área **ya derrotados alguna vez en el historial de la cuenta**. Si el salto incluye un jefe nunca vencido, la zona de inicio se detiene justo antes de él.
  * Los jefes saltados **no entregan su Cofre de Área de primera victoria de la *run***.
* **Elección del jugador:** Al iniciar la *run*, el jugador puede elegir cualquier zona de inicio entre la $1$ y el máximo permitido (por ejemplo, para recoger los cofres de primera victoria de los jefes intermedios).
* **Recompensas de las zonas saltadas:** Ninguna (ni Oro, ni XP, ni botín). El personaje empieza la *run* con nivel $0$ y el equipo del Alijo; la XP de la zona de inicio, mayor que la de las primeras zonas, compensa el arranque.
* **Cambio de clase:** Al ser de cuenta, el salto se aplica igual a cualquier clase elegida tras el Prestigio.
