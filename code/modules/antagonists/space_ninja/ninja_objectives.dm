// Контракты Клана Паука, портированные с Paradise-SS220 (ss220club).
// В отличие от Paradise, костюм, перчатки и пути ниндзя остаются местными (/tg/),
// а контрактная прослойка (цели, сканер, награда ТК, захват в тюрьму) добавляется сверху.

#define NINJA_CONTRACT_EASY 10
#define NINJA_CONTRACT_NORMAL 20
#define NINJA_CONTRACT_HARD 40

/datum/objective/ninja_contract
	name = "ninja contract"
	/// Награда за выполнение контракта, начисляется на аплинк Клана Паука ниндзя.
	var/reward_tc = NINJA_CONTRACT_NORMAL

/// Выдаёт награду владельцу и закрывает контракт. Вызывается сканером после проверки цели.
/datum/objective/ninja_contract/proc/complete_contract()
	completed = TRUE
	for(var/datum/mind/M in get_owners())
		var/mob/living/carbon/human/H = M.current
		if(!ishuman(H))
			continue
		var/obj/item/uplink/ninja/uplink = locate() in H
		if(!uplink)
			continue
		var/datum/component/uplink/U = uplink.GetComponent(/datum/component/uplink)
		if(U)
			U.telecrystals += reward_tc
			to_chat(H, span_notice("Контракт выполнен. На аплинк Клана Паука зачислено [reward_tc] ТК."))

/datum/objective/ninja_contract/kill
	name = "Kill a Target"
	martyr_compatible = TRUE

/datum/objective/ninja_contract/kill/update_explanation_text()
	if(target?.current)
		if(target.assigned_role in GLOB.command_positions + GLOB.security_positions)
			reward_tc = NINJA_CONTRACT_HARD
		explanation_text = "Убейте [target.current.real_name], [target.assigned_role]. Отсканируйте труп сканером Клана Паука, чтобы подтвердить выполнение контракта. Усиленная цель (командование или служба безопасности) оплачивается дороже."
	else
		explanation_text = "Убейте цель Клана Паука и отсканируйте труп сканером."

/datum/objective/ninja_contract/capture
	name = "Capture a Target"
	/// Вещи пленника, лежащие в шкафу при тюрьме.
	var/list/obj/item/victim_belongings
	/// Временные предметы, выданные пленнику в камере (хлеб, чай, монета). Удаляются при возврате.
	var/list/obj/temp_objs
	/// Таймер возврата пленника на станцию.
	var/prisoner_timer
	/// Турф, где пленника взяли, — туда его вернут в шкафу.
	var/turf/return_turf
	/// Шкаф с вещами пленника у тюрьмы.
	var/obj/structure/closet/secure_closet/belongings_locker
	/// Пленник. Слабая ссылка: тело может исчезнуть (призрак, крио, удаление) раньше возврата.
	var/datum/weakref/prisoner_ref

/datum/objective/ninja_contract/capture/Destroy()
	var/mob/living/prisoner = prisoner_ref?.resolve()
	if(prisoner && !QDELETED(prisoner))
		handle_target_return()
	if(prisoner_timer)
		deltimer(prisoner_timer)
		prisoner_timer = null
	if(belongings_locker && !QDELETED(belongings_locker))
		QDEL_NULL(belongings_locker)
	if(temp_objs)
		for(var/atom/temp_atom in temp_objs)
			if(!QDELETED(temp_atom))
				qdel(temp_atom)
		temp_objs = null
	return ..()

/datum/objective/ninja_contract/capture/update_explanation_text()
	if(target?.current)
		if(target.assigned_role in GLOB.command_positions + GLOB.security_positions)
			reward_tc = NINJA_CONTRACT_HARD
		explanation_text = "Захватите [target.current.real_name], [target.assigned_role]. Обездвижьте цель, накройте энергосетью и отсканируйте сканером Клана Паука — пленника отправят в тайную тюрьму на допрос. Усиленная цель (командование или служба безопасности) оплачивается дороже."
	else
		explanation_text = "Захватите цель Клана Паука живой с помощью энергосети и сканера."

