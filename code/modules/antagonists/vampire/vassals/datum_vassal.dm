/datum/antagonist/vassal
	name = "\improper Vassal"
	roundend_category = "Vassal"
	antagpanel_category = "Vampire"
	job_rank = ROLE_VAMPIRE
	show_in_roundend = FALSE
	hud_icon = 'icons/mob/huds/vampire.dmi'
	antag_hud_name = "vassal"
	antag_count_points = 2
	stinger_sound = 'sound/effects/magic/mutate.ogg'
	hijack_speed = 0
	desensitized_modifier = DESENSITIZED_THRESHOLD

	/// The Master Vampire's antag datum.
	var/datum/antagonist/vampire/master
	/// The Vampire's team
	var/datum/team/vampire/vampire_team
	/// List of Powers, like Vampires.
	var/list/datum/action/powers = list()
	/// How much time has been spent away from their master, used for moodlets.
	var/time_away_from_master = 0
	var/last_life_tick = 0

	/// The master's blood in us. Every vassal power spends it, and only the master can refill it.
	var/vitae = VASSAL_VITAE_MAX
	/// The most vitae we can hold.
	var/max_vitae = VASSAL_VITAE_MAX
	/// Whether we're our master's favorite.
	var/favorite = FALSE
	/// When each power we've been taught was last used, by type, so swapping one out and back doesn't reset its cooldown.
	var/list/taught_power_cooldowns = list()
	/// Vitae display HUD
	var/atom/movable/screen/vampire/vassal_vitae/vitae_display
	/// The one power our master taught us on the rack, if any.
	var/datum/action/cooldown/vampire/taught_power
	/// The `vassal2` mark that vampires and vassals outside our master's household see on us.
	var/datum/weakref/outsider_hud_ref
	/// How much more of our blood counts toward our master's next Rank before it's spent.
	var/rank_vitae_left = VASSAL_RANK_VITAE_CAP
	/// Once our blood is spent, it counts toward Rank again when this finishes.
	COOLDOWN_DECLARE(rank_vitae_refill)

/datum/antagonist/vassal/Destroy()
	if(master?.favorite_vassal == src)
		master.favorite_vassal = null
	QDEL_NULL(outsider_hud_ref)
	return ..()

/datum/antagonist/vassal/antag_panel_data()
	return "Master: [master.owner.name]"

