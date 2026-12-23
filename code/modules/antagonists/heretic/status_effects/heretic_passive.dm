#define HERETIC_LEVEL_START 1
#define HERETIC_LEVEL_UPGRADE 2
#define HERETIC_LEVEL_FINAL 3

/datum/status_effect/heretic_passive
	id = "heretic_passive"
	duration = STATUS_EFFECT_PERMANENT
	status_type = STATUS_EFFECT_REPLACE
	processing_speed = STATUS_EFFECT_PRIORITY
	alert_type = null
	on_remove_on_mob_delete = TRUE
	/// Reference to the owning heretic datum
	var/datum/antagonist/heretic/heretic_datum
	///What level is our passive currently on
	var/passive_level = HERETIC_LEVEL_START
	/// Name of the passive, used by the UI
	var/name = "Heretic Passive"
	var/list/passive_descriptions = list(
		"Grants you a passive ability based on your heretic type. This ability will upgrade as you gain more power.",
		"Your passive ability has been upgraded, doing something else.",
		"Your passive ability has been upgraded to its final form, granting you a powerful new ability.",
	)

/datum/status_effect/heretic_passive/on_apply()
	. = ..()
	heretic_datum = GET_HERETIC(owner)
	RegisterSignal(heretic_datum, COMSIG_HERETIC_PASSIVE_UPGRADE_FIRST, PROC_REF(heretic_level_upgrade))
	RegisterSignal(heretic_datum, COMSIG_HERETIC_PASSIVE_UPGRADE_FINAL, PROC_REF(heretic_level_final))
	if(!heretic_datum)
		return FALSE

	// Just in case of shenanigans, assume the antag datum is correct about our level
	if(heretic_datum.passive_level == 3)
		heretic_level_final()
		return
	if(heretic_datum.passive_level == 2)
		heretic_level_upgrade()
		return

/datum/status_effect/heretic_passive/on_remove()
	UnregisterSignal(heretic_datum, list(
		COMSIG_HERETIC_PASSIVE_UPGRADE_FIRST,
		COMSIG_HERETIC_PASSIVE_UPGRADE_FINAL,
	))
	heretic_datum = null
	return ..()

/// Gives our first upgrade
/datum/status_effect/heretic_passive/proc/heretic_level_upgrade()
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	passive_level = HERETIC_LEVEL_UPGRADE
	heretic_datum.passive_level = HERETIC_LEVEL_UPGRADE
	SStgui.update_uis(heretic_datum)
	if(!heretic_datum.unlimited_blades)
		heretic_datum.disable_blade_breaking()

/// Gives our final upgrade
/datum/status_effect/heretic_passive/proc/heretic_level_final()
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(passive_level == HERETIC_LEVEL_START)
		heretic_level_upgrade()
	passive_level = HERETIC_LEVEL_FINAL
	heretic_datum.passive_level = HERETIC_LEVEL_FINAL
	SStgui.update_uis(heretic_datum)


//---- Ash Passive
// Level 1 grants heat and ash storm immunity
// Level 2 grants lava immunity
// Level 3 grants resistance to high pressure
/datum/status_effect/heretic_passive/ash
	name = "Vow of Destruction"
	passive_descriptions = list(
		"Heat and ash storm immunity.",
		"Lava immunity.",
		"Resistance to high and low pressure."
	)

/datum/status_effect/heretic_passive/ash/on_apply()
	. = ..()
	owner.add_traits(list(TRAIT_RESISTHEAT, TRAIT_ASHSTORM_IMMUNE), TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/ash/heretic_level_upgrade()
	. = ..()
	ADD_TRAIT(owner, TRAIT_LAVA_IMMUNE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/ash/heretic_level_final()
	. = ..()
	owner.add_traits(list(TRAIT_RESISTHIGHPRESSURE, TRAIT_RESISTLOWPRESSURE), TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/ash/on_remove()
	owner.remove_traits(list(TRAIT_RESISTHEAT, TRAIT_ASHSTORM_IMMUNE, TRAIT_LAVA_IMMUNE, TRAIT_RESISTHIGHPRESSURE, TRAIT_RESISTLOWPRESSURE), TRAIT_STATUS_EFFECT(id))
	return ..()

//---- Blade Passive
// Gives you riposte while wielding a heretic blade
// Cooldown starts at 20 and goes down 5 seconds per level
// Level 1 has a 20 second cooldown + counts as block
// Level 2 Makes you immune to fall damage/stun from falling
// Level 3 only has the cooldown reduction (nothing else added)
/datum/status_effect/heretic_passive/blade
	name = "Dance of the Brand"
	id = "blade_passive"
	passive_descriptions = list(
		"Being attacked while wielding a Heretic Blade in either hand will deliver a free, instant counterattack to the attacker. This effect can only trigger once every 20 seconds.",
		"Immunity to fall damage.",
		"Cooldown of the riposte reduced to 10 seconds."
	)
	/// The cooldown before we can riposte again
	var/base_cooldown = 20 SECONDS
	/// The cooldown reduction gained from upgrading
	var/cooldown_reduction = 5 SECONDS
	/// Whether the counter-attack is ready or not.
	/// Used so we can give feedback when it's ready again
	var/riposte_ready = TRUE

/datum/status_effect/heretic_passive/blade/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_LIVING_CHECK_BLOCK, PROC_REF(on_shield_reaction))

/datum/status_effect/heretic_passive/blade/heretic_level_upgrade()
	. = ..()
	RegisterSignal(owner, COMSIG_LIVING_Z_IMPACT, PROC_REF(z_impact_react))

/datum/status_effect/heretic_passive/blade/on_remove()
	. = ..()
	UnregisterSignal(owner, list(COMSIG_LIVING_CHECK_BLOCK, COMSIG_LIVING_Z_IMPACT))

/// Blocks the effects from falling
/datum/status_effect/heretic_passive/blade/proc/z_impact_react(datum/source, levels, turf/fell_on)
	SIGNAL_HANDLER
	new /obj/effect/temp_visual/mook_dust(fell_on)
	owner.visible_message(span_notice("[owner] lands on [fell_on] safely, and quite stylishly on [p_their()] feet!"))
	INVOKE_ASYNC(owner, TYPE_PROC_REF(/atom, SpinAnimation), 0.5 SECONDS, 0)
	INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob/, emote), "flip")
	return NO_Z_IMPACT_DAMAGE /* ZIMPACT_CANCEL_DAMAGE | ZIMPACT_NO_MESSAGE | ZIMPACT_NO_SPIN */

