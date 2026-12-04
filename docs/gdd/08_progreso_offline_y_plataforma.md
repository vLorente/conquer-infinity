# Game Design Document (GDD): Progreso Offline y Plataforma

**Título del Proyecto:** Conquer Infinity *(Provisional)*

**Documentos relacionados:** Supervivencia y Defensa (§5.1 Modelo Agregado), Progresión y Curvas, Loot y Equipamiento (§7 Filtro de Botín), Árbol Pasivo (§2 Plantillas de Auto-Asignación), Arquitectura Técnica.

## 1. Decisiones Cerradas

| Decisión | Resolución |
| :--- | :--- |
| **Progreso offline** | **Sí**, con **tope de tiempo ampliable**. |
| **Actividad offline** | El personaje **farmea su zona actual**: Oro, XP y Botín (pasado por el Filtro). No avanza de zona ni se enfrenta a jefes. |
| **Eficiencia offline** | **$50\%$** de la ganancia con el juego abierto, **ampliable**. |
| **Tope offline base** | **$4\text{ h}$** (reducido desde $8\text{ h}$ tras la hoja de balance). |
| **Plataforma (1.ª versión)** | **PC: Steam + itch.io.** |
| **Idiomas** | **Inglés** como idioma principal + **traducción al español** desde la primera versión. |

## 2. Progreso Offline

### 2.1. Tiempo Computable
`Δt_offline = min(ahora − marca_de_guardado, Tope_offline)`

* **Tope base:** $4\text{ h}$. Una sesión offline completa al $50\%$ equivale a $2\text{ h}$ de juego activo en la zona de farmeo.
* **Ampliación del tope (permanente):** Ligada a los hitos de cuenta, por ejemplo $+2\text{ h}$ por cada Jefe Maestro derrotado por primera vez (propuesta, ajustable).
* **Si el reloj del sistema retrocede** (marca de guardado en el futuro), `Δt_offline = 0`. No se aplica ninguna otra protección: es un juego para un jugador.
* **Referencia de balance:** Con el tope de $4\text{ h}$, una sesión completa aporta $\sim 23$–$30$ niveles en la zona anterior al muro (hoja de balance, sección *Progreso offline*). Como el coste de cada nivel crece de forma exponencial, reducir la XP a la mitad solo resta unos pocos niveles: el ajuste se valora mejor en horas de juego activo equivalentes.

### 2.2. Eficiencia
* **Base:** $50\%$.
* **Ampliación:** Nodo General ***Vigilia*** (coste Oro + XP, se reinicia con la *run*) que sube la eficiencia por rangos hasta un máximo del $100\%$ (propuesta, ajustable).

### 2.3. Cálculo (Modelo Agregado)
Usa el mismo modelo que las oleadas estándar (doc. Supervivencia §5.1); no se simula combate golpe a golpe.

1. **Zona de farmeo estable:** Si en la zona actual `Sostenimiento < DPS_entrante_efectivo` (el personaje moriría), se aplica el retroceso de zona de forma iterativa hasta la zona más alta en la que el personaje sobrevive indefinidamente. El farmeo offline se calcula en esa zona.
2. **Ritmo de derrotas:** `Derrotas/s = DPS_efectivo / Vida(z)` (limitado por el ritmo mínimo de aparición de enemigos).
3. **Recompensas:**
   * `Oro = Derrotas/s × Oro(z) × Δt × eficiencia`
   * `XP = Derrotas/s × XP(z) × Δt × eficiencia`
   * `Drops esperados = Derrotas × P_normal (con Nodos Generales) × eficiencia`
4. **Generación de Botín:**
   * Los objetos se generan individualmente hasta un máximo de **$200$ tiradas** y se pasan por el **Filtro de Botín** (los que no lo cumplen se desmantelan en materiales u oro).
   * Por encima de ese límite, el excedente se convierte **directamente en materiales** según la proporción esperada de rarezas, sin generar objetos (rendimiento y control del inventario).
5. **XP y Plantillas:** La XP obtenida se asigna automáticamente siguiendo la **Plantilla de Auto-Asignación** activa, en el mismo orden que durante el juego.

### 2.4. Pantalla de Regreso
Al abrir el juego se muestra un resumen ***Mientras estabas fuera*** (*While you were away*): tiempo computado (y tiempo perdido por tope), zona farmeada, Oro, XP, niveles y rangos asignados, objetos conservados por el filtro y materiales obtenidos.

### 2.5. Juego Abierto en Segundo Plano
* Con el juego abierto (aunque esté minimizado o sin foco), la simulación se calcula a **$100\%$ de eficiencia** a partir del **tiempo real del sistema**, nunca contando *frames*.
* Si el motor reduce el ritmo de actualización en segundo plano y aparece un salto de tiempo grande, ese intervalo se resuelve con el **modelo agregado al $100\%$** en lugar de simular cada *tick*.
* Los combates contra jefes nunca se resuelven en segundo plano ni offline.

## 3. Plataforma: PC (Steam + itch.io)