/datum/antagonist/vassal/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner.current

	RegisterSignal(current_mob, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(current_mob, COMSIG_MOB_EXAMINING, PROC_REF(on_examining))
	RegisterSignal(current_mob, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(on_update_sight))
	RegisterSignal(current_mob, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	RegisterSignal(current_mob, COMSIG_MOVABLE_HEAR, PROC_REF(handle_hearing))
	RegisterSignal(current_mob, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))

	current_mob.update_sight()

	// HUD
	add_team_hud(current_mob)
	if(favorite)
		apply_favorite_effects(current_mob)

	master.point_arrow(src, current_mob)
	current_mob.grant_language(/datum/language/vampiric, source = LANGUAGE_VASSAL)

	current_mob.faction += FACTION_VAMPIRE

	current_mob.clear_mood_event("vampcandle")

	if(current_mob.hud_used)
		on_hud_created()
	else
		RegisterSignal(current_mob, COMSIG_MOB_HUD_CREATED, PROC_REF(on_hud_created))

/datum/antagonist/vassal/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner.current

	UnregisterSignal(current_mob, list(
		COMSIG_ATOM_EXAMINE,
		COMSIG_MOB_EXAMINING,
		COMSIG_MOB_UPDATE_SIGHT,
		COMSIG_LIVING_LIFE,
		COMSIG_MOVABLE_HEAR,
		COMSIG_MOVABLE_MOVED,
		COMSIG_MOB_HUD_CREATED,
	))
	current_mob.update_sight()
	current_mob.clear_mood_event("vassal")
	if(favorite)
		remove_favorite_effects(current_mob)

	if(current_mob.hud_used)
		current_mob.hud_used.infodisplay -= vitae_display
	if(current_mob.client)
		current_mob.client.screen -= vitae_display
	QDEL_NULL(vitae_display)

	master.clear_arrow(src, current_mob)
	current_mob.remove_language(/datum/language/vampiric, source = LANGUAGE_VASSAL)

	// Remove traits
	REMOVE_TRAITS_IN(current_mob, TRAIT_VAMPIRE)
	current_mob.faction -= FACTION_VAMPIRE

/datum/antagonist/vassal/on_gain()
	ADD_TRAIT(owner, TRAIT_VAMPIRE_ALIGNED, REF(src))
	if(!master)
		owner.remove_antag_datum(src)
		CRASH("[owner.current] was vassilized without a master!")

	master.vassals |= src
	. = ..()

	vampire_team = master.vampire_team
	vampire_team.add_member(owner)

	if(!owner.special_role)
		owner.special_role = "Vassal"

	// Enslave them to their Master
	owner.enslave_mind_to_creator(master.owner.current)
	owner.current.log_message("has been vassalized by [master.owner.name]!", LOG_ATTACK, color="#960000")
	owner.current.remove_status_effect(/datum/status_effect/blood_bond)

	// Give powers
	grant_power(new /datum/action/cooldown/vampire/recuperate)
	grant_power(new /datum/action/cooldown/vampire/distress)
	grant_power(new /datum/action/cooldown/vampire/brawn)

	// Give objectives
	forge_objectives()

/datum/antagonist/vassal/on_removal()
	REMOVE_TRAIT(owner, TRAIT_VAMPIRE_ALIGNED, REF(src))
	if(master?.favorite_vassal == src)
		master.favorite_vassal = null

	if(owner.special_role == "Vassal")
		owner.special_role = null

	// Free them from their Master
	if(master)
		master.vassals -= src
		owner.enslaved_to = null

	vampire_team.remove_member(owner)
	vampire_team = null

	// Remove powers
	for(var/datum/action/cooldown/vampire/power in powers)
		remove_power(power)

	return ..()

/datum/antagonist/vassal/on_body_transfer(mob/living/old_body, mob/living/new_body)
	. = ..()
	for(var/datum/action/cooldown/vampire/power in powers)
		power.Remove(old_body)
		power.Grant(new_body)

/datum/antagonist/vassal/greet()
	var/mob/living/living_vassal = owner.current
	var/mob/living/living_master = master.owner.current

	// Alert vassal
	var/list/msg = list()
	msg += span_cultlarge("You are now the mortal servant of [master.owner.name], a Vampire!")
	msg += span_cult("Only [master.owner.name] is your master; you owe no obedience to any other vampire. The laws of Nanotrasen mean nothing now, only your master's word.")
	msg += span_cult("Your powers run on your master's blood, which slowly drains away. Only [master.owner.name] can refill it by sharing [living_master.p_their()] blood with you again.")
	to_chat(living_vassal, boxed_message(msg.Join("\n")))

	play_stinger()

	antag_memory += "You are the mortal servant of <b>[master.owner.name]</b>, a vampire!<br>"
	antag_memory += "Your powers spend your master's blood. It drains on its own, and only your master can refill it.<br>"

	// Alert master
	to_chat(living_master, span_cultbold("[living_vassal] has succumbed to your blood. [living_vassal.p_They()] [living_vassal.p_are()] now your devoted servant."))
	living_master.playsound_local(null, 'sound/effects/magic/mutate.ogg', 100, FALSE, pressure_affected = FALSE)

/datum/antagonist/vassal/farewell()
	if(silent)
		return

	owner.current.visible_message(
		span_deconversion_message("[owner.current]'s eyes dart feverishly from side to side, then go still. [owner.current.p_They()] seem[owner.current.p_s()] calm, \
			as though [owner.current.p_they()] [owner.current.p_have()] reclaimed some lost piece of [owner.current.p_them()]self."),
		span_deconversion_message("The haze snaps away. You are no longer bound to [master.owner]! You draw a ragged breath as your free will rushes back, though your time in [master.owner.current ? master.owner.current.p_their() : "their"] service feels like a half-remembered fever dream...")
	)
	owner.current.playsound_local(null, 'sound/effects/magic/mutate.ogg', 100, FALSE, pressure_affected = FALSE)

	// Alert master
	if(master.owner)
		to_chat(master.owner, span_cultbold("You feel the bond with your vassal [owner.name] has somehow been broken!"))

/datum/antagonist/vassal/pre_mindshield(mob/implanter, mob/living/mob_override)
	if(!favorite)
		return ..()
	owner.current.log_message("resisted a mindshield from [key_name(implanter)] as a favorite vassal", LOG_ATTACK, color="#960000")
	return COMPONENT_MINDSHIELD_RESISTED

/datum/antagonist/vassal/on_mindshield(mob/implanter, mob/living/mob_override)
	var/mob/living/target = mob_override || owner.current
	target.log_message("has been deconverted from Vassalization by [key_name(implanter)]!", LOG_ATTACK, color="#960000")
	owner.remove_antag_datum(/datum/antagonist/vassal)
	return COMPONENT_MINDSHIELD_DECONVERTED

/datum/antagonist/vassal/admin_add(datum/mind/new_owner, mob/admin)
	var/list/datum/mind/possible_vampires = list()

	// Get possible vampires
	for(var/datum/antagonist/vampire/vampire in GLOB.antagonists)
		var/datum/mind/vampire_mind = vampire.owner
		if(QDELETED(vampire_mind?.current) || vampire_mind.current.stat == DEAD)
			continue

		possible_vampires += vampire_mind

	if(!length(possible_vampires))
		return

	// CHOOSE A DAMN PERSON
	var/datum/mind/choice = tgui_input_list(admin, "Which vampire should this vassal belong to?", "Vampire", possible_vampires)
	if(!choice)
		return

	log_admin("[key_name_admin(usr)] turned [key_name_admin(new_owner)] into a vassal of [key_name_admin(choice)]!")
	var/datum/antagonist/vampire/vampire = IS_VAMPIRE(choice.current)
	master = vampire
	new_owner.add_antag_datum(src)

	to_chat(choice, span_notice("Through divine intervention, you've gained a new vassal!"))

/datum/antagonist/vassal/forge_objectives()
	var/datum/objective/vampire/vassal/vassal_objective = new
	vassal_objective.owner = owner
	objectives += vassal_objective

/datum/antagonist/vassal/add_team_hud(mob/target)
	QDEL_NULL(team_hud_ref)
	QDEL_NULL(outsider_hud_ref)
	team_hud_ref = WEAKREF(target.add_alt_appearance(
		/datum/atom_hud/alternate_appearance/basic/vampire/vassal,
		"antag_team_hud_[REF(src)]",
		hud_image_on(target),
		master,
		TRUE,
	))
	var/image/outsider_image = hud_image_on(target)
	outsider_image.icon_state = "vassal2"
	outsider_hud_ref = WEAKREF(target.add_alt_appearance(
		/datum/atom_hud/alternate_appearance/basic/vampire/vassal,
		"vassal_outsider_hud_[REF(src)]",
		outsider_image,
		master,
		FALSE,
	))

/datum/antagonist/vassal/proc/on_moved(mob/living/source)
	SIGNAL_HANDLER
	master.point_arrow(src, source)

/datum/antagonist/vassal/proc/on_examine(datum/source, mob/examiner, list/examine_text)
	SIGNAL_HANDLER

	var/text = "<img class='icon' src='\ref['icons/obj/antags/vampire/vampiric.dmi']?state=vassal'> "

	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(examiner)
	if(src in vampiredatum?.vassals)
		text += span_cult("<EM>This is your [favorite ? "favorite " : ""]vassal!</EM>")
		examine_text += text
	else if(master.is_household_ally(examiner))
		text += span_cult("<EM>This is a vassal of [master.return_full_name()], whose household you're allied with.</EM>")
		examine_text += text
	else if(HAS_MIND_TRAIT(examiner, TRAIT_VAMPIRE_ALIGNED) || (master.humanity < VAMPIRE_LOW_HUMANITY && IS_VAMPIRE_HUNTER(examiner)))
		text += span_cult("<EM>This is [master.return_full_name()]'s vassal.</EM>")
		examine_text += text

/datum/antagonist/vassal/proc/on_examining(mob/source, atom/target, list/examine_strings)
	SIGNAL_HANDLER
	if(!isliving(target))
		return
	var/mob/living/living_target = target
	if(!HAS_MIND_TRAIT(living_target, TRAIT_VAMPIRE_ALIGNED) && master.is_household_ally(living_target))
		examine_strings += span_cult("<EM>This is an ally of your household.</EM>")

// Vassals get night vision, so they can at least somewhat be useful to their masters in dark areas without revealing themselves with a flashlight or something.
// The night vision is weaker than true night vision like a vampire has, but it's still better than mesons.
/datum/antagonist/vassal/proc/on_update_sight(mob/user)
	SIGNAL_HANDLER
	user.lighting_cutoff = max(user.lighting_cutoff, round((LIGHTING_CUTOFF_HIGH + LIGHTING_CUTOFF_MEDIUM) / 2, 1))
	user.lighting_color_cutoffs = user.lighting_color_cutoffs ? blend_cutoff_colors(user.lighting_color_cutoffs, list(25, 8, 5)) : list(25, 8, 5)

/// Used when your Master teaches you a new Power.
/datum/antagonist/vassal/proc/grant_power(datum/action/cooldown/vampire/power)
	powers += power
	power.Grant(owner.current)
	log_vampire_power("[key_name(owner.current)] has received \"[power]\" as a vassal")

/datum/antagonist/vassal/proc/remove_power(datum/action/cooldown/vampire/power)
	if(power.currently_active)
		power.deactivate_power()
	powers -= power
	power.Remove(owner.current)

/// Swaps out whatever the rack taught us last time.
/datum/antagonist/vassal/proc/teach_power(power_type)
	if(taught_power)
		taught_power_cooldowns[taught_power.type] = taught_power.next_use_time
		remove_power(taught_power)
	taught_power = new power_type
	taught_power.next_use_time = max(taught_power.next_use_time, taught_power_cooldowns[power_type])
	grant_power(taught_power)

/// Makes us our master's favorite.
/datum/antagonist/vassal/proc/make_favorite()
	favorite = TRUE
	master.favorite_vassal = src
	max_vitae = FAVORITE_VASSAL_VITAE_MAX
	antag_hud_name = "vassal6"
	var/mob/living/body = owner.current
	add_team_hud(body)
	apply_favorite_effects(body)
	update_hud()
	to_chat(body, span_cultlarge("[master.owner.name] has made you [master.owner.current.p_their()] favorite. Your blood runs deeper, and so does the master's hold on you."))
	to_chat(master.owner.current, span_cultbold("[body] is now your favorite vassal."))
	body.log_message("has been made [master.owner.name]'s favorite vassal", LOG_ATTACK, color="#960000")

/// Everything the favorite status puts on a body, so it moves with us when we change bodies.
/datum/antagonist/vassal/proc/apply_favorite_effects(mob/living/body)
	if(ishuman(body))
		var/mob/living/carbon/human/human_body = body
		human_body.physiology?.stamina_mod *= FAVORITE_VASSAL_STAMINA_RESIST
	master.my_clan?.apply_favorite_effects(body)
	update_withdrawal(body)

/datum/antagonist/vassal/proc/remove_favorite_effects(mob/living/body)
	if(ishuman(body))
		var/mob/living/carbon/human/human_body = body
		human_body.physiology?.stamina_mod /= FAVORITE_VASSAL_STAMINA_RESIST
	master.my_clan?.remove_favorite_effects(body)
	body.remove_status_effect(/datum/status_effect/vitae_withdrawal)

/datum/antagonist/vassal/proc/update_withdrawal(mob/living/body)
	if(vitae <= 0)
		body.apply_status_effect(/datum/status_effect/vitae_withdrawal)
	else
		body.remove_status_effect(/datum/status_effect/vitae_withdrawal)

/datum/antagonist/vassal/proc/adjust_vitae(amount)
	vitae = clamp(vitae + amount, 0, max_vitae)
	update_hud()
	if(favorite && !QDELETED(owner.current))
		update_withdrawal(owner.current)

/// Spends up to `amount` of our Rank allowance, returning how much of it counts.
/datum/antagonist/vassal/proc/take_rank_vitae(amount)
	if(!rank_vitae_left && COOLDOWN_FINISHED(src, rank_vitae_refill))
		rank_vitae_left = VASSAL_RANK_VITAE_CAP
	. = min(amount, rank_vitae_left)
	rank_vitae_left -= .
	if(. && !rank_vitae_left)
		COOLDOWN_START(src, rank_vitae_refill, 15 MINUTES)

/datum/antagonist/vassal/proc/on_hud_created(datum/source)
	SIGNAL_HANDLER
	var/datum/hud/vassal_hud = owner.current.hud_used
	vitae_display = new /atom/movable/screen/vampire/vassal_vitae(null, vassal_hud)
	vassal_hud.infodisplay += vitae_display
	vassal_hud.show_hud(vassal_hud.hud_version)
	UnregisterSignal(owner.current, COMSIG_MOB_HUD_CREATED)
	master.point_arrow(src, owner.current)
	update_hud()

/datum/antagonist/vassal/proc/on_life(datum/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	var/mob/living/current = owner.current
	master.point_arrow(src, current)
	if(QDELETED(current) || current.stat == DEAD)
		return
	// a full pool runs dry in 25 minutes, asleep or not
	var/drain_mult = (favorite && master.my_clan?.favorite_drain_mult(current)) || 1
	adjust_vitae(-VASSAL_VITAE_MAX / (25 MINUTES / (1 SECONDS)) * seconds_per_tick * drain_mult)
	if(current.stat != CONSCIOUS)
		return
	var/mob/living/master_body = master.owner.current
	if(QDELETED(master_body))
		return
	time_away_from_master += (world.time - last_life_tick)
	last_life_tick = world.time
	var/loneliness_mult = (favorite && master.my_clan?.favorite_loneliness_mult) || 1
	if(CAN_THEY_SEE(master_body, current))
		time_away_from_master = 0
		current.add_mood_event("vassal", /datum/mood_event/vassal_happy)
	else if(time_away_from_master >= 25 MINUTES * loneliness_mult)
		current.add_mood_event("vassal", /datum/mood_event/vassal_away_severe)
		current.set_jitter_if_lower(5 SECONDS)
	else if(time_away_from_master >= 5 MINUTES * loneliness_mult)
		current.add_mood_event("vassal", /datum/mood_event/vassal_away)
	else
		current.clear_mood_event("vassal")

/**
 * Makes it so stuff our master's speech is more noticable by adding a chat effect to it.
 */
/datum/antagonist/vassal/proc/handle_hearing(datum/source, list/hearing_args)
	SIGNAL_HANDLER
	if(hearing_args[HEARING_SPEAKER] == master.owner?.current)
		hearing_args[HEARING_SPANS] = list("vampire_master") + hearing_args[HEARING_SPANS]
