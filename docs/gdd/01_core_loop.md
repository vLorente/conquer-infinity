# Game Design Document (GDD): Core Loop y Progresión

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Género:** Incremental / Clicker + Action RPG (ARPG)

**Referencias Clave:** *Clicker Heroes*, *Cookie Clicker* (bucle incremental y escalado) / *Diablo 2*, *Path of Exile*, *Diablo 3* (personalización, *loot*, *crafteo*, *gambling* y árboles de ascendencia).

**Público Objetivo:** Jugadores *hardcore* / *try hard* amantes del *theorycrafting*, la optimización matemática (*min-maxing*) y la progresión profunda.

**Documentos relacionados:** Clases y Ascendencias, Árbol de Habilidades Pasivas, Loot y Equipamiento, Sistema de Crafteo y Forjas, Supervivencia y Defensa, Progresión y Curvas, Progreso Offline y Plataforma, Arquitectura Técnica.

## 1. Visión General del Bucle Principal (Core Loop)

**Conquer Infinity** combina la satisfacción exponencial de los juegos incrementales con la profundidad mecánica y de equipo de los ARPG clásicos. El ciclo de juego se divide en cuatro fases interconectadas que evolucionan desde una experiencia activa hacia una gestión estratégica de *builds*:

1. **Combate y Farmeo (Activo** $\rightarrow$ **Pasivo):**
   * **Inicio de partida (*Early Run*):** Cada *run* empieza **sin ataque automático**: todo el daño proviene del clic manual, que golpea con el arma equipada (`Daño de clic = Daño del arma × (1 + % Daño de clic)`). Al asignar el **primer rango del árbol pasivo** se activa el ataque automático (*DPS pasivo*), que desde ese momento se suma a los clics.
   * **Avance de partida (*Mid/Late Run*):** A medida que se invierten puntos en el árbol pasivo y se equipa mejor botín, el daño automático (*DPS pasivo*) asume el protagonismo para limpiar oleadas de forma fluida.
   * **Recompensas:** Todos los enemigos otorgan **Oro** y **Experiencia (XP)** garantizados, además de una probabilidad controlada de soltar piezas de **Equipo**, **Catalizadores de Crafteo** o Cofres de Jefe.
   * **Progreso Offline:** Con el juego cerrado, el personaje sigue farmeando su zona actual con eficiencia reducida (ver doc. Progreso Offline y Plataforma).

2. **Optimización de Personaje y Economía de Run:**
   * **Experiencia (XP):** Se gasta en subir de nivel las **habilidades pasivas de la clase activa**.
   * **Oro:** Se invierte en la **Tienda de Apuestas (*Gambling*)** para obtener equipo de una ranura específica y financiar intentos en la forja.
   * **Nodos Generales (Oro + XP):** Requieren ambos recursos simultáneamente para mejorar estadísticas transversales a todas las clases (probabilidad de drop de objetos, oro, experiencia, hallazgo mágico, clic y eficiencia offline).
   * **Equipo y Crafteo:** Se equipan las mejores piezas ofensivas y defensivas y se perfeccionan mediante la Forja Básica, Maestra e Imperial.

3. **Pruebas de Hito (Encuentros contra Jefes):**
   * Cada cierta cantidad de zonas, el avance automático se pone a prueba contra enemigos de élite que exigen superar controles de daño (*DPS checks* con temporizador) o superar mecánicas activas de clic.

4. **El Muro y la Ascensión (*Prestige*):**
   * Cuando la curva matemática de dificultad frena el avance del jugador, se ejecuta un reinicio estratégico para obtener **Puntos de Clase**, permitiendo ampliar los límites mecánicos de su arquetipo base, rotar entre clases conservando su progreso acumulado y desbloquear los grandes hitos de *endgame* (Zonas $500$ a $3000$). Cada nueva zona máxima histórica adelanta además, de forma automática, la zona de inicio de las siguientes *runs* (*Marcha del Conquistador*).

