/obj/item/clothing/under/dress
	female_sprite_flags = FEMALE_UNIFORM_TOP_ONLY
	can_adjust = FALSE
	body_parts_covered = CHEST|ARMS|GROIN
	supports_variations_flags = CLOTHING_DIGITIGRADE_VARIATION_NO_NEW_ICON
	bodyshapes_with_variations = NONE
	icon = 'icons/obj/clothing/under/dress.dmi'
	worn_icon = 'icons/mob/clothing/under/dress.dmi'

/obj/item/clothing/under/dress/striped
	name = "striped dress"
	desc = "Fashion in space."
	icon_state = "striped_dress"
	body_parts_covered = CHEST|GROIN|ARMS
	inhand_icon_state = null
	female_sprite_flags = FEMALE_UNIFORM_FULL

/obj/item/clothing/under/dress/sailor
	name = "sailor dress"
	desc = "Formal wear for a leading lady."
	icon_state = "sailor_dress"
	body_parts_covered = CHEST|GROIN|ARMS
	inhand_icon_state = null

/obj/item/clothing/under/dress/wedding_dress
	name = "wedding dress"
	desc = "A luxurious gown for once-in-a-lifetime occasions."
	icon_state = "wedding_dress"
	inhand_icon_state = null
	body_parts_covered = CHEST|GROIN|LEGS
	flags_inv = HIDESHOES

/obj/item/clothing/under/dress/redeveninggown
	name = "red evening gown"
	desc = "Fancy dress for space bar singers."
	icon_state = "red_evening_gown"
	inhand_icon_state = null
	body_parts_covered = CHEST|GROIN|LEGS
	flags_inv = HIDESHOES

/obj/item/clothing/under/dress/skirt
	name = "black skirt"
	desc = "A black skirt, very fancy!"
	icon_state = "blackskirt"
	inhand_icon_state = "blackskirt"
	body_parts_covered = CHEST|GROIN|ARMS

/obj/item/clothing/under/dress/skirt/plaid
	name = "plaid skirt"
	desc = "A preppy plaid skirt with a white blouse."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("plaidskirt", "/obj/item/clothing/under/dress/skirt/plaid")
	can_adjust = TRUE
	alt_covers_chest = TRUE
	custom_price = PAYCHECK_CREW
	greyscale_config = /datum/greyscale_config/plaidskirt
	greyscale_config_worn = /datum/greyscale_config/plaidskirt_worn
	greyscale_colors = "#CC2102"
	flags_1 = IS_PLAYER_COLORABLE_1
	body_parts_covered = CHEST|GROIN

/obj/item/clothing/under/dress/skirt/turtleskirt
	name = "turtleneck skirt"
	desc = "A casual turtleneck skirt."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("turtleskirt", "/obj/item/clothing/under/dress/skirt/turtleskirt")
	greyscale_config = /datum/greyscale_config/turtleskirt
	greyscale_config_worn = /datum/greyscale_config/turtleskirt_worn
	greyscale_colors = "#cc0000#5f5f5f"
	custom_price = PAYCHECK_CREW
	flags_1 = IS_PLAYER_COLORABLE_1

/obj/item/clothing/under/dress/tango
	name = "tango dress"
	desc = "Filled with Latin fire."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("tango", "/obj/item/clothing/under/dress/tango")
	custom_price = PAYCHECK_CREW
	greyscale_config = /datum/greyscale_config/tango
	greyscale_config_worn = /datum/greyscale_config/tango_worn
	greyscale_colors = "#ff0000#1c1c1c"
	flags_1 = IS_PLAYER_COLORABLE_1
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/sundress
	name = "sundress"
	desc = "Makes you want to frolic in a field of daisies."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("sundress", "/obj/item/clothing/under/dress/sundress")
	custom_price = PAYCHECK_CREW
	greyscale_config = /datum/greyscale_config/sundress
	greyscale_config_worn = /datum/greyscale_config/sundress_worn
	greyscale_colors = "#FFE60F#9194A5#1F243C"
	flags_1 = IS_PLAYER_COLORABLE_1
	body_parts_covered = CHEST|GROIN

//MONKESTATION ADDITIONS
/obj/item/clothing/under/dress/ballgown
	name = "ballgown"
	desc = "A luxurious ballgown best worn before midnight. A signature of the letters 'VA` is stitched on the hem."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("ballgown", "/obj/item/clothing/under/dress/ballgown")
	greyscale_config = /datum/greyscale_config/ballgown
	greyscale_config_worn = /datum/greyscale_config/ballgown_worn
	greyscale_colors = "#FFFFFF#CCECFF#FFFFFF"
	custom_price = PAYCHECK_COMMAND
	body_parts_covered = CHEST|GROIN|LEGS
	flags_1 = IS_PLAYER_COLORABLE_1
	flags_inv = HIDESHOES

