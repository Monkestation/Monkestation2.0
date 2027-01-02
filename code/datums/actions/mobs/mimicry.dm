/// Base type for abilities managed by the perfect mimicry component.
/// These abilities require the component to function and should not be granted independently.
/datum/action/cooldown/mimic
	abstract_type = /datum/action/cooldown/mimic
	name = "Mimic Abilities"
	desc = "You shouldn't see this, call the coders."
	button_icon = 'icons/hud/mimicry.dmi'
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED

/datum/action/cooldown/mimic/New(Target, original)
	. = ..()
	if(!istype(target, /datum/component/perfect_mimicry))
		qdel(src)
		return

/datum/action/cooldown/mimic/update_status_on_signal(datum/source)
	. = ..()
	if(owner?.click_intercept == src && !IsAvailable())
		unset_click_ability(owner, refund_cooldown = FALSE)

/datum/action/cooldown/mimic/proc/update_disguise_state(disguised)
	if(owner?.click_intercept == src && !IsAvailable())
		unset_click_ability(owner, refund_cooldown = FALSE)

	build_all_button_icons(UPDATE_BUTTON_ICON | UPDATE_BUTTON_STATUS | UPDATE_BUTTON_NAME)

/datum/action/cooldown/mimic/mimic_object
	name = "Mimic Object"
	desc = "Take on the appearance and behavior of a nearby object."
	button_icon_state = "mimic"

	click_to_activate = TRUE
	cooldown_time = 1 SECONDS
	var/cooldown_after_use = 3 SECONDS
	ranged_mousepointer = 'icons/effects/mouse_pointers/supplypod_target.dmi'

/datum/action/cooldown/mimic/mimic_object/Destroy(force)
	if(istype(target, /datum/component/perfect_mimicry) && !QDELETED(target))
		var/datum/component/perfect_mimicry/mimic_component = target
		mimic_component.stop_mimicry()
	return ..()

/datum/action/cooldown/mimic/mimic_object/PreActivate(atom/mimic_target)
	var/datum/component/perfect_mimicry/mimic_component = target

	if(!istype(mimic_component) || QDELETED(mimic_component))
		return FALSE
	if(mimic_component.mimicked_object)
		return ..()
	if(!mimic_component.can_start_mimicry(mimic_target))
		return FALSE

	return ..()

/datum/action/cooldown/mimic/mimic_object/Activate(atom/mimic_target)
	var/datum/component/perfect_mimicry/mimic_component = target

	if(!istype(mimic_component) || QDELETED(mimic_component))
		return FALSE
	if(mimic_component.mimicked_object)
		if(!mimic_component.stop_mimicry())
			return FALSE
	else
		if(!mimic_component.start_mimicry(mimic_target))
			return FALSE

	StartCooldown(mimic_component.mimicked_object ? cooldown_time : cooldown_after_use)
	return TRUE

/datum/action/cooldown/mimic/mimic_object/update_disguise_state(disguised)
	if(disguised)
		click_to_activate = FALSE
		button_icon_state = "unmimic"
		name = "End Mimicry"
		desc = "You are currently mimicking. You can end it immediately. You are capable of pixel shifting yourself in this form."
	else
		click_to_activate = TRUE
		button_icon_state = "mimic"
		name = initial(name)
		desc = initial(desc)

	return ..()

/datum/action/cooldown/mimic/launch_self
	name = "Hurl Self"
	desc = "Hurl yourself toward a targeted location without breaking your disguise."

	click_to_activate = TRUE
	cooldown_time = 5 SECONDS
	ranged_mousepointer = 'icons/effects/mouse_pointers/supplypod_target.dmi'

/datum/action/cooldown/mimic/launch_self/IsAvailable(feedback = FALSE)
	var/datum/component/perfect_mimicry/mimic_component = target
	if(!istype(mimic_component) || QDELETED(mimic_component))
		return FALSE

	if(QDELETED(mimic_component.mimicked_object))
		return FALSE

	return ..()

/datum/action/cooldown/mimic/launch_self/PreActivate(atom/launch_target)
	var/datum/component/perfect_mimicry/mimic_component = target

	if(!istype(mimic_component) || QDELETED(mimic_component))
		return FALSE
	if(!mimic_component.can_launch_self(launch_target))
		return FALSE

	return ..()

/datum/action/cooldown/mimic/launch_self/Activate(atom/launch_target)
	var/datum/component/perfect_mimicry/mimic_component = target
	if(!istype(mimic_component) || QDELETED(mimic_component))
		return FALSE

	var/obj/disguise = mimic_component.mimicked_object
	if(QDELETED(disguise))
		return FALSE

	if(MOVE_FORCE_DEFAULT < (disguise.move_resist * MOVE_FORCE_THROW_RATIO) || disguise.move_resist == INFINITY)
		to_chat(owner, span_warning("Your current form is too heavy to launch yourself."))
		return FALSE

	if(ismob(disguise.loc))
		var/mob/holder = disguise.loc
		var/datum/embedding/embed
		if(isitem(disguise))
			var/obj/item/item_disguise = disguise
			embed = item_disguise.get_embed()

		if(embed?.owner == holder)
			holder.visible_message(
				span_danger("[disguise] tears itself free from [holder]'s [embed.owner_limb.plaintext_zone]!"),
				span_userdanger("[disguise] tears itself free from your [embed.owner_limb.plaintext_zone]!"),
			)

			if(!embed.is_harmless())
				embed.damaging_removal_effect(1)

			// Removal damage may have already severed the limb.
			if(!QDELETED(embed) && embed.owner == holder)
				embed.remove_embedding()

		else if(!holder.dropItemToGround(disguise, silent = TRUE))
			to_chat(owner, span_warning("You are being gripped too tightly to launch yourself."))
			return FALSE

	if(QDELETED(disguise) || !isturf(disguise.loc))
		return FALSE

	if(!disguise.safe_throw_at(launch_target, disguise.throw_range, max(1, disguise.throw_speed), thrower = null, spin = TRUE, force = MOVE_FORCE_DEFAULT))
		return FALSE

	StartCooldown()
	return TRUE