## 2. Estructura de Zonas, Jerarquía de Encuentros y Botín

El mundo está dividido en zonas numeradas de dificultad creciente donde el jugador puede farmear cualquier zona de forma indefinida. Para evitar la saturación de objetos y recompensar el avance constante, los encuentros siguen esta estructura:

| Tipo de Encuentro | Frecuencia | Mecánica de Clic (1.ª Vez Historial) | Probabilidad de Drop Base | Recompensa de Equipo |
| :--- | :--- | :--- | :--- | :--- |
| **Oleadas Estándar** | Zonas regulares | Ninguna | **Muy baja ($1,5\%$ base — `P_normal`)** | $1$ objeto aleatorio |
| **Minijefes Intermedios** | Cada $10$ zonas *(10, 20, 30, 40...)* | Ninguna | **`P_normal` $\times 6,67$** ($10\%$ base) — **tope $50\%$** | $1$ objeto aleatorio |
| **Jefes de Área** | Cada $50$ zonas *(50, 100... 450)* | **1 Fase Activa** | **$100\%$** en 1.ª victoria de la *run*<br>**`P_normal` $\times 3$** al farmear ($4,5\%$ base) | **1 Cofre de Área** ($2$ objetos) |
| **Jefes Maestros** | Cada $500$ zonas *(500, 1000, 1500...)* | **3 Fases Activas** | **$100\%$** en 1.ª victoria de la *run*<br>**`P_normal` $\times 5$** al farmear ($7,5\%$ base) | **1 Cofre Maestro** ($3$ objetos + materiales exclusivos) |

* **Enemigos por zona:** $10$ de base. En zonas ya exploradas (hasta la zona máxima histórica de la cuenta) pueden reducirse hasta $5$ con el nodo *Embestida* del árbol pasivo (doc. Árbol Pasivo §3.1.1).
* **Farmeo de jefes:** Volver a enfrentarse a un jefe ya vencido en la misma *run* compensa de forma moderada: cada combate tiene más probabilidad de botín que un enemigo estándar y entrega un cofre de varios objetos, a cambio de un combate más largo.
* **Tope de Minijefes:** El $50\%$ garantiza que el drop asegurado siga siendo exclusivo de la primera victoria contra un Jefe en cada *run*.

## 3. Árbol de Nodos Generales (Transversales a Todas las Clases)

Además de las habilidades pasivas propias de cada clase (que consumen únicamente XP) y los árboles de prestigio (que consumen Puntos de Clase), existe una rama de **Nodos Generales** compartida por todos los arquetipos:

* **Costo Dual:** Cada nivel de estos nodos exige invertir tanto **Oro** como **Experiencia (XP)**.
* **Efectos Transversales:** Potencian las reglas globales del progreso y la economía:
  * **Veta de Fortuna (*Drop Chance*):** Incrementa la probabilidad base de caída de objetos en zonas estándar (`P_normal`), escalando proporcionalmente la de Minijefes ($\times 6,67$, tope $50\%$) y la de farmeo de Jefes de Área ($\times 3$) y Jefes Maestros ($\times 5$).
  * **Ojo del Tasador (*Magic Find*):** Mejora la probabilidad de obtener rarezas superiores (Raros, Únicos y Primigenios) cuando cae un objeto.
  * **Instinto Mercantil (*Gold Gain*):** Aumenta el oro obtenido para financiar más tiradas en la Tienda de Apuestas y en la Forja.
  * **Erudición Arcana (*XP Gain*):** Multiplica la experiencia ganada para escalar más rápido las pasivas de clase.
  * **Golpe Maestro (*Click Authority*):** Aumenta el porcentaje de DPS transferido a los clics activos.
  * **Vigilia (*Offline Efficiency*):** Aumenta la eficiencia del progreso offline desde el $50\%$ base hasta un máximo del $100\%$.

## 4. Diseño de Mecánicas de Clic en Jefes