/**
 * Отправляет пленника в тюрьму Клана Паука (камеры /area/centcom/prison на ЦК,
 * ландмарки /obj/effect/landmark/prisonwarp): забирает вещи в шкаф, лечит,
 * выдаёт хлеб/чай/монету и запускает таймер возврата на станцию.
 * Вызывается сканером ниндзя после проверки сети и цели.
 */
/datum/objective/ninja_contract/capture/proc/handle_capture(mob/living/sucker, turf/capture_turf)
	if(!sucker || QDELETED(sucker) || sucker.stat == DEAD)
		return FALSE
	if(!ishuman(sucker))
		return FALSE
	if(!LAZYLEN(GLOB.prisonwarp))
		return FALSE

	var/turf/prison_turf = pick(GLOB.prisonwarp)

	// Вещи пленника складываем в шкаф при тюрьме, а не бросаем на месте захвата.
	belongings_locker = new /obj/structure/closet/secure_closet(prison_turf)
	belongings_locker.name = "шкаф Клана Паука"
	victim_belongings = list()
	prisoner_ref = WEAKREF(sucker)
	return_turf = capture_turf

	var/mob/living/carbon/human/H = sucker

	// Оставляем форму и обувь, а воксам и плазманам — ещё и маску с баллонами, иначе они погибнут в камере.
	var/obj/item/suit_store_item = H.get_item_by_slot(ITEM_SLOT_SUITSTORE)
	for(var/obj/item/I in H.contents.Copy())
		// Конечности и внутренние органы тоже лежат в contents человека, но это не вещи — их не трогаем.
		if(istype(I, /obj/item/bodypart) || istype(I, /obj/item/organ))
			continue
		if(I == H.w_uniform || I == H.shoes)
			continue
		if((isplasmaman(H) && (I == H.head || I == H.wear_mask || I == H.internal || I == suit_store_item)) || (isvox(H) && (I == H.wear_mask || I == H.internal || I == suit_store_item)))
			continue
		if(H.dropItemToGround(I))
			I.forceMove(belongings_locker)
			victim_belongings += I

	// Телепортируем пленника в камеру.
	do_teleport(sucker, prison_turf, channel = TELEPORT_CHANNEL_BLUESPACE)

	// Возврат запланирован через несколько минут (как в Paradise: 3-5).
	prisoner_timer = addtimer(CALLBACK(src, PROC_REF(handle_target_return)), rand(3 MINUTES, 5 MINUTES), TIMER_STOPPABLE)

	// Пленника лечат и глушат мутадоном, чтобы допрос не превратился в лечение и переодевание.
	if(H.reagents)
		H.reagents.add_reagent(/datum/reagent/medicine/mutadone, 1)
		H.reagents.add_reagent(/datum/reagent/medicine/omnizine, 10)

	// Стандартный набор заключённого: хлеб, чай и монета для игр.
	temp_objs = list()
	var/obj/item/bread = new /obj/item/reagent_containers/food/snacks/breadslice/plain(prison_turf)
	bread.name = "черствый хлеб"
	bread.desc = "Тюремщики Клана Паука заботятся о своих пленниках ровно настолько, насколько позволяет чёрствый хлеб."
	var/obj/item/tea = new /obj/item/reagent_containers/food/drinks/mug/tea(prison_turf)
	var/obj/item/coin/coin_token = new /obj/item/coin/antagtoken(prison_turf)
	temp_objs += bread
	temp_objs += tea
	temp_objs += coin_token

	if(sucker.stat != DEAD)
		to_chat(sucker, span_warning("Вы чувствуете странность..."))
		sucker.Paralyze(30 SECONDS)
		sucker.blur_eyes(35 SECONDS)
		sucker.confused += 35 SECONDS
		addtimer(CALLBACK(src, PROC_REF(narrate_capture_step), sucker, 1), 6 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(narrate_capture_step), sucker, 2), 12.5 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(narrate_capture_step), sucker, 3), 15.5 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(narrate_capture_step), sucker, 4), 25.5 SECONDS)

	return TRUE

