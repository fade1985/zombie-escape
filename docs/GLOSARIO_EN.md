# Glosario del inglés · cómo se dice cada cosa

Para que el inglés suene siempre igual. **Provisional hasta que lo apruebe el dueño** (antes de empezar con los datos:
armas, objetos, talentos, logros...). Si cambia un nombre, se cambia aquí y en `locale/en.po` (buscar y reemplazar).

**Nombres nuevos (15 nov, lo pidió el dueño):** lo que por dentro (y más abajo, en este glosario) se llama *talento*, el jugador lo ve como **mutación** (Mutation(s); «Resetear mutaciones» = Reset mutations; el programa, MUTATIONS.EXE; el árbol ya no tiene nombre) y las *mutaciones* de los jefes son ahora **efectos secundarios** (Side effect(s)). Lo de abajo que diga talento/mutación se lee así. Y los *arrojables* se llaman ahora **lanzables** (la traducción no cambia: ya era la misma palabra).

## Reglas

- **«zombi» → *sleeper(s)*** (decidido el 13 nov: en el juego ya no hay «zombis», hay «sleepers», que hasta el 1 ene 2027 en español eran «durmientes»). Mayúscula solo al principio de frase o título (*Fast Sleepers*); *the key sleeper* = el zombi de la llave.
- **Inglés americano** (*apartment*, *elevator*, *janitor*, *flashlight*, *gray*...).
- El tono del español se mantiene: seco, algo irónico, frases cortas. Los gritos de los jefes se **adaptan**, no se
  traducen palabra por palabra (¡QUE ACABO DE FREGAR! → *I JUST MOPPED!*).
- Títulos y nombres propios en **Title Case** (*Daily Challenge*, *Choose a building*); los botones de acción, solo la
  primera en mayúscula (*Reset controls*). Los avisos en pantalla, sin punto final, como en español.
- Comillas y apóstrofos **rectos** (`"` `'`): a la letra del juego le faltan los rizados.
- Numeración de plantas: como en Estados Unidos, la de la calle ya es la 1ª (*1st floor*): las plantas y las puertas van un
  número por encima del español (`Planta.CALLE_ES_LA_PRIMERA`), y así cuadran con los textos que cuentan la de la calle como
  la 1 («planta %d»: *floor %d*).
- Un texto en inglés **no puede llevar otros `%d`/`%s`** que el español (lo comprueba `tools/traducciones.py`).

## Nombres

| Español | Inglés | Notas |
|---|---|---|
| Johnny, el conserje | Johnny, the janitor | |
| la portera (jefa de los Apartamentos) | the super | de *building superintendent*; por decidir |
| el gerente | the manager | |
| el doctor Salas | Dr. Salas | |
| el Glotón | the Glutton | |
| el Gymbro | the Gymbro | ya es una palabra inglesa |
| el jefe de bomberos | the fire chief | |
| el antidisturbios | the riot cop | |
| el cocinero / la modista / la mascota | the cook / the seamstress / the mascot | |
| los Apartamentos | the Apartments | |
| el Centro comercial | the Shopping Mall | |
| Oficina de seguridad · Cocina central · Taller de costura · Juguetería | Security Office · Main Kitchen · Sewing Shop · Toy Store | tiendas de los minijefes |
| el Reto del día | the Daily Challenge | |
| Alerta (nivel) | Alert (level) | «Alerta 3» → *Alert 3* |
| Ayudas (opciones de accesibilidad) | Assists | |
| Ajolote (talento) | Axolotl | antes Lobezno / Wolverine: se cambió el 29 oct porque Wolverine es marca de Marvel |
| arrojables | throwables | molotov, granadas, atraedora, congeladora |
| baúl · mochila | stash · backpack | por confirmar |
| dólares · puntos · materiales (antes «piezas») | dollars · points · materials | |
| logro · bestiario · dosier | achievement · bestiary · dossier | |

## Interfaz

