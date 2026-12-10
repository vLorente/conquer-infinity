# Arte — M4: Loot

**Issue:** #13 (épica #10). **Código del hito:** M4a hecho (#6); M4b (Únicos) pendiente.

**Objetivo:** iconos de todo el equipo de la *slice*, presentación de la rareza y efectos de botín.

**Referencias:** `README.md`, `docs/gdd/05_loot_y_equipamiento.md` (§3, §4, §5 y §8).

## 1. Bases de Equipo ($32 \times 32$)

$8$ bases × $2$ variantes visuales por tramo de iLvl ($1$–$100$ y $101$–$200$, coherentes con los biomas) = **$16$ iconos**. La primera variante es P1; la segunda, P2.

| Base | Ranura |
| :--- | :--- |
| Espada de Guerrero | Arma |
| Escudo de Cometa | Mano secundaria |
| Yelmo de Hierro | Casco |
| Coraza de Hierro | Pechera |
| Guanteletes de Hierro | Guantes |
| Grebas de Hierro | Botas |
| Amuleto de Hueso | Amuleto |
| Anillo de Hierro | Anillo |

La rareza **no se dibuja en el icono**: la marca el marco de la interfaz (§3).

## 2. Únicos ($32 \times 32$, M4b)

**$10$ iconos propios** (P1 en M4b). Propuesta de selección (Loot §5), priorizando la sinergia con el Guerrero y cubriendo todas las ranuras. **Pendiente de confirmar en `docs/gdd/05_loot_y_equipamiento.md`.**

| Único | Ranura |
| :--- | :--- |
| Filo del Martillo Compulsivo | Arma (espada) |
| Quebrantacráneos de Kaom | Arma (maza) |
| Égida de Espinas Negras | Mano secundaria |
| Yelmo de la Furia Ciega | Casco |
| Coraza del Coloso Imparable | Pechera |
| Garras de Sangre Seca | Guantes |
| Guanteletes del Clic Frenético | Guantes |
| Grebas de la Carga Implacable | Botas |
| Talismán del Verdugo | Amuleto |
| Sello del Bucle Eterno | Anillo |

## 3. Interfaz de Inventario

| Asset | Detalle | Prioridad |
| :--- | :--- | :--- |
| **Marcos de rareza** | Común (blanco), Mágico (azul), Raro (amarillo) y Único (naranja) | P1 |
| **Siluetas de ranura vacía** | Arma, mano secundaria, casco, pechera, guantes, botas, amuleto y anillo ($8$) | P1 |
| **Marco de *tooltip* de objeto** | Variante del *tooltip* base con cabecera coloreada por rareza | P1 |

## 4. Efectos y Cofre

| Asset | Uso | Prioridad |
| :--- | :--- | :--- |
| Haz de botín por rareza ($4$ colores) | Caída de objeto | P1 |
| Icono de Cofre de Área (cerrado y abierto) | Recompensa de jefe | P1 |
| Apertura del Cofre de Área ($4$–$6$ frames) | Primera victoria contra un Jefe de Área | P2 |

## 5. Nodos Generales ($32 \times 32$)

*Veta de Fortuna*, *Ojo del Tasador*, *Instinto Mercantil*, *Erudición Arcana*, *Golpe Maestro* y *Vigilia* (**$6$ iconos**, P1). Se producen cuando se implementen los Nodos Generales; si eso ocurre en otro hito, se mueven a él.

## 6. Criterios de Cierre
* Iconos de $32 \times 32$ legibles a $\times 2$ en el inventario; la rareza solo la indica el marco.
* El inventario y el Alijo usan los iconos y marcos definitivos.
