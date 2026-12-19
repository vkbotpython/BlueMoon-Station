/**
 * # Spider Scanner
 *
 * Сканер Клана Паука из Paradise-SS220. Подтверждает выполнение контрактов ниндзя:
 * сканирует труп цели по контракту на убийство и живого пленника в энергосети
 * по контракту на захват (после сканирования пленник отправляется в тюрьму ЦК
 * через /datum/objective/ninja_contract/capture/handle_capture).
 */

/obj/item/ninja_scanner
	name = "spider scanner"
	desc = "Продвинутый сканер Клана Паука для подтверждения контрактов. Подойдите к цели контракта и используйте сканер: труп подтвердит убийство, а пленник в энергосети будет отправлен в тайную тюрьму."
	icon = 'icons/obj/device.dmi'
	icon_state = "scanner"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	force = 9
	hitsound = 'sound/weapons/genhit1.ogg'

/obj/item/ninja_scanner/attack(mob/living/target, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(!user.mind)
		return ..()
	var/datum/antagonist/ninja/ninja_antag = user.mind.has_antag_datum(/datum/antagonist/ninja)
	if(!ninja_antag)
		return ..()

	for(var/datum/objective/objective in ninja_antag.objectives)
		if(objective.completed)
			continue

		if(istype(objective, /datum/objective/ninja_contract/kill))
			var/datum/objective/ninja_contract/kill/kill_contract = objective
			if(!kill_contract.target?.current || target != kill_contract.target.current)
				continue
			if(target.stat != DEAD)
				continue
			user.visible_message(span_danger("[user] начинает сканировать [target] сканером!"), span_notice("Вы сканируете [target]."))
			if(!do_after(user, 8 SECONDS, target = target))
				return TRUE
			kill_contract.complete_contract()
			return TRUE

		if(istype(objective, /datum/objective/ninja_contract/capture))
			var/datum/objective/ninja_contract/capture/capture_contract = objective
			if(!capture_contract.target?.current || target != capture_contract.target.current)
				continue
			if(target.stat == DEAD)
				to_chat(user, span_notice("Цель мертва. Мёртвые не разговаривают. Верните её к жизни, затем отправьте нам."))
				return TRUE
			var/turf/target_turf = get_turf(target)
			var/obj/structure/energy_net/trapped_net = locate() in target_turf
			if(!trapped_net || target.buckled != trapped_net)
				to_chat(user, span_warning("[target] не в энергосети. Сначала обездвижьте цель и накройте её сетью."))
				return TRUE
			user.visible_message(span_danger("[user] начинает сканировать [target] сканером!"), span_notice("Вы сканируете [target]."))
			if(!do_after(user, 5 SECONDS, target = target))
				return TRUE
			if(QDELETED(target) || QDELETED(trapped_net) || target.buckled != trapped_net)
				return TRUE
			// Сеть уничтожаем молча: иначе сообщение о «спасении» соврёт в момент телепорта.
			trapped_net.affecting = null
			trapped_net.unbuckle_mob(target, TRUE)
			qdel(trapped_net)
			if(capture_contract.handle_capture(target, target_turf))
				capture_contract.complete_contract()
			return TRUE

	return ..()