| Español | Inglés |
|---|---|
| JUGAR · Salir · Volver | PLAY · Quit · Back |
| Opciones · Controles · Mando · Teclado y ratón | Options · Controls · Gamepad · Keyboard and mouse |
| Pantalla completa | Fullscreen |
| Modo de atacar: Asistido / Apuntar libre | Attack mode: Assisted / Free aim |
| Intro · Mayús · Borrar | Enter · Shift · Backspace |
| Sí / No | Yes / No |

## Elegidos en la fase 2 (por confirmar)

Salieron al pasar la interfaz; las fases siguientes tienen que igualarlos (nombres de armas, objetos, supervivientes...).

| Español | Inglés | Notas |
|---|---|---|
| Objetos · Munición · Arrojables | Items · Ammo · Throwables | los tres apartados de la mochila |
| Cuerpo a cuerpo · A distancia · Especial · Arrojable (debajo del nombre, en la ficha) | Melee · Ranged · Special · Throwable | |
| Equipada · Guardada (las armas del inventario) | Equipped · Stowed | (13 nov: antes «En la mano · De repuesto»; ya no hay arrojables de repuesto) |
| barras de la ficha: Daño · Cadencia · Alcance · Empuje · Recarga | Damage · Rate · Range · Push · Reload | 13 nov: antes «Ritmo» y «Barrido» |
| Durabilidad: %d (las partidas que le quedan, de 0 a 3) | Durability: %d | (13 nov: la ficha ya no dice «Le quedan N partidas») |
| Seguir (cerrar el inventario) · Continuar (pausa) · Seguir (página del dosier) | Resume · Resume · Continue | «Seguir» lleva contexto `inventario` |
| Ponérmela · Tirar al suelo · Destruir | Equip · Drop · Destroy | |
| Baúl (del taller) · Banco de trabajo · Taquilla | Stash · Workbench · Locker (*Johnny's Locker*) | |
| Calidades: Normal, Poco común, Rara, Épica | Normal, Uncommon, Rare, Epic | |
| gasolina · bidón de ácido · baterías | gas can · acid drum · batteries | tipos de munición de depósito |
| materiales de fabricación (cuerpo a cuerpo, a distancia, especial, arrojable); antes «piezas de mejora», 11 nov | crafting materials (melee, ranged, special, throwable material) | |
| Tienda de armas · Cambiar (en la tienda) | Weapon Shop · Trade | |
| partida | run | «Abandonar partida» → *Abandon run*; «Jugar otra vez» → *Play again*; «Otra vez» (cartel de derrota) → *Try again* |
| ConserjeOS · CONSERJE OS 95 | JanitorOS · JANITOR OS 95 | los nombres de archivo de las ventanas (PUNTOS.EXE...) también se traducen |
| Canal 8 | Channel 8 | `Historia.CANAL` (fase 4) |
| ¡NOTICIAS NUEVAS! | BREAKING NEWS! | |
| ¡Piso limpio! | All clear! | también vale en las tiendas |
| Joyería · Farmacéutica | Jewelry Store · Pharmacist | los supervivientes van **sin artículo** («The %s moves into their room») |
| Vida · Crítico | Health · Crit chance | las filas de la pausa |

## Elegidos en la fase 3 (por confirmar)

Los datos. Los nombres de armas, munición, piezas y arrojables se fijaron antes de escribir (están en cada ficha); los de talentos y logros
son **adaptaciones**, no traducciones literales.

| Español | Inglés |
|---|---|
| Fregona · Bate · Cuchillo · Pistola · Escopeta · MP5 | Mop · Bat · Knife · Pistol · Shotgun · MP5 |
| Lanzallamas · Lanza ácido · Lanza rayos | Flamethrower · Acid launcher · Lightning gun |
| Balas de pistola · Cartuchos · Gasolina · Bidón de ácido · Batería | Pistol bullets · Shells · Gas can · Acid drum · Battery |
| Molotov · Granada · Atraedora · Congeladora | Molotov · Grenade · Decoy · Freeze bomb |
| Truco (de la Épica) | Perk |
| Ramas: Militar · Superviviente · Químico | Military · Survivor · Chemist |
| Talentos: Durito · Larguirucho · Desatascador · Fabricante · Artificiero · Tirador · Mirilla · Ajolote | Tough Cookie · Lanky · Drain Cleaner · Bomb Maker · Demolitions · Gunner · Scope · Axolotl |
| Logros: Alerta naranja / máxima · Sube, conserje · Liquidación total · Visto y no visto · Sin tiritas | Orange Alert / Red Alert · Going Up · Everything Must Go · In a Flash · No Band-Aids |
| Logros: Comunidad de vecinos · Chatarrero · Caja fuerte · Ninguna regla me para | Tenants' Association · Packrat · Safecracker · No Rule Stops Me |
| Mutaciones: Tentacular · Gastroenteritis · Insensible · Caníbal · Ansiedad · Endurecimiento · Locura · Flatulento | Tentacular · Gastroenteritis · Numb · Cannibal · Anxiety · Thick Skin · Madness · Flatulent |
| Mutágeno (lo que suelta cada sleeper y paga los talentos (15 nov); en el marcador, una hélice de ADN en vez del «$») | Mutagen |
| Trajes: Conserje · El portero · El glotón · El gymbro · El bombero | Janitor · The Super · The Glutton · The Gymbro · The Fireman |
| pasillo · cámara acorazada · llave dorada · llave maestra («Maestra» en la mochila) | hallway · vault · gold key · master key («Master») |
| rueda de combinación (la de la cámara acorazada, 1 dic) · rueda | combination dial (the vault's) · dial |
| apertura de emergencia · cuadro eléctrico · palanca · cable (pelado) · horda | emergency override · electrical panel · lever · wire · horde |
| las viviendas (en el juego, Trasteros desde el 16 nov) | storage rooms |

## Elegidos en la fase 4 (por confirmar)

La voz del juego. Los gritos y los chistes se **adaptaron** (no se tradujeron palabra por palabra). Siguen sin traducir, a propósito:
Johnny, Velaria, Marta Ruiz, VD-7, los nombres en inglés que ya tenía el juego (*NO PAIN, NO GAIN!*).

| Español | Inglés |
|---|---|
| Supervivientes (sin artículo, con mayúscula): Policía · Militar · Médica · Farmacéutica · Ferretero · Técnico | Cop · Soldier · Doctor · Pharmacist · Hardware Guy · Technician |
| Sleepers: el vecino · la vecina · el reptante · el corredor · el inestable · el de los tentáculos · el gordo · la dependienta · el vigilante · el guardia · el maniquí · la de las uñas | the Neighbor · the Neighbor Lady · the Crawler · the Runner · the Unstable One · the Tentacle Guy · the Fat Man · the Sales Clerk · the Security Guard · the Keycard Guard · the Mannequin · the Nail Lady |
| El cazador (1 ene 2027) | the Hunter |
| Jefes: la criatura · el gerente mutado | the Creature · the Mutated Manager |
| Gritos de la portera: ¡QUE ACABO DE FREGAR! · ¡VECINOS! · ¡LEJÍA! · ¡ÁCIDO! · ¡A BARRER! | I JUST MOPPED! · TENANTS! · BLEACH! · ACID! · CLEAN SWEEP! |
| Gerente: ¡A TRABAJAR! · ¡AQUÍ NO PARA NADIE! | BACK TO WORK! · NOBODY CLOCKS OUT! |
| Gymbro: ¡HORA DE LOS SUPLEMENTOS! · ¡SIN SUPLEMENTOS! | SUPPLEMENT TIME, BRO! · OUT OF SUPPS! |
| Bombero · mascota · cocinero · modista | FIRE DRILL! / FIVE-ALARM FIRE! · FREE HUGS! / PLAYTIME! · PIPING HOT! / INTO THE POT! · HSSSS! / TIME FOR A FITTING! |
| Antidisturbios: ¡ATRÁS! · ¡QUEDAS DETENIDO! | GET BACK! · YOU'RE UNDER ARREST! |
| Glotón: ¡HAMBRE! · ¡ÑAM! | HUNGRY! · CHOMP! |
| Dr. Salas: ¡MÁS SUJETOS! · ¡NO ME TOCARÁS! | MORE TEST SUBJECTS! · HANDS OFF, JANITOR! |
| Sleepers: ¡¡¡AAAHHH!!! (grito de la dependienta) | AAAHHH!!! |
| sleeper · sleepwalker | sleeper · sleepwalker |
| Sujeto 0 · «Asunto:» | Subject 0 · «Subject:» |
| Torre Velaria · Turno infinito · Dirección · SOLO DIRECCIÓN · Velaria Noche | Velaria Tower · Endless Shift · Head Office · DIRECTOR ONLY · Velaria Night |
| Torre: Planta 10 (la del laboratorio; del 14 se baja al 10) · tarjeta (de nivel 1) · «Nivel 1» en la mochila | Floor 10 · keycard · Level 1 |
| Sleepers de uniforme de los Apartamentos (31 dic): el policía · el militar | The Police Officer · The Soldier |
| Sleepers de la torre: el científico · el sujeto de pruebas · la secretaria · el directivo · el sleeper de fuego · el engendro · el sleeper grande | the Scientist · The Test Subject · The Secretary · The Executive · The Fire Sleeper · The Spawn · The Big Sleeper |
| La élite electrocutada (Sala de servidores) | The Electrocuted Elite |
| La masa de mutágeno (Zona de residuos) | The Mutagen Mass |
| La rata topo · la reina de las ratas topo | The Mole-Rat · The Mole-Rat Queen |
| La planta madre | The Mother Plant |
| Canal 8 | Channel 8 |
| almacén · cámara (frigorífica) · rebotica · probadores · taquillas | storeroom · freezer · back room · fitting rooms · lockers |
| Tutoriales: lanzables · truco · materiales de fabricación · peligros de las tiendas · vida en tercios | throwables · perk · crafting materials · store hazards · health in thirds |

Las noticias y los documentos hablan en dólares, como el resto del juego (*$300*, *$3.99*; hasta el 29 oct, en euros).

## Elegidos en la fase 5 (por confirmar)

El mundo. Las plantas se nombran así para que valgan detrás de «the» y en minúscula («You fell on the 1st floor of the Apartments»).

| Español | Inglés |
|---|---|
| Planta baja · 1ª, 2ª, 3ª, 4ª planta · Azotea | 1st floor · 2nd, 3rd, 4th, 5th floor · Rooftop (cartel dibujado: *FLOOR 1, 2, 3, 4*) |
| Puertas de los pisos: Bajo C · 1ºD | 1C · 2D (en las frases: *apt. 1C*, *the key to apt. 2D*) |
| Vestuario · Despacho · Taller · Gimnasio · Cuarto de la limpieza · Mantenimiento | Locker room · Office · Workshop · Gym · Janitor's closet · Maintenance |
| Salón · Cocina · Baño (principal) · Dormitorio (de matrimonio, individual) · Pasillo | Living room · Kitchen · Bathroom (Main bathroom) · Bedroom (Master, Single) · Hallway |
| Apartamento / tienda destrozado/a · Apartamento en llamas | Wrecked apartment / store · Burning apartment |
| Tiendas: Supermercado · Ferretería · Electrónica · Restaurante · Tienda de ropa · Farmacia · Joyería | Supermarket · Hardware Store · Electronics · Restaurant · Clothing Store · Pharmacy · Jewelry Store |
| Neones: SUPER · FERRETERIA · ELECTRO · BURGER · MODA · FARMACIA · JOYAS | SUPER · HARDWARE · ELECTRO · BURGER · FASHION · PHARMACY · JEWELS |
| Salas: Almacén · Cámara frigorífica · Taquillas · Probadores · Rebotica · Aseo · Trastienda · Cámara acorazada | Storeroom · Freezer · Lockers · Fitting rooms · Back room · Restroom · Stockroom · Vault |
| TRASTEROS (cartel) | STORAGE |
| Cerrada con llave | Locked: you need the key |

## Torre Velaria (repaso del 5 nov: los nombres como ya están en el juego)

| Español | Traducción |
|---|---|
| Minijefes: La directora de Recursos Humanos · El informático · El presentador · El becario | The HR Director · The IT guy · The Presenter · The Intern |
| Jefe final: El Sujeto 1 | Subject 1 |
| Supervivientes: Informático joven · Limpiadora de noche · Secretaria | IT Kid · Night Cleaner · Secretary |
| Departamentos: Informática · Recursos Humanos · Marketing · Seguridad corporativa | IT · Human Resources · Marketing · Corporate Security |
| Salas: Sala de servidores · Archivo · Centro de datos · Sala de fotocopias · Laboratorio | Server Room · Archive · Data Center · Copy Room · Laboratory |
| Estancias del laboratorio de la torre (9 dic): Sala limpia de producción · Vestuario y esclusa · Control de calidad · Laboratorio de I+D · Cámara fría y almacén · Lavado y esterilización · Sala de residuos | Production Clean Room · Changing Room and Airlock · Quality Control · Research Lab · Cold Room and Storeroom · Washing and Sterilization · Waste Room |
| Animalario de la torre (20 dic): Animalario · Sala de colonias · Sala de ensayos · Sala de necropsias · Cuarentena | Animal Facility · Colony Room · Testing Room · Necropsy Room · Quarantine |
| Invernadero de la torre (20 dic): Invernadero · Nave de cultivo · Vestíbulo de trasplantes · Germinación · Secadero y extracción | Greenhouse · Grow Hall · Potting Room · Germination Room · Drying and Extraction Room |
| Morgue de la torre (22 dic): Morgue · Depósito de cadáveres · Recepción de cuerpos · Sala de autopsias · Sala del incinerador | Morgue · Body Storage · Body Intake · Autopsy Room · Incinerator Room |
| Dormitorios de ensayo de la torre (25 dic): Dormitorios de ensayo · Dormitorio común · Ingreso de sujetos · Aseos y duchas · Sala de observación · Habitación de aislamiento | Trial Dormitories · Shared Dormitory · Subject Intake · Restrooms and Showers · Observation Room · Isolation Room |
| Quirófano de la torre (25 dic): Quirófano · Sala de operaciones · Preoperatorio · Lavado de cirujanos · Almacén de gases · Reanimación | Surgery Ward · Operating Room · Pre-op · Scrub Room · Gas Storage · Recovery Room |
| Sala de servidores de la torre (31 dic): Sala de servidores · Nave de servidores · Control de accesos · Cuarto eléctrico · Climatización · Sala de programación | Server Room · Server Hall · Access Control · Electrical Room · Climate Control · Programming Room |
| Zona de residuos de la torre (31 dic): Zona de residuos · RESIDUOS · Nave de contenedores · Recogida de residuos · Depósito de mutágeno · Sala de la compactadora | Waste Zone · WASTE · Container Hall · Waste Intake · Mutagen Storage · Compactor Room |
| Recursos Humanos de la torre (31 dic): Recursos Humanos · RECURSOS HUMANOS · Oficina general · Ventanilla · Despacho de dirección · Archivo de personal · Sala de reuniones · Sala de descanso | Human Resources · HUMAN RESOURCES · Main Office · Service Window · Director's Office · Personnel Files · Meeting Room · Break Room |
| Sleepers de la morgue (23 dic): el forense · el nomuerto | the Coroner · the Undead |
| Logros: Reestructuración · Horas extra | Restructuring · Overtime |
| Tutoriales: Peligros de la torre | Tower hazards |
| control de productividad · refuerzos | productivity check · reinforcements |
