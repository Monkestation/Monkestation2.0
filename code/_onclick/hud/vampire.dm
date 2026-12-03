/// 1 tile up
#define UI_HUMANITY_DISPLAY "WEST:6,CENTER+1:-8"
/// 1 tile down
#define UI_BLOOD_DISPLAY "WEST:6,CENTER:0"
/// 2 tiles down
#define UI_VAMPRANK_DISPLAY "WEST:6,CENTER-1:-2"

///Maptext define for Vampire HUDs
#define FORMAT_VAMPIRE_HUD_TEXT(valuecolor, value) MAPTEXT("<div align='center' valign='middle' style='position:relative; top:0px; left:6px'><font color='[valuecolor]'>[round(value,1)]</font></div>")

/// Points a vassal or thrall back at their master.
/atom/movable/screen/arrow/vampire_master
	color = "#960000"

/// Same maths as the team monitor arrows: turn toward `target`, fade out as `origin` gets close, gray on another z.
/atom/movable/screen/arrow/vampire_master/proc/aim_at(turf/target, turf/origin)
	var/same_z = target.z == origin.z
	color = same_z ? initial(color) : "#808080"
	var/new_alpha = 240
	if(same_z)
		switch(get_dist(target, origin))
			if(0)
				new_alpha = 0
			if(1)
				new_alpha = 60
			if(2)
				new_alpha = 100
			if(3)
				new_alpha = 150
	var/matrix/rotation = matrix()
	rotation.Scale(1.5)
	rotation.Translate(0, -20)
	rotation.Turn(get_angle(target, origin))
	animate(src, alpha = new_alpha, transform = rotation, time = 0.2 SECONDS)

/atom/movable/screen/vampire
	icon = 'icons/mob/actions/actions_vampire.dmi'
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/vampire/blood_counter
	name = "Vitae"
	icon_state = "blood_display"
	screen_loc = UI_BLOOD_DISPLAY

/atom/movable/screen/vampire/blood_counter/Click()
	. = ..()
	var/list/msg = list()
	var/mob/living/owner_mob = hud.mymob
	var/datum/antagonist/vampire/owner_vamp = IS_VAMPIRE(owner_mob)

	if(!owner_vamp)
		return

	msg += span_cultlarge("This is your Vitae.")
	msg += span_cult("Your pool of vampiric blood. It fuels every power you use and keeps your body whole.")
	msg += span_cult("\n<b>Drink enough blood from living, sentient prey to earn your next Rank.</b>")
	msg += span_cult("Blood from other kindred, other vampires' vassals, and changelings sustains you, but does not count toward your Rank. Your own vassals' blood counts only a little at a time.")
	msg += span_cult("Your healing scales with your vitae, peaking at [BS_BLOOD_VOLUME_MAX_REGEN].")

	var/bloodlevel
	if(owner_vamp.current_vitae <= 200)
		bloodlevel = "starved"
	else if(owner_vamp.current_vitae <= 500)
		bloodlevel = "thirsty"
	else if(owner_vamp.current_vitae <= 700)
		bloodlevel = "peckish"
	else
		bloodlevel = "content"

	msg += span_cult("Your current maximum is: [owner_vamp.max_vitae].")
	msg += span_cult("This shift, you have drunk [owner_vamp.total_blood_drank] units of blood.")

	msg += span_cultlarge("\n<b>Right now, you are feeling <i>[bloodlevel].</i></b>")

	if(owner_vamp.vitae_goal_progress < owner_vamp.current_vitae_goal)
		msg += span_cultlarge("\n<b>Your progress to the next Rank is: <i>[owner_vamp.vitae_goal_progress]/[owner_vamp.current_vitae_goal].</i></b>")
	else
		msg += span_cultlarge("\n<b>You have drunk deeply and greedily. Sleep in a coffin to advance your Rank.</b>")

	to_chat(usr, boxed_message(msg.Join("\n")))

/atom/movable/screen/vampire/rank_counter
	name = "Vampire Rank"
	icon_state = "rank"
	screen_loc = UI_VAMPRANK_DISPLAY

/atom/movable/screen/vampire/rank_counter/Click()
	. = ..()
	var/list/msg = list()
	var/mob/living/owner_mob = hud.mymob
	var/datum/antagonist/vampire/owner_vamp = IS_VAMPIRE(owner_mob)

	if(!owner_vamp)
		return

	msg += span_cultlarge("This is your Vampire Rank.")
	msg += span_cult("Your standing among the Kindred and your mastery of the blood.")
	msg += span_cult("Drain another vampire dry to steal two-thirds of their Ranks.")
	msg += span_cult("<b>Among the Kindred, you are known as \a [owner_vamp.get_rank_string()].</b>")
	msg += span_cult("\n<b>Currently, your Rank affords you the following benefits:</b>")
	msg += span_cult("Base regeneration rate: +[owner_vamp.vampire_regen_rate]")
	msg += span_cult("Max vitae pool: +[owner_vamp.max_vitae - 600]")
	msg += span_cult("Unarmed damage: +[1 + (owner_vamp.vampire_level * owner_vamp.extra_damage_per_rank)]")

	var/list/disciplinestext
	for(var/datum/discipline/discipline in owner_vamp.owned_disciplines)
		disciplinestext += "\n[discipline.name] - Level: [discipline.level - 1]"

	if(disciplinestext)
		msg += span_cult("\n<b>Your disciplines and their levels are:</b>[disciplinestext]")

	to_chat(usr, boxed_message(msg.Join("\n")))

/atom/movable/screen/vampire/humanity_counter
	name = "Humanity"
	icon_state = "humanity"
	screen_loc = UI_HUMANITY_DISPLAY