/// Checks if we can counter-attack
/datum/status_effect/heretic_passive/blade/proc/on_shield_reaction(
	mob/living/carbon/human/source,
	atom/movable/hitby,
	damage = 0,
	attack_text = "the attack",
	attack_type = MELEE_ATTACK,
	armour_penetration = 0,
	damage_type = BRUTE,
)
	SIGNAL_HANDLER

	if(attack_type != MELEE_ATTACK)
		return

	if(!riposte_ready)
		return

	if(source.incapacitated(IGNORE_GRAB) /* INCAPACITATED_IGNORING(source, INCAPABLE_GRAB) */)
		return

	var/mob/living/attacker = hitby.loc
	if(!istype(attacker))
		return

	if(!source.Adjacent(attacker))
		return

	// Let's check their held items to see if we can do a riposte
	var/obj/item/main_hand = source.get_active_held_item()
	var/obj/item/off_hand = source.get_inactive_held_item()
	// This is the item that ends up doing the "blocking" (flavor)
	var/obj/item/striking_with

	// First we'll check if the offhand is valid
	if(!QDELETED(off_hand) && istype(off_hand, /obj/item/melee/sickly_blade))
		striking_with = off_hand

	// Then we'll check the mainhand
	// We do mainhand second, because we want to prioritize it over the offhand
	if(!QDELETED(main_hand) && istype(main_hand, /obj/item/melee/sickly_blade))
		striking_with = main_hand

	// No valid item in either slot? No riposte
	if(!striking_with)
		return

	// If we made it here, deliver the strike
	INVOKE_ASYNC(src, PROC_REF(counter_attack), source, attacker, striking_with, attack_text)

	// And reset after a bit
	riposte_ready = FALSE
	addtimer(CALLBACK(src, PROC_REF(reset_riposte), source), (base_cooldown - cooldown_reduction * (passive_level - 1)))

	if(passive_level > HERETIC_LEVEL_START)
		return SUCCESSFUL_BLOCK

/// Does the actual counter-attack
/datum/status_effect/heretic_passive/blade/proc/counter_attack(mob/living/carbon/human/source, mob/living/target, obj/item/melee/sickly_blade/weapon, attack_text)
	playsound(get_turf(source), 'sound/items/weapons/parry.ogg', 100, TRUE)
	source.balloon_alert(source, "riposte used")
	source.visible_message(
		span_warning("[source] leans into [attack_text] and delivers a sudden riposte back at [target]!"),
		span_warning("You lean into [attack_text] and deliver a sudden riposte back at [target]!"),
		span_hear("You hear a clink, followed by a stab."),
	)
	weapon.melee_attack_chain(source, target)

/// Gives feedback to the user
/datum/status_effect/heretic_passive/blade/proc/reset_riposte(mob/living/carbon/human/source)
	riposte_ready = TRUE
	source.balloon_alert(source, "riposte ready")

//---- Cosmic Passive
// Level 1 Cosmic fields will speed up the caster and provide stamina regen
// Level 2 Cosmic fields will disable any nearby bombs/TTVs/Syndicate Bombs
// Level 3 Cosmic fields will reflect bullets that pass through them.
/datum/status_effect/heretic_passive/cosmic
	name = "Chosen of the Stars"
	id = "cosmic_passive"
	passive_descriptions = list(
		"Cosmic fields speed you up and regenerate stamina.",
		"Cosmic fields disrupt grenades or signalers from being activated and turn off already primed grenades.",
		"Cosmic fields reflects projectiles."
	)

