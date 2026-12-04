# UI Visibility

*(Instrucciones en español más abajo.)*

Controls when parts of the interface are visible in **WoW: Forever**, and helps you read the names of the characters you point at. Every part is a module that can be turned on or off.

## What it does

The options have a page for each part of the interface, listed on the left. Some pages hold two modules, one under the other. Turn a module on or off with **Enabled** in its header.

### Action bars

Action Bars 1 to 8, and the class bars (Stance, Pet, Possess and Totem).

### Unit frames

- **Unit frames**: Player, pet, target, target of target, focus, party (classic and raid-style), raid frames, raid manager, boss frames, totem timers and cast bar.
- **Personal Resource Display**: By default, fully visible in combat, half visible while health or resources regenerate, and hidden when everything is full. Every opacity can be changed (what counts as regenerating is set in the General page), and the bar text can show only in combat. Two dropdowns add the same conditions as Show when (mouse over it, mounted, with a target...), each with its own opacity: **Also show when** can only make the display more visible, and **Also hide when** can only make it less visible, even in combat. If both apply, hide wins. It can also be part of a hover group.

### Interface

- **Interface**: Chat (with its tabs and buttons), social button, quest tracker, Questie tracker, buffs, debuffs, bags, main menu, queue status, reputation bar, durability figure, zone announcements (the big zone name when you enter one) and error messages (like "Not enough mana").
- **Experience bar**: By default, hidden, shown on mouse hover and for a few seconds after gaining experience.

### Minimap

The map itself, the minimap border, zone text, clock, calendar, tracking, mail, addon button, compass border, zoom buttons, instance difficulty, day/night icon and other addons' minimap buttons. **Map** covers everything inside the minimap: terrain, your arrow, party and quest markers, tracking dots and addon buttons. At 0% it fades out and is then hidden completely, so it can't be clicked or zoomed; hovering where it sits still shows it if **Mouse over it** is ticked. At a partial opacity the markers stay fully visible, because the game draws them at full opacity.

### Names

- **Name at the cursor**: While you hover a player or NPC, their name shows in big letters next to the cursor, in the game's name colors, at any distance. It can also show their level (colored by difficulty, and optionally not on friendly NPCs), the title of friendly NPCs under their name (like <Food & Drink Vendor>), and a quest mark when they're part of one of your active quests.
- You choose who it's for (allied players, enemy players, friendly NPCs, hostile NPCs) and when to hide it (in combat, in an instance, on dead characters, on characters close enough to have a nameplate, or over the interface).
- **Tooltip**: The tooltip can show next to the cursor instead of in the corner, bigger, and after a short delay.
- **Names above heads**: Turn the game's own names above heads on or off by category (allied and enemy players, hostile, interactive and special NPCs, pets, guardians and minions, totems, critters, your own name, weak enemies, guild names and titles). One button, or `/uiv togglenames` in a macro, hides them all and brings them back exactly as they were. It can hide only the names, or the names and the whole interface (like Alt+Z), by hand or automatically while you're away or after some time out of combat. That button can also sit on your screen, always visible or only on mouse hover. While everything is hidden, the chat shows while you type (press Enter) and hides again when you're done. Names never stay hidden after the game closes: they're put back when you log out or reload, and if the game crashes while they're hidden, they're shown again at your next login.

### Shown, Hidden or Show when

In the Action bars, Unit frames, Interface and Minimap modules, every element has a menu where it can be:

- **Shown**: the game's normal behavior. The addon doesn't touch the element.
- **Hidden**: invisible, and it ignores the mouse. Keybinds of hidden action bars still work.
- **Show when**: tick one or more conditions. The element shows while any of them is true:
  - Mouse over it, in combat, out of combat, regenerating (health or resource), I have a target, my target is an enemy, in a group, in an instance, resting (inn or city), mounted, flying, swimming, moving, standing still, dragging a spell or item.
  - Two opacities in the same menu: **when shown** (100% by default) and **otherwise** (0% by default). For example, a bar at 50% that goes to 100% when you hover it.
  - **Regenerating** works like the Personal Resource Display, for any element: with it ticked, the element shows while your health or resource refills out of combat, at its own opacity (50% by default). For example, tick **In combat** and **Regenerating** for a frame at 100% in combat, 50% while regenerating and hidden when everything is full.
  - While it's invisible it can't be clicked, so you can't press a hidden ability by mistake. Keybinds always work.
  - In combat, the game doesn't let addons change what can be clicked, so it's decided when combat starts: what's visible then (or appears because you're in combat) can be clicked. With **No clicks on invisible elements in combat** (General page, on by default, for every module), anything invisible when combat starts stays unclickable until it ends, even if it shows on hover. Turn it off to keep those clickable during the fight.

