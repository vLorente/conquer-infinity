# Game Design Document (GDD): Loot, Rarezas y Equipamiento

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Referencias Clave:** *Diablo 2*, *Path of Exile* (jerarquía de rarezas, afijos ofensivos, objetos únicos que alteran reglas, *gambling* de oro) + Progresión Incremental Controlada.

**Nota de Alcance:** Las mecánicas de modificación de afijos, catalizadores y recetas avanzadas se detallan en `06_sistema_de_crafteo_y_forjas.md`. Las estadísticas defensivas y su resolución, en `04_supervivencia_y_defensa.md`.

## 1. Sistema de Caída de Botín (Doble Tirada y Probabilidades)

Debido a que el jugador puede farmear una misma zona de manera indefinida, la generación de objetos está diseñada para que cada caída resulte significativa sin saturar el inventario. El sistema se resuelve en **dos tiradas independientes**:

### Tirada 1: Probabilidad de Drop Base (¿Cae equipo?)

Determina si el encuentro genera botín físico además del Oro y la Experiencia garantizados:

| Tipo de Encuentro | Frecuencia | Probabilidad Base de Drop | Recompensa de Equipo | 
| :--- | :--- | :--- | :--- | 
| **Zonas Estándar** | Zonas regulares | **Muy baja (**$1,5\%$ **base — `P_normal`)** *(escalable vía Veta de Fortuna)* | $1$ objeto aleatorio | 
| **Minijefes Intermedios** | Cada $10$ zonas *(10, 20, 30, 40...)* | **`P_normal` $\times 6,67$** *(*$10\%$ *base)*, **tope** $50\%$ | $1$ objeto aleatorio | 
| **Jefe de Área (1.ª victoria de la *run*)** | Cada $50$ zonas *(50, 100... 450)* | $100\%$ **garantizado** | **1 Cofre de Área** (contiene $2$ **objetos**) | 
| **Jefe de Área (Farmeo repetido)** | Cada $50$ zonas *(tras 1.ª victoria en la run)* | **`P_normal` $\times 3$** *(ej.* $4,5\%$ *base)* | **1 Cofre de Área** (contiene $2$ **objetos**) | 
| **Jefe Maestro (1.ª victoria de la *run*)** | Cada $500$ zonas *(500, 1000, 1500...)* | $100\%$ **garantizado** | **1 Cofre Maestro** (contiene $3$ **objetos** + bono de rareza y materiales de hito) | 
| **Jefe Maestro (Farmeo repetido)** | Cada $500$ zonas *(tras 1.ª victoria en la run)* | **`P_normal` $\times 5$** *(ej.* $7,5\%$ *base)* | **1 Cofre Maestro** (contiene $3$ **objetos** + bono de rareza y materiales de hito) | 

* **Tope de Minijefes:** El límite del $50\%$ asegura que el drop garantizado siga siendo exclusivo de la primera victoria contra un Jefe en cada *run*.
* **Farmeo de Jefes:** Compensa de forma moderada frente a las oleadas: más probabilidad por combate y cofres de varios objetos, a cambio de combates más largos.

### Tirada 2: Rareza y Tiers (¿Qué calidad tiene?)

*Solo se ejecuta cuando se supera la Tirada 1.* Evalúa el nivel de la zona (*Item Level*), los hitos de cuenta desbloqueados ($500, 1500$) y la estadística de **Hallazgo Mágico (*Magic Find*)** para asignar la rareza del objeto y los *Tiers* de sus afijos.

## 2. Economía de Run: Experiencia, Oro y Tienda de Apuestas (*Gambling*)

Todas las oleadas y jefes otorgan **Experiencia (XP)** y **Oro** de forma garantizada, asegurando progreso constante incluso cuando no cae equipo:

* **Experiencia (XP):** Se invierte en subir de nivel las **habilidades pasivas de la clase activa** durante la *run* y como requisito parcial para los Nodos Generales.
* **Oro:** Se utiliza en la **Tienda de Apuestas (*Gambling*)**, en la Forja y como requisito parcial para los Nodos Generales.
* **Tienda de Apuestas (*Gambling*):** Permite gastar oro para comprar objetos sin identificar de una **ranura específica** (Arma, Mano Secundaria, Casco, Pechera, Guantes, Botas, Amuleto o Anillo). El coste y el nivel del objeto escalan según la zona máxima alcanzada en la *run* actual, ofreciendo una vía dirigida para cubrir huecos débiles del equipo y buscar piezas Raras o Únicas.

## 3. Ranuras de Equipo, Compañero y Persistencia entre Prestigios

El personaje dispone de **9 ranuras equipables** divididas en tres categorías funcionales:

* **Ofensivas (2 ranuras):** Arma Principal y Mano Secundaria (Escudo, Carcaj, Orbe Arcano o Segunda Daga).
* **Defensivas (4 ranuras):** Casco, Pechera, Guantes y Botas.
* **Joyería (3 ranuras):** Amuleto y 2 Anillos.

