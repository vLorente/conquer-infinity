# Game Design Document (GDD): Sistema de Crafteo y Forjas

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Referencias Clave:** *Diablo 3* (reencantamiento de ranura única con bloqueo permanente) + *Path of Exile* (alteración estructural de afijos, catalizadores de rango y exaltación de endgame).

**Documentos relacionados:** Loot y Equipamiento (§4 Afijos y Tiers), Progresión y Curvas (§4 iLvl).

## 1. Filosofía del Sistema de Crafteo

El sistema de forja de **Conquer Infinity** está diseñado para acompañar toda la vida útil de la cuenta sin abrumar al jugador en los primeros niveles, desbloqueando herramientas progresivamente más profundas cada $500$–$1000$ zonas:

1. **Riesgo y Recompensa Real:** Ningún re-roll ofrece red de seguridad; cada intento sustituye directamente el afijo por un único resultado aleatorio, obligando al jugador a decidir cuándo plantarse o cuándo abandonar una base encarecida.
2. **Escalado Económico por Objeto:** Cada intento sobre una misma pieza incrementa su coste de forma exponencial, evitando la perfección gratuita y manteniendo el valor de farmear nuevas bases en oleadas o en la Tienda de Apuestas.
3. **Resurrección del Equipo Raro en el *Late Game*:** A través de los desbloqueos de zona $1000$, $2000$ y $3000$, los objetos **Raros** evolucionan hasta superar en potencia bruta a los Únicos y Primigenios.

---

## 2. Etapa 1: La Forja Básica (Reencantamiento — Disponible desde Nivel 1)

Accesible desde el inicio de la partida para modificar objetos **Mágicos** ($2$ afijos) y **Raros** ($4$ afijos). Los objetos **Únicos** y **Primigenios** no pueden ser reencantados.

### 2.1. Regla de Bloqueo de Ranura Única
* **Selección Permanente:** Al introducir una pieza en la forja, el jugador selecciona **1 sola ranura de afijo** (Prefijo o Sufijo) para modificar. En el instante en que se ejecuta el primer intento, **esa ranura queda marcada como modificable y las demás quedan bloqueadas para siempre**.
* **Tirada Directa (1 Resultado Aleatorio):** Al pulsar *Re-rollear*, el afijo actual se destruye y se reemplaza inmediatamente por **1 nuevo afijo aleatorio** (sin opción de conservar el anterior ni elegir entre múltiples alternativas).
* **Restricciones de Generación:**
  * Si la ranura elegida es un **Prefijo**, solo puede obtener resultados del *pool* de Prefijos. Si es un **Sufijo**, solo del *pool* de Sufijos.
  * El sistema excluye automáticamente los afijos ya presentes en las ranuras bloqueadas del objeto (nunca habrá afijos duplicados).
  * El **Tier** del nuevo afijo se asigna al azar dentro de los rangos permitidos por el *Item Level* del objeto (ver §3.2).

### 2.2. Economía de Materiales y Escalado de Coste
Los materiales base provienen directamente del desmantelamiento automático configurado en el **Filtro de Botín (*Loot Filter*)** y **se conservan de forma permanente entre prestigios**:

| Material Base | Fuente de Obtención | Uso en la Forja |
| :--- | :--- | :--- |
| **Polvo de Forja** | Desmantelar objetos **Comunes** y **Mágicos** | Re-roll de piezas Mágicas y Raras de nivel bajo. |
| **Esencia Cristalina** | Desmantelar objetos **Raros** | Material principal para re-rollear objetos **Raros**. |
| **Esquirla de Reliquia** | Desmantelar objetos **Únicos** repetidos/descartados | Requisito adicional para Raros de alto nivel (Zonas $250+$) y recetas avanzadas. |
| **Oro** | Oleadas, jefes y venta directa | Coste base de cada tirada (se reinicia al hacer Prestigio). |

Cantidades por objeto desmantelado en la *slice* (M4b): Común $1$ Polvo, Mágico $3$ Polvo, Raro $1$ Esencia, Único $1$ Esquirla (Loot §7.2). Desmantelar ya no da oro.

#### Tabla de Escalado por Objeto (`N.º de Rolls`)
Cada objeto almacena un contador interno de intentos realizados. Cada re-roll multiplica el coste en **Oro + Materiales** de esa pieza concreta:

| Intento sobre el mismo objeto | Multiplicador de Coste | Impacto en la Decisión |
| :--- | :--- | :--- |
| **Intento 1 (Inicial)** | $1\times$ *(Coste base por rareza e iLvl)* | Ideal para corregir un afijo muerto recién caído. |
| **Intentos 2 – 5** | $1,5\times \rightarrow 3\times$ | Margen asumible para buscar un afijo funcional de Tier medio. |
| **Intentos 6 – 12** | $4\times \rightarrow 12\times$ | Inversión elevada; solo rentable si los otros $3$ afijos son *Tier 1–2*. |
| **Intentos 13+** | Escalado exponencial ($15\times+$) | **Techo económico (*Soft Brick*):** resulta más eficiente farmear o apostar una base nueva. |

---

## 3. Pool Secundario: Catalizadores de Tier (T10 a T1)

Durante la aventura existe un segundo *pool* de objetos consumibles destinados exclusivamente a controlar la calidad numérica de los re-rolls.

