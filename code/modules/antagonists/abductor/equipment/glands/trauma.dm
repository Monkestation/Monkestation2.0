/obj/item/organ/internal/heart/gland/trauma
	abductor_hint = "white matter randomiser. The abductee occasionally gains a random brain trauma, up to five times. The traumas can range from basic to deep-rooted."
	cooldown_low = 80 SECONDS
	cooldown_high = 2 MINUTES
	uses = 5
	icon_state = "emp"
	mind_control_uses = 3
	mind_control_duration = 3 MINUTES

/obj/item/organ/internal/heart/gland/trauma/on_mob_insert(mob/living/carbon/organ_owner, special)
	. = ..()
	ADD_TRAIT(organ_owner, TRAIT_SPECIAL_TRAUMA_BOOST, ABDUCTOR_GLAND_TRAIT)

/obj/item/organ/internal/heart/gland/trauma/on_mob_remove(mob/living/carbon/organ_owner, special)
	. = ..()
	REMOVE_TRAIT(organ_owner, TRAIT_SPECIAL_TRAUMA_BOOST, ABDUCTOR_GLAND_TRAIT)

/obj/item/organ/internal/heart/gland/trauma/activate()
	owner.balloon_alert(owner, "you feel a sudden headache")
	// anesthetic will prevent deep-rooted traumas, allowing for a safe(r) lobotomy before removal
	var/resilience = (owner.stat == CONSCIOUS && prob(15)) ? TRAUMA_RESILIENCE_LOBOTOMY : (prob(40) ? TRAUMA_RESILIENCE_SURGERY : TRAUMA_RESILIENCE_BASIC)
	if(prob(33))
		owner.gain_trauma_type(BRAIN_TRAUMA_SPECIAL, resilience)
		return

	if(prob(20))
		owner.gain_trauma_type(BRAIN_TRAUMA_SEVERE, resilience)
	else
		owner.gain_trauma_type(BRAIN_TRAUMA_MILD, resilience)