### Reglas del Alijo (*Stash*), *Item Level* y Compañero

* **Persistencia Total:** Todo el equipo almacenado en el Alijo compartido **se conserva intacto tras ejecutar un Prestigio** o al cambiar de clase.
* **Sin Requisito de Nivel:** Ninguna pieza exige nivel de personaje. Todo el Alijo es **equipable desde el primer segundo** de cada *run*.
* ***Item Level*:** Cada pieza cae con **`iLvl = zona de caída`**, que determina el Tier máximo de sus afijos (ver Crafteo §3.2) y el valor de sus estadísticas base defensivas.
* **Equipamiento del Compañero (Post-Zona 2500):** Al desbloquear el compañero en el nivel $2500$, el jugador puede equipar un segundo set de piezas desde el mismo Alijo compartido para vestir a la clase acompañante, multiplicando el valor de conservar equipo de alto nivel para todos los arquetipos.
* **Simplificación Defensiva:** Las estadísticas de supervivencia (Vida máxima, Armadura, Evasión, Escudo de Energía y Probabilidad de Bloqueo en escudos) existen **únicamente como estadística base** en las piezas defensivas y escudos, y escalan con el iLvl. Ningún afijo aleatorio otorga estadísticas defensivas, obligando al jugador a renovar sus bases conforme escala de zona.

## 4. Jerarquía de Rarezas y Estructura de Afijos

Los objetos aleatorios nacen con un máximo de **4 afijos exclusivamente ofensivos** ($2$ Prefijos y $2$ Sufijos), pudiendo alcanzar hasta **$5$ afijos** en el *endgame* mediante la **Forja Imperial (Nivel 3000)**.

| Rareza | Color | Estructura de Afijos | Rol en la Progresión | 
| :--- | :--- | :--- | :--- | 
| **Común** | Blanco | Solo base + implícito fijo | Equipo inicial y fuente de *Polvo de Forja* al desmantelarse. | 
| **Mágico** | Azul | **1 Prefijo + 1 Sufijo** | Mejoras rápidas y directas durante el avance temprano. | 
| **Raro** | Amarillo | **2 Prefijos + 2 Sufijos** *(Ampliable a `3+1`/`1+3` en Nv. 1000 y a **5 afijos** en Nv. 3000)* | El núcleo del *theorycrafting* ofensivo y el techo máximo de poder en el *late game*. | 
| **Único / Reliquia** | Naranja | Afijos fijos especiales | Piezas con nombre propio que alteran mecánicas de clase o clic. | 
| **Primigenio** | Carmesí | Únicos ascendidos *(De clase en Nv. 500; Transversales en Nv. 1500)* | Piezas definitorias de *endgame* que rompen reglas de clase. | 

### Pool de Afijos Ofensivos y Sistema de Tiers

* **Prefijos (Escalado Bruto y Topes de Clase):**
  * Daño plano añadido (Físico, Elemental o Veneno).
  * `%` de Daño aumentado (Físico, Hechizos, Proyectiles o Daño en el Tiempo).
  * Atributo principal (`+X` Fuerza, Inteligencia, Destreza o Agilidad).
  * Modificadores de límite de clase (`+X` al máximo de cargas de Veneno, `+X` Ira máxima, `+X` Proyectiles adicionales).
* **Sufijos (Multiplicadores, Ritmo y Sinergia de Clic):**
  * Velocidad de ataque / Velocidad de lanzamiento de hechizos.
  * Probabilidad de Golpe Crítico y Multiplicador de Daño Crítico.
  * `%` de DPS total añadido al daño de Clic (clave para Jefes de Área y Maestros).
  * Reducción de tiempo de reutilización (*Cooldown Reduction*).
* **Hallazgo Mágico (*Magic Find*):** **No forma parte del *pool* de afijos aleatorios.** Solo se obtiene como efecto fijo de objetos **Únicos** y **Primigenios** (ej. *Mitones del Carroñero*) y mediante el Nodo General *Ojo del Tasador*.
* **Tiers (T10 a T1):** El rango numérico de cada afijo escala según el *Item Level* del objeto, siendo **Tier 1** el rango máximo. El Tier máximo por iLvl sigue la tabla del documento de Crafteo (§3.2).

## 5. Catálogo de Equipo Único (5 Piezas por Ranura)

Los objetos Únicos poseen estadísticas base fijas y efectos especiales diseñados para cambiar las reglas de combate o crear sinergias entre clases y clics.

