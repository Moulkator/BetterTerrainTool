extends Reference

# better_terrain_tool_record.gd — custom undo record for a Better Terrain Tool stroke.
#
# Stores the mask of ONE layer before and after a stroke/fill/clear and hands
# it back to the driver to restore. Layers are referenced by their persistent
# uid (not by list index) so reordering does not break undo.
#
# `rect` (Rect2, mask texels) is set for strokes: before / after are then the
# stroke's bounding box only, restored in place (a full mask per record was
# tens of MB on a large map). Fills / clears keep full masks and no rect.

var driver = null
var level_id: int = -1
var layer_uid: int = -1
var before: Image = null
var after: Image = null
var rect = null


func undo() -> void:
	if driver != null and is_instance_valid(driver) and before != null:
		_restore(before)


func redo() -> void:
	if driver != null and is_instance_valid(driver) and after != null:
		_restore(after)


func _restore(img: Image) -> void:
	if rect is Rect2 and driver.has_method("restore_mask_rect"):
		driver.restore_mask_rect(level_id, layer_uid, img, rect)
	else:
		driver.restore_mask(level_id, layer_uid, img)
