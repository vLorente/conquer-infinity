# Game Design Document (GDD): Progresión, Curvas de Escalado y Prestigio

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Referencias Clave:** *Clicker Heroes* (vida enemiga exponencial por tramos, temporizador de jefes, oro proporcional a la vida) + *Path of Exile* (iLvl como determinante de Tiers).

**Documentos relacionados:** Core Loop, Árbol Pasivo, Loot y Equipamiento, Supervivencia y Defensa, Progreso Offline y Plataforma, Arquitectura Técnica.

**Hoja de balance:** *Balance — Conquer Infinity (Vertical Slice Guerrero)* (Claude Sheets: https://claude.ai/artifact/JcdCGBUq4LgCDeTDx3F95S).

> **Estado:** Los valores numéricos de este documento son **valores iniciales de diseño**. La calibración de la *vertical slice* se mantiene en la hoja de balance (ver §9).

## 1. Decisiones de Diseño Cerradas

| Decisión | Resolución |
| :--- | :--- |
| **Duración de una *run* temprana** | $30$–$60$ minutos hasta el muro. Las *runs* se alargan progresivamente en el *mid/late game*. |
| **Primer muro (1.ª *run*)** | Zona **$\sim 100$–$150$**, tras superar $1$–$2$ Jefes de Área y conocer la Forja Básica ($30$–$45$ min). |
| **Nivel de personaje** | **Sin tope.** El coste exponencial de cada rango actúa como freno natural. |
| **Árbol completo** | Al completar una rama se desbloquean **Nodos de Maestría** de rangos ilimitados. |
| **Requisito de nivel del equipo** | **Eliminado.** Todo objeto del Alijo es equipable desde el primer segundo de cada *run*. |
| **iLvl** | **`iLvl = zona de caída`** ($1$–$3000$). Solo determina los Tiers de afijos y las estadísticas base. |
| **Primigenios de *Item Level 1*** | **Eliminados del diseño.** Sin requisito de nivel de equipo, su ventaja deja de existir. |
| **Puntos de Clase por Prestigio** | Dependen de la **zona máxima alcanzada** mediante una curva creciente. |
| **Clase de la *vertical slice*** | **Guerrero.** |
| **Alcance de la *vertical slice*** | **Zonas $1$–$200$** (ampliado desde $1$–$150$ para validar $3$ *runs*). |
| ***Embestida*** | $-1$ enemigo por zona cada $2$ rangos (mín. $5$), **solo en zonas hasta la zona máxima histórica**. |
| ***Marcha del Conquistador*** | **De cuenta y automática**: $+1$ rango por cada $50$ zonas de zona máxima histórica; $+10$ zonas de inicio por rango. |
| **Tope offline** | **$4\text{ h}$** base. |

## 2. Escala de Zonas y Enemigos

### 2.1. Vida Enemiga por Tramos
La vida de los enemigos estándar crece de forma exponencial con un ritmo que se suaviza por tramos, para que las $3000$ zonas sean recorribles:

`Vida(z) = Vida(z_inicio_tramo) · g_tramo^(z − z_inicio_tramo)`

| Tramo | Zonas | `g` (crecimiento por zona) | La vida se duplica cada… |
| :--- | :--- | :--- | :--- |
| **Inicial** | $1$ – $150$ | $1,18$ | $\sim 4$ zonas |
| **Medio** | $151$ – $500$ | $1,10$ | $\sim 7$ zonas |
| **Profundo** | $501$ – $3000$ | $1,06$ | $\sim 12$ zonas |

* **Orden de magnitud orientativo:** $\sim 10^{10}$ en la zona $150$, $\sim 10^{25}$ en la zona $500$ y $\sim 10^{88}$ en la zona $3000$. Combinado con los multiplicadores del jugador, **obliga a usar un tipo `BigNumber` (mantisa + exponente)** en todo el código de combate y economía.
* **Daño enemigo** (`DPS_enemigo(z)`, `Golpe_enemigo(z)`) y **Referencia Defensiva** `Ref(z)` (doc. Supervivencia) usan la misma curva.

### 2.2. Ritmo de Oleada
* **Enemigos por zona:** $10$ derrotas para avanzar a la siguiente zona (reducibles a $5$ con *Embestida* en zonas ya exploradas).
* **Tiempo mínimo por enemigo:** $1\text{ s}$ (ritmo máximo de aparición).
* **Objetivo de ritmo temprano:** $1$–$2\text{ s}$ por enemigo en zona "al día" $\rightarrow$ $\sim 15$–$20\text{ s}$ por zona $\rightarrow$ zona $50$ en $\sim 12$–$15$ minutos de la primera *run*.

### 2.3. Multiplicadores de Encuentro

| Encuentro | Vida | Temporizador (*DPS check*) | Notas |
| :--- | :--- | :--- | :--- |
| **Oleada estándar** | $\times 1$ | — | Modelo agregado (doc. Supervivencia §5.1). |
| **Minijefe (cada 10)** | $\times 5$ | — | Golpes medianos. Recompensa (Oro y XP) $\times 5$. |
| **Jefe de Área (cada 50)** | $\times 10$ | $30\text{ s}$ | Fase de clic hasta la primera victoria de la cuenta. Recompensa (Oro y XP) $\times 10$. |
| **Jefe Maestro (cada 500)** | $\times 25$ | $60\text{ s}$ ($3$ fases) | Incluye Golpe Devastador. |

* **Recompensas:** cada encuentro multiplica el Oro y la XP de un enemigo estándar de su zona por el mismo factor que su vida.
* Agotar el temporizador cuenta como **derrota** (flujo único del doc. Supervivencia §6).
* **Hallazgo de la hoja de balance:** con estos valores, **el muro de cada *run* cae siempre en un Jefe de Área** (el temporizador es el control que frena), de modo que cada *run* avanza un tramo de $50$ zonas.

### 2.4. Techo de Velocidad y Aceleradores de Avance
* **Problema detectado:** Con el tiempo mínimo de $1\text{ s}$ por enemigo, recorrer $50$ zonas nunca baja de $\sim 8$ minutos, por fuerte que sea el personaje. Repetir desde la zona $1$ hasta zonas profundas tras cada Prestigio sería inviable (ej. volver a la zona $2000$ llevaría $5\text{ h}+$).
* **Solución:**
  * ***Marcha del Conquistador*** (progresión de cuenta, automática): $+1$ rango por cada $50$ zonas de zona máxima histórica; $+10$ zonas de inicio por rango (el salto efectivo ronda el $20\%$ de la zona máxima; tope de seguridad del $50\%$). Solo salta Jefes de Área ya vencidos en la cuenta y sin su cofre de primera victoria; el jugador elige la zona de inicio (doc. Árbol Pasivo §6).
  * ***Embestida*** (Árbol Pasivo, por *run*): $-1$ enemigo por zona cada $2$ rangos, de $10$ a $5$, **solo en zonas ya exploradas**. Acelera el tramo repetido sin alterar el ritmo de las zonas nuevas ni las recompensas por unidad de tiempo (doc. Árbol Pasivo §3.1.1).
* **Efecto en la hoja:** la *run* 2 alcanza la zona $50$ en $\sim 3,4$ min y la *run* 3 en $\sim 2,5$ min (frente a $8,2$ min sin aceleradores), manteniendo los tiempos totales dentro del objetivo.

## 3. Experiencia, Nivel y Árbol

### 3.1. Coste por Rango
`Coste_XP(n) = C0 · r^n`, donde `n` es el número de rangos ya asignados en la *run* actual (incluye Nodos de Maestría).

### 3.2. XP por Enemigo
`XP(z) = X0 · gx^(z − 1)`, con el mismo esquema de tramos que la vida: `X0` es la XP de un enemigo de la zona $1$ (igual que `Vida(1)` es la vida base).

### 3.3. Relación Zona $\rightarrow$ Nivel
Como coste y ganancia son ambos exponenciales, el **nivel crece de forma aproximadamente lineal con la zona**:

`Nivel(z) ≈ z · ln(gx) / ln(r)`

* **Objetivo inicial:** $\sim 1,5$ niveles por zona en el tramo $1$–$150$, decreciendo en tramos posteriores (se ajusta `gx` por tramo).
* Los Nodos Generales (*Erudición Arcana*) y la Ascendencia desplazan esta relación hacia arriba.

### 3.4. Usos del Nivel de Personaje
Al eliminarse el requisito de equipo, el nivel queda como:
1. Indicador de rangos asignados en la *run*.
2. Fuente de **Precisión** base (doc. Supervivencia §7).
3. Base del coste exponencial del árbol.

### 3.5. Nodos de Maestría (Rangos Ilimitados)
* **Desbloqueo:** Al asignar todos los rangos de una de las $3$ ramas de clase.
* **Efecto:** Rangos ilimitados de bonificación pequeña y temática de la rama (ej. `+1 % Daño Físico`, `+1 % Escudo de Energía`, `+0,5 % DPS al Clic`).
* **Coste:** Sigue la misma curva `Coste_XP(n)`; nunca rompe el freno exponencial.
* **Persistencia:** Se reinician con el Prestigio como el resto del Árbol de Clase (incluidos en las plantillas de auto-asignación).

## 4. Equipo, iLvl y Persistencia

* **`iLvl = zona de caída`.** Determina el rango de Tiers posibles (T10 $\rightarrow$ T1, según la tabla de Crafteo §3.2) y el valor de las estadísticas base defensivas, que escalan con `Ref(iLvl)`.
* **Sin requisito de nivel:** Todo el contenido del Alijo es equipable al instante tras un Prestigio. El equipo es el **principal arrastre de poder entre *runs***, junto con la Ascendencia.
* **Consecuencia de diseño:** Las primeras zonas de cada *run* se atraviesan muy rápido con el equipo guardado; el muro lo marca la relación entre la curva de vida enemiga y el poder combinado de equipo + árbol + Ascendencia.
* **Obsolescencia defensiva:** Como las defensas base escalan con `Ref(iLvl)`, una pieza de iLvl $200$ mitiga cada vez menos a medida que el jugador supera la zona $200$, incentivando renovar bases (doc. Supervivencia §1).

## 5. Oro y Sumideros

* **Oro por enemigo:** Proporcional a la vida del enemigo (`Oro(z) ≈ Vida(z) / k_oro`), para que los costes en oro escalen con la profundidad.
* **Tienda de Apuestas:** `Coste(z_max) = G0 · gg^z_max`, basado en la zona máxima de la *run* actual.
* **Forja:** Coste base por rareza e iLvl, multiplicado por el contador de intentos del objeto (doc. Crafteo §2.2).
* **Nodos Generales:** Coste dual Oro + XP con curva exponencial propia por nodo (incluye el nodo *Vigilia* de eficiencia offline, doc. Progreso Offline §2.2).

## 6. Prestigio: Puntos de Clase

`Puntos_de_Clase = floor( (z_max / 10)^1,5 )`

| Zona máxima | Puntos (aprox.) |
| :--- | :--- |
| $100$ | $31$ |
| $150$ | $58$ |
| $300$ | $164$ |
| $500$ | $353$ |
| $1000$ | $1000$ |

* **Diseño:** El exponente $> 1$ hace que llegar más lejos compense más que prestigiar con frecuencia.
* **Zona mínima para prestigiar:** Zona $50$ (primer Jefe de Área derrotado en la *run*).
* Los costes de los nodos del Anillo de Ascendencia se calibran contra esta curva. *Marcha del Conquistador* no consume Puntos de Clase.

## 7. Objetivos de Ritmo (Validación)

| Hito | Objetivo |
| :--- | :--- |
| Primer Jefe de Área (zona $50$) | $12$–$15$ min de la 1.ª *run* |
| Primer muro / 1.er Prestigio | Zona $100$–$150$, $30$–$45$ min |
| Primeras *runs* posteriores | $30$–$60$ min cada una, superando la zona máxima anterior |
| Primer Jefe Maestro (zona $500$) | Por definir en la hoja de balance |

## 8. Puntos Pendientes

* **Ampliación del tope offline por hitos** y rangos de *Vigilia*: calibrar en la hoja de balance.
* **Costes de los nodos de Ascendencia Base** del Guerrero (*Coloso* / *Berserker*) en Puntos de Clase.
* *(Resuelto)* Referencias al requisito de nivel y a los Primigenios de *Item Level 1* eliminadas de Core Loop, Árbol Pasivo y Loot.

## 9. Balance para el Primer Desarrollo (Alcance Reducido)

> La hoja de balance modela **solo el alcance del primer desarrollo** (*vertical slice*). Los valores fuera de este alcance (zonas $200+$, Jefes Maestros, Forjas Maestra e Imperial, Compañero) se mantienen como provisionales hasta validar el núcleo.

### 9.1. Alcance de la *Vertical Slice*
* **Clase: Guerrero** (Fuerza; Ira, Frenesí y Sangrado; Armadura + Bloqueo + Vida como capa defensiva; clic *Golpe Aplastante*).
* **Zonas $1$–$200$**, con Minijefes y Jefes de Área de las zonas $50$, $100$, $150$ y $200$ (incluida la fase de clic del primer encuentro) y el inicio del tramo medio de vida (zona $151+$).
* **Árbol Pasivo del Guerrero** reducido (las $3$ ramas con menos nodos, incluida la *Keystone* *Técnica Resuelta* y el nodo *Embestida*) + **Nodos Generales** + **Ascendencia Base** (*Coloso* / *Berserker*) + **Marcha del Conquistador** (cuenta).
* **Forja Básica** y **Catalizadores T10–T8**.
* **Loot:** rarezas Común, Mágico y Raro + **$\sim 10$ Únicos** (priorizando los de sinergia con el Guerrero); Tienda de Apuestas; Filtro de Botín.
* **Supervivencia** completa (sin resistencias) y **progreso offline** (tope $4\text{ h}$).
* **Primer Prestigio** funcional y $2$–$3$ *runs* posteriores.
* **Localización** inglés + español desde el inicio.

### 9.2. Calibración Inicial (resultados de la hoja)
> **Recalibración M4a:** con el loot real (drops, Tienda y afijos) el juego usa `W0 = 5` y coste base de Tienda $35$ en lugar del retraso fijo de $3$ zonas; ver Loot §8.5 y la hoja *Equipo*.

Parámetros principales (modelo original de la hoja): arma `W0 = 6`, `gw = 1,15` (tramo inicial), retraso del arma $3$ zonas, $+4\%$ de daño por rango del árbol, Ira/Frenesí $\times 1,25$, `C0 = 5`, `r = 1,12`, **$+4\%$ de daño por Punto de Clase**, daño enemigo $7\%$ de su vida por segundo, defensas base con el mismo crecimiento que `g`. Escenario: *Embestida* $0$ rangos en la Run 1 (sin efecto) y $10$ en las Runs 2 y 3; *Marcha* automática.

| | Run 1 | Run 2 | Run 3 |
| :--- | :--- | :--- | :--- |
| Zona de inicio | $1$ | $11$ | $21$ |
| Zona del muro | $100$ | $150$ | $200$ |
| Tiempo hasta el muro | $35,7$ min | $32,1$ min | $38,5$ min |
| Zona $50$ | $13,8$ min | $3,4$ min | $2,5$ min |
| Supera el muro anterior en | — | $7,5$ min | $10,7$ min |

* Los $8$ objetivos de validación de la hoja se cumplen.
* Con bases defensivas al día el ratio de supervivencia mínimo es $\sim 11$; con $\sim 12$ zonas de retraso en las bases el personaje muere (muro defensivo real).
* Una sesión offline completa ($4\text{ h}$ al $50\%$) aporta $\sim 23$–$30$ niveles en la zona anterior al muro (equivale a $2\text{ h}$ de juego activo).

### 9.3. Qué debe validar la hoja de balance
1. Los objetivos de ritmo del §7 (Jefe de Área $50$ en $12$–$15$ min, muro en zona $100$–$150$ en $30$–$45$ min).
2. Que cada *run* posterior al Prestigio supere la zona máxima anterior en $30$–$60$ min.
3. Que el `Sostenimiento` frente al `DPS_entrante_efectivo` genere un muro defensivo real si no se renuevan bases.
4. Que la economía de oro (Tienda de Apuestas + Forja + Nodos Generales) no sobre ni falte de forma sistemática.
5. Ganancias offline de una sesión completa frente a una sesión activa equivalente.
6. Que la Ira, el Frenesí y el tope de Sangrado del Guerrero (y su ampliación con la Ascendencia Base) aporten un salto de poder perceptible tras el primer Prestigio.
7. Que la probabilidad de farmeo de jefes ($\times 3$ / $\times 5$ de `P_normal`) resulte moderadamente atractiva sin desplazar al farmeo de oleadas.
8. Que *Marcha del Conquistador* y *Embestida* acorten de forma perceptible el tramo repetido de cada *run* sin anular el muro.