### 5.1. Arma Principal
1. **Quebrantacráneos del Titán (Maza):** Tu velocidad de ataque base se fija en $1,0\text{ ataques/seg}$, pero todo el exceso de velocidad de ataque se convierte en Multiplicador de Daño Físico y de Clic.
2. **Susurro del Vacío (Daga):** Tus ataques básicos no infligen daño directo; en su lugar aplican $2$ cargas de Veneno y tus clics detonan un $15\%$ del veneno acumulado sin consumirlo.
3. **Arco de los Mil Ecos (Arco):** Cada vez que un proyectil impacta en un jefe, tiene un $25\%$ de probabilidad de disparar una copia gratuita desde el lado opuesto.
4. **Cetro de la Singularidad (Vara):** Tus hechizos pasivos tienen el doble de tiempo de reutilización, pero lanzan $3$ copias simultáneas en cascada.
5. **Filo del Martillo Compulsivo (Espada):** Cada clic en fase de jefe otorga un $+2\%$ de daño total acumulable durante $3\text{ segundos}$ (hasta $100$ cargas).

### 5.2. Mano Secundaria
1. **Égida de Espinas Negras (Escudo):** Suma el $35\%$ de la armadura total de todo tu equipo como daño físico plano a tus ataques pasivos y clics.
2. **Carcaj de Plumas Espectrales (Carcaj):** $+2$ Proyectiles adicionales. Tus invocaciones y trampas heredan el $100\%$ de tu probabilidad de golpe crítico.
3. **Orbe del Caos Elemental (Orbe):** Cada lanzamiento de hechizo pasivo rota aleatoriamente el elemento del siguiente, otorgando un $+60\%$ de daño elemental al cambiar de tipo.
4. **Colmillo Gemelo (Daga Secundaria):** $+2$ al límite máximo de cargas de Veneno. Al alcanzar $5$ Puntos de Combo, el siguiente clic golpea tres veces.
5. **Relicario del Ritmo Eterno (Foco):** Si no has recibido daño en los últimos $4\text{ segundos}$, tu daño de clic se duplica.

### 5.3. Casco
1. **Corona del Teórico Loco:** Aumenta un $+40\%$ el efecto de todos los **Nodos Notables de tu Árbol Pasivo de Clase**, pero reduce un $20\%$ tu defensa base total.
2. **Capucha del Acechador Nocturno:** Entrar en *Sigilo* otorga un $+150\%$ de multiplicador crítico durante $2\text{ segundos}$ y aplica una *Marca de Presa* automática.
3. **Yelmo de la Furia Ciega:** $+25$ al límite máximo de Ira. Al alcanzar el máximo de Ira, lanzas automáticamente una onda de choque física cada segundo.
4. **Diadema de Escarcha Perpetua:** Los enemigos afectados por *Congelación* reciben un $+50\%$ de daño adicional de todas tus fuentes de daño en el tiempo (*DoT*).
5. **Visera del Ojo Clínico:** Los golpes críticos tienen un $20\%$ de probabilidad de activar los efectos *On-Hit* de tus clics de forma automática.

### 5.4. Pechera
1. **Coraza del Coloso Imparable:** Convierte el $100\%$ de tu Evasión en Armadura. Por cada $500$ puntos de Armadura base, ganas un $+5\%$ de daño físico aumentado.
2. **Túnica de los Tres Soles:** Permite acumular $1$ estado elemental adicional sobre el límite actual de tu Hechicera.
3. **Jubón de Piel de Víbora:** $+3$ al límite máximo de cargas de Veneno. El daño de veneno inflige daño un $30\%$ más rápido.
4. **Cota del Guardabosques Real:** $+1$ al límite máximo de trampas o compañeros activos. Tus flechas perforan hasta $2$ enemigos adicionales.
5. **Manto del Asceta:** Si no tienes ninguna pieza de joyería equipada con afijos de velocidad de ataque, tu daño base total se multiplica por $1,8$.

### 5.5. Guantes
1. **Guanteletes del Clic Frenético:** Durante las fases de clic de los jefes, cada $10$ clics realizados en menos de $2\text{ segundos}$ provocan una explosión equivalente al $300\%$ de tu DPS.
2. **Garras de Sangre Seca:** $+2$ al límite máximo de cargas de Sangrado. Los enemigos sangrando reciben un $+25\%$ más de daño físico.
3. **Manoplas de Tejido Arcano:** Cada clic reduce el tiempo de reutilización de tus habilidades pasivas un $50\%$ adicional al valor base.
4. **Guantes de Puntería Letal:** Convierte el exceso de Probabilidad de Crítico por encima del $100\%$ en Multiplicador de Daño Crítico a razón de $1:2$.
5. **Mitones del Carroñero:** $+50\%$ Hallazgo Mágico (*Magic Find*). Derrotar a un minijefe otorga un $+30\%$ de velocidad de ataque durante $8\text{ segundos}$.