/datum/status_effect/heretic_passive/cosmic/tick(seconds_between_ticks)
	. = ..()
	if(locate(/obj/effect/forcefield/cosmic_field) in get_turf(owner))
		var/delta_time = DELTA_WORLD_TIME(SSclient_mobs) * 0.5 // SSmobs.wait is 2 secs, so this should be halved.
		owner.stamina?.adjust(15 * delta_time/* , updating_stamina = FALSE */)

/datum/status_effect/heretic_passive/cosmic/heretic_level_final()
	. = ..()
	RegisterSignal(owner, COMSIG_ATOM_PRE_BULLET_ACT, PROC_REF(on_pre_bullet_act), override = TRUE)

/datum/status_effect/heretic_passive/cosmic/on_remove()
	UnregisterSignal(owner, COMSIG_ATOM_PRE_BULLET_ACT)
	return ..()

/datum/status_effect/heretic_passive/cosmic/proc/on_pre_bullet_act(mob/living/source, obj/projectile/hitting_projectile, def_zone)
	SIGNAL_HANDLER

	for(var/turf/field_turf in list(get_turf(source), hitting_projectile.starting))
		for(var/obj/effect/forcefield/cosmic_field/field in field_turf)
			if(field.reflects_projectiles && field.try_reflect_projectile(hitting_projectile))
				return COMPONENT_BULLET_PIERCED

/**
 * Creates a cosmic field at a given loc
 *
 * * Args:
 * * `loc`: Where the cosmic field is created
 * * Optional `creator`: Checks if the passed mob has a cosmic passive. Upgrades the cosmic field based on their passive level
 * * Optional `type`: Makes a specific type of cosmic field if we don't want the default
 */
/proc/create_cosmic_field(loc, mob/living/creator, type = /obj/effect/forcefield/cosmic_field)
	var/obj/effect/forcefield/cosmic_field/new_field
	new_field = new type(loc)

	if(!creator || !ismob(creator))
		return
	new_field.summoner = WEAKREF(creator)
	if(isstargazer(creator))
		new_field.reflects_projectiles()
		new_field.prevents_explosions()
		return
	var/datum/status_effect/heretic_passive/cosmic/cosmic_passive = creator.has_status_effect(/datum/status_effect/heretic_passive/cosmic)
	if(!cosmic_passive)
		return
	if(cosmic_passive.passive_level > HERETIC_LEVEL_START)
		new_field.prevents_explosions()
	if(cosmic_passive.passive_level > HERETIC_LEVEL_UPGRADE)
		new_field.reflects_projectiles()

/// Multiplier to ballistic projectile damage a fat fles heretic gets
#define FLESH_PROJECTILE_DAMAGE_MULT 0.15
/// How many embedded items a fat flesh heretic can hold before shooting them out
#define FLESH_EMBED_BURST_THRESHOLD 8

//---- Flesh Passive
// Makes you never get disgust, virus immune, immune to damage from space ants and halves your hunger rate
// Level 2, organs and raw meat heals you. You also become a voracious glutton who likes all food. No slowdown from being fat
// Level 3, being fat gives baton resistance, makes ballistic projectiles embed for reduced damage, and expels them all at a threshold
/datum/status_effect/heretic_passive/flesh
	name = "Ravenous Hunger"
	id = "flesh_passive"
	passive_descriptions = list(
		"Immunity to Diseases, Disgust and space ants. You get hungry half as fast.",
		"Eating organs or meat now heals you, gain the voracious and gluttonous trait and being fat doesn't slow you down.",
		"When fat you gain baton resistance and bolas sink harmlessly into your flesh instead of tangling your legs. \
		Ballistic projectiles always embed in your flesh and only deal 15% of their damage, as does anything embedded in you. \
		Once enough is lodged in you, your flesh violently expels it all in a ring around you."
	)
	/// assoc list of embedded item to list(pixel_x, pixel_y, rotation)
	var/list/embed_visuals

/datum/status_effect/heretic_passive/flesh/on_apply()
	. = ..()
	owner.add_traits(list(TRAIT_VIRUSIMMUNE, TRAIT_SPACE_ANT_IMMUNITY), TRAIT_STATUS_EFFECT(id))
	if(ishuman(owner))
		var/mob/living/carbon/human/heretic = owner
		heretic.physiology.hunger_mod *= 0.5 // the flesh hoards everything it's fed

/datum/status_effect/heretic_passive/flesh/tick(seconds_between_ticks)
	. = ..()
	owner.set_disgust(0)

/datum/status_effect/heretic_passive/flesh/heretic_level_upgrade()
	. = ..()
	RegisterSignal(owner, COMSIG_LIVING_EAT_FOOD, PROC_REF(on_eat))
	owner.add_traits(list(TRAIT_FAT_IGNORE_SLOWDOWN, TRAIT_VORACIOUS, TRAIT_GLUTTON), TRAIT_STATUS_EFFECT(id))
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/fat_human = owner
	fat_human.on_fat() // Make sure to update the movespeed modifier in case we gain the trait while already fat
	var/obj/item/organ/internal/tongue/tongue = fat_human.get_organ_slot(ORGAN_SLOT_TONGUE)
	if(!tongue)
		return
	tongue.liked_foodtypes = ALL
	tongue.disliked_foodtypes = NONE
	tongue.toxic_foodtypes = NONE

