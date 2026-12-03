/datum/quirk/prosthetic_organ
	name = "Prosthetic Organ"
	desc = "An accident caused you to lose one of your organs. Because of this, you now have a surplus prosthetic! WARNING: This quirk might be extra dangerous on certain species."
	icon = FA_ICON_GEARS
	value = -3
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_OOZELING_SKIP
	medical_record_text = "During physical examination, patient was found to have a low-budget prosthetic organ. \
		<b>Removal of these organs is known to be dangerous to the patient as well as the practitioner.</b>"
	hardcore_value = 3
	mail_goodies = list(/obj/item/storage/organbox)
	species_blacklist = list(SPECIES_IPC, SPECIES_OOZELING, SPECIES_SATYR)
	/// The slot to replace, in string form
	var/slot_string = "organ"
	/// The original organ from before the prosthetic was applied
	var/obj/item/organ/old_organ

/datum/quirk/prosthetic_organ/add_unique(client/client_source)
	var/mob/living/carbon/human/human_holder = quirk_holder
	var/static/list/organ_slots = list(
		ORGAN_SLOT_HEART,
		ORGAN_SLOT_LUNGS,
		ORGAN_SLOT_LIVER,
		ORGAN_SLOT_STOMACH,
		ORGAN_SLOT_SPLEEN,
	)

	var/list/possible_organ_slots = organ_slots.Copy()
	for(var/slot in possible_organ_slots)
		if(!human_holder.get_organ_slot(slot))
			possible_organ_slots -= slot

	if(HAS_TRAIT(human_holder, TRAIT_NOBLOOD))
		possible_organ_slots -= ORGAN_SLOT_HEART
	if(HAS_TRAIT(human_holder, TRAIT_NOBREATH) || human_holder.dna.species.breathid != "o2")
		possible_organ_slots -= ORGAN_SLOT_LUNGS
	if(HAS_TRAIT(human_holder, TRAIT_LIVERLESS_METABOLISM))
		possible_organ_slots -= ORGAN_SLOT_LIVER
	if(HAS_TRAIT(human_holder, TRAIT_NOHUNGER))
		possible_organ_slots -= ORGAN_SLOT_STOMACH
	if(HAS_TRAIT(human_holder, TRAIT_SPLEENLESS_METABOLISM))
		possible_organ_slots -= ORGAN_SLOT_SPLEEN

	if(!length(possible_organ_slots)) // you get NOTHING I guess
		CRASH("Prosthetic organ applied to a mob who had no available organ slots, consider blacklisting their species ([human_holder.dna.species.type]) from this quirk")

	var/organ_slot = pick(possible_organ_slots)
	var/obj/item/organ/prosthetic
	switch(organ_slot)
		if(ORGAN_SLOT_HEART)
			prosthetic = new /obj/item/organ/internal/heart/cybernetic/surplus
			slot_string = "heart"
		if(ORGAN_SLOT_LUNGS)
			prosthetic = new /obj/item/organ/internal/lungs/cybernetic/surplus
			slot_string = "lungs"
		if(ORGAN_SLOT_LIVER)
			prosthetic = new /obj/item/organ/internal/liver/cybernetic/surplus
			slot_string = "liver"
		if(ORGAN_SLOT_STOMACH)
			prosthetic = new /obj/item/organ/internal/stomach/cybernetic/surplus
			slot_string = "stomach"
		if(ORGAN_SLOT_SPLEEN)
			prosthetic = new /obj/item/organ/internal/spleen/cybernetic/surplus
			slot_string = "spleen"
	medical_record_text = "During physical examination, patient was found to have a low-budget prosthetic [slot_string]. \
		Removal of these organs is known to be dangerous to the patient as well as the practitioner."
	old_organ = human_holder.get_organ_slot(organ_slot)
	if(prosthetic.Insert(human_holder, special = TRUE))
		old_organ.moveToNullspace()
		STOP_PROCESSING(SSobj, old_organ)

/datum/quirk/prosthetic_organ/post_add()
	to_chat(quirk_holder, span_bolddanger("Your [slot_string] has been replaced with a surplus organ. It is weak and highly unstable. \
	Additionally, any EMP will make it stop working entirely."))

/datum/quirk/prosthetic_organ/remove()
	if(old_organ)
		old_organ.Insert(quirk_holder, special = TRUE)
	old_organ = null
