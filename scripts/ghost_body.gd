extends Node3D


func _ready() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mesh_node.mesh == null:
			continue
		for i in mesh_node.mesh.get_surface_count():
			var source := mesh_node.get_active_material(i)
			var material: StandardMaterial3D
			if source is StandardMaterial3D:
				material = source.duplicate()
			else:
				material = StandardMaterial3D.new()
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.albedo_color = Color(0.45, 0.82, 1.0, 0.32)
			material.emission_enabled = true
			material.emission = Color(0.3, 0.7, 1.0)
			material.emission_energy_multiplier = 0.35
			mesh_node.set_surface_override_material(i, material)