Settings from older versions are kept: **On hover** is now Show when with **Mouse over it** ticked.

**Hide glows too** (Action bars, needs Glowing Bars, on by default): some addons, like Glowing Bars, make glowing buttons ignore their bar's opacity so they always show. With this on, buttons on bars that UI Visibility hides or fades follow their bar, glow included, on the action bars and the class bars. Bars set to Shown aren't affected.

**Live Portraits**: if you use it, its 3D portraits hide together with their unit frame. Nothing to set up.

Parts that your game version doesn't have aren't listed in the options.

### Hover groups

**Hover groups** show elements together across modules: put elements from any of the four modules above, or the Personal Resource Display, in a group (for example Action Bar 1, the player frame and the bags), and hovering any of them shows every element of the group that has **Mouse over it** ticked. There are eight groups. Each group can have its own **delay after hover**; otherwise it uses the one in the General page.

- Other elements can be in a group too (for example one in **Shown** mode): hovering them shows the rest of the group.
- Elements in **Hidden** mode stay hidden.
- A group needs at least two elements.
- **Show hover elements together**, which older versions had in each module, is now done with hover groups. If you had it on, your settings were moved to a hover group.

### Settings per character

In the General page, under **Settings for this character**:

- **Use account-wide settings** (on by default): every character with it on shares the same settings. Turn it off to give a character its own, starting as a copy of the account-wide ones.
- **Copy settings from**: copies the account-wide settings, or another character's own settings, to this character.

Both reload the interface. The language is always shared.

## Before you start: parts that are off in the game

UI Visibility only controls parts of the interface that the game is showing. Some of them are **off by default in the WoW client** and have to be turned on there first:

- **Personal Resource Display**: Turn it on in **Edit Mode** (check "Personal Resource Display"). Then select it and set its **Visibility** to **Always** and its **Opacity** to **100%**, so UI Visibility decides when it shows. Turn on **Show Bar Text** if you want the health and resource numbers in combat.
- **Action Bars 2 to 8**: Turn them on in **Edit Mode** or in **Options > Action Bars**.
- **Class bars**: The Stance, Pet, Possess and Totem bars can be turned off in **Edit Mode**. They also only appear for classes and situations that use them (for example the Pet Bar with a pet out).
- **Focus frame, party frames and raid manager**: They only appear when you have a focus or are in a group.
- **Questie tracker**: Needs the Questie addon.
- **Names, "Has a nameplate"**: Only matters if you have nameplates turned on (Shift+V for friendly nameplates, V for enemy nameplates).

## Other details

- Every element starts as **Shown**, so nothing changes until you choose what to hide.
- Everything is shown in **Edit Mode**, so you can move it.
- The chat is always shown while you type a message.
- **Fade smoothness** (0 to 10) sets how fast elements appear and disappear. 0 is instant.
- **Delay after hover** (0 to 5 seconds, 0.5 by default) sets how long an element stays visible after the mouse leaves it, before it starts fading out.
- Action bars and unit frames can't be fully changed during combat: if you change their mode in a fight, they become invisible right away, but they keep reacting to the mouse until combat ends.
- The game doesn't let addons know where a character's head is on screen, so the bigger name follows the cursor instead of replacing the name above the head.
- Available in English and Spanish.

## Installation

