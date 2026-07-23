extends Control
class_name Email

@onready var subject_label         : Label = %SubjectLabel
@onready var sender_label        : Label = %SenderLabel
@onready var email_content_label : Label = %EmailContentLabel

@onready var yes_button : Button = %YesButton
@onready var no_button  : Button = %NoButton
@onready var event_slider : EventWindowSlider = %EventSider

var subject : String
var sender_name : String
var email_content : String
var deletion_time : int

func _ready() -> void:
    subject_label.text         = subject
    sender_label.text        = sender_name
    email_content_label.text = email_content
    event_slider.deletion_time = deletion_time
    yes_button.pressed.connect(on_yes_button_pressed)
    no_button.pressed.connect(on_no_button_pressed)

func on_yes_button_pressed():
    pass

func on_no_button_pressed():
    pass