### 3.1. Mecánica de Uso
* **Garantía de Rango, Azar de Estadística:** Al consumir un **Catalizador de Tier X** durante un re-roll, el sistema asegura al **$100\%$ que el afijo resultante tendrá ese Tier exacto**, pero **el tipo de afijo sigue siendo completamente aleatorio** dentro del *pool* válido.
* **Restricción por *Item Level*:** Un Catalizador **no puede usarse** sobre un objeto cuyo iLvl no permita su Tier (ver §3.2). La interfaz lo muestra deshabilitado. Ejemplo: un Catalizador de Tier 1 solo es utilizable en objetos de iLvl $2000+$.
* **Sin Protección de Contador:** Usar un Catalizador incrementa igualmente el contador de intentos del objeto y encarece la siguiente tirada. Todos los Catalizadores se conservan tras hacer Prestigio.

### 3.2. Tabla de Caída por Profundidad de Zona y Tier Máximo por iLvl
Esta tabla define tanto la **zona de caída** de cada Catalizador como el **Tier máximo de afijo que permite el iLvl** de un objeto (`iLvl = zona de caída`).

| Rango de Catalizador | Zonas / iLvl | Fuentes de Obtención |
| :--- | :--- | :--- |
| **Tier 10 – Tier 8** | **$1 - 249$** | Caída escasa en zonas estándar; probabilidad moderada en Minijefes (cada $10$) y Cofres de Área (cada $50$). |
| **Tier 7 – Tier 5** | **$250 - 499$** | Tramo avanzado pre-500; caen en oleadas, Minijefes y Cofres de Área. |
| **Tier 4 – Tier 3** | **$500 - 1249$** | Post-500; desbloqueados tras superar al Primer Jefe Maestro (incluye el Jefe Maestro de la zona $1000$). |
| **Tier 2** | **$1250 - 1999$** | Drop muy raro; restringido a Jefes de Área de ese tramo y al Jefe Maestro de la zona $1500$. |
| **Tier 1 (*Catalizador Primordial*)** | **$2000+$** | **Exclusivo del Jefe Maestro de la Zona 2000** (y Jefes Maestros posteriores: $2500, 3000...$). No cae en ninguna otra fuente. |

---

## 4. Etapa 2: La Forja Maestra (Desbloqueo en Zona 1000)

Se desbloquea de forma permanente al derrotar al **Jefe Maestro de la Zona 1000**, habilitando dos recetas de manipulación estructural de altísimo coste:

### 4.1. Sello de Desvinculación (Eliminar Restricción de Clase)
* **Efecto:** Elimina la restricción de arquetipo de cualquier pieza de equipo (incluidos Únicos y Primigenios de clase), permitiendo equipar, por ejemplo, un Arco exclusivo de Explorador en un Guerrero o una Daga de Bandido en una Hechicera.
* **Coste:** Cantidad masiva de Oro, *Esquirlas de Reliquia* y una **Esencia del Paria** (material consumible de caída rara en Jefes Maestros $1000+$).

### 4.2. Inversión de Proporción de Afijos (`3+1` / `1+3`)
Permite romper la simetría clásica de `2 Prefijos + 2 Sufijos` en objetos Raros manteniendo el límite de $4$ afijos totales:
* **Catalizador de Poder (Sufijo $\rightarrow$ Prefijo):** Transforma $1$ ranura de Sufijo en Prefijo para construir piezas de **`3 Prefijos + 1 Sufijo`** (ideal para apilar daño plano, `%` daño y topes de clase).
* **Catalizador de Cadencia (Prefijo $\rightarrow$ Sufijo):** Transforma $1$ ranura de Prefijo en Sufijo para construir piezas de **`1 Prefijo + 3 Sufijos`** (ideal para maximizar velocidad, crítico, reducción de *cooldown* y escalado de clic).
* **Regla de Bloqueo (coherente con la Forja Básica):**
  * Si el objeto **ya tiene una ranura marcada como re-rolleable**, **solo esa ranura** puede transformarse. Por tanto, el Catalizador de Poder exige que la ranura re-rolleable sea un Sufijo, y el de Cadencia, que sea un Prefijo.
  * Si el objeto **nunca ha pasado por la forja**, el jugador elige la ranura a transformar y esta queda marcada automáticamente como la **única ranura re-rolleable** de la pieza.

---

## 5. Etapa 3: La Forja Imperial (Desbloqueo en Zona 3000)

Se desbloquea al derrotar al **Jefe Maestro de la Zona 3000** y representa la cúspide del sistema de crafteo:

* **Exaltación del 5.º Afijo:** Permite añadir una **quinta ranura ofensiva** a un objeto **Raro** de $4$ afijos.
* **Combinación con Etapas Previas:**
  * Un Raro estándar (`2+2`) puede convertirse en **`3 Prefijos + 2 Sufijos`** o **`2 Prefijos + 3 Sufijos`**.
  * Un Raro previamente alterado en la Forja Maestra (`3+1` o `1+3`) puede alcanzar proporciones extremas de **`4 Prefijos + 1 Sufijo`** o **`1 Prefijo + 4 Sufijos`**.
  * Puede combinarse con un **Catalizador de Tier 1** para garantizar que el 5.º afijo nazca directamente en el rango máximo (los objetos de zona $3000$ cumplen el requisito de iLvl).
* **Impacto en el Meta:** Al alcanzar $5$ afijos de *Tier 1*, los objetos Raros perfeccionados superan en potencia matemática pura a las piezas Únicas y Primigenias, devolviendo el protagonismo absoluto al crafteo y al filtrado de bases Raras en el *endgame* profundo.
* **Coste:** Inversión extrema de Oro, *Esquirlas de Reliquia* y un **Decreto Imperial** (material exclusivo del Jefe Maestro de la Zona $3000+$).