/// Any time you take a bite of something, if it's meat or an organ you will heal some damage
/datum/status_effect/heretic_passive/flesh/proc/on_eat(mob/eater, atom/food)
	SIGNAL_HANDLER
	var/obj/item/organ/consumed_organ = food
	if(istype(consumed_organ) && !IS_ROBOTIC_ORGAN(consumed_organ))
		heal_glutton() // Heal the owner if they eat meat
		return
	var/obj/item/food/consumed_food = food
	if(istype(consumed_food) && consumed_food.foodtypes & MEAT)
		heal_glutton() // Heal the owner if they eat meat

/datum/status_effect/heretic_passive/flesh/proc/heal_glutton()
	owner.overeatduration = min(owner.overeatduration + 20 SECONDS, 20 MINUTES) // Feasting on flesh fattens you up quickly
	var/healed_amount = owner.heal_overall_damage(2, 2, updating_health = FALSE)
	healed_amount += owner.adjustOxyLoss(-2, FALSE)
	healed_amount += owner.adjustToxLoss(-2, FALSE, TRUE)
	owner.blood_volume += 2.5
	if(!iscarbon(owner))
		return
	var/mob/living/carbon/carbon_eater = owner
	for(var/obj/item/bodypart/wounded_limb as anything in carbon_eater.get_bodyparts())
		for(var/datum/wound/to_cure as anything in wounded_limb.wounds)
			to_cure.remove_wound()
			break
	if(healed_amount > 0)
		owner.updatehealth()
		new /obj/effect/temp_visual/heal(get_turf(owner), COLOR_RED)

/datum/status_effect/heretic_passive/flesh/heretic_level_final()
	. = ..()
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/fat_human = owner
	RegisterSignals(fat_human, list(SIGNAL_ADDTRAIT(TRAIT_FAT), SIGNAL_REMOVETRAIT(TRAIT_FAT)), PROC_REF(on_fat), override = TRUE)
	RegisterSignal(fat_human, COMSIG_ATOM_PRE_BULLET_ACT, PROC_REF(on_pre_bullet_act), override = TRUE)
	RegisterSignal(fat_human, COMSIG_ATOM_PREHITBY, PROC_REF(on_pre_hitby), override = TRUE)
	RegisterSignal(fat_human, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(on_damage_modifiers), override = TRUE)
	RegisterSignal(fat_human, COMSIG_CARBON_EMBED_ADDED, PROC_REF(on_embed_added), override = TRUE)
	RegisterSignal(fat_human, COMSIG_CARBON_EMBED_REMOVED, PROC_REF(on_embed_removed), override = TRUE)
	RegisterSignal(fat_human, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_update_overlays), override = TRUE)
	for(var/obj/item/bodypart/limb as anything in fat_human.bodyparts)
		for(var/obj/item/embedded as anything in limb.embedded_objects)
			add_embed_visual(embedded)
	fat_human.update_appearance(UPDATE_OVERLAYS)
	on_fat()

