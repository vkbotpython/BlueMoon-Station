/**
 * # Энергосеть-проектор и принтер сюрикенов Клана Паука
 *
 * Порт из Paradise-SS220 (ninja_weapons.dm) под API /tg/: пушка садится на
 * кинетический ускоритель, снаряд — на /obj/item/projectile (имя energy/net
 * в этом неймспейсе уже занято DRAGnet-снарядом, поэтому тип назван ninja_net),
 * а сеть — местный /obj/structure/energy_net из костюма ниндзя.
 */

/obj/item/gun/energy/kinetic_accelerator/energy_net
	name = "energy net projector"
	desc = "Несмертельное оружие Клана Паука. Цель в глубоком выматывании, поражённая зарядом, оказывается в энергосети — готовая к сканированию и отправке в тюрьму."
	ammo_type = list(/obj/item/ammo_casing/energy/ninja_net)
	overheat_time = 30
	holds_charge = TRUE
	unique_frequency = TRUE
	can_flashlight = FALSE
	max_mod_capacity = 0
	w_class = WEIGHT_CLASS_SMALL

/obj/item/ammo_casing/energy/ninja_net
	projectile_type = /obj/item/projectile/energy/ninja_net
	e_cost = 500
	select_name = "энергосеть"

/obj/item/projectile/energy/ninja_net
	name = "энергосеть"
	icon_state = "e_netting"
	nodamage = TRUE
	stamina = 60
	knockdown = 40
	hitsound = 'sound/weapons/taserhit.ogg'

/obj/item/projectile/energy/ninja_net/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(blocked >= 100 || !ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	if(H.stat == DEAD)
		return
	// Сеть ловит только тех, кто уже не может сопротивляться: тяжёлое выматывание.
	if(H.staminaloss < STAMINA_CRIT)
		return
	if(locate(/obj/structure/energy_net) in get_turf(H))
		return

	if(!H.handcuffed)
		var/obj/item/restraints/handcuffs/cable/zipties/cuff = new
		if(ismob(firer))
			cuff.apply_cuffs(H, firer)
		else
			qdel(cuff)

	var/obj/structure/energy_net/net = new /obj/structure/energy_net(get_turf(H))
	net.affecting = H
	if(H.buckled)
		H.buckled.unbuckle_mob(H, TRUE)
	net.buckle_mob(H, TRUE)

/obj/item/shuriken_printer
	name = "shuriken printer"
	desc = "Миниатюрный автофабрикатор Клана Паука: медленно печатает энергосюрикены и хранит их в себе. Alt-клик — достать звезду."
	icon = 'icons/obj/ninjaobjects.dmi'
	icon_state = "shuriken"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = FIRE_PROOF
	/// Сколько энергосюрикенов принтер может хранить.
	var/maximum_stars = 4
	/// Сколько энергосюрикенов сейчас напечатано.
	var/current_stars = 2
	/// Таймер печати следующей звезды.
	var/fabrication_timer

/obj/item/shuriken_printer/Initialize(mapload)
	. = ..()
	fabrication_timer = addtimer(CALLBACK(src, PROC_REF(print_star)), 30 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)

/obj/item/shuriken_printer/Destroy()
	if(fabrication_timer)
		deltimer(fabrication_timer)
		fabrication_timer = null
	return ..()

/obj/item/shuriken_printer/examine(mob/user)
	. = ..()
	. += span_notice("Alt-клик — достать энергосюрикен! Заряжено: [current_stars] из [maximum_stars].")

/obj/item/shuriken_printer/AltClick(mob/user)
	if(!iscarbon(user))
		return ..()
	if(current_stars < 1)
		to_chat(user, span_warning("В [src] больше нет напечатанных сюрикенов. Подождите немного."))
		return TRUE
	current_stars--
	var/obj/item/throwing_star/stamina/ninja/printed/star = new /obj/item/throwing_star/stamina/ninja/printed(get_turf(src))
	if(user.put_in_hands(star))
		to_chat(user, span_notice("Вы достаёте [star] из [src]."))
	else
		star.forceMove(get_turf(src))
		to_chat(user, span_warning("[star] выпадает на пол — руки заняты."))
	var/mob/living/carbon/user_carbon = user
	user_carbon.throw_mode_on()
	return TRUE

/obj/item/shuriken_printer/proc/print_star()
	if(current_stars < maximum_stars)
		current_stars++

/obj/item/throwing_star/stamina/ninja/printed
	name = "энергосюрикен"
	desc = "Энергосюрикен Клана Паука: клинок гудит электрическим краем и питается сам от себя. Через полминуты заряд рассеивается."

/obj/item/throwing_star/stamina/ninja/printed/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(lifespan_expired)), 30 SECONDS)

/obj/item/throwing_star/stamina/ninja/printed/proc/lifespan_expired()
	qdel(src)
