extends GameMode
class_name RNAMaker

const BACKBONE_Y := 450.0; # height at which the backbone stays
const BACKBONE_SECTION_SIZE := Vector2(200.0, 150.0); # size of sections on-screen
const DNA_NUCLEOTIDE_DISTANCE := 100.0; # pixels from the backbone to the nucleotides
const NUCLEOTIDE_SCALE := 0.80; # scaled down factor of the nucelotide sprites

@onready var backbone_texture: Texture2D = preload("res://assets/images/dna_backbone.png");
@onready var num_backbone_parts := ceili(get_viewport_rect().size.x / BACKBONE_SECTION_SIZE.x) + 1;
@onready var backbone: Node2D = $"Backbone";
@onready var backbone_parts: Array[Node]:
	get: return backbone.get_children();

const nucleotide_initials := ["A", "G", "T", "C", "U"];
const nucleotide_names := ["adenine", "guanine", "thymine", "cytosine", "uracil"];
@onready var nucleotide_textures: Array[Texture2D] = [
	preload("res://assets/images/adenine.png"), preload("res://assets/images/guanine.png"),
	preload("res://assets/images/thymine.png"), preload("res://assets/images/cytosine.png"),
	preload("res://assets/images/uracil.png")
];
@onready var dna_nucleotides: Node2D = $"DNA Nucleotides";
@onready var rna_nucleotides: Node2D = $"RNA Nucleotides";


@export var scroll_speed := 50.0; # pixels per second


func _ready() -> void:
	backbone.position = Vector2(0, BACKBONE_Y);
	dna_nucleotides.position = Vector2(0, BACKBONE_Y - DNA_NUCLEOTIDE_DISTANCE);
	rna_nucleotides.position = dna_nucleotides.position;
	
	# set each part's position (Y can be 0 because of relative positioning)
	for i in num_backbone_parts:
		var part := Sprite2D.new();
		part.texture = backbone_texture;
		part.scale = BACKBONE_SECTION_SIZE / part.texture.get_size();
		part.centered = false;
		part.position = Vector2(i * BACKBONE_SECTION_SIZE.x, 0);
		backbone.add_child(part);
	
	# test code ======================================
	spawn_dna_at("A", 2);
	spawn_dna_at("C", 5);


func _process(delta: float) -> void:
	for part: Node2D in backbone_parts:
		part.position += Vector2(-scroll_speed * delta, 0);
		
		if part.position.x + BACKBONE_SECTION_SIZE.x < 0:
			part.position.x = (num_backbone_parts-1) * BACKBONE_SECTION_SIZE.x;
	
	for nucleotide: Node2D in dna_nucleotides.get_children():
		nucleotide.position += Vector2(-scroll_speed * delta, 0);



func spawn_nucleotide(which: String, pos: Vector2):
	var index: int;
	if nucleotide_initials.has(which): index = nucleotide_initials.find(which);
	elif nucleotide_names.has(which): index = nucleotide_names.find(which);
	else: return;
	
	var nucleo_node := Sprite2D.new();
	nucleo_node.texture = nucleotide_textures[index];
	nucleo_node.scale = NUCLEOTIDE_SCALE * Vector2.ONE;
	nucleo_node.centered = true;
	nucleo_node.position = pos;
	dna_nucleotides.add_child(nucleo_node);

# spawn a DNA nucleotide on a certain backbone part
func spawn_dna_at(which: String, back_part: int):
	var section: Node2D = backbone_parts[back_part];
	var pos := Vector2(section.position.x + BACKBONE_SECTION_SIZE.x / 2 + 50.0, 0);
	
	spawn_nucleotide(which, pos);