/datum/status_effect/heretic_passive/flesh/proc/on_fat(datum/source)
	SIGNAL_HANDLER
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/heretic = owner
	if(HAS_TRAIT(heretic, TRAIT_FAT))
		if(source)
			heretic.balloon_alert(heretic, "your flesh feels dense")
		ADD_TRAIT(heretic, TRAIT_BATON_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	else
		if(source)
			heretic.balloon_alert(heretic, "your flesh feels thinner")
		REMOVE_TRAIT(heretic, TRAIT_BATON_RESISTANCE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/flesh/proc/is_physical_projectile(obj/projectile/proj)
	return proj.armor_flag == BULLET && proj.damage_type == BRUTE && proj.damage > 0

/datum/status_effect/heretic_passive/flesh/proc/on_pre_bullet_act(mob/living/carbon/human/source, obj/projectile/proj, def_zone, piercing_hit, blocked)
	SIGNAL_HANDLER
	if(!HAS_TRAIT(source, TRAIT_FAT) || piercing_hit || !is_physical_projectile(proj))
		return NONE
	proj.damage *= FLESH_PROJECTILE_DAMAGE_MULT
	proj.stamina *= FLESH_PROJECTILE_DAMAGE_MULT
	var/shrapnel_type = proj.shrapnel_type || /obj/item/shrapnel/bullet
	var/obj/item/payload = new shrapnel_type(get_turf(source))
	if(istype(payload, /obj/item/shrapnel/bullet))
		payload.name = proj.name
	var/datum/embedding/heretic_flesh/flesh_embed = new()
	flesh_embed.projectile_type = proj.type
	flesh_embed.hit_angle = proj.angle + proj.projectile_angle
	flesh_embed.register_on(payload)
	payload.set_embed(flesh_embed)
	payload.force_embed(source, source.check_hit_limb_zone_name(def_zone))
	// hey it would be funny if you get hit by a rocket and it doesn't blow you up
	return COMPONENT_BULLET_ACTED

// too thick to get a bola around you
/datum/status_effect/heretic_passive/flesh/proc/on_pre_hitby(mob/living/carbon/human/source, obj/item/restraints/legcuffs/bola/bola, datum/thrownthing/throwingdatum)
	SIGNAL_HANDLER
	if(!HAS_TRAIT(source, TRAIT_FAT) || !istype(bola))
		return NONE
	var/datum/embedding/heretic_flesh/bola/bola_embed = new()
	bola_embed.register_on(bola)
	bola.set_embed(bola_embed)
	bola.force_embed(source, pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
	return COMSIG_HIT_PREVENTED

/datum/status_effect/heretic_passive/flesh/proc/on_damage_modifiers(mob/living/carbon/human/source, list/damage_mods, damage_amount, damagetype, def_zone, sharpness, attack_direction, obj/item/attacking_item)
	SIGNAL_HANDLER
	if(!HAS_TRAIT(source, TRAIT_FAT) || !istype(attacking_item))
		return
	if(attacking_item.get_embed()?.owner == source)
		damage_mods += FLESH_PROJECTILE_DAMAGE_MULT

/datum/status_effect/heretic_passive/flesh/proc/on_embed_added(mob/living/carbon/source, obj/item/embedded, obj/item/bodypart/limb)
	SIGNAL_HANDLER
	add_embed_visual(embedded)
	source.update_appearance(UPDATE_OVERLAYS)
	if(!HAS_TRAIT(source, TRAIT_FAT) || LAZYLEN(embed_visuals) < FLESH_EMBED_BURST_THRESHOLD)
		return
	addtimer(CALLBACK(src, PROC_REF(expel_embeds)), 0.1 SECONDS, TIMER_UNIQUE)

/datum/status_effect/heretic_passive/flesh/proc/on_embed_removed(mob/living/carbon/source, obj/item/embedded, obj/item/bodypart/limb)
	SIGNAL_HANDLER
	LAZYREMOVE(embed_visuals, embedded)
	source.update_appearance(UPDATE_OVERLAYS)

/datum/status_effect/heretic_passive/flesh/proc/add_embed_visual(obj/item/embedded)
	if(LAZYACCESS(embed_visuals, embedded))
		return
	LAZYSET(embed_visuals, embedded, list(rand(-7, 7), rand(-9, 7), rand(0, 359)))

/datum/status_effect/heretic_passive/flesh/proc/on_update_overlays(atom/source, list/overlays)
	SIGNAL_HANDLER
	for(var/obj/item/embedded as anything in embed_visuals)
		var/list/visual = embed_visuals[embedded]
		var/overlay_icon = embedded.icon
		var/overlay_state = embedded.icon_state
		var/overlay_scale = 0.5
		var/overlay_angle = visual[3]
		var/datum/embedding/heretic_flesh/flesh_embed = embedded.get_embed()
		if(istype(flesh_embed) && flesh_embed.projectile_type)
			overlay_icon = initial(flesh_embed.projectile_type.icon)
			overlay_state = initial(flesh_embed.projectile_type.icon_state)
			overlay_scale = 1 // Projectile sprites are already tiny (usually)
			overlay_angle = flesh_embed.hit_angle
		var/mutable_appearance/embed_overlay = mutable_appearance(overlay_icon, overlay_state, -HIGHEST_LAYER)
		embed_overlay.pixel_w = visual[1]
		embed_overlay.pixel_z = visual[2]
		var/matrix/embed_matrix = matrix()
		embed_matrix.Scale(overlay_scale, overlay_scale)
		// looks cute if it points at the source
		embed_matrix.Turn(overlay_angle)
		embed_overlay.transform = embed_matrix
		overlays += embed_overlay

/datum/status_effect/heretic_passive/flesh/proc/expel_embeds()
	var/mob/living/carbon/carbon_owner = owner
	if(QDELETED(carbon_owner))
		return
	var/list/to_expel = LAZYCOPY(embed_visuals)
	if(!length(to_expel))
		return

	var/turf/our_turf = get_turf(carbon_owner)
	carbon_owner.visible_message(
		span_danger("[carbon_owner]'s flesh convulses and violently spits out everything lodged in it!"),
		span_hypnophrase("Your flesh heaves and hurls out everything lodged within it!"),
	)
	playsound(carbon_owner, 'sound/effects/splat.ogg', 70, TRUE)
	carbon_owner.add_splatter_floor(our_turf)

	var/angle_step = 360 / length(to_expel)
	var/current_angle = rand(0, 359)
	for(var/obj/item/embedded as anything in to_expel)
		current_angle += angle_step
		var/datum/embedding/embed_data = embedded.get_embed()
		if(embed_data?.owner != carbon_owner)
			continue
		var/datum/embedding/heretic_flesh/flesh_embed = embed_data
		var/projectile_type = istype(flesh_embed) ? flesh_embed.projectile_type : null
		embed_data.remove_embedding()
		if(projectile_type)
			if(!QDELETED(embedded))
				qdel(embedded)
			var/obj/projectile/expelled = new projectile_type(our_turf)
			expelled.starting = our_turf
			expelled.firer = carbon_owner
			expelled.fired_from = carbon_owner
			expelled.original = get_turf_in_angle(current_angle, our_turf, 7) || our_turf
			expelled.fire(current_angle)
		else if(!QDELETED(embedded) && embedded.loc == our_turf)
			embedded.throw_at(get_turf_in_angle(current_angle, our_turf, 7), 7, EMBED_THROWSPEED_THRESHOLD, carbon_owner)

/datum/status_effect/heretic_passive/flesh/on_remove()
	. = ..()
	owner.remove_traits(list(TRAIT_VIRUSIMMUNE, TRAIT_SPACE_ANT_IMMUNITY, TRAIT_FAT_IGNORE_SLOWDOWN, TRAIT_VORACIOUS, TRAIT_GLUTTON, TRAIT_BATON_RESISTANCE), TRAIT_STATUS_EFFECT(id))
	UnregisterSignal(owner, list(
		COMSIG_LIVING_EAT_FOOD,
		SIGNAL_ADDTRAIT(TRAIT_FAT),
		SIGNAL_REMOVETRAIT(TRAIT_FAT),
		COMSIG_ATOM_PRE_BULLET_ACT,
		COMSIG_ATOM_PREHITBY,
		COMSIG_MOB_APPLY_DAMAGE_MODIFIERS,
		COMSIG_CARBON_EMBED_ADDED,
		COMSIG_CARBON_EMBED_REMOVED,
		COMSIG_ATOM_UPDATE_OVERLAYS,
	))
	embed_visuals = null
	owner.update_appearance(UPDATE_OVERLAYS)
	if(ishuman(owner))
		var/mob/living/carbon/human/heretic = owner
		heretic.physiology.hunger_mod *= 2
		heretic.on_fat()

/datum/embedding/heretic_flesh
	fall_chance = 0
	pain_chance = 1
	jostle_chance = 0.1
	pain_stam_pct = 0

	var/obj/projectile/projectile_type
	var/hit_angle = 0

/datum/embedding/heretic_flesh/embed_message()
	owner.visible_message(span_danger("[parent] sinks into the swollen flesh of [owner]'s [owner_limb.plaintext_zone]!"),
		span_hypnophrase("[parent] sinks into the flesh of your [owner_limb.plaintext_zone]."))

/datum/embedding/heretic_flesh/bola
	pain_mult = 0
	impact_pain_mult = 0
	remove_pain_mult = 0
	jostle_pain_mult = 0

/datum/embedding/heretic_flesh/bola/embed_message()
	owner.visible_message(span_danger("[parent] wraps around [owner]'s [owner_limb.plaintext_zone], but sinks harmlessly into the folds of fat!"),
		span_hypnophrase("[parent] tangles into the folds of your [owner_limb.plaintext_zone]."))

/datum/embedding/heretic_flesh/bola/remove_embedding(mob/living/to_hands)
	var/obj/item/bola = parent
	. = ..()
	if(!QDELETED(bola))
		bola.set_embed(bola.embed_type) // This deletes us

#undef FLESH_PROJECTILE_DAMAGE_MULT
#undef FLESH_EMBED_BURST_THRESHOLD

//---- Lock Passive
// On gain you can understand and speak every language
// Level 1 Shock immunity + Side knowledge is cheaper
// Level 2 Gains X-ray Vision
// Level 3 your grasp no longer goes on cooldown when opening things
/datum/status_effect/heretic_passive/lock
	name = "Open Invitation"
	id = "lock_passive"
	passive_descriptions = list(
		"Shock insulation, all knowledges researched from the shop are cheaper, prevents manifestation of the eldritch aura, and access to the final row in the knowledge shop.",
		"X-ray vision, you can see through walls and objects.",
		"Grasp no longer goes on cooldown when used to open a door or locker."
	)

/datum/status_effect/heretic_passive/lock/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_SHOCKIMMUNE, TRAIT_STATUS_EFFECT(id))
	RegisterSignal(heretic_datum, COMSIG_HERETIC_SHOP_SETUP, PROC_REF(on_shop_setup)) // Just in case we are applying this after the shop was set up

/datum/status_effect/heretic_passive/lock/heretic_level_upgrade()
	. = ..()
	ADD_TRAIT(owner, TRAIT_XRAY_VISION, TRAIT_STATUS_EFFECT(id))
	owner.update_sight()

/datum/status_effect/heretic_passive/lock/heretic_level_final()
	. = ..()
	ADD_TRAIT(owner, TRAIT_LOCK_GRASP_UPGRADED, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/lock/on_remove()
	UnregisterSignal(owner, COMSIG_HERETIC_SHOP_SETUP)
	owner.remove_traits(list(TRAIT_SHOCKIMMUNE, TRAIT_XRAY_VISION, TRAIT_LOCK_GRASP_UPGRADED), TRAIT_STATUS_EFFECT(id))
	owner.update_sight()
	return ..()

/datum/status_effect/heretic_passive/lock/proc/on_shop_setup(datum/antagonist/heretic/heretic_datum)
	SIGNAL_HANDLER
	var/list/shop = heretic_datum.heretic_shops[HERETIC_KNOWLEDGE_SHOP]
	for(var/knowledge_type in shop)
		var/list/heretic_info = shop[knowledge_type]
		if(heretic_info)
			heretic_info[HKT_COST] = max(1, heretic_info[HKT_COST] - 1) // Reduce cost by 1, minimum of 1

//---- Moon Passive
// Heals 5 brain damage per level
// Prevents brain trauma
// Level 2 grants sleep immunity
// Level 3, Mind gate + Ringleader's rise will channel the moon amulet effects
/datum/status_effect/heretic_passive/moon
	name = "Do You Hear The Voices Too?"
	id = "moon_passive"
	passive_descriptions = list(
		"Can no longer develop brain traumas, passively regenerates brain health, (this bonus is halved in combat).",
		"Sleep immunity, increases the ratio at which your brain damage regenerates.",
		"Mind gate and Ringleader's rise will channel the moon amulet effects, further inreases brain regeneration."
	)
	/// Whether the moon amulet's effect channels through your spells
	var/channels_amulet = FALSE
	/// When were we last attacked?
	var/last_attack = 0
	/// How long the combat tag lasts for
	var/combat_lockout = 5 SECONDS
	/// Boolean if you are wearing the moon amulet
	var/amulet_equipped = FALSE

/datum/status_effect/heretic_passive/moon/on_apply()
	. = ..()
	var/obj/item/organ/internal/brain/our_brain = owner.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!our_brain)
		return
	ADD_TRAIT(our_brain, TRAIT_BRAIN_TRAUMA_IMMUNITY, TRAIT_STATUS_EFFECT(id))
	owner.AddElement(/datum/element/relay_attackers)
	RegisterSignal(owner, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_attacked))

/// Saves world.time when we are attacked by anything
/datum/status_effect/heretic_passive/moon/proc/on_attacked(mob/victim, atom/attacker)
	SIGNAL_HANDLER
	last_attack = world.time

/datum/status_effect/heretic_passive/moon/tick(seconds_between_ticks)
	. = ..()
	var/healing_amount = ((world.time > last_attack + combat_lockout) ? -2 * passive_level * seconds_between_ticks : -4 * passive_level * seconds_between_ticks)
	if(heretic_datum.ascended)
		healing_amount = -15 * seconds_between_ticks
	if(!amulet_equipped)
		healing_amount *= 0.5 // Half healing if you dont have the moon amulet
	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, healing_amount)

	var/obj/item/organ/internal/brain/our_brain = owner.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!our_brain)
		return
	for(var/datum/brain_trauma/trauma as anything in our_brain.traumas)
		if(istype(trauma, BRAIN_TRAUMA_MILD) || istype(trauma, BRAIN_TRAUMA_SEVERE))
			our_brain.cure_trauma_type(trauma.type, trauma.resilience)