1. Put the `UIVisibility` folder inside `World of Warcraft\_forever_\Interface\AddOns\`.
2. It must look like `...\Interface\AddOns\UIVisibility\UIVisibility.toc`, with no extra folder in between.
3. If you used the separate addons (PRDVisibility, XPBarVisibility, ClassBarsVisibility, MinimapElementsVisibility), disable or delete them. UI Visibility warns you in chat if one of them is still enabled.
4. Turn on the parts you want in the game, as explained in **Before you start**.

## Options and commands

Options are in **Options > AddOns > UI Visibility**, and in a window with the same pages that opens with `/uiv` or by clicking UI Visibility in the minimap's addon button. The pages are listed on the left: **General**, then **Action bars**, **Unit frames** (with the Personal Resource Display), **Interface** (with the experience bar), **Minimap**, **Names** and **Hover groups**. Modules that are off show in grey. The General page has the options shared by every module: fade smoothness, delay after hover, clicks in combat, what counts as regenerating, settings for this character, language and help. Hover any option to see what it does.

- `/uiv`: Opens the options window
- `/uiv prd`, `xp`, `bars`, `actionbars`, `unitframes`, `interface`, `minimap`, `names`, `groups`: Opens the page of that module
- `/uiv options`: Opens the pages in the game's Options menu
- `/uiv help`: Opens the help window
- `/uiv status`: Shows the state of every module
- `/uiv perf`: Shows how long each module takes per update, to check its impact on performance
- `/uiv debug` (or `/uiv regen debug`): How regeneration is being detected, and its timing
- `/uiv list`: Lists the addon minimap buttons found
- `/uiv add Name`: Adds an addon minimap button that wasn't found
- `/uiv remove Name`: Removes a button you added
- `/uiv togglenames`: Hides all names above heads, or brings them back as they were

The old commands still work: `/prdv`, `/xpbv`, `/cbv` and `/mev` open their page.

### Addon minimap buttons

They are found automatically when they use the common LibDBIcon library or have "MinimapButton" in their name. If one is missing from `/uiv list`:

1. Type `/fstack` and hover the button.
2. Look for its name at the top of the list (for example `MyAddonButton`).
3. Type `/uiv add MyAddonButton` (names are case-sensitive).

## If the addon stops loading

After a WoW: Forever update, the addon may stop loading.

1. At character select, open the AddOns list and find UI Visibility.
2. If it says **Out of date**, check **Load out of date AddOns** at the top of the list. That's all.
3. If it says **Incompatible**:
   1. Enter the game and type `/dump select(4, GetBuildInfo())` in chat. It prints a number, for example 16001.
   2. Open `UIVisibility.toc` with Notepad.
   3. Replace the number in the first line: `## Interface: 16001`
   4. Save the file and restart the game.

Never put an invented number like 00000 in that line: the game marks it as Incompatible and the addon will not load at all.

---

# UI Visibility (español)

Controla cuándo se ven las partes de la interfaz en **WoW: Forever**, y te ayuda a leer el nombre de los personajes que apuntas. Cada parte es un módulo que se puede activar o desactivar.

## Qué hace

Las opciones tienen una página por cada parte de la interfaz, listadas a la izquierda. Algunas páginas tienen dos módulos, uno debajo del otro. Activa o desactiva un módulo con **Activado** en su encabezado.

### Barras de acción

Barras de acción 1 a 8, y las barras de clase (posturas, mascota, posesión y tótems).

### Marcos de unidad

- **Marcos de unidad**: Jugador, mascota, objetivo, objetivo del objetivo, foco, grupo (clásico y estilo banda), marcos de banda, administrador de banda, marcos de jefes, tiempos de tótems y barra de lanzamiento.
- **Personal Resource Display**: Por defecto, totalmente visible en combate, a medias mientras se regenera la vida o el recurso, y oculto cuando todo está lleno. Cada opacidad se puede cambiar (qué cuenta como regeneración se elige en la página General), y el texto de las barras puede verse solo en combate. Dos menús agregan las mismas condiciones de Mostrar cuando (mouse encima, montado, con objetivo...), cada uno con su propia opacidad: **Mostrar también cuando** solo puede hacerlo más visible, y **Ocultar también cuando** solo puede hacerlo menos visible, incluso en combate. Si se cumplen ambos, gana ocultar. También puede estar en un grupo al apuntar.

### Interfaz

- **Interfaz**: Chat (con sus pestañas y botones), botón social, misiones, rastreador de Questie, beneficios, perjuicios, bolsas, menú principal, estado de cola, barra de reputación, figura de durabilidad, anuncios de zona (el nombre grande de la zona al entrar) y mensajes de error (como "No tienes suficiente maná").
- **Barra de experiencia**: Por defecto, oculta, visible al pasar el mouse y unos segundos después de ganar experiencia.

