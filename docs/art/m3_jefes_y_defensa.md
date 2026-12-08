# Arte — M3: Jefes y Defensa

**Issue:** #12 (épica #10). **Código del hito:** hecho (#5).

**Objetivo:** arte de los cuatro Jefes de Área y sus fases de clic, efectos de las mecánicas del Guerrero e iconos de estado. Incluye **el Bioma II completo**, porque la primera *run* ya alcanza las zonas $100$–$150$ (`docs/gdd/07_progresion_y_curvas.md` §9.2).

**Referencias:** `README.md` (criterios y animaciones por tipo), `00_direccion_de_arte.md` (§7.3), `docs/gdd/01_core_loop.md` §4, `docs/gdd/04_supervivencia_y_defensa.md` §2 y §7.

## 1. Bioma II — *El Bosque Ahogado* (zonas $101$–$200$)

Bosque anegado tras una crecida antigua: troncos podridos, agua negra, niebla baja y hongos luminiscentes.

* **Acento de color:** verde azulado bioluminiscente (hongos, ojos y luciérnagas) sobre azules y verdes muy apagados.

### 1.1. Fondos

| Asset | Tamaño | Prioridad |
| :--- | :--- | :--- |
| Capa lejana: copas muertas y niebla | $480 \times 270$ | P1 |
| Capa media: troncos anegados y hongos luminosos | $960 \times 270$, encadenable | P1 |
| Capa de suelo: cieno y agua somera | $480 \times 60$, encadenable | P1 |

### 1.2. Enemigos Básicos ($64 \times 64$)

| Enemigo | Concepto | Silueta | Prioridad |
| :--- | :--- | :--- | :--- |
| **Ahogado** | Cadáver hinchado que gotea agua negra | Humanoide encorvado | P1 |
| **Acechador del Cieno** | Reptil anfibio de mandíbulas largas | Baja y horizontal | P1 |
| **Portador de Esporas** | Criatura fúngica con sombrero luminoso | Alta y redondeada | P1 |
| **Moscardón del Pantano** | Insecto gigante (en vuelo) | Flotante | P1 |

### 1.3. Minijefes ($96 \times 96$)

| Minijefe | Zonas | Concepto | Prioridad |
| :--- | :--- | :--- | :--- |
| **Barquero Ahogado** | $110$ y $160$ | Remero no-muerto con farol | P1 |
| **Coloso del Cieno** | $120$ y $170$ | Gólem de barro y raíces | P1 |
| **Reina de la Colmena** | $130$ y $180$ | Insecto enorme con aguijón | P1 |
| **Druida Podrido** | $140$ y $190$ | Chamán cubierto de hongos | P1 |

Cada minijefe lleva su variante de paleta para la segunda aparición (zonas $160$–$190$).

## 2. Jefes de Área ($128 \times 128$)

| Jefe | Zona | Bioma | Concepto | Barrera de la fase de clic |
| :--- | :--- | :--- | :--- | :--- |
| **El Señor de la Carroña** | $50$ | I | Gigante necrófago coronado con huesos | **Canalización**: absorbe almas de los cadáveres del campo |
| **El Mariscal Hueco** | $100$ | I | El antiguo comandante de la legión, alzado como no-muerto | **Barrera rúnica** de juramentos rotos |
| **La Madre del Cieno** | $150$ | II | Masa anfibia gigantesca | **Cristales de curación**: brotes luminosos que la regeneran |
| **El Rey Ahogado** | $200$ | II | Monarca no-muerto con corona de coral y raíces | **Canalización** de la marea |

* **Animaciones:** `idle`, `attack`, `hit`, `death` y `channel` (`README.md` §2). Todas P1.
* **Golpe pesado:** el `attack` debe leerse como un golpe lento y telegrafiado (un golpe cada $3\text{ s}$; `docs/gdd/04_supervivencia_y_defensa.md` §2).
* **Fase de barrera:** el jefe pasa a `channel` en bucle mientras la barrera está activa; el temporizador se pausa y el jefe sigue atacando.

## 3. Efectos Visuales

| Efecto | Uso | Prioridad |
| :--- | :--- | :--- |
| Golpe Aplastante | Clic en jefe: golpe de escudo, onda de choque y *hitstop* | P1 |
| Barrera de jefe ($3$ variantes: canalización, rúnica y cristales de curación) | Fase de clic de los Jefes de Área | P1 |
| Rotura de barrera | Al completar los $20$ clics en $10\text{ s}$ | P1 |
| Aura de Frenesí + estela | Estado Frenesí (con *shader*) | P1 |
| Goteo de Sangrado | Sobre el enemigo, uno por carga (hasta el tope) | P1 |
| Brasas de Ira ($3$ niveles: $25$ / $50$ / $75$ %) | Sobre el Guerrero | P2 |
| Chispa de Bloqueo | En el escudo del Guerrero (complementa la animación `block`) | P2 |
| Aturdimiento de canalización | Destello en la barra del jefe | P2 |

## 4. Iconos

| Grupo | Iconos | Tamaño | Prioridad |
| :--- | :--- | :--- | :--- |
| **Estados** | Sangrado (con contador), Frenesí, Exposición (con contador) y Aturdido | $16 \times 16$ | P1 |
| **Notables** | *Impacto Sísmico*, *Piel de Hierro* y los que defina el árbol reducido | $32 \times 32$ | P1 |
| ***Keystone*** | *Técnica Resuelta* | $32 \times 32$ | P1 |

## 5. Interfaz de Jefe

| Asset | Detalle | Prioridad |
| :--- | :--- | :--- |
| **Barras** | Ira, temporizador de jefe ($30\text{ s}$) y barrera ($20$ clics) | P1 |
| **Botón *Desafiar Jefe*** | Variante destacada del botón base | P1 |
| **Números de daño** | Color de Sangrado | P1 |

## 6. Criterios de Cierre
* Cada combate de jefe se lee bien a $\times 4$: golpe pesado telegrafiado y fase de barrera claramente distinta.
* El cambio a la zona $101$ sustituye fondos y *pool* de enemigos.
* Assets P1 importados y usados en las escenas de oleadas y jefes.