/datum/status_effect/heretic_passive/moon/heretic_level_upgrade()
	. = ..()
	ADD_TRAIT(owner, TRAIT_SLEEPIMMUNE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/moon/heretic_level_final()
	. = ..()
	channels_amulet = TRUE

/datum/status_effect/heretic_passive/moon/on_remove()
	var/obj/item/organ/internal/brain/our_brain = owner.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!our_brain)
		return ..()
	REMOVE_TRAIT(our_brain, TRAIT_BRAIN_TRAUMA_IMMUNITY, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_SLEEPIMMUNE, TRAIT_STATUS_EFFECT(id))
	UnregisterSignal(owner, COMSIG_ATOM_WAS_ATTACKED)
	channels_amulet = FALSE
	return ..()

//---- Rust Passive
// Level 2 and 3 will increase our rust strength
// Level 1 provides healing and baton resist when standing on rust
// Level 2 will heal wounds when standing on rust
// Level 3 will restore lost limbs when standing on rust
/datum/status_effect/heretic_passive/rust
	name = "Leeching Walk"
	id = "rust_passive"
	passive_descriptions = list(
		"Standing on Rusted tiles heals and purge chems off your body.",
		"Standing on Rusted tiles closes up your wounds and heals your organs, you may now rust reinforced floors and walls, healing effect increased.",
		"Standing on Rusted tiles regenerates your limbs, you may now rust titanium and plastitanium walls, healing effect increased."
	)