### 5.6. Botas
1. **Grebas de la Carga Implacable:** Al entrar en una nueva zona, tus primeros $3\text{ segundos}$ de combate tienen un $+100\%$ de velocidad de ataque y lanzamiento.
2. **Botas de Paso Sombrío:** Aumenta un $+25\%$ la frecuencia con la que el Bandido entra en *Sigilo* y otorga un $+40\%$ de daño mientras está oculto.
3. **Escarpines del Cazador Errante:** Cada $5$ proyectiles disparados, invocas automáticamente una trampa gratuita bajo el enemigo con más vida.
4. **Sandalias de Flujo Etéreo:** Tus hechizos pasivos tienen un $15\%$ de probabilidad de no activar su tiempo de reutilización al lanzarse.
5. **Botas de Hierro Pesado:** Reduce tu velocidad de ataque un $15\%$, pero duplica el daño de tus efectos de Sangrado y Espinas.

### 5.7. Amuleto
1. **Corazón del Infinito:** Todos los modificadores de límites de clase de tu equipo (`+X` cargas de veneno, ira, proyectiles) aumentan su valor en $+1$.
2. **Colgante de la Estrella Binaria:** Tus golpes críticos aplican tanto *Quemadura* como *Electrocución* sin importar el tipo de daño base del ataque.
3. **Talismán del Verdugo:** Infliges un $+100\%$ de daño total contra jefes de área y jefes maestros que estén por debajo del $30\%$ de su vida.
4. **Amuleto de la Sangre Antigua:** Tus clics aplican $1$ carga de Sangrado y $1$ carga de Veneno simultáneamente.
5. **Ojo de la Omnisciencia:** Tu atributo principal otorga un $+50\%$ adicional de su bonificación base a todas tus estadísticas ofensivas.

### 5.8. Anillo
1. **Sello del Bucle Eterno:** Cada vez que detonas Puntos de Combo o consumes Ira máxima, recuperas instantáneamente el $30\%$ del recurso gastado.
2. **Sortija de la Resonancia Pura:** El efecto de *Resonancia* elemental aumenta un $+40\%$ su multiplicador de daño recibido por el enemigo.
3. **Anillo del Enjambre:** Por cada compañero o trampa activa en pantalla, ganas un $+15\%$ de velocidad de ataque y un $+10\%$ de daño de clic.
4. **Aro de la Ruptura Crítica:** Los golpes críticos de tus habilidades pasivas añaden un $10\%$ de tu multiplicador crítico al daño de tus clics durante $4\text{ segundos}$.
5. **Banda del Coleccionista:** Ganas un $+8\%$ de daño total por cada pieza de equipo Único que lleves equipada en este momento.

## 6. Equipo Primigenio (Post-500 y Post-1500)

### 6.1. Primigenios Exclusivos de Clase (Desbloqueo en Zona 500)
Solo pueden caer tras derrotar al **Primer Jefe Maestro (zona 500)** y poseen restricción de clase *(eliminable posteriormente mediante la Forja Maestra en el nivel 1000)*:

* **Guerrero — *Devastador del Trono de Sangre* (Mandoble a dos manos):**
  * *Efecto Primigenio:* Tu Ira máxima pasa a ser ilimitada y nunca decae. Por cada $100$ puntos de Ira acumulados, tus clics y ataques pasivos aplican $5$ cargas adicionales de Sangrado de forma simultánea y convierten el $100\%$ de tu Armadura base en Daño Crítico plano.
* **Hechicera — *Códice del Cataclismo Astral* (Orbe Arcano):**
  * *Efecto Primigenio:* Elimina el tiempo de reutilización base de todos tus hechizos pasivos (limitados únicamente por tu velocidad de lanzamiento). Cada clic lanza simultáneamente los $3$ hechizos elementales principales y aplica *Resonancia* con un $+200\%$ de efectividad.
* **Explorador — *Arco Largo del Horizonte Infinito* (Arco):**
  * *Efecto Primigenio:* Tus proyectiles no tienen límite de rebotes ni de perforación. Cada vez que un proyectil golpea a un objetivo con *Marca de Presa*, se divide en $2$ flechas nuevas (hasta un máximo de $50$ proyectiles en pantalla por disparo) y tus mascotas heredan el $250\%$ de tu daño de arma.
* **Bandido — *Aguijón de la Muerte Silenciosa* (Daga):**
  * *Efecto Primigenio:* Tus cargas infinitas de Veneno infligen daño cada $0,1\text{ segundos}$ en lugar de cada segundo. Cada clic en fases de jefe aplica $25$ cargas de Veneno instantáneas y detona un $50\%$ del daño total acumulado sin eliminar las cargas activas.

### 6.2. Primigenios Transversales (Desbloqueo en Zona 1500)
Al derrotar al **Jefe Maestro de la Zona 1500**, se incorporan al *pool* Primigenio los **Primigenios Transversales de Clase**: piezas carmesíes equipables por cualquiera de los cuatro arquetipos sin necesidad de Forja Maestra, centradas en sinergias globales (como bonificaciones masivas al daño de clic, multiplicadores por cantidad de Primigenios equipados, Hallazgo Mágico o sinergias entre el personaje principal y el Compañero).

