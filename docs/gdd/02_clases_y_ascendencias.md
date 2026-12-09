# Game Design Document (GDD): Clases Base, Especializaciones y Ascendencias Primigenias

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Sistema de Progresión:** 4 Arquetipos Base $\rightarrow$ Ascendencia Base (Zonas 1–499) $\rightarrow$ Ascendencia Primigenia (Post-Zona 500).

**Documentos relacionados:** Árbol de Habilidades Pasivas, Supervivencia y Defensa (§8 Identidad Defensiva por Clase).

## 1. Filosofía de Diseño de Clases

En **Conquer Infinity**, cada una de las cuatro clases posee una identidad mecánica diferenciada basada en tres pilares:

1. **Gestión de Topes (Zonas 1–499):** Ninguna clase empieza con escalado infinito. Todas tienen restricciones numéricas claras en su mecánica principal. Los puntos obtenidos al hacer **Prestigio** permiten ampliar estos límites paso a paso.
2. **Integración con el Clic Activo:** Durante los encuentros contra Jefes de Área (cada 50 zonas) y Jefes Maestros (cada 500 zonas), el clic del jugador no es un daño genérico, sino una habilidad activa que interactúa directamente con la mecánica única de su clase. Además, todos los clics nunca fallan y aplican **Exposición** (reducción temporal de la evasión del jefe).
3. **Ruptura Primigenia (Post-Zona 500):** Derrotar al Primer Jefe Maestro desbloquea la **Ascendencia Primigenia**, un árbol de poder superior que elimina los topes iniciales y transforma las reglas matemáticas del personaje para el *late game*.

### Avance Común a Todas las Clases
Además de su identidad propia, las cuatro clases comparten dos mecanismos que aceleran el recorrido de cada *run* (ver doc. Árbol Pasivo §3.1.1 y §6):

| Mecanismo | Capa | Persistencia | Efecto |
| :--- | :--- | :--- | :--- |
| ***Embestida*** | Árbol Pasivo de Clase (XP) | Se reinicia con la *run* | $10$ rangos; cada $2$ rangos, $-1$ enemigo por zona (de $10$ a un mínimo de $5$), **solo en zonas ya exploradas** (hasta la zona máxima histórica). |
| ***Marcha del Conquistador*** | Progresión de cuenta (automática) | Permanente, **compartida por las 4 clases** | $+1$ rango por cada $50$ zonas de zona máxima histórica; cada rango adelanta $+10$ zonas el inicio de la *run* (solo salta Jefes de Área ya vencidos, sin su cofre de primera victoria). |

### Cuadro Comparativo General

| Clase | Atributo Principal | Tipo de Daño | Mecánica Insignia | Tope Inicial (Nivel 1) | Efecto de Clic en Jefes | Capa Defensiva Principal |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Guerrero** | Fuerza | Físico / Sangrado | Ira y Frenesí | Máx. 100 Ira / 3 Sangrados | Golpe Pesado (*Aplastamiento* por Armadura). | Armadura + Bloqueo + Vida |
| **Hechicera** | Inteligencia | Fuego / Hielo / Rayo | Conducto Elemental | 1 Estado Elemental activo | *Descarga Arcana* (reduce *cooldowns* pasivos). | Escudo de Energía |
| **Explorador** | Destreza | Proyectiles / Invocación | Enjambre y Compañeros | 1 Proyectil / 2 Trampas o Mascotas | *Marca de Presa* (garantiza críticos pasivos y Exposición máxima). | Evasión + Compañeros |
| **Bandido** | Agilidad | Crítico / Veneno | Toxinas y Combo | Máx. 5 Cargas de Veneno | Golpe de Daga + *Ruptura Tóxica* (detona veneno). | Evasión + Sigilo |

## 2. Guerrero (Combate Físico Melee)

Arquetipo enfocado en la **resistencia, el escalado defensivo convertido en ataque y el daño físico bruto**. Es la clase más estable para sostener combates largos contra minijefes sin morir.

