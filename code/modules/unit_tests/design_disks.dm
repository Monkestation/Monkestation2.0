/// Checks the printable design disks and the R&D console actions that write designs to them.
/datum/unit_test/design_disks
	/// Original build_type of every design this test touches, so the changes it makes to the shared design datums can be undone.
	var/list/original_build_types = list()

/datum/unit_test/design_disks/Run()
	// The disks can be built, and science can build them from the start.
	var/datum/techweb_node/base_node = SSresearch.techweb_node_by_id("base")
	for(var/design_id in list("design_disk", "design_disk_adv"))
		var/datum/design/disk_design = SSresearch.techweb_design_by_id(design_id)
		TEST_ASSERT(disk_design.id == design_id, "Design [design_id] doesn't exist.")
		TEST_ASSERT(disk_design.departmental_flags & DEPARTMENT_BITFLAG_SCIENCE, "Design [design_id] isn't a science design.")
		TEST_ASSERT(disk_design.build_type & PROTOLATHE, "Design [design_id] can't be printed at a protolathe.")
		TEST_ASSERT(design_id in base_node.design_ids, "Design [design_id] isn't in the base research node.")
	var/datum/design/basic_disk_design = SSresearch.techweb_design_by_id("design_disk")
	TEST_ASSERT(basic_disk_design.build_type & AUTOLATHE, "The basic design disk can't be printed at an autolathe.")
	TEST_ASSERT(basic_disk_design.build_path == /obj/item/disk/design_disk, "The basic design disk design builds [basic_disk_design.build_path].")
	var/datum/design/advanced_disk_design = SSresearch.techweb_design_by_id("design_disk_adv")
	TEST_ASSERT(advanced_disk_design.build_path == /obj/item/disk/design_disk/adv, "The advanced design disk design builds [advanced_disk_design.build_path].")

	// Science can print the unloaded technological shotshell, and the scatter laser shell is printable.
	var/datum/design/techshell_design = SSresearch.techweb_design_by_id("techshell")
	TEST_ASSERT(techshell_design.departmental_flags & DEPARTMENT_BITFLAG_SCIENCE, "Science can't print the unloaded technological shotshell.")
	TEST_ASSERT(techshell_design.departmental_flags & DEPARTMENT_BITFLAG_SECURITY, "Security can no longer print the unloaded technological shotshell.")
	TEST_ASSERT(/obj/item/ammo_casing/shotgun/scatterlaser::can_be_printed, "The scatter laser shell isn't printable.")

	var/obj/item/disk/design_disk/basic_disk = allocate(/obj/item/disk/design_disk)
	var/obj/item/disk/design_disk/adv/advanced_disk = allocate(/obj/item/disk/design_disk/adv)
	TEST_ASSERT_EQUAL(basic_disk.get_slot_count(), 1, "The basic design disk doesn't have exactly one slot.")
	TEST_ASSERT_EQUAL(advanced_disk.get_slot_count(), 5, "The advanced design disk doesn't have exactly five slots.")

	// Pick designs the console is allowed to write: lathe designs that aren't already autolathe designs and don't use reagents.
	var/list/datum/design/test_designs = list()
	for(var/design_id in SSresearch.techweb_designs)
		var/datum/design/candidate = SSresearch.techweb_designs[design_id]
		if(!(candidate.build_type & PROTOLATHE) || (candidate.build_type & AUTOLATHE))
			continue
		if(!candidate.autolathe_exportable || length(candidate.reagents_list))
			continue
		test_designs += candidate
		if(length(test_designs) >= 7)
			break
	TEST_ASSERT(length(test_designs) >= 7, "Couldn't find 7 protolathe-only designs to test with.")
	for(var/datum/design/test_design as anything in test_designs)
		original_build_types[test_design] = test_design.build_type

	// A console on its own techweb that has researched the test designs, so the shared science techweb isn't touched.
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/datum/techweb/web = new
	if(console.stored_research)
		console.stored_research.consoles_accessing -= console
	console.stored_research = web
	web.consoles_accessing += console
	console.locked = FALSE
	// Only the first six are researched, the seventh is left for the upload test.
	for(var/i in 1 to 6)
		web.add_design(test_designs[i])
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/datum/tgui/ui = new(user, console, "Techweb")

	console.d_disk = basic_disk
	console.ui_act("writeDesign", list("slot" = "1", "selectedDesign" = test_designs[1].id), ui)
	TEST_ASSERT_EQUAL(length(basic_disk.blueprints), 1, "Writing to slot 1 of the basic disk didn't store a design.")
	TEST_ASSERT_EQUAL(basic_disk.blueprints[1], test_designs[1], "Slot 1 of the basic disk holds the wrong design.")
	TEST_ASSERT(test_designs[1].build_type & AUTOLATHE, "Writing a design to a disk didn't make it autolathe-importable.")

	console.ui_act("writeDesign", list("slot" = "2", "selectedDesign" = test_designs[2].id), ui)
	TEST_ASSERT_EQUAL(length(basic_disk.blueprints), 1, "The basic disk accepted a design in a second slot.")
	TEST_ASSERT(!(test_designs[2].build_type & AUTOLATHE), "A rejected write still changed the design's build type.")

	console.ui_act("writeDesign", list("slot" = "1", "selectedDesign" = test_designs[2].id), ui)
	TEST_ASSERT_EQUAL(length(basic_disk.blueprints), 1, "Overwriting slot 1 changed how many designs the disk holds.")
	TEST_ASSERT_EQUAL(basic_disk.blueprints[1], test_designs[2], "Overwriting slot 1 didn't replace the design.")

	console.ui_act("writeDesign", list("slot" = "0", "selectedDesign" = test_designs[3].id), ui)
	console.ui_act("writeDesign", list("slot" = "-1", "selectedDesign" = test_designs[3].id), ui)
	TEST_ASSERT_EQUAL(length(basic_disk.blueprints), 1, "A slot below 1 was accepted.")

	// Surgeries can't be lathe printed, so they can't be put on a disk even though the techweb has them.
	var/datum/design/surgery_design = SSresearch.techweb_design_by_id("surgery_lobotomy")
	TEST_ASSERT(surgery_design, "The lobotomy surgery design doesn't exist.")
	web.add_design(surgery_design)
	console.ui_act("writeDesign", list("slot" = "1", "selectedDesign" = surgery_design.id), ui)
	TEST_ASSERT_EQUAL(basic_disk.blueprints[1], test_designs[2], "A surgery design overwrote a printable design on a disk.")
	var/list/surgery_data = console.ui_data(user)
	TEST_ASSERT(!(surgery_design.id in surgery_data["d_disk"]["writable_designs"]), "The UI offers surgery designs for design disks.")
	TEST_ASSERT(test_designs[1].id in surgery_data["d_disk"]["writable_designs"], "The UI doesn't offer a printable design for design disks.")

	var/list/data = console.ui_data(user)
	TEST_ASSERT_EQUAL(data["d_disk"]["max_blueprints"], 1, "The UI isn't told the basic disk has one slot.")
	TEST_ASSERT_EQUAL(length(data["d_disk"]["blueprints"]), 1, "The UI isn't sent exactly one slot for the basic disk.")

	console.ui_act("clearDesignSlot", list("slot" = "1"), ui)
	TEST_ASSERT_EQUAL(length(basic_disk.blueprints), 0, "Clearing the only slot left a design on the disk.")
	data = console.ui_data(user)
	TEST_ASSERT_EQUAL(length(data["d_disk"]["blueprints"]), 1, "An empty basic disk isn't sent as one empty slot.")
	TEST_ASSERT_EQUAL(data["d_disk"]["blueprints"][1], null, "The empty slot isn't empty in the UI data.")

	console.d_disk = advanced_disk
	for(var/slot in 1 to 5)
		console.ui_act("writeDesign", list("slot" = "[slot]", "selectedDesign" = test_designs[slot].id), ui)
	TEST_ASSERT_EQUAL(length(advanced_disk.blueprints), 5, "The advanced disk didn't take five designs.")
	for(var/slot in 1 to 5)
		TEST_ASSERT_EQUAL(advanced_disk.blueprints[slot], test_designs[slot], "Slot [slot] of the advanced disk holds the wrong design.")
	console.ui_act("writeDesign", list("slot" = "6", "selectedDesign" = test_designs[6].id), ui)
	TEST_ASSERT_EQUAL(length(advanced_disk.blueprints), 5, "The advanced disk accepted a sixth design.")

	// Clearing a middle slot closes the gap.
	console.ui_act("clearDesignSlot", list("slot" = "2"), ui)
	TEST_ASSERT_EQUAL(length(advanced_disk.blueprints), 4, "Clearing a slot didn't remove its design.")
	TEST_ASSERT_EQUAL(advanced_disk.blueprints[2], test_designs[3], "Clearing slot 2 didn't shift the later designs up.")
	data = console.ui_data(user)
	TEST_ASSERT_EQUAL(length(data["d_disk"]["blueprints"]), 5, "The advanced disk isn't sent as five slots.")
	TEST_ASSERT_EQUAL(data["d_disk"]["blueprints"][5], null, "The freed slot isn't empty in the UI data.")

	// Uploading a slot teaches the console's techweb the design.
	var/datum/design/to_upload = test_designs[7]
	TEST_ASSERT(!web.researched_designs[to_upload.id], "The test design was already researched before uploading.")
	advanced_disk.blueprints += to_upload
	console.ui_act("uploadDesignSlot", list("slot" = "5"), ui)
	TEST_ASSERT(web.researched_designs[to_upload.id], "Uploading a slot didn't research its design.")

	console.ui_act("eraseDisk", list("type" = "design"), ui)
	TEST_ASSERT_EQUAL(length(advanced_disk.blueprints), 0, "Erasing the disk left designs on it.")

	// Undo the changes this test made to the shared design datums.
	for(var/datum/design/test_design as anything in test_designs)
		test_design.build_type = original_build_types[test_design]
		test_design.category -= RND_CATEGORY_IMPORTED
	// The console would try to eject the disk while it's being deleted otherwise.
	console.d_disk = null
	console.stored_research = null
	web.consoles_accessing -= console
	qdel(web)