Para mantener viva la esencia *clicker* sin caer en la repetición tediosa durante el farmeo posterior a un prestigio:

* **Regla de Primer Encuentro:** Las fases de clic de cada Jefe de Área (cada $50$ zonas) o Jefe Maestro (cada $500$ zonas) **se activan hasta que la cuenta lo derrota por primera vez** (también en los reintentos tras una derrota). Una vez derrotado, en futuras pasadas el daño pasivo del personaje lo eliminará sin interrupciones.
* **Escalado ARPG del Clic:** Durante estas fases cada clic escala directamente con la *build* del jugador (aplicando un porcentaje del DPS total, pudiendo asestar Golpes Críticos y activando efectos al golpear / *On-Hit* propios de cada clase y equipo).
* **Relevancia del Clic en el *Endgame* (Exposición):** Los clics **nunca fallan** y cada clic sobre un jefe aplica una carga de **Exposición** que reduce temporalmente su evasión. Como solo los jefes poseen evasión, clicar sigue mejorando el DPS pasivo contra jefes aunque sus fases de clic ya no se activen (ver doc. Supervivencia y Defensa §7).

### Anatomía de los Combates de Jefe:

* **Jefes de Área (1 Fase — Cada 50 zonas):** Al bajar al **$50\%$ de su vida**, el jefe levanta una **barrera** (mecánica temática: barrera rúnica, canalización o cristales de curación) que se rompe con **$20$ clics en $10\text{ s}$**. Mientras la barrera está activa el jefe no recibe daño, **su temporizador se pausa** y sigue atacando. No romperla a tiempo cuenta como derrota.
* **Desafiar Jefe:** El último enemigo de la zona de un Jefe de Área es siempre el jefe (también al volver a farmearla). Tras una derrota, el botón **Desafiar Jefe** lleva directamente al combate contra el jefe pendiente (el de la zona más avanzada alcanzada en la *run*), con la Vida que tenga el personaje en ese momento.
* **Jefes Maestros (3 Fases — Cada 500 zonas):** Combates climáticos divididos en tres tramos de vida, introduciendo una mecánica de clic distinta al completar cada fase:
  1. *Transición Fase 1* $\rightarrow$ *2:* Ruptura de guardia o escudo elemental.
  2. *Transición Fase 2* $\rightarrow$ *3:* Interrupción de habilidad devastadora (supervivencia). Si no se interrumpe, el **Golpe Devastador** impacta con su daño completo.
  3. *Fin de Fase 3:* Ejecución final / Golpe de gracia para reclamar la recompensa de hito.

## 5. Sistema de Derrota y Flujo de Reintentos

Existe un **único flujo de derrota** para todo el juego, **sin pérdida de experiencia, oro ni materiales** (ver doc. Supervivencia y Defensa §6):

1. **Derrota en zona estándar o Minijefe:** Si el personaje muere, retrocede **automáticamente a la zona inmediatamente anterior** y sigue farmeando. El interruptor de **Auto-Avance** se desactiva y el jugador decide cuándo reactivarlo.
2. **Derrota contra un Jefe:** Si el jugador muere, falla la mecánica de clic o se agota el temporizador del jefe, es devuelto **automáticamente a la oleada estándar inmediatamente anterior** (por ejemplo, si cae en el jefe de la zona $50$, regresa a farmear la zona $49$).
3. **Bucle de Recuperación:** En la zona previa, el personaje sigue combatiendo y acumulando oro y experiencia sin detenerse mientras el jugador ajusta sus pasivas, apuesta en la tienda o mejora su equipo.
4. **Reintento Manual:** El jugador decide cuándo volver a pulsar el botón de **Desafiar Jefe** (o reactivar el Auto-Avance) para intentar superar de nuevo el encuentro.

## 6. Sistema de Prestigio y Escalera de Hitos Endgame (Zonas 500 – 3000)