/obj/item/clothing/under/dress/wlpinafore
	name = "wonderland pinafore"
	desc = "An adorable pinafore, just don't chase any white rabbits down any holes this time. It has the initials 'VA' embroidered on the skirt hem."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("wlpinafore", "/obj/item/clothing/under/dress/wlpinafore")
	greyscale_config = /datum/greyscale_config/wlpinafore
	greyscale_config_worn = /datum/greyscale_config/wlpinafore_worn
	greyscale_colors = "#5190c8#FFFFFF"

	custom_price = PAYCHECK_COMMAND
	flags_1 = IS_PLAYER_COLORABLE_1
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/ribbondress
	name = "ribboned gown"
	desc = "A classy and elegant gown with ribbon sleeves. It has the initials 'VA' stitched on the back hem."
	icon = 'icons/map_icons/clothing/under/dress.dmi'
	SETUP_MAP_ICONS("ribbondress", "/obj/item/clothing/under/dress/ribbondress")
	greyscale_config = /datum/greyscale_config/ribbondress
	greyscale_config_worn = /datum/greyscale_config/ribbondress_worn
	greyscale_colors = "#845FAA#D5A6F4"

	custom_price = PAYCHECK_COMMAND
	flags_1 = IS_PLAYER_COLORABLE_1
	flags_inv = HIDESHOES
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/sparkle
	name = "sparkly ribbon dress"
	desc = "A fancy dress that sparkles gently in the light, and it comes with removeable sleeves!"
	icon_state = "sparkledress"
	inhand_icon_state = "sparkledress"
	can_adjust = TRUE
	alt_covers_chest = TRUE

/obj/item/clothing/under/dress/white
	name = "gaudy white dress"
	desc = "A simple easy to wear dress for when you're in a rush but still want to look good."
	icon_state = "whitedress"
	inhand_icon_state = "whitedress"
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/angel
	name = "lace angel dress"
	desc = "I can be your angle or your debil."
	icon_state = "angeldress"
	body_parts_covered = CHEST|GROIN|ARMS
	inhand_icon_state = "angeldress"

/obj/item/clothing/under/dress/angel/alt
	name = "lace devil dress"
	desc = "I can be your angle or your debil."
	icon_state = "devildress"
	inhand_icon_state = "devildress"

/obj/item/clothing/under/dress/drunkard
	name = "Dress of the Drunkard"
	desc = "Wearing this makes you want to drink and mine at the same time."
	icon_state = "irisdress"
	can_adjust = TRUE
	inhand_icon_state = null

/obj/item/clothing/under/dress/musician
	name = "Dress of the Shy Musician"
	desc = "You feel more musical while wearing this."
	icon_state = "rainedress"
	can_adjust = TRUE
	inhand_icon_state = null

/obj/item/clothing/under/dress/flowery
	name = "perfumed light dress"
	desc = "A delicate dress that's vastly worth more than it's weight in fabric. On top of that it smells great!"
	icon_state = "flowerydress"
	inhand_icon_state = "flowerydress"
	can_adjust = FALSE
	flags_inv = HIDESHOES
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/starry
	name = "starry dress"
	desc = "A modest dress "
	icon_state = "stardress"
	inhand_icon_state = "stardress"
	can_adjust = FALSE
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/gown //Miss me with subtypes I dont wanna fuck with it
	name = "regal ball gown"
	desc = "A delicate dress that's vastly worth more than it's weight in fabric. On top of that it smells great!"
	icon_state = "rballgown"
	inhand_icon_state = null
	can_adjust = TRUE
	flags_inv = HIDESHOES
	body_parts_covered = CHEST|ARMS|GROIN|LEGS

/obj/item/clothing/under/dress/moonlit
	name = "moonlit gown"
	desc = "A luxurious gown for VERY special occasions, this gown glitters with silver sewn into the very fabric itself."
	icon_state = "stargown"
	inhand_icon_state = null
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/under/dress/hula
	name = "hula skirt"
	desc =  "A plastic coconut bra combined with a synthetic grass skirt, inspired by Hawaiian hula dancers. Somewhat less revealing than tradition."
	body_parts_covered = GROIN
	can_adjust = FALSE
	icon_state = "hulaskirt"
	inhand_icon_state = "hulaskirt"
	body_parts_covered = GROIN|LEGS


/obj/item/clothing/under/dress/wedding_dress/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/adjust_fishing_difficulty, 4) //You aren't going to fish with this are you?