/atom/movable/screen/vampire/humanity_counter/Click()
	. = ..()
	var/list/msg = list()
	var/mob/living/owner_mob = hud.mymob
	var/datum/antagonist/vampire/owner_vamp = IS_VAMPIRE(owner_mob)

	msg += span_cultlarge("This is your Humanity.")
	msg += span_cult("How closely you cling to mortal life, and how well you hold the Beast at bay.")
	msg += span_cult("Lose your grip on it and the curse shows. Below [VAMPIRE_LOW_HUMANITY] you lose Blush of Life and look deathly pale to anyone close enough to notice; hunters, chaplains, and royalty may treat you as fair game. At [VAMPIRE_HUMANITY_MONSTROUS] or less, you look deathly pale from across the room and burn on holy ground.")

	var/humanitylevel
	switch(owner_vamp.humanity)
		if(0)
			humanitylevel = "Monstrous"
		if(1)
			humanitylevel = "Horrific"
		if(2)
			humanitylevel = "Bestial"
		if(3)
			humanitylevel = "Cold"
		if(4)
			humanitylevel = "Unfeeling"
		if(5)
			humanitylevel = "Removed"
		if(6)
			humanitylevel = "Distant"
		if(7)
			humanitylevel = "Normal"
		if(8)
			humanitylevel = "Caring"
		if(9)
			humanitylevel = "Compassionate"
		if(10)
			humanitylevel = "Saintly"

	msg += span_cult("\n<b>Right now, others would describe you as <i>'[humanitylevel]'.</i></b>")
	if(owner_vamp.humanity >= VAMPIRE_LOW_HUMANITY)
		msg += span_cult("Your hold on mortal life lets you use Blush of Life.")

	msg += span_cult("\n<b>You may gain humanity by engaging in human activities, such as:</b>")
	msg += span_cult("Hugging different mortals: [length(owner_vamp.humanity_trackgain_hugged)] of [owner_vamp.humanity_hugging_goal].")
	msg += span_cult("Petting various animals: [length(owner_vamp.humanity_trackgain_petted)] of [owner_vamp.humanity_petting_goal].")
	msg += span_cult("Looking at art: [length(owner_vamp.humanity_trackgain_art)] of [owner_vamp.humanity_art_goal].")

	to_chat(usr, boxed_message(msg.Join("\n")))

/// Updates just the blood counter.
/datum/antagonist/vampire/proc/update_vitae_hud()
	if(!blood_display)
		return
	var/valuecolor
	switch(current_vitae)
		if(0 to 200)
			valuecolor = "#560808"
		if(200 to 300)
			valuecolor = "#a32a2a"
		if(300 to 500)
			valuecolor = "#d55c5c"
		if(500 to 700)
			valuecolor = "#ffc2c2"
		if(700 to INFINITY)
			valuecolor = "#ffffff"

	blood_display.maptext = FORMAT_VAMPIRE_HUD_TEXT(valuecolor, current_vitae)

/// Update Blood Counter + Rank Counter + Humanity Counter
/datum/antagonist/vampire/proc/update_hud()
	update_vitae_hud()

	if(vamprank_display)
		if(vampire_level_unspent > 0)
			vamprank_display.icon_state = "[initial(vamprank_display.icon_state)]_up"
		else
			vamprank_display.icon_state = initial(vamprank_display.icon_state)
		vamprank_display.maptext = FORMAT_VAMPIRE_HUD_TEXT("#ffd8d8", vampire_level)

	if(humanity_display)
		var/humanityvaluecolor
		switch(humanity)
			if(0 to 2)
				humanityvaluecolor = "#600000"
			if(3 to 4)
				humanityvaluecolor = "#a71c1c"
			if(4 to 5)
				humanityvaluecolor = "#db4646"
			if(6 to 8)
				humanityvaluecolor = "#e8adad"
			if(9 to 10)
				humanityvaluecolor = "#ffffff"

		humanity_display.maptext = FORMAT_VAMPIRE_HUD_TEXT(humanityvaluecolor, humanity)

/atom/movable/screen/vampire/vassal_vitae
	name = "Master's Blood"
	icon_state = "blood_display"
	screen_loc = UI_BLOOD_DISPLAY

/atom/movable/screen/vampire/vassal_vitae/Click()
	. = ..()
	var/mob/living/owner_mob = hud.mymob
	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(owner_mob)
	if(!vassaldatum)
		return

	var/list/msg = list()
	msg += span_cultlarge("This is your master's blood.")
	msg += span_cult("Every one of your powers spends it, except calling for help. It slowly drains away on its own.")
	msg += span_cult("Only [vassaldatum.master.owner.name] can refill it by sharing [vassaldatum.master.owner.current.p_their()] blood with you.")
	msg += span_cultlarge("\n<b>You have [round(vassaldatum.vitae)] of [VASSAL_VITAE_MAX] left.</b>")
	to_chat(owner_mob, boxed_message(msg.Join("\n")))

/datum/antagonist/vassal/proc/update_hud()
	vitae_display?.maptext = FORMAT_VAMPIRE_HUD_TEXT(vitae > VASSAL_VITAE_MAX / 3 ? "#ffffff" : "#a32a2a", vitae)

/// 1 tile up
#undef UI_HUMANITY_DISPLAY
/// 1 tile down
#undef UI_BLOOD_DISPLAY
/// 2 tiles down
#undef UI_VAMPRANK_DISPLAY

///Maptext define for Vampire HUDs
#undef FORMAT_VAMPIRE_HUD_TEXT
