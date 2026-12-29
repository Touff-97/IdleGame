extends MeshInstance3D

@export var noise : FastNoiseLite
@export_range(0.0, 1.0, 0.05) var noise_influence : float = 0.2

@export var radius : float = 2.0


func _ready() -> void:
	randomize()
	manipulate_surface()


func _process(delta: float) -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(self, "rotation", Vector3(rotation.x, rotation.y + deg_to_rad(-0.01), rotation.z), delta)


func manipulate_surface() -> void:
	var mesh_data_tool := MeshDataTool.new()
	var array_mesh := ArrayMesh.new()
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.get_mesh_arrays())
	
	var err := mesh_data_tool.create_from_surface(array_mesh, 0)
	if err == OK:
		create_noise(randi())
		
		for index in range(mesh_data_tool.get_vertex_count()):
			var vertex := mesh_data_tool.get_vertex(index)
			var random := noise.get_noise_3dv(vertex)
			
			vertex += vertex * noise_influence * random
			
			var distance : float = vertex.length()
			var color : Color = Color.PURPLE
			
			if distance < radius * 0.8:
				color = Color.DARK_BLUE
			elif distance < radius * 1.0:
				color = Color.SANDY_BROWN
			elif distance < mesh.radius * 1.1:
				color = Color.FOREST_GREEN
			elif distance < mesh.radius * 1.15:
				color = Color.SLATE_GRAY
			else:
				color = Color.SNOW
			
			mesh_data_tool.set_vertex(index, vertex)
			mesh_data_tool.set_vertex_color(index, color)
		
		array_mesh.clear_surfaces()
		err = mesh_data_tool.commit_to_surface(array_mesh)
		
		if err == OK:
			mesh = array_mesh
			mesh.surface_set_material(0, create_material(Color.WHITE))


func create_noise(seed_id: int) -> void:
	noise = FastNoiseLite.new()
	noise.seed = seed_id
	noise.frequency = 0.1
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 5
	noise.fractal_lacunarity = 2.0
	noise.fractal_gain = 0.5
	noise.fractal_weighted_strength = 0.0


func create_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.vertex_color_use_as_albedo = true
	
	return material