### Minimapa

El mapa, el borde del minimapa, texto de zona, reloj, calendario, rastreo, correo, botón de addons, borde de brújula, botones de zoom, dificultad de instancia, ícono de día/noche y los botones de otros addons. **Mapa** abarca todo lo que hay dentro del minimapa: terreno, tu flecha, marcadores de grupo y misiones, puntos de rastreo y botones de addons. Al 0% se desvanece y luego se oculta por completo, así que no se puede clickear ni hacer zoom; pasar el mouse donde está lo sigue mostrando si **Mouse encima** está marcado. Con una opacidad parcial los marcadores se ven completos, porque el juego los dibuja siempre opacos.

### Nombres

- **Nombre junto al cursor**: Mientras apuntas a un jugador o PNJ, su nombre aparece en grande junto al cursor, con los colores de nombre del juego, a cualquier distancia. También puede mostrar su nivel (coloreado por dificultad, y si quieres no en los PNJ amistosos), el título de los PNJ amistosos bajo su nombre (como <Vendedor de comida y bebida>) y una marca de misión cuando es parte de una de tus misiones activas.
- Eliges para quién (jugadores aliados, jugadores enemigos, PNJ amistosos, PNJ hostiles) y cuándo ocultarlo (en combate, en instancias, en personajes muertos, en personajes con placa de nombre visible, o sobre la interfaz).
- **Tooltip**: El tooltip puede aparecer junto al cursor en vez de en la esquina, más grande y con un pequeño retraso.
- **Nombres sobre la cabeza**: Activa o desactiva por categoría los nombres que el juego muestra sobre la cabeza (jugadores aliados y enemigos, PNJ hostiles, interactivos y especiales, mascotas, guardianes y esbirros, tótems, criaturas, tu propio nombre, enemigos menores, hermandad y títulos). Un botón, o `/uiv togglenames` en una macro, los oculta todos y los vuelve a mostrar exactamente como estaban. Puede ocultar solo los nombres, o los nombres y toda la interfaz (como Alt+Z), a mano o automáticamente mientras estás ausente o tras un tiempo fuera de combate. Ese botón también puede estar en tu pantalla, siempre visible o solo al pasar el mouse. Mientras todo está oculto, el chat se muestra mientras escribes (al presionar Enter) y se oculta de nuevo al terminar. Los nombres nunca quedan ocultos después de cerrar el juego: se devuelven al salir o recargar, y si el juego se cae mientras están ocultos, se muestran de nuevo al volver a entrar.

### Visible, Oculto o Mostrar cuando

En los módulos de barras de acción, marcos de unidad, interfaz y minimapa, cada elemento tiene un menú donde puede estar:

- **Visible**: el comportamiento normal del juego. El addon no toca el elemento.
- **Oculto**: invisible, y no responde al mouse. Los atajos de teclado de las barras de acción ocultas siguen funcionando.
- **Mostrar cuando**: marca una o más condiciones. El elemento se muestra mientras cualquiera se cumpla:
  - Mouse encima, en combate, fuera de combate, regenerando (vida o recurso), tengo un objetivo, mi objetivo es enemigo, en grupo, en una instancia, descansando (posada o ciudad), montado, volando, nadando, en movimiento, quieto, arrastrando un hechizo u objeto.
  - Dos opacidades en el mismo menú: **al mostrarse** (100% por defecto) y **el resto del tiempo** (0% por defecto). Por ejemplo, una barra al 50% que sube a 100% al pasar el mouse.
  - **Regenerando** funciona como el Personal Resource Display, para cualquier elemento: si está marcado, el elemento se muestra mientras tu vida o recurso se recupera fuera de combate, con su propia opacidad (50% por defecto). Por ejemplo, marca **En combate** y **Regenerando** para un marco al 100% en combate, al 50% mientras regeneras y oculto cuando todo está lleno.
  - Mientras está invisible no se puede clickear, así que no puedes presionar una habilidad oculta por error. Los atajos de teclado siempre funcionan.
  - En combate, el juego no deja que los addons cambien qué se puede clickear, así que se decide al empezar el combate: lo que se ve en ese momento (o aparece por estar en combate) se puede clickear. Con **Sin clics en lo invisible en combate** (página General, activado por defecto, para todos los módulos), lo que esté invisible al empezar el combate no se puede clickear hasta que termine, aunque aparezca con el mouse. Desactívalo para poder clickearlos durante el combate.