/// Допросная болтовня захватчикам в голову пленника, по шагам после телепорта.
/datum/objective/ninja_contract/capture/proc/narrate_capture_step(mob/living/sucker, step)
	if(!sucker || QDELETED(sucker))
		return
	switch(step)
		if(1)
			to_chat(sucker, span_warning("Этот портал что-то с вами сделал..."))
		if(2)
			to_chat(sucker, span_warning("Ваша голова пульсирует... Кажется, череп вот-вот треснет!"))
			sucker.flash_act()
			sucker.confused += 20 SECONDS
			sucker.blur_eyes(3 SECONDS)
		if(3)
			to_chat(sucker, span_warning("Виски набухли..."))
		if(4)
			sucker.flash_act()
			sucker.Unconscious(20 SECONDS)
			to_chat(sucker, span_reallybig("<i>\"В твоей памяти хранилось много ценного — благодарим за доступ. Твоя ценность исчерпана, и тебя выкупят обратно на станцию. Мы всегда получаем свои кредиты — осталось дождаться доставки...\"</i>"))
			to_chat(sucker, span_danger("<font size=3>Вас похитили и допросили ради ценной информации! Вас отправят обратно на станцию через несколько минут...</font>"))
			sucker.blur_eyes(10 SECONDS)
			sucker.Dizzy(15 SECONDS)
			sucker.confused += 20 SECONDS

/// Возвращает пленника с его вещами в шкафу на место захвата и наносит травмы допроса.
/datum/objective/ninja_contract/capture/proc/handle_target_return()
	var/mob/living/sucker = prisoner_ref?.resolve()
	prisoner_timer = null
	if(!sucker || QDELETED(sucker))
		if(belongings_locker && !QDELETED(belongings_locker))
			for(var/obj/item/I in victim_belongings)
				if(!QDELETED(I))
					I.forceMove(get_turf(belongings_locker))
			QDEL_NULL(belongings_locker)
		victim_belongings = list()
		prisoner_ref = null
		return

	var/turf/destination = return_turf || get_turf(sucker)
	var/obj/structure/closet/return_closet = new /obj/structure/closet(destination)

	// Вещи возвращаем в шкафу вместе с пленником.
	for(var/obj/item/I in victim_belongings)
		if(!QDELETED(I))
			I.forceMove(return_closet)
	victim_belongings = list()

	if(temp_objs)
		for(var/atom/temp_atom in temp_objs)
			if(!QDELETED(temp_atom))
				qdel(temp_atom)
		temp_objs = null

	if(ishuman(sucker))
		injure_target(sucker)

	sucker.visible_message(span_notice("[sucker] внезапно исчезает..."))
	if(sucker.buckled)
		sucker.buckled.unbuckle_mob(sucker, TRUE)
	sucker.forceMove(return_closet)
	if(sucker.stat != DEAD)
		sucker.Paralyze(3 SECONDS)
		sucker.blur_eyes(5 SECONDS)
		sucker.confused += 5 SECONDS
		sucker.Dizzy(70 SECONDS)
	do_sparks(4, FALSE, destination)

	if(belongings_locker && !QDELETED(belongings_locker))
		QDEL_NULL(belongings_locker)
	prisoner_ref = null

/// Травмы допроса из Paradise, адаптированные под конечности /obj/item/bodypart.
/datum/objective/ninja_contract/capture/proc/injure_target(mob/living/carbon/human/H)
	if(!H)
		return
	H.adjustBruteLoss(40)
	H.adjustOrganLoss(ORGAN_SLOT_BRAIN, 25)

	// Иногда допрос заканчивается потерей конечности.
	if(prob(20))
		var/obj/item/bodypart/limb = H.get_bodypart(pick(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
		if(!limb)
			return
		var/turf_name = limb.name
		limb.receive_damage(brute = 150)
		to_chat(H, span_warning("Вас пытали перед отправкой обратно! Боже, чего-то не хватает — судя по всему, [turf_name]..."))
		return

	// Чаще всего — переломы и повреждение внутренних органов.
	var/obj/item/bodypart/limb = H.get_bodypart(pick(BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
	if(limb)
		limb.receive_damage(brute = 60)
	to_chat(H, span_warning("Вас пытали перед отправкой обратно! Всё тело болит, а в голове — туман."))

#undef NINJA_CONTRACT_EASY
#undef NINJA_CONTRACT_NORMAL
#undef NINJA_CONTRACT_HARD