## 7. Filtro de Botín (*Loot Filter*) y Auto-Reciclaje

Para facilitar la gestión del inventario durante el farmeo continuo (también durante el progreso offline), el juego incorpora un **Filtro de Botín automatizado**:

* **Auto-Desmantelamiento:** Todo objeto que caiga y no cumpla las reglas configuradas por el jugador se desmantela automáticamente al instante, convirtiéndose en materiales de forja (*Polvo*, *Esencias* o *Esquirlas*) o en oro.
* **Criterios de Filtrado:** El jugador puede establecer reglas por rareza mínima, nivel de objeto (*Item Level*), ranura específica y presencia de afijos o *Tiers* mínimos deseados (vital a partir del nivel $3000$ para capturar bases Raras óptimas destinadas a la Forja Imperial).

### 7.1. Reglas de la *Vertical Slice* (M4b)
Un único filtro por cuenta (se conserva entre prestigios). Un objeto se **conserva** solo si cumple **todos** los criterios activos:

| Criterio | Regla | Por defecto |
| :--- | :--- | :--- |
| **Rareza mínima por tipo** | Cada tipo de objeto (arma, escudo, casco, pechera, guantes, botas, amuleto, anillo) tiene su rareza mínima: Común, Mágico, Raro o Único. Los Únicos siguen las reglas como la rareza más alta. | Común en todos |
| **iLvl** | `iLvl ≥ zona más alta de la cuenta − N`, con `N` elegido por el jugador. | Desactivado |
| **Afijos deseados** | El jugador marca afijos; el objeto debe tener **al menos uno** de ellos con un *Tier* igual o mejor que el *Tier* mínimo elegido (T10, T9 o T8). Sin afijos marcados no se filtra por afijo (un Común nunca cumple si hay afijos marcados). | Ninguno marcado (Tier mínimo T10) |

* **Alcance:** solo **drops y cofres** (también el farmeo agregado y el offline). Lo comprado en la Tienda de Apuestas siempre entra al Alijo.
* **Auto-equipar:** el filtro decide primero; solo un objeto conservado puede equiparse automáticamente.
* Los valores por defecto conservan todo: una cuenta nueva o migrada nunca pierde objetos sin haber configurado el filtro.

### 7.2. Materiales de Desmantelado (M4b)
Desde el M4b **desmantelar no da oro**: todo objeto desmantelado (por el filtro, con el botón o por Alijo lleno) da materiales de forja, que se guardan en la cuenta y **se conservan entre prestigios**. Hasta la Forja (M5) solo se acumulan.

| Rareza | Material | Cantidad |
| :--- | :--- | :--- |
| Común | Polvo de Forja | $1$ |
| Mágico | Polvo de Forja | $3$ |
| Raro | Esencia Cristalina | $1$ |
| Único | Esquirla de Reliquia | $1$ |

## 8. Valores de la *Vertical Slice* (M4a)

Concreción del núcleo de loot para el Guerrero (zonas $1$–$200$). Los números viven en `data/source/*.csv` y en la hoja de balance.

### 8.1. Bases de Equipo
| Base | Ranura | Estadística base |
| :--- | :--- | :--- |
| **Espada de Guerrero** | Arma | Daño del arma: `W0 · gw^(iLvl − 1)` |
| **Escudo de Cometa** | Mano secundaria | $20\%$ de la Armadura del set + **$20\%$ de Bloqueo** |
| **Yelmo de Hierro** | Casco | $20\%$ de la Armadura y $25\%$ de la Vida del set |
| **Coraza de Hierro** | Pechera | $30\%$ de la Armadura y $35\%$ de la Vida del set |
| **Guanteletes de Hierro** | Guantes | $15\%$ de la Armadura y $20\%$ de la Vida del set |
| **Grebas de Hierro** | Botas | $15\%$ de la Armadura y $20\%$ de la Vida del set |
| **Amuleto de Hueso** / **Anillo de Hierro** | Joyería | Sin estadística base (solo afijos) |

* El "set" es la curva de defensas de la hoja (`Arm0`, `L0`, crecimiento `gd`) evaluada en el iLvl de cada pieza.
* **Equipo inicial:** toda cuenta nueva recibe un set **Común de iLvl 1** (arma, escudo y las 4 piezas defensivas). Los Comunes no tienen afijos ni implícito en la *slice*.

### 8.2. Rareza
| Fuente | Común | Mágico | Raro | Único (M4b) |
| :--- | :--- | :--- | :--- | :--- |
| **Drops** | $60\%$ | $30\%$ | $9\%$ | $1\%$ |
| **Tienda de Apuestas** | $50\%$ | $35\%$ | $13\%$ | $2\%$ |