Se mantiene la configuración de versiones anteriores: **Con el mouse** ahora es Mostrar cuando con **Mouse encima** marcado.

**Ocultar brillos** (Barras de acción, necesita Glowing Bars, activado por defecto): algunos addons, como Glowing Bars, hacen que los botones que brillan ignoren la opacidad de su barra para verse siempre. Con esto activado, los botones de barras que UI Visibility oculta o desvanece siguen a su barra, brillo incluido, en las barras de acción y las de clase. Las barras en Visible no se ven afectadas.

**Live Portraits**: si lo usas, sus retratos 3D se ocultan junto con su marco de unidad. No hay nada que configurar.

Las partes que tu versión del juego no tiene no aparecen en las opciones.

### Grupos al apuntar

Los **Grupos al apuntar** muestran juntos elementos de distintos módulos: pon en un grupo elementos de cualquiera de los cuatro módulos de arriba, o el Personal Resource Display, (por ejemplo la Barra de acción 1, el marco del jugador y las bolsas), y al pasar el mouse sobre cualquiera de ellos se muestran todos los elementos del grupo que tienen **Mouse encima** marcado. Hay ocho grupos. Cada grupo puede tener su propia **espera tras apuntar**; si no, usa la de la página General.

- Los demás elementos también pueden estar en un grupo (por ejemplo uno en modo **Visible**): pasar el mouse sobre ellos muestra al resto del grupo.
- Los elementos en modo **Oculto** siguen ocultos.
- Un grupo necesita al menos dos elementos.
- **Mostrar juntos al apuntar**, que las versiones anteriores tenían en cada módulo, ahora se hace con los grupos. Si lo tenías activado, tu configuración pasó a un grupo.

### Configuración por personaje

En la página General, en **Configuración de este personaje**:

- **Usar la configuración de la cuenta** (activado por defecto): todos los personajes que lo tienen activado comparten la misma configuración. Desactívalo para darle a un personaje la suya propia, que empieza como copia de la de la cuenta.
- **Copiar configuración de**: copia a este personaje la configuración de la cuenta, o la configuración propia de otro personaje.

Ambos recargan la interfaz. El idioma siempre es compartido.

## Antes de empezar: partes que están apagadas en el juego

UI Visibility solo controla partes de la interfaz que el juego está mostrando. Algunas vienen **desactivadas por defecto en el cliente de WoW** y hay que activarlas ahí primero:

- **Personal Resource Display**: Actívalo en el **Modo Edición** (marca "Personal Resource Display"). Luego selecciónalo y deja su **Visibilidad** en **Always** y su **Opacidad** en **100%**, para que UI Visibility decida cuándo se muestra. Activa **Show Bar Text** si quieres ver los números de vida y recurso en combate.
- **Barras de acción 2 a 8**: Actívalas en el **Modo Edición** o en **Opciones > Barras de acción**.
- **Barras de clase**: Las barras de posturas, mascota, posesión y tótems se pueden desactivar en el **Modo Edición**. Además, solo aparecen para las clases y situaciones que las usan (por ejemplo la barra de mascota con una mascota invocada).
- **Foco, grupo y administrador de banda**: Solo aparecen cuando tienes un foco o estás en grupo.
- **Rastreador de Questie**: Necesita el addon Questie.
- **Nombres, "Tiene placa"**: Solo importa si tienes las placas de nombre activadas (Shift+V para las aliadas, V para las enemigas).

## Otros detalles