### 3.1. Sistemas Operativos
* **Windows:** Plataforma principal de desarrollo y pruebas.
* **Linux:** Exportación secundaria, prácticamente gratuita en Godot (útil también para Steam Deck).
* **macOS:** Opcional. Requiere firma y notarización con una cuenta de desarrollador de Apple de pago; se pospone hasta tener tracción.

### 3.2. Pantalla e Interfaz
* **Resolución de referencia:** $1920 \times 1080$. Mínima soportada: $1280 \times 720$ (cubre también $1280 \times 800$ de Steam Deck).
* **Escalado:** modo de estiramiento `canvas_items` con aspecto `expand`, para que la interfaz densa (árbol, forja, filtro) aproveche pantallas panorámicas.
* **Entrada:** Ratón y teclado como control principal, con atajos de teclado para las pantallas frecuentes (árbol, alijo, forja, tienda). El mando no se contempla en la primera versión.

### 3.3. Steam
* **Integración:** Addon **GodotSteam** para logros y presencia.
* **Guardado en la nube:** **Steam Cloud** (Auto-Cloud sobre la carpeta de guardado). La marca de tiempo del guardado es la que usa el cálculo offline.
* **Requisitos de tienda:** Tasa de Steam Direct por juego y página de tienda publicada con antelación para acumular listas de deseados. Página de tienda en inglés y español.

### 3.4. itch.io
* **Uso:** Demos, *playtests* y versiones tempranas, publicados con la herramienta de línea de comandos **butler**.
* **Versión web opcional:** Con GDScript, la exportación web de Godot es viable para una demo sin instalación (el guardado del navegador es menos fiable, aceptable para una demo).

### 3.5. Guardado
* **Ubicación:** `user://` de Godot (carpeta de datos de usuario del sistema operativo).
* **Formato:** **JSON versionado** con funciones de migración entre versiones (detalle en el documento de Arquitectura Técnica).
* **Frecuencia:** Autoguardado cada $30\text{ s}$, al cerrar el juego y tras eventos importantes (Prestigio, forja, jefe derrotado).
* **Copias de seguridad:** Rotación de las últimas $3$ partidas guardadas para recuperar archivos corruptos.

## 4. Localización: Inglés (Principal) + Español

### 4.1. Reglas de Implementación
* **Todo texto visible pasa por el sistema de traducción de Godot** (`tr()` / claves de traducción) desde el primer día; nunca se escriben cadenas directamente en escenas o código.
* **Claves en inglés** con formato descriptivo (ej. `ITEM_UNIQUE_KAOM_NAME`, `UI_FORGE_REROLL`), almacenadas en una tabla **CSV** (columnas `keys`, `en`, `es`) importada por Godot. Se puede migrar a ficheros `.po` si se incorporan traductores externos.
* **Idioma por defecto:** Inglés. Al primer arranque se detecta el idioma del sistema (o de Steam) y se selecciona español si corresponde; siempre cambiable desde Opciones.
* **Datos de juego** (afijos, Únicos, nodos, descripciones de clase) referencian claves de traducción en sus *Resources*, no texto literal.

### 4.2. Textos con Valores Dinámicos
* Las descripciones de afijos y nodos usan **plantillas con marcadores** (ej. `"+{value}% Attack Speed"` / `"+{value}% de velocidad de ataque"`), porque el orden de las palabras cambia entre idiomas.
* Contemplar **plurales** en textos con cantidades (ej. *1 charge / 2 charges*, *1 carga / 2 cargas*).

### 4.3. Formato Numérico
* Los números grandes (`BigNumber`) se muestran con un formateador propio que respete el idioma: separador decimal (`1.5` en inglés / `1,5` en español) y sufijos.
* **Notación configurable** por el jugador: sufijos abreviados (*K, M, B, T…*), científica (`1.5e30`) o ingeniería. Por defecto: sufijos hasta un umbral y científica a partir de ahí.
* **Sufijos iguales en todos los idiomas (decisión cerrada):** se usan los sufijos de la escala corta inglesa (*K, M, B, T, Qa, Qi, Sx, Sp, Oc, No, Dc*) también en español, como es habitual en los incrementales. Solo cambia el separador decimal según el idioma. Siguen siendo claves de traducción (`NUMBER_SUFFIX_*`), por si en el futuro se añade un idioma que lo requiera.

### 4.4. Interfaz y Tipografía
* Las cadenas en español suelen ser **más largas** que en inglés: los botones y paneles deben usar contenedores que se adapten al texto y probarse con ambos idiomas.
* Las fuentes deben incluir el juego de caracteres español completo (`ñ`, `á`, `é`, `í`, `ó`, `ú`, `ü`, `¿`, `¡`).

### 4.5. Nombres en el GDD
* Los nombres de objetos, nodos, clases y mecánicas de los documentos de diseño son **nombres de trabajo en español**. Cada uno necesitará su nombre definitivo en inglés (idioma principal) al crear su clave de traducción.

## 5. Puntos Pendientes
* **Calibración** de la ampliación del tope por hitos y de los rangos de *Vigilia* en la hoja de balance.
* **Nombres en inglés** de clases, Únicos, Primigenios, nodos y materiales.