/datum/status_effect/heretic_passive/rust/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_move))
	RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(on_life))

/datum/status_effect/heretic_passive/rust/on_remove()
	. = ..()
	UnregisterSignal(owner, list(COMSIG_MOVABLE_MOVED, COMSIG_LIVING_LIFE))

/datum/status_effect/heretic_passive/rust/heretic_level_upgrade()
	. = ..()
	if(heretic_datum.rust_strength < 2)
		heretic_datum.increase_rust_strength() // Bring us up to 2

/datum/status_effect/heretic_passive/rust/heretic_level_final()
	. = ..()
	if(heretic_datum.rust_strength < 3)
		heretic_datum.increase_rust_strength() // Bring us up to 3

/*
 * Signal proc for [COMSIG_MOVABLE_MOVED].
 *
 * Checks if we should have baton resistance on the new turf.
 */
/datum/status_effect/heretic_passive/rust/proc/on_move(mob/source, atom/old_loc, dir, forced, list/old_locs)
	SIGNAL_HANDLER

	if(source.is_touching_rust())
		ADD_TRAIT(source, TRAIT_BATON_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	else
		REMOVE_TRAIT(source, TRAIT_BATON_RESISTANCE, TRAIT_STATUS_EFFECT(id))

/**
 * Signal proc for [COMSIG_LIVING_LIFE].
 *
 * Gradually heals the heretic ([source]) on rust,
 * including baton knockdown and stamina damage.
 */
/datum/status_effect/heretic_passive/rust/proc/on_life(mob/living/source, seconds_per_tick)
	SIGNAL_HANDLER

	if(!source.is_touching_rust())
		return

	// Heals all damage + Stamina
	var/need_mob_update = FALSE
	var/delta_time = DELTA_WORLD_TIME(SSclient_mobs) * 0.5 // SSmobs.wait is 2 secs, so this should be halved.
	var/main_healing = 1 + 1 * passive_level * delta_time
	var/stam_healing = 5 + 5 * passive_level * delta_time
	need_mob_update += source.heal_overall_damage(main_healing, main_healing, updating_health = FALSE)
	need_mob_update += source.adjustToxLoss(-main_healing, updating_health = FALSE, forced = TRUE) // Slimes are people too
	need_mob_update += source.adjustOxyLoss(-main_healing, updating_health = FALSE)
	need_mob_update += source.adjustCloneLoss(-main_healing, updating_health = FALSE)
	source.stamina?.adjust(stam_healing/* , updating_stamina = FALSE */)
	if(need_mob_update)
		source.updatehealth()
		new /obj/effect/temp_visual/heal(get_turf(owner), COLOR_BROWN)
	// Reduces duration of stuns/etc
	var/stun_reduction = 0.5 * passive_level * delta_time
	source.AdjustAllImmobility(-stun_reduction)
	// Heals blood loss
	if(source.blood_volume < BLOOD_VOLUME_NORMAL)
		source.blood_volume += 2.5 * delta_time
	// Slowly regulates your body temp
	source.adjust_bodytemperature((source.get_body_temp_normal() - source.bodytemperature) / 5)
	for(var/datum/reagent/reagent as anything in source.reagents?.reagent_list)
		source.reagents.remove_reagent(reagent.type, delta_time)

	if(!iscarbon(source))
		return
	var/mob/living/carbon/carbon_owner = source
	if(passive_level < HERETIC_LEVEL_UPGRADE)
		return
	for(var/obj/item/bodypart/wounded_limb as anything in carbon_owner.get_bodyparts())
		for(var/datum/wound/to_cure as anything in wounded_limb.wounds)
			to_cure.remove_wound()
	for(var/obj/item/organ/internal as anything in carbon_owner.organs)
		internal.apply_organ_damage(round(-2 * delta_time))
	if(passive_level < HERETIC_LEVEL_FINAL)
		return
	if(length(carbon_owner.get_missing_limbs()))
		carbon_owner.regenerate_limbs()

//---- Void Passive
// Level 1 Cold and Low pressure resist
// Level 2 No breathe
// Level 3 No slip on water/ice
/datum/status_effect/heretic_passive/void
	name = "Aristocrat's Way"
	id = "void_passive"
	passive_descriptions = list(
		"Cold and low pressure immunity.",
		"You no longer need to breathe.",
		"Water, ice and slippery surfaces no slip you."
	)

/datum/status_effect/heretic_passive/void/on_apply()
	. = ..()
	owner.add_traits(list(TRAIT_RESISTCOLD, TRAIT_RESISTLOWPRESSURE), TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/void/heretic_level_upgrade()
	. = ..()
	ADD_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/void/heretic_level_final()
	. = ..()
	owner.add_traits(list(TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_ICE, TRAIT_NO_SLIP_SLIDE), TRAIT_STATUS_EFFECT(id))

/datum/status_effect/heretic_passive/void/on_remove()
	. = ..()
	owner.remove_traits(list(TRAIT_RESISTCOLD, TRAIT_RESISTLOWPRESSURE, TRAIT_NOBREATH, TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_ICE, TRAIT_NO_SLIP_SLIDE), TRAIT_STATUS_EFFECT(id))

#undef HERETIC_LEVEL_START
#undef HERETIC_LEVEL_UPGRADE
#undef HERETIC_LEVEL_FINAL
