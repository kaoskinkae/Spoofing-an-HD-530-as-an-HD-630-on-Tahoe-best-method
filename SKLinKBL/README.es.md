# SKLinKBL · Intel HD 530 en macOS Tahoe

[🇬🇧 English](README.md) · [PDF original de Claude, 6 páginas](SKLinKBL-guia-completa.pdf) · [Debate abierto #2](https://github.com/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/issues/2)

> **En estudio. La primera prueba terminó en un kernel panic.** Sigue sin demostrarse la aceleración con el ID original. Conserva la EFI que funciona. El PDF incluye cambios de arranque sin validar y su script original borra la copia anterior del escritorio. Para revisar el plist utiliza el generador revisado.

**Objetivo.** Comprobar si la Intel HD 530 de sobremesa puede mantener su identificador real `8086:1912` en Tahoe sin presentarse como una HD 630 (`8086:5912`). La propuesta sigue utilizando los controladores de Kaby Lake.

**Equipo de kaoskinkae** · HP Pavilion 2B47 · Intel Core i5-6400 Skylake · HD 530 · iMac17,1 · OpenCore 1.0.8 · Tahoe 26.7. Falta confirmar la compilación exacta del arranque fallido.

## Páginas 1 y 2 · Cómo se seleccionan los controladores

Según el PDF, con el falseo se cargaron los dos controladores KBL 24.0.5. SKLinKBL contiene únicamente un plist. Añade dos personalidades de IOKit que apuntan a los controladores de Apple.

| Controlador de Apple | Personalidad original → copia | IOClass | IOProbeScore |
| --- | --- | --- | ---: |
| AppleIntelKBLGraphics | Gen7 → Gen7_SKL | IntelAccelerator | 1000 |
| AppleIntelKBLGraphicsFramebuffer | AppleIntelFramebufferController → AppleIntelFramebufferController_SKL | AppleIntelFramebufferController | 80005 |

Ambas copias utilizan `IOPCIPrimaryMatch = 0x19128086` (dispositivo y fabricante). En la revisión estática sobre Tahoe 26.7.4 (25G429), el ID no aparecía en las dos listas originales. Solo cambió ese campo en cada personalidad. Que IOKit encuentre una coincidencia deja pendiente comprobar la inicialización, Metal, la aceleración de vídeo y la salida de imagen. Las referencias a GL, MTL, VA y VAME describen componentes auxiliares.

## Páginas 2 y 3 · Lo que lleva la EFI y lo que propone el PDF

| Parámetro | Configuración que funciona | Experimento del PDF |
| --- | --- | --- |
| device-id | Datos `12 59 00 00` → `0x5912` | Retirar el falseo y comprobar el ID efectivo |
| AAPL,ig-platform-id | **Ausente en la iGPU** | Se propone `0x59160000`, un framebuffer móvil |
| Framebuffer | Parches de memoria y conectores 1 y 2 | En la primera prueba se retiraron varios a la vez |
| Kernel → Add | Lilu y WhateverGreen activos, sin SKLinKBL | Entrada propuesta después de ambos, ExecutablePath vacío y Contents/Info.plist |

[Extracto de la iGPU](iGPU-reference.plist) · Solo contiene propiedades gráficas de `DeviceProperties → Add → PciRoot(0x0)/Pci(0x2,0x0)`. No es una configuración completa.

La ausencia de una propiedad explícita permite que el sistema seleccione un framebuffer durante el arranque. El valor `AAAWWQ==` del PDF equivale a `00 00 16 59`. Es una hipótesis y no forma parte del ejemplo que funciona. Tampoco figuran `igfxframe` ni `-igfxsklaskbl` en los argumentos aportados. Desde Ventura, WhateverGreen 1.7.1 ya activa la ruta de Skylake a Kaby Lake. Su documentación contempla identificadores KBL y reserva `igfxframe` para pruebas. El estudio investiga si se puede conservar el ID Skylake.

## Páginas 3 y 4 · Qué falta demostrar

Según el estudio, no se guardó una traza del fallo. Al retirar a la vez el falseo y los parches del framebuffer, quedaron varias posibles causas. Los ajustes de diagnóstico del PDF son propuestas. En el archivo aportado, `PanicNoKextDump` está activado. El reposo y el segundo HDMI se investigan por separado.

1. Comparar registros existentes con la referencia que funciona y separar los cambios de uno en uno. Conservar una EFI de recuperación independiente. Se puede colaborar sin arrancar con el inyector.
2. Aportar versiones exactas, conexión del monitor, motivo del panic y traza sin datos privados. La aparición de un controlador en la traza no demuestra por sí sola que lo causara.
3. Si alguien consigue arrancar, documentar el ID efectivo de la iGPU, framebuffer seleccionado, servicios asociados, Metal e imagen en pantalla. El nombre mostrado y la lista de controladores cargados no bastan. Un inyector sin ejecutable puede quedar fuera de esa lista.

## Páginas 5 y 6 · Material de revisión

- [Inyector original 1.0.0](SKLinKBL.kext/Contents/Info.plist) · [Generador Bash revisado](make_SKLinKBL.sh) · [ZIP del estudio](SKLinKBL-study.zip) · [SHA-256](SHA256SUMS.txt)
- Para inspeccionar el plist en un Mac con los dos controladores KBL, ejecuta `bash make_SKLinKBL.sh 1912` en una carpeta con permiso de escritura. Crea una carpeta nueva y comprueba ambas coincidencias sin instalar nada. El resultado leído como plist coincide con el original. La prueba de generación no valida el arranque.

**Créditos** · kaoskinkae aportó el equipo, la configuración y el resultado inicial. Claude preparó el PDF y el generador original. Codex revisó el material, adaptó el generador y redactó estas notas. Las personalidades proceden de Apple. Fuentes de Acidanthera y colaboradores de WhateverGreen · [Opciones 1.7.1](https://github.com/acidanthera/WhateverGreen/blob/1.7.1/README.md) · [Código gráfico](https://github.com/acidanthera/WhateverGreen/blob/1.7.1/WhateverGreen/kern_igfx.cpp) · [Tablas de framebuffer](https://github.com/acidanthera/WhateverGreen/blob/master/Manual/FAQ.IntelHD.en.md).