- Cada elemento empieza como **Visible**, así que nada cambia hasta que elijas qué ocultar.
- En el **Modo Edición** todo se muestra, para que puedas moverlo.
- El chat siempre se muestra mientras escribes un mensaje.
- **Suavidad del fundido** (0 a 10) define qué tan rápido aparecen y desaparecen los elementos. 0 es instantáneo.
- **Espera tras apuntar** (0 a 5 segundos, 0,5 por defecto) define cuánto sigue visible un elemento después de quitarle el mouse, antes de empezar a desvanecerse.
- Las barras de acción y los marcos de unidad no se pueden cambiar por completo en combate: si cambias su modo en una pelea, se vuelven invisibles de inmediato, pero siguen respondiendo al mouse hasta que termina el combate.
- El juego no deja a los addons saber dónde está la cabeza de un personaje en la pantalla, así que el nombre grande sigue al cursor en vez de reemplazar el nombre sobre la cabeza.
- Disponible en inglés y español. Para ver el addon en español, elige "Español" en el menú de idioma de la página General.

## Instalación

1. Pon la carpeta `UIVisibility` dentro de `World of Warcraft\_forever_\Interface\AddOns\`.
2. Tiene que quedar `...\Interface\AddOns\UIVisibility\UIVisibility.toc`, sin una carpeta de más en medio.
3. Si usabas los addons separados (PRDVisibility, XPBarVisibility, ClassBarsVisibility, MinimapElementsVisibility), desactívalos o bórralos. UI Visibility te avisa en el chat si alguno sigue activado.
4. Activa en el juego las partes que quieras, como se explica en **Antes de empezar**.

## Opciones y comandos

Las opciones están en **Opciones > AddOns > UI Visibility**, y en una ventana con las mismas páginas que se abre con `/uiv` o haciendo clic en UI Visibility dentro del botón de addons del minimapa. Las páginas están a la izquierda: **General**, luego **Barras de acción**, **Marcos de unidad** (con el Personal Resource Display), **Interfaz** (con la barra de experiencia), **Minimapa**, **Nombres** y **Grupos**. Los módulos desactivados se ven en gris. La página General tiene las opciones comunes a todos los módulos: suavidad del fundido, espera tras apuntar, clics en combate, qué cuenta como regeneración, configuración de este personaje, idioma y ayuda. Pasa el mouse sobre cualquier opción para ver qué hace.

- `/uiv`: Abre la ventana de opciones
- `/uiv prd`, `xp`, `bars`, `actionbars`, `unitframes`, `interface`, `minimap`, `names`, `grupos`: Abre la página de ese módulo
- `/uiv opciones`: Abre las páginas en el menú de Opciones del juego
- `/uiv ayuda`: Abre la ventana de ayuda
- `/uiv estado`: Muestra el estado de cada módulo
- `/uiv perf`: Muestra cuánto tarda cada módulo en cada actualización, para revisar su impacto en el rendimiento
- `/uiv debug` (o `/uiv regen debug`): Cómo se está detectando la regeneración, y sus tiempos
- `/uiv lista`: Muestra los botones de addons encontrados
- `/uiv add Nombre`: Agrega un botón de addon que no se encontró
- `/uiv remove Nombre`: Quita un botón que agregaste
- `/uiv togglenames`: Oculta todos los nombres sobre la cabeza, o los vuelve a mostrar como estaban

Los comandos antiguos siguen funcionando: `/prdv`, `/xpbv`, `/cbv` y `/mev` abren su página.

### Botones de addons

Se encuentran solos cuando usan la librería común LibDBIcon o tienen "MinimapButton" en su nombre. Si falta alguno en `/uiv lista`:

1. Escribe `/fstack` y pon el mouse sobre el botón.
2. Busca su nombre arriba en la lista (por ejemplo `MiAddonButton`).
3. Escribe `/uiv add MiAddonButton` (distingue mayúsculas y minúsculas).

## Si el addon deja de cargar

Después de una actualización de WoW: Forever, el addon podría dejar de cargar.

1. En la selección de personaje, abre la lista de AddOns y busca UI Visibility.
2. Si dice **Out of date**, marca **Load out of date AddOns** arriba de la lista. Con eso basta.
3. Si dice **Incompatible**:
   1. Entra al juego y escribe `/dump select(4, GetBuildInfo())` en el chat. Te mostrará un número, por ejemplo 16001.
   2. Abre `UIVisibility.toc` con el Bloc de notas.
   3. Reemplaza el número de la primera línea: `## Interface: 16001`
   4. Guarda el archivo y reinicia el juego.

Nunca pongas un número inventado como 00000 en esa línea: el juego lo marca como Incompatible y el addon no cargará.