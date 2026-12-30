# Instalador MicroControler

Este directorio instala, actualiza y valida las librerías de microcontrolador de GEN Framework.

| Archivo | Uso |
|---------|-----|
| `microcontroler.py` | Hace la instalación, la actualización y la validación. |
| `microcontroler.bat` | Lanzador de Windows. |
| `microcontroler.bash` | Lanzador de Linux / WSL. |
| `microcontroler.cfg` | Lista de paquetes. |

Windows y Linux usan los mismos comandos y los mismos selectores.

```text
microcontroler.bat  <COMMAND> <SELECTOR> <absolute_path>
microcontroler.bash <COMMAND> <SELECTOR> <absolute_path>
```

El instalador de GEN acepta los mismos comandos y los mismos selectores:

```text
install.bat  <COMMAND> <SELECTOR> <absolute_path>
install.bash <COMMAND> <SELECTOR> <absolute_path>
```

`COMMAND` va en mayúsculas. La ruta tiene que ser absoluta.

`INSTALL GEN`, sin otro selector, instala por defecto `ESP32`, `STM32_F0`, `STM32_F4` y `STM32_WB`. Un paquete que ya está presente y es válido se deja como está. `INSTALL GEN_NOTANDROID` omite Android y también instala ese conjunto.

Los paquetes STM32 HAL1 se instalan en `ThirdPartyLibraries/STM32`. La librería ESP32 se instala en `ThirdPartyLibraries/esp-idf`.

Los compiladores de host de ESP-IDF no los instala este script. Eso lo hace `INSTALL ESP_IDF_TOOLCHAIN`.

## Comandos

| Comando | Qué hace |
|---------|----------|
| `INSTALL` | Instala el selector. Un paquete presente y válido se deja como está. |
| `UPDATE` | Sustituye los paquetes del selector y los vuelve a instalar. |
| `CHECK` | Valida el selector. No descarga. Si falta un paquete, termina con error. |

Sin argumentos, el script muestra la ayuda.

Un directorio incompleto hace fallar `INSTALL`. En ese caso hay que usar `UPDATE`.

## Selectores

| Selector | Qué selecciona |
|----------|----------------|
| `STM32` | Todos los paquetes STM32 HAL1 soportados. No incluye ESP32. |
| `ESP32` | La librería `esp-idf`. |
| `STM32_C0` … `STM32_WL3` | Un solo paquete STM32 HAL1. |

Selectores de serie STM32:

`STM32_C0`, `STM32_F0`, `STM32_F1`, `STM32_F2`, `STM32_F3`, `STM32_F4`, `STM32_F7`, `STM32_G0`, `STM32_G4`, `STM32_H5`, `STM32_H7`, `STM32_H7RS`, `STM32_L0`, `STM32_L1`, `STM32_L4`, `STM32_L5`, `STM32_N6`, `STM32_U0`, `STM32_U3`, `STM32_U5`, `STM32_WB`, `STM32_WB0`, `STM32_WBA`, `STM32_WL`, `STM32_WL3`.

`STM32_F0` instala `STM32CubeF0`. La misma forma vale para el resto de series.

Las series HAL2 `STM32_C5`, `STM32_G5` y `STM32_H7P` no están soportadas. El script las rechaza.

La librería ESP32 de `microcontroler.cfg` es `esp-idf` versión `v6.1.1`.

## Ejemplos

Windows:

```bat
microcontroler.bat INSTALL STM32 C:\Projects\GENFrameWork
microcontroler.bat INSTALL STM32_F0 C:\Projects\GENFrameWork
microcontroler.bat INSTALL ESP32 C:\Projects\GENFrameWork
microcontroler.bat CHECK STM32 C:\Projects\GENFrameWork
microcontroler.bat CHECK STM32_F0 C:\Projects\GENFrameWork
microcontroler.bat UPDATE STM32_F0 C:\Projects\GENFrameWork
microcontroler.bat UPDATE ESP32 C:\Projects\GENFrameWork

install.bat INSTALL STM32 C:\Projects\GENFrameWork
install.bat INSTALL STM32_F0 C:\Projects\GENFrameWork
install.bat INSTALL ESP32 C:\Projects\GENFrameWork
install.bat CHECK STM32 C:\Projects\GENFrameWork
install.bat UPDATE ESP32 C:\Projects\GENFrameWork
```

Linux / WSL:

```bash
./microcontroler.bash INSTALL STM32 /home/[user]/Projects/genframework
./microcontroler.bash INSTALL STM32_F0 /home/[user]/Projects/genframework
./microcontroler.bash INSTALL ESP32 /home/[user]/Projects/genframework
./microcontroler.bash CHECK STM32 /home/[user]/Projects/genframework

./install.bash INSTALL STM32 /home/[user]/Projects/genframework
./install.bash INSTALL STM32_F0 /home/[user]/Projects/genframework
./install.bash INSTALL ESP32 /home/[user]/Projects/genframework
./install.bash CHECK STM32 /home/[user]/Projects/genframework
```

## Descarga

STM32: el script clona el repositorio oficial de ST e inicializa los submódulos del HAL y del dispositivo CMSIS. Los submódulos de BSP y de middleware quedan sin inicializar. Hace falta Git.

ESP-IDF: el script descarga el zip oficial de la versión fijada en `microcontroler.cfg`, comprueba el SHA-256 y deja el árbol como lo usa GEN: submódulos en su sitio, sin metadatos de Git y con `version.txt`. Si el zip no se puede usar, clona la etiqueta de ESP-IDF.

Hace falta que exista `ThirdPartyLibraries` en la ruta indicada.