* **Atributo Principal:** **Fuerza** (incrementa el Daño Físico base y la Vida Máxima).
* **Estadísticas Secundarias Clave:** Armadura, Probabilidad de Bloqueo, Daño de Sangrado y Regeneración de Vida.

### Mecánica Insignia: Ira y Sangrado
* **Funcionamiento:** Cada golpe automático infligido o recibido genera puntos de Ira. Al llenar la barra, el Guerrero entra en estado **Frenesí**, duplicando su velocidad de ataque automático durante 4 segundos antes de vaciar la barra. Sus golpes críticos aplican **Sangrado** (daño físico en el tiempo).
* **Tope Inicial (Nivel 1):** Máximo de **100 puntos de Ira** y un límite de **3 cargas de Sangrado** simultáneas por enemigo.

### Interacción con el Clic (Fases de Jefe)
* **Golpe Aplastante:** Cada clic durante una fase de jefe escala con un porcentaje de la **Fuerza + Armadura Total** del Guerrero. Además, cada clic tiene probabilidad de aturdir brevemente la barra de canalización del jefe e infligir daño adicional proporcional a la vida máxima del enemigo.

### Valores de la *Vertical Slice* (M4b)
Concreción de la mecánica insignia para la *slice*. Los números viven en `data/source/balance_params.csv` y en la hoja de balance.

* **Ataque automático:** golpes discretos a $1$ ataque por segundo de base, multiplicado por `(1 + % Velocidad de ataque)`. Cada golpe hace `Daño del arma · (1 + % Daño)`.
* **Ira:** **$+4$** por golpe automático infligido y **$+4$** por golpe recibido (las oleadas golpean una vez por segundo y los Jefes de Área una vez cada $3\text{ s}$). El `% Ira por golpe` multiplica las dos fuentes. Los clics no generan Ira, salvo con *Impacto Sísmico*. Ira máxima base: **$100$**.
* **Frenesí:** al llenarse la barra, el Guerrero entra en Frenesí: **velocidad de ataque $\times 2$** durante **$4\text{ s}$ por cada $100$ de Ira máxima**. La barra se vacía durante el Frenesí y no se gana Ira mientras dura. Cada $100$ de Ira máxima por encima de $100$ da **$+10\%$ de daño** durante el Frenesí. Con estadísticas base la barra se llena en $12,5\text{ s}$ y el multiplicador medio es **$\times 1,24$**, cerca del $\times 1,25$ fijo que usaba la hoja.
* **Críticos:** probabilidad base **$5\%$** y multiplicador base **$\times 1,5$**. Los afijos y nodos suman puntos de probabilidad y `%` al multiplicador (`×1,5 + suma`). Los golpes automáticos y los clics pueden ser críticos.
* **Sangrado:** cada crítico aplica $1$ carga que inflige el **$20\%$ del daño del golpe crítico por segundo durante $4\text{ s}$**, multiplicado por `(1 + % Daño de Sangrado)`. Tope base: **$3$ cargas** por enemigo; con el tope lleno, la carga nueva sustituye a la más antigua. Las cargas desaparecen al morir el enemigo.
* **Daño sobrante:** el daño de más del golpe que mata a un enemigo de oleada pasa al siguiente, salvo mientras se espera el tiempo mínimo por enemigo. Así, en media, los golpes discretos rinden lo mismo que el modelo continuo.
* ***Golpe Aplastante* (parcial):** cada clic contra un Jefe de Área suma el **$10\%$ de la Armadura total** a su daño. La Fuerza, el aturdimiento de la canalización y el daño proporcional a la vida máxima llegan en un bloque posterior.
* **Modelo híbrido:** en combate activo y contra jefes, la Ira, el Frenesí, los críticos y el Sangrado se simulan golpe a golpe. El modelo agregado de oleadas (saltos de tiempo y offline) usa el valor esperado con las mismas fórmulas: fracción de tiempo en Frenesí, factor medio de crítico y Sangrado realizado según la vida de cada enemigo.

