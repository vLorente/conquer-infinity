# Documento de Arquitectura Técnica: Conquer Infinity

**Título del Proyecto:** Conquer Infinity *(Provisional)*
**Alcance:** Primer desarrollo (*vertical slice*: Guerrero, zonas $1$–$200$; ver `gdd/07_progresion_y_curvas.md` §9).
**Documentos relacionados:** Todos los GDD de `docs/gdd/`; hoja de balance (Claude Sheets: https://claude.ai/artifact/JcdCGBUq4LgCDeTDx3F95S).

## 1. Decisiones Técnicas Cerradas

| Área | Decisión |
| :--- | :--- |
| **Motor** | Godot **4.7.x estable**, versión fijada durante todo el desarrollo de la *slice* (solo se aplican parches `4.7.x`). |
| **Lenguaje** | **GDScript con tipado estático** en todo el proyecto. GDExtension (C++/Rust) solo si una medición demuestra que el núcleo de `BigNumber` o la simulación lo necesitan. |
| **Datos de juego** | Se editan en **hojas de cálculo** $\rightarrow$ se exportan a **CSV** $\rightarrow$ un **importador** genera *Resources* tipados de Godot. |
| **Guardado** | **JSON versionado** con migraciones. |
| **Tests** | **gdUnit4** (6.2.3, compatible con Godot 4.7.1). |
| **Arte** | **Pixel art 2D lateral, tono "oscuro con color"**, con Aseprite (licencia) + Aseprite Wizard + plugin Aseprite AI Artist en Claude Code; ver `docs/art/00_direccion_de_arte.md`. La interfaz se construye primero con *placeholders*; el arte de cada hito está en `docs/art/` (épica #10). |
| **Repositorio y CI** | **GitHub + GitHub Actions**, **Git LFS** para binarios propios (los addons de terceros quedan fuera de LFS). |
| **Desarrollo asistido** | Repositorio preparado para **Claude Code** con agente configurado (CLAUDE.md, skills, subagentes y hooks). |
| **Plataforma** | PC: Windows (principal) y Linux; Steam + itch.io (`gdd/08_progreso_offline_y_plataforma.md` §3). |
| **Idiomas** | Inglés (principal) + español, con `tr()` desde el primer día. |

## 2. Principios de Arquitectura

1. **La simulación no conoce la presentación.** Toda la lógica de juego (combate, defensa, loot, forja, progresión, prestigio, offline) vive en clases `RefCounted` puras, sin `Node`, sin escenas y sin acceso al árbol de escena. La interfaz solo **lee estado** y **escucha eventos**.
2. **Determinismo.** Cada sistema aleatorio usa su propio generador (`RandomNumberGenerator`) con semilla guardada en la partida, para poder reproducir errores y ejecutar tests de balance estables.
3. **Tiempo real, no *frames*.** La simulación avanza con el reloj del sistema (`gdd/08` §2.5). Un salto de tiempo grande (ventana minimizada, offline) se resuelve con el **modelo agregado**.
4. **`BigNumber` en toda magnitud que escale** (vida, daño, oro, XP, costes). Los `float` nativos solo se usan para porcentajes, probabilidades y tiempos.
5. **Datos fuera del código.** Ningún valor de balance se escribe en GDScript: todos salen de los *Resources* generados por el importador.
6. **Autoloads mínimos.** Solo servicios transversales (§5); el estado de juego no vive repartido en *singletons*.

## 3. Estructura del Repositorio

```
conquer-infinity/
├── project.godot
├── CLAUDE.md                      # Convenciones para Claude Code (§10)
├── .claude/                       # Skills, subagentes y hooks del agente
├── .github/workflows/             # CI (§9)
├── .gitattributes                 # Reglas de Git LFS
├── addons/gdUnit4/                # (más adelante: godotsteam/)
├── data/
│   ├── source/                    # CSV exportados desde las hojas (versionados)
│   └── generated/                 # .tres generados por el importador (no se editan a mano)
├── docs/                          # GDD y arquitectura (copia versionada del proyecto "Godot")
├── localization/strings.csv       # keys, en, es
├── src/
│   ├── core/                      # BigNumber + formateador, RNG con semilla, reloj
│   ├── defs/                      # Clases Resource de datos (AffixDef, UniqueDef...)
│   ├── sim/                       # Simulación pura: combat, defense, progression, loot,
│   │                              #   crafting, prestige, offline
│   ├── state/                     # AccountState, RunState, CharacterState, Stash
│   ├── services/                  # Autoloads (§5)
│   └── ui/                        # screens, components, theme
├── assets/                        # Placeholders bajo Git LFS
├── tests/                         # unit, integration, balance
└── tools/                         # import_data.gd y scripts de CI
```

## 4. Capas y Flujo de Datos

| Capa | Contenido | Depende de |
| :--- | :--- | :--- |
| **Core** | `BigNumber`, RNG, reloj | Nada |
| **Defs** | *Resources* de datos generados | Core |
| **State** | Estado serializable de cuenta, *run* y personaje | Core, Defs |
| **Sim** | Reglas del juego; muta el State y emite eventos | Core, Defs, State |
| **Services** | Orquestación, guardado, datos, reloj | Todas las anteriores |
| **UI** | Escenas y nodos de interfaz | Lee State, escucha eventos, envía comandos a Services |

* **Comandos:** La UI nunca muta el estado directamente; llama a métodos de `Game` (ej. `assign_passive_rank(node_id)`, `forge_reroll(item_id, catalyst_id)`, `prestige(class_id, start_zone)`).
* **Eventos:** La simulación publica eventos tipados (`EnemyKilled`, `LootDropped`, `BossPhaseStarted`, `ZoneAdvanced`, `PlayerDied`...) que la UI consume para animaciones y textos.

## 5. Servicios (Autoloads)

| Autoload | Responsabilidad |
| :--- | :--- |
| `DataRegistry` | Carga los *Resources* de `data/generated/` y los indexa por id. |
| `GameClock` | Proporciona el tiempo real, detecta saltos de tiempo y los entrega a la simulación. |
| `Game` | Orquesta la sesión: posee el `AccountState`, ejecuta la simulación, recibe comandos de la UI y emite eventos. |
| `SaveService` | Serializa/deserializa a JSON, migraciones, autoguardado y copias de seguridad (§7). |
| `Settings` | Opciones del jugador (idioma, notación numérica, volumen), separadas de la partida. |

## 6. Núcleo de Simulación

### 6.1. Bucle de Combate
* **Tick fijo de $0,1\text{ s}$** para el combate activo de oleadas y jefes.
* **Oleadas con mucho DPS de sobra** (tiempo por enemigo en el mínimo de aparición) y **saltos de tiempo**: se resuelven con el **modelo agregado** (`gdd/04` §5.1), idéntico al de la calculadora offline.
* **Jefes:** siempre se simulan golpe a golpe (capas defensivas, Golpe Devastador, fases de clic, Exposición) y nunca en segundo plano ni offline.
* **Clics:** llegan como comandos desde la UI con marca de tiempo y se aplican en el siguiente tick.

### 6.2. BigNumber
* Representación: **mantisa `float` normalizada en $[1, 10)$ + exponente `int`**.
* Operaciones: suma, resta, multiplicación, división, potencia, `log10`, comparación y conversión a `float` cuando el valor cabe.
* Rendimiento: en los bucles calientes se usan variantes **en el sitio** (`mul_in_place`, `add_in_place`) para evitar crear objetos en cada tick.
* Serialización: `[mantisa, exponente]` en JSON.
* **Formateador** dependiente del idioma y de la notación elegida por el jugador (sufijos, científica, ingeniería; `gdd/08` §4.3).
* Cobertura de tests exhaustiva (casos límite, normalización, precisión).

### 6.3. Aleatoriedad
* *Streams* independientes con semilla propia: `combat`, `loot`, `forge`, `gambling`, `offline`.
* El estado de cada *stream* se guarda en la partida, de modo que las tiradas de forja no cambian al recargar.

## 7. Guardado

* **Ruta:** `user://saves/slot_0.json`.
* **Esquema:** `{ "version": N, "saved_at_unix": …, "account": {…}, "run": {…}, "rng": {…} }`.
* **Migraciones:** Lista ordenada de funciones `migrate_vN_to_vN+1`; al cargar se aplican en cadena hasta la versión actual. Cada migración tiene su test con un guardado de ejemplo.
* **Escritura atómica:** se escribe en un fichero temporal y después se renombra, para no corromper la partida si el juego se cierra a mitad.
* **Copias de seguridad:** rotación de las $3$ últimas partidas guardadas.
* **Disparadores:** cada $30\text{ s}$, al cerrar el juego, y tras Prestigio, forja o jefe derrotado.
* **Offline:** al cargar, `Δt = min(ahora − saved_at_unix, tope)` y se ejecuta la calculadora offline antes de mostrar la pantalla *Mientras estabas fuera*.
* **Steam Cloud** (más adelante): Auto-Cloud sobre `user://saves/`.

## 8. Pipeline de Datos y Balance

1. **Fuente:** Hojas de cálculo de datos (afijos, bases de objeto, Únicos, nodos del árbol, Ascendencia, Nodos Generales, tablas de drop, Catalizadores, parámetros de curva). Los parámetros de curva salen de la hoja de balance existente.
2. **Exportación:** Cada tabla se exporta a CSV en `data/source/` y se versiona en Git.
3. **Importación:** `tools/import_data.gd` (ejecutable con `godot --headless --script`) lee los CSV, **valida** (ids únicos, referencias existentes, rangos válidos, claves de traducción presentes) y genera los *Resources* tipados en `data/generated/`.
4. **Tipos de *Resource*** (`src/defs/`): `BalanceParams`, `ZoneCurveDef`, `ClassDef`, `PassiveNodeDef`, `AscendancyNodeDef`, `GeneralNodeDef`, `ItemBaseDef`, `AffixDef`, `UniqueDef`, `LootTableDef`, `CatalystDef`.
5. **CI:** Comprueba que `data/generated/` está al día con los CSV (si no, falla).
6. **Tests de balance** (`tests/balance/`): Simulan las *runs* de la *slice* con la simulación real (modo agregado acelerado) y comprueban que los resultados caen dentro de los objetivos de la hoja de balance (zonas de muro y tiempos, con tolerancia).

## 9. Repositorio, Ramas y CI

* **GitHub**, desarrollo *trunk-based*: rama `main` siempre jugable; ramas cortas por funcionalidad con *pull request*.
* **Git LFS** para `*.png`, `*.jpg`, `*.wav`, `*.ogg`, `*.mp3`, `*.ttf`, `*.otf`, `*.aseprite`, `*.blend`, `*.psd`, `*.kra` (excepto `addons/`).
* **GitHub Actions:**
  * **CI** (cada *push* a `main` y cada PR): `gdformat --check` + `gdlint`, importación de datos + verificación de `data/generated/`, tests de gdUnit4 en *headless*.
  * **Release** (cada *tag* `v*`): tests, exportación de Windows y Linux con las plantillas de Godot 4.7.1 y publicación en una *release* de GitHub.
  * **Más adelante:** subida automática a itch.io con `butler`.

## 10. Desarrollo con Claude Code

* **`CLAUDE.md`:** reglas de arquitectura, convenciones, comandos y flujo de trabajo.
* **Skills** (`.claude/skills/`): `nuevo-unico`, `nuevo-nodo-pasivo`, `nuevo-afijo`, `importar-datos`, `balance-check`, `migracion-guardado`.
* **Subagentes** (`.claude/agents/`): `sim-reviewer` (revisa `src/sim` y `src/core`), `test-writer` (escribe tests gdUnit4).
* **Hooks** (`.claude/settings.json`): `gdformat` + `gdlint` tras cada edición de GDScript; tests antes de terminar si hay cambios y `GODOT_BIN` está definido.

## 11. Interfaz

* **Resolución base** $1920 \times 1080$, estiramiento `canvas_items` con aspecto `expand`, mínimo $1280 \times 720$.
* **Nodos `Control`** con un **`Theme`** único en `src/ui/theme/`; contenedores que se adaptan a la longitud del texto (español más largo que inglés).
* **Pantallas de la *slice*:** Combate (zona, oleada, jefe, clic, auto-avance), Árbol Pasivo + Nodos Generales, Alijo/Equipo, Forja Básica, Tienda de Apuestas, Filtro de Botín, Prestigio (con selección de zona de inicio), *Mientras estabas fuera*, Opciones.
* **Placeholders:** paquetes gratuitos (p. ej. Kenney) bajo `assets/`, sustituibles sin tocar la lógica.

## 12. Hitos de Desarrollo de la *Vertical Slice*

| Hito | Contenido | Criterio de cierre |
| :--- | :--- | :--- |
| **M0 — Fundaciones** | Repositorio, Git LFS, CI, gdUnit4, `gdtoolkit`, CLAUDE.md, skills, subagentes y hooks. | CI en verde con un test de ejemplo. |
| **M1 — Núcleo** | `BigNumber` + formateador, RNG, `GameClock`, `SaveService` con migraciones, `DataRegistry` e importador. | Tests de núcleo en verde; guardar y cargar un estado vacío. |
| **M2 — Combate de oleadas** | Zonas, oleadas, Minijefes, XP, niveles, árbol mínimo del Guerrero, oro. | Run jugable hasta la zona 49 sin jefes. |
| **M3 — Jefes y defensa** | Jefes de Área con temporizador, fase de clic, Exposición, capas defensivas, flujo de derrota, auto-avance. | Muro en Jefe de Área reproducible. |
| **M4 — Loot** | Drops, rarezas, afijos, Alijo, equipo, Tienda de Apuestas, Filtro de Botín, $\sim 10$ Únicos. | Ciclo de mejora de equipo completo. |
| **M5 — Forja** | Forja Básica, materiales, contador de intentos, Catalizadores T10–T8. | Re-roll con coste escalado y restricción por iLvl. |
| **M6 — Prestigio** | Puntos de Clase, Ascendencia Base, Marcha del Conquistador, Embestida, zona de inicio. | Run 1 $\rightarrow$ Prestigio $\rightarrow$ Run 2 más rápida. |
| **M7 — Offline** | Calculadora offline, pantalla *Mientras estabas fuera*, Vigilia. | Test offline coincide con la hoja. |
| **M8 — Pulido y *playtest*** | Pasada de UI, localización EN/ES completa, tests de balance, build de itch.io. | Los $8$ objetivos de la hoja se cumplen en el juego real. |