Hasta el M4b el Raro tenía $10\%$ en drops y $15\%$ en la Tienda; el Único toma su peso del Raro.

### 8.3. Afijos de la *Slice* (Tiers T10–T8, iLvl $1$–$249$)
Solo afijos que ya tienen efecto en el juego. Los de crítico, Ira y Sangrado llegan con las mecánicas del Guerrero (M4b).

| Afijo | Tipo | T10 | T9 | T8 |
| :--- | :--- | :--- | :--- | :--- |
| **Daño físico añadido** (fracción del daño de arma de su iLvl) | Prefijo | $4$–$8\%$ | $8$–$12\%$ | $12$–$16\%$ |
| **`%` Daño físico aumentado** | Prefijo | $4$–$8\%$ | $8$–$12\%$ | $12$–$16\%$ |
| **`+` Ira máxima** (M4b) | Prefijo | $5$–$10$ | $10$–$15$ | $15$–$20$ |
| **`%` Daño de Sangrado** (M4b) | Prefijo | $8$–$16\%$ | $16$–$24\%$ | $24$–$32\%$ |
| **`%` Velocidad de ataque** | Sufijo | $2$–$4\%$ | $4$–$6\%$ | $6$–$8\%$ |
| **`%` del DPS añadido al clic** | Sufijo | $2$–$4\%$ | $4$–$6\%$ | $6$–$8\%$ |
| **Probabilidad de crítico** (puntos, M4b) | Sufijo | $1$–$2$ | $2$–$3$ | $3$–$4$ |
| **`%` Multiplicador crítico** (M4b) | Sufijo | $5$–$10\%$ | $10$–$15\%$ | $15$–$20\%$ |

* El Tier se elige al azar entre los que permite el iLvl y el valor al azar dentro del Tier.
* **Multiplicador global de afijos:** los valores tirados se multiplican por `affix_value_mult` ($0,5$ en la calibración actual), palanca de balance de la hoja.

### 8.4. Drops, Cofres y Tienda
* **Drops:** `P_normal` $1,5\%$; Minijefe $\times 6,67$ (tope $50\%$); Jefe de Área: cofre de $2$ objetos garantizado en la 1.ª victoria de la *run*, después `P_normal` $\times 3$. Cada objeto cae con ranura al azar e `iLvl = zona`.
* **Tienda de Apuestas:** `Coste = 35 · 1,18^(z_max − 1)` (tramo inicial) con `z_max` = zona más alta de la *run*; el objeto sale con `iLvl = z_max`.
* **Alijo:** capacidad $100$. Si se llena, se desmantela el objeto nuevo (o el que reemplazó al equiparse).
* **Desmantelar:** en el M4a daba oro (Común $5\%$, Mágico $10\%$, Raro $20\%$, Único $40\%$ del coste de apuesta de su iLvl). Desde el M4b da materiales de forja en lugar de oro (§7.2).
* **Equipar mejoras automáticamente** (opción del jugador, **desactivada por defecto**): compara el objeto nuevo con el equipado mediante `log(DPS potencial) + log(Vida efectiva frente a las oleadas)` y lo equipa si mejora.

### 8.5. Calibración (M4a)
Parámetros: `W0 = 5` (antes $6$), coste base de la Tienda $35$ (antes $100$), `affix_value_mult = 0,5`.

Con el bot de los tests de balance (compra en la Tienda la ranura de menor iLvl, equipa mejoras y reintenta los jefes cada $30\text{ s}$) y **8 semillas**, el loot introduce mucha varianza en la primera *run*:

* **Zona $50$:** entre $11,8$ y $21,4$ min (mediana ~$16$).
* **Muro** (regla de la hoja: $180\text{ s}$ sin avanzar): $3$ partidas en el Jefe $100$ a los ~$40$ min, $1$ en el Jefe $50$ a los $17$ min y $4$ que superan el $100$ y avanzan despacio hasta la zona ~$150$ en $75$–$90$ min.

**Decisión:** se acepta la varianza por ahora. Los tests comprueban la **mediana** con márgenes amplios (zona $50$ en $12$–$18$ min, muro en las zonas $100$–$150$) y la recalibración fina queda para el M8 (playtest).

La hoja de balance modela el equipo en la pestaña **Equipo** con valores medios: apuestas por zona ($1,43$), drops por zona ($0,16$), retraso medio del equipo (~$2,8$ zonas) y multiplicador medio de afijos al DPS (~$\times 1,40$), con un **ajuste medido** de $0,8$. Con él da zona $50$ en $14,4$ min y muro en la zona $100$ a los $37,4$ min: describe una partida media, no la dispersión de las partidas reales.

