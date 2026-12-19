// Аплинк Клана Паука (Paradise-SS220, ninja_uplink.dm): товары доступны только
// с флагом UPLINK_NINJA и только за ТК, заработанные выполнением контрактов.
// Поля reference у /tg/-аплинка нет (товары ключируются по имени), поэтому не используем.

/datum/uplink_item/ninja
	category = "Клан Паука"
	surplus = 0
	purchasable_from = UPLINK_NINJA

/datum/uplink_item/ninja/energy_net
	name = "Энергосеть-проектор"
	desc = "Несмертельное оружие Клана Паука. Заряд накрывает вымотанную цель энергосетью — для захвата по контракту."
	item = /obj/item/gun/energy/kinetic_accelerator/energy_net
	cost = 30

/datum/uplink_item/ninja/shuriken_printer
	name = "Принтер сюрикенов"
	desc = "Миниатюрный автофабрикатор, медленно печатающий и хранящий энергосюрикены. Alt-клик — достать звезду."
	item = /obj/item/shuriken_printer
	cost = 25

/datum/uplink_item/ninja/energy_katana
	name = "Энергокатана"
	desc = "Катана из пластика с усиленным излучателем на лезвии. Надёжный инструмент ниндзя."
	item = /obj/item/energy_katana
	cost = 20

/datum/uplink_item/ninja/power_cell
	name = "Чёрный элемент питания"
	desc = "Высокоёмкий элемент питания для костюма ниндзя. Зарядите костюм, вставив его через интерфейс."
	item = /obj/item/stock_parts/cell/high
	cost = 10

/datum/uplink_item/ninja/c4
	name = "Паучий заряд"
	desc = "Взрывпакет Клана Паука из стандартного комплекта ниндзя."
	item = /obj/item/grenade/plastic/c4/ninja
	cost = 15

/datum/uplink_item/ninja/suit
	name = "Костюм ниндзя"
	desc = "Костюм из наноусиленной брони, разработанный специально для ассасинов Клана Паука."
	item = /obj/item/clothing/suit/space/space_ninja
	cost = 10

/datum/uplink_item/ninja/hood
	name = "Капюшон ниндзя"
	desc = "С виду простое чёрное одеяние — на самом деле высокотехнологичный шлем из нановолокна."
	item = /obj/item/clothing/head/helmet/space/space_ninja
	cost = 10

/datum/uplink_item/ninja/mask
	name = "Маска ниндзя"
	desc = "Плотно прилегающая маска: воздушный фильтр и дань моде одновременно."
	item = /obj/item/clothing/mask/gas/space_ninja
	cost = 10

/datum/uplink_item/ninja/gloves
	name = "Перчатки ниндзя"
	desc = "Наноусиленные перчатки: изоляция от электричества и защита от огня."
	item = /obj/item/clothing/gloves/space_ninja
	cost = 10

/datum/uplink_item/ninja/shoes
	name = "Обувь ниндзя"
	desc = "Лёгкая обувь с резиновой подошвой. Превосходно для бега и ещё лучше — для проламывания черепов."
	item = /obj/item/clothing/shoes/space_ninja
	cost = 10