El prestigio en **Conquer Infinity** abandona los simples multiplicadores planos para centrarse en **romper los topes mecánicos de cada clase** y desbloquear nuevas capas de sistema cada $500$ zonas. Los Puntos de Clase obtenidos dependen de la zona máxima alcanzada (ver doc. Progresión y Curvas §6).

### Flujo de Reinicio (*Soft Reset*) y Cambio de Clase:
* **Se reinicia:** Nivel del personaje, oro acumulado, progreso de zona actual, nodos de habilidades pasivas de clase (incluidos los Nodos de Maestría y *Embestida*), Nodos Generales de *run* y la ranura activa de Compañero.
* **Se conserva:** Puntos de Clase/Ascendencia gastados en cada arquetipo, todos los materiales de *crafteo* (Polvo, Esencias, Esquirlas, Catalizadores y materiales de Jefes Maestros), los desbloqueos de hito, la zona máxima histórica (y con ella los rangos de *Marcha del Conquistador*) y el **Alijo (*Stash*) de equipo**, equipable al instante en la nueva *run* (no existe requisito de nivel).
* **Zona de Inicio:** Con la progresión de cuenta ***Marcha del Conquistador*** ($+1$ rango automático por cada $50$ zonas de zona máxima histórica; $+10$ zonas de inicio por rango), la nueva *run* puede empezar varias zonas más adelante, sin saltar Jefes de Área nunca vencidos y sin sus cofres de primera victoria. El jugador elige la zona de inicio dentro de ese margen, con cualquier clase (ver doc. Árbol Pasivo §6).
* **Cambio de Clase y Persistencia de Progreso:** Al ejecutar un Prestigio, el jugador puede mantener su clase o cambiar libremente a cualquiera de las otras tres. Los nuevos Puntos de Clase ganados se invierten en el arquetipo elegido, mientras que **todos los puntos gastados previamente en otras clases permanecen guardados de forma indefinida**.

### Mapa de Hitos Mayores (Jefes Maestros):

| Hito / Zona | Desbloqueo Permanente | Transformación Mecánica |
| :--- | :--- | :--- |
| **Zonas 1 – 499** | **Ascendencia Base** | Gestión de topes duros de clase (ej. máx. $5$ cargas de veneno en Bandido o $100$ Ira en Guerrero), ampliables mediante Puntos de Prestigio. |
| **Nivel 500** | **Ascendencias Primigenias** + Equipo Primigenio de Clase | Elimina los topes mecánicos base (veneno infinito, Frenesí permanente) y habilita la caída de objetos Primigenios exclusivos por clase. |
| **Nivel 1000** | **Forja Maestra** | Permite eliminar la restricción de clase en cualquier objeto e invertir proporciones de afijos en Raros (`3+1` o `1+3`). |
| **Nivel 1500** | **Primigenios Transversales** | Desbloquea Primigenios equipables por cualquier clase. |
| **Nivel 2000** | **Catalizadores de Tier 1** | El Jefe Maestro $2000+$ habilita la caída exclusiva de Catalizadores que garantizan afijos de rango máximo (*Tier 1*) en la forja. |
| **Nivel 2500** | **Sistema de Compañero (Doble Clase Activa)** | Al alcanzar la zona $2500$ en una *run*, el jugador puede elegir **1 de las otras 3 clases** como compañero activo, combatiendo en paralelo con su propia equipación y heredando los Puntos de Clase y Ascendencia Primigenia ya guardados en ese arquetipo. |
| **Nivel 3000** | **Forja Imperial (5.º Afijo)** | Permite exaltar objetos Raros hasta **$5$ afijos**, devolviendo a los Raros perfeccionados el techo de poder más alto por encima de Únicos y Primigenios. |

* **Ampliación del tope offline:** Cada Jefe Maestro derrotado por primera vez amplía el tope de progreso offline (propuesta: $+2\text{ h}$ sobre las $4\text{ h}$ base; ver doc. Progreso Offline y Plataforma §2.1).