### 8.6. Calibración (M4b, mecánicas del Guerrero)
Sin cambios de parámetros respecto al M4a. Las mecánicas del Guerrero (Clases §2) sustituyen el $\times 1,25$ fijo de Ira/Frenesí por un DPS esperado base de **~$\times 1,34$** (Frenesí $\times 1,24$, críticos $\times 1,025$ y Sangrado ~$\times 1,06$). Los $4$ afijos nuevos, en cambio, diluyen el *pool*: la mitad de los afijos tirados ya no son de daño directo.

**Bot de balance:** recuerda el iLvl al que compró cada tipo de objeto y no vuelve a comprarlo hasta superar ese nivel. Sin esa memoria, la joyería sin afijos útiles nunca se equipaba, el anillo seguía siendo la ranura de menor iLvl y el bot gastaba todo el oro en anillos.

Resultado con $8$ semillas:
* **Zona $50$:** entre $14,4$ y $17,9$ min (mediana ~$15,8$).
* **Muro:** $7$ partidas en el Jefe $150$ a los $71$–$79$ min y $1$ en el Jefe $100$ a los $36$ min (mediana: zona $150$, el límite alto del objetivo).

La varianza baja respecto al M4a. El muro queda en el borde alto del rango; la recalibración fina sigue reservada al M8.

### 8.7. Únicos de la *Slice* (M4b)
$10$ Únicos del catálogo (§5) con sinergia con el Guerrero, al menos uno por ranura. Lista cerrada: el arte (épica de arte, iconos de $32 \times 32$) parte de ella.

**Reglas comunes:**
* **Rareza Única:** pesos en §8.2. Cuando sale Único se elige uno al azar entre los de la ranura tirada; si la ranura no tiene ninguno, el objeto baja a Raro.
* **Base:** cada Único usa la base de su ranura (§8.1) con su estadística base al iLvl del objeto (daño de arma, Armadura, Vida, Bloqueo).
* **Afijos fijos:** $2$ prefijos + $2$ sufijos fijos por Único, siempre con el **valor máximo del Tier más alto** que permite su iLvl (multiplicado por `affix_value_mult`, como cualquier afijo).
* **Desmantelar:** $40\%$ del coste de apuesta de su iLvl.
* **Modelo agregado** (saltos y *offline*): los efectos permanentes entran en el DPS esperado. Los que dependen de los clics (Filo del Martillo Compulsivo, Guanteletes del Clic Frenético), del cambio de zona (Grebas) o de los jefes (Talismán) no cuentan, porque el modelo agregado solo farmea oleadas sin clics. Las Garras estiman la parte de golpes sobre enemigos que sangran a partir del tiempo medio de muerte: el agregado queda ~$1$ punto por encima de los golpes reales con un $5\%$ de crítico y ~$1,6$ puntos con un $25\%$, además del sesgo propio del Sangrado.

| Único | Ranura (base) | Efecto en la *slice* | Prefijos | Sufijos |
| :--- | :--- | :--- | :--- | :--- |
| **Filo del Martillo Compulsivo** | Arma (Espada) | Cada clic sobre un jefe da $+2\%$ de daño total (más), acumulable hasta $100$ cargas. Cada clic renueva la duración de $3\text{ s}$ de todas las cargas. "Daño total": golpes, clics, Sangrado, ondas del Yelmo y explosiones de los Guanteletes. | Daño añadido, `%` Físico | `%` Clic, Prob. crítico |
| **Quebrantacráneos del Titán** | Arma (Maza) | La velocidad de ataque queda fijada en $1,0\text{ ataques/s}$. Todo el exceso (afijos, nodos, Frenesí y Grebas) se convierte $1:1$ en multiplicador de daño: la velocidad de equipo y nodos multiplica golpes y clics (como dice el catálogo, §5.1); el Frenesí da $\times 2$ de daño en lugar de $\times 2$ de velocidad a golpes y ondas del Yelmo; la carga de las Grebas, solo a los golpes automáticos. | Daño añadido, `%` Físico | `%` Vel. ataque, Mult. crítico |
| **Égida de Espinas Negras** | Mano secundaria (Escudo) | Daño plano añadido a golpes y clics $= 35\%$ del daño de arma del iLvl del escudo $\times$ (Armadura total / Armadura de un set completo al iLvl medio de las piezas con Armadura, ponderado por su parte de Armadura). Con un equipo normal equivale a $+35\%$ del daño de arma del escudo; un escudo viejo se queda atrás como cualquier pieza y los huecos sin pieza defensiva lo reducen. | `%` Físico, Ira máxima | `%` Clic, Prob. crítico |
| **Yelmo de la Furia Ciega** | Casco | $+25$ de Ira máxima. Mientras dura el Frenesí, una onda de choque por segundo con el $50\%$ del daño de golpe (sin crítico ni Sangrado). El contador vuelve a empezar con cada Frenesí: solo cuentan los segundos enteros (un Frenesí de $5,8\text{ s}$ da $5$ ondas). | Ira máxima, `%` Físico | `%` Vel. ataque, Mult. crítico |
| **Manto del Asceta** | Pechera | Si ninguna joya equipada (amuleto o anillos) tiene afijos de velocidad de ataque, el daño de golpe y de clic se multiplica por $1,8$ (más). | Daño añadido, `%` Físico | Prob. crítico, Mult. crítico |
| **Garras de Sangre Seca** | Guantes | $+2$ al límite de cargas de Sangrado ($3 \to 5$). Los golpes y clics contra enemigos que sangran hacen un $25\%$ más de daño (el propio Sangrado no). | `%` Sangrado, `%` Físico | Prob. crítico, Mult. crítico |
| **Guanteletes del Clic Frenético** | Guantes | Contra un jefe, cada $10$ clics en menos de $2\text{ s}$ provocan una explosión del $300\%$ del DPS pasivo. Durante la barrera los clics cuentan, pero la explosión no hace daño. | Daño añadido, `%` Físico | `%` Clic, `%` Vel. ataque |
| **Grebas de la Carga Implacable** | Botas | Al entrar en una zona (avance, retirada, viaje o "Desafiar Jefe"), $+100\%$ de velocidad de ataque durante $3\text{ s}$. | `%` Físico, Ira máxima | `%` Vel. ataque, Prob. crítico |
| **Talismán del Verdugo** | Amuleto | $+100\%$ de daño total (más) contra Jefes de Área por debajo del $30\%$ de su vida: golpes, clics, Sangrado, ondas del Yelmo y explosiones de los Guanteletes. El umbral se comprueba al principio de cada evento de combate. | Daño añadido, `%` Sangrado | Prob. crítico, Mult. crítico |
| **Sello del Bucle Eterno** | Anillo | Al terminar el Frenesí recuperas el $30\%$ de la Ira máxima. | Ira máxima, `%` Sangrado | `%` Vel. ataque, Mult. crítico |

* **Cambios respecto al catálogo (§5):** la Égida mide la Armadura relativa al set, porque la Armadura crece más deprisa que el daño de arma ($\times 1,18$ frente a $\times 1,15$ por zona) y el $35\%$ literal valdría ~$28$ veces el daño de arma en la zona $100$. La referencia es el iLvl medio del equipo defensivo y no el del escudo: con la del escudo, una Égida vieja crecía $\times 1,18$ por cada zona que subía el resto del equipo y rompía el muro (zonas $277$–$318$ en los tests de balance). La onda del Yelmo funciona durante el Frenesí, porque al llenar la Ira el Frenesí salta al instante. El Sello devuelve Ira al acabar el Frenesí, que es cuando se "consume" la Ira máxima.
* **Coraza del Coloso Imparable** queda fuera de la *slice*: el Guerrero no tiene Evasión.

### 8.8. Calibración (M4b, Únicos)
Sin cambios de parámetros: el peso del Único sale del Raro (§8.2). Dos correcciones del combate activo que afectan a todos los personajes:

* **Último golpe del Frenesí:** un golpe que coincide con el final del Frenesí cuenta dentro de él, y un Frenesí que empieza con un golpe no envejece en ese mismo instante. Antes se perdía un golpe por Frenesí (con el Quebrantacráneos del Titán, $1$ de cada $4$), y el DPS real quedaba hasta un $4\%$ por debajo del esperado.
* **Égida de Espinas Negras:** referencia de Armadura al equipo defensivo (§8.7).

Resultado con $8$ semillas:
* **Zona $50$:** entre $13,4$ y $17,4$ min (mediana ~$15,4$).
* **Muro:** $7$ partidas en el Jefe $150$ a los $68$–$72$ min y $1$ que llega a la zona $173$ a los $90$ min (mediana: zona $150$ a los ~$69$ min).

Los Únicos apenas mueven la mediana: caen pocos ($1\%$ de los drops y $2\%$ de las apuestas) y la mayoría de sus efectos son situacionales.

### 8.9. Calibración (M4b, Filtro de Botín)
Sin cambios de parámetros. El bot de balance deja el filtro en sus valores por defecto (conserva todo): compra en la Tienda y equipa mejoras, así que el filtro no le aporta nada. El único efecto es que **desmantelar ya no da oro** (§7.2); solo afecta a los objetos que se desmantelan con el Alijo lleno.

Resultado con $8$ semillas:
* **Zona $50$:** sin cambios, entre $13,4$ y $17,4$ min (mediana ~$15,4$).
* **Muro:** $6$ partidas en el Jefe $150$ a los $67$–$73$ min y $2$ que llegan a la zona $171$ a los $89$ min (mediana: zona $150$ a los ~$73$ min).

El oro de desmantelar era marginal. Las diferencias en el muro vienen de que el oro disponible cambia el momento de las compras y, con él, la secuencia de objetos de cada semilla.