### Progresión de Prestigio y Ascendencia
* **Ascendencia Base (Zonas 1–499 — *Coloso* / *Berserker*):**
  * Aumenta el tope máximo de Ira (200, 400, 600 puntos) y prolonga la duración del Frenesí.
  * Eleva el límite de cargas de Sangrado (hasta 10–15 cargas).
  * Desbloquea nodos que convierten un porcentaje de la Armadura y el Bloqueo en daño físico plano.
* **Ascendencia Primigenia (Post-500 — *Avatar de la Guerra*):**
  * **Frenesí Eterno:** Elimina el vaciado de Ira; al llegar al máximo, el estado Frenesí se vuelve permanente y todo exceso de Ira acumulado multiplica exponencialmente el daño físico total.
  * **Hemorragia Incontrolable:** Elimina el límite de cargas de Sangrado y permite que tanto los ataques pasivos como los clics apliquen acumulaciones infinitas.

## 3. Hechicera (Magia y Daño Elemental)

Arquetipo especializado en **daño explosivo (*burst*), limpieza masiva de oleadas en área y manipulación de tiempos de reutilización (*cooldowns*)**.

* **Atributo Principal:** **Inteligencia** (incrementa el Daño Elemental y el Escudo de Energía).
* **Estadísticas Secundarias Clave:** Daño de Hechizos, Reducción de Enfriamiento (*CDR*), Penetración Elemental y Efecto de Estados Alterados.

### Mecánica Insignia: Conducto Elemental
* **Funcionamiento:** A diferencia de las clases de ataque básico, el grueso de su daño pasivo proviene de hechizos automáticos con *cooldown* (Meteoritos de Fuego, Ventiscas de Hielo, Cadenas de Relámpagos) que aplican estados elementales (*Quemadura*, *Congelación*, *Electrocución*).
* **Tope Inicial (Nivel 1):** Solo puede mantener **1 estado elemental activo** a la vez sobre un enemigo (aplicar un elemento distinto sobrescribe el anterior).

### Interacción con el Clic (Fases de Jefe)
* **Descarga Arcana:** Cada clic dispara un proyectil mágico que escala con el Daño de Hechizos y **reduce en 0,2 segundos el tiempo de reutilización** de todas sus habilidades pasivas, permitiendo desencadenar una lluvia continua de hechizos durante las fases activas de jefe.

### Progresión de Prestigio y Ascendencia
* **Ascendencia Base (Zonas 1–499 — *Archimaga* / *Ocultista*):**
  * Permite mantener hasta **2 estados elementales simultáneos**, desbloqueando la reacción **Resonancia** (aumenta el daño recibido por enemigos afectados por dos elementos).
  * Añade cargas extra a los hechizos pasivos (lanzar 2 o 3 meteoritos por ciclo).
  * Aumenta la reducción de *cooldown* obtenida por cada clic.
* **Ascendencia Primigenia (Post-500 — *Arconte Elemental*):**
  * **Trinidad Arcana:** Elimina la exclusividad elemental, permitiendo aplicar y acumular **Quemadura, Congelación y Electrocución de forma simultánea e ilimitada**.
  * **Flujo Infinito:** Todo exceso de Reducción de Enfriamiento por encima del límite se convierte directamente en probabilidad de lanzamiento múltiple (*Multicast*) sin techo máximo.

## 4. Explorador (Arcos y Supervivencia)

Arquetipo basado en la **consistencia a distancia, el daño sostenido mediante proyectiles múltiples y el apoyo de trampas o compañeros animales**.

* **Atributo Principal:** **Destreza** (incrementa el Daño de Proyectiles, la Precisión y la Evasión).
* **Estadísticas Secundarias Clave:** Velocidad de Ataque, Proyectiles Adicionales, Daño de Invocaciones/Trampas y Probabilidad de Perforación.

### Mecánica Insignia: Enjambre y Compañeros
* **Funcionamiento:** Realiza disparos automáticos continuos a distancia mientras despliega trampas o invoca bestias espirituales que atacan de forma autónoma.
* **Tope Inicial (Nivel 1):** Dispara **1 único proyectil base** por ataque y posee un límite máximo de **2 trampas o 1 compañero** activo simultáneamente en pantalla.

