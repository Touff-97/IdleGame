extends GraphEdit

const TECH_NODE = preload("uid://jn6lxnp1g8le")
const LOAD_OR_CREATE_TECH_ITEMS = preload("uid://nk7yqw4axiqx")

var latest_node : GraphNode


func _on_connection_drag_ended() -> void:
	print("drag ended")


func _on_connection_from_empty(to_node: StringName, to_port: int, release_position: Vector2) -> void:
	print("dragged from %s [%s] into empty space @ %s" % [ to_node, to_port, release_position ])
	create_tech_node(to_node, to_port, release_position, false)


func _on_connection_to_empty(from_node: StringName, from_port: int, release_position: Vector2) -> void:
	print("dragged from %s [%s] into empty space @ %s" % [ from_node, from_port, release_position ])
	create_tech_node(from_node, from_port, release_position)


func _on_connection_request(_from_node: StringName, _from_port: int, _to_node: StringName, _to_port: int) -> void:
	pass # Replace with function body.


func create_tech_node(node: StringName, port: int, release_position: Vector2, is_to: bool = true) -> void:
	var origin_node = get_node(str(node))
	var tech_node := TECH_NODE.instantiate()
	tech_node.selected = false
	add_child(tech_node, true)
	
	if is_to:
		tech_node.position_offset = release_position - origin_node.position - Vector2(origin_node.size.x / 1.5, origin_node.size.y)
		connect_tech_nodes(node, port, StringName(tech_node.name), 0)
	else:
		tech_node.position_offset = release_position - origin_node.position - Vector2(origin_node.size.x * 1.5, origin_node.size.y)
		connect_tech_nodes(StringName(tech_node.name), 0, node, port)
	
	latest_node = tech_node
	
	create_or_load_dialog()


func connect_tech_nodes(node: StringName, port: int, other_node: StringName, other_port: int) -> void:
	var conns := get_connection_list()
	print(conns)
	
	var connection := {
		"from_node": node,
		"from_port": port,
		"to_node": other_node,
		"to_port": other_port,
		"keep_alive": true
	}
	conns.append(connection)
	print(conns)
	
	set_connections(conns)


func create_or_load_dialog() -> void:
	var pop := LOAD_OR_CREATE_TECH_ITEMS.instantiate()
	pop.item_selected.connect(_on_item_selected)
	add_child(pop, true)


func _on_item_selected(item: UpgradableItem) -> void:
	latest_node.tech_item = item
	latest_node.item_name.text = item.upgrade_name
