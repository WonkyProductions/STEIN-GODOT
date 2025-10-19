extends Node

# Called when the node enters the scene tree for the first time.
func _ready():
	# Enable Y-sorting for all YSort nodes in the scene
	enable_y_sorting_recursive(get_tree().root)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

# Recursively enable Y-sorting for all nodes that support it
func enable_y_sorting_recursive(node: Node):
	# Check if this node is a CanvasItem (Node2D, Sprite, etc.)
	if node is CanvasItem:
		node.y_sort_enabled = true
	
	# Recursively process all children
	for child in node.get_children():
		enable_y_sorting_recursive(child)

# Helper function to manually sort a group of nodes by Y position
func sort_nodes_by_y(nodes: Array) -> Array:
	var sorted = nodes.duplicate()
	sorted.sort_custom(func(a, b): return a.global_position.y < b.global_position.y)
	return sorted

# Apply Y-sorting to a specific parent node
func apply_y_sort_to_parent(parent: Node):
	if parent is CanvasItem:
		parent.y_sort_enabled = true
	
	for child in parent.get_children():
		if child is CanvasItem:
			child.y_sort_enabled = true