### Interacción con el Clic (Fases de Jefe)
* **Marca de Presa:** Al clicar sobre un jefe durante sus fases activas, el Explorador fija puntos débiles sobre su cuerpo. Cada clic aplica una *Marca* que provoca que todos los proyectiles pasivos, trampas y compañeros impacten con **100 % de Probabilidad Crítica** durante unos segundos. Mientras la *Marca* está activa, el jefe sufre además **Exposición máxima** (evasión reducida al mínimo permitido).

### Progresión de Prestigio y Ascendencia
* **Ascendencia Base (Zonas 1–499 — *Tirador Maestro* / *Señor de Bestias*):**
  * Añade proyectiles adicionales fijos (+2, +4 flechas por disparo) y probabilidad de rebote entre enemigos.
  * Amplía el límite de invocaciones/trampas simultáneas (hasta 4–6 activas) y hace que hereden un porcentaje del daño del arco.
  * Incrementa el multiplicador de daño crítico contra objetivos con *Marca de Presa*.
* **Ascendencia Primigenia (Post-500 — *Cazador Eterno*):**
  * **Tormenta de Flechas:** Elimina el límite de proyectiles adicionales; cada tramo de Velocidad de Ataque acumulado añade flechas extra de forma ilimitada.
  * **Legión Salvaje:** Elimina el tope de compañeros y trampas activas, y convierte la *Marca de Presa* en un efecto permanente contra Jefes de Área y Jefes Maestros.

## 5. Bandido (Sigilo y Dagas)

Arquetipo **técnico y *try hard***. Comienza con baja supervivencia, pero posee el mayor potencial de escalado exponencial mediante golpes críticos y acumulación de veneno.

* **Atributo Principal:** **Agilidad** (incrementa la Probabilidad de Golpe Crítico y la Evasión).
* **Estadísticas Secundarias Clave:** Multiplicador de Daño Crítico, Daño de Veneno, Velocidad de Ataque y Duración de Toxinas.

### Mecánica Insignia: Toxinas y Puntos de Combo
* **Funcionamiento:** Sus ataques pasivos con dagas son los más rápidos del juego y aplican acumulaciones de **Veneno** que infligen daño en el tiempo (*DoT*). Cada 5 ataques automáticos entra brevemente en *Sigilo*, garantizando un golpe crítico.
* **Tope Inicial (Nivel 1):** Existe un **límite estricto de 5 cargas de Veneno** simultáneas sobre un enemigo. Al alcanzar las 5 cargas, los siguientes golpes solo reinician su duración sin añadir daño nuevo.

### Interacción con el Clic (Fases de Jefe)
* **Ruptura Tóxica:** Cada clic ejecuta un corte rápido que aplica veneno al instante y genera **1 Punto de Combo**. Al alcanzar **5 Puntos de Combo**, el siguiente clic detona *Ruptura Tóxica*, consumiendo los puntos para infligir de golpe todo el daño pendiente de las cargas de veneno activas en el jefe.

### Progresión de Prestigio y Ascendencia
* **Ascendencia Base (Zonas 1–499 — *Asesino* / *Sombra*):**
  * Amplía progresivamente el límite de acumulaciones de veneno simultáneas (10, 25, 50 cargas) y acelera la velocidad de *tick* del daño en el tiempo.
  * Desbloquea clones de sombra que replican un porcentaje de los ataques pasivos y aplican veneno adicional.
  * Potencia el multiplicador de daño de *Ruptura Tóxica* al detonar cargas con el clic.
* **Ascendencia Primigenia (Post-500 — *Señor de la Plaga*):**
  * **Veneno Infinito:** Elimina por completo el límite de acumulaciones de veneno; cada ataque pasivo y cada clic suman cargas sin techo máximo durante todo el combate.
  * **Toxinas Letales:** Permite que el daño por segundo del veneno pueda asestar **Golpes Críticos** escalando con todo el Multiplicador Crítico del personaje.
