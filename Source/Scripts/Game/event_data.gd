extends Resource
class_name EventData


@export var email_name  : String = ""
@export var description : String = ""
@export var sender_name : String = ""
@export var receiver_name : Array[String]
@export var email_content : String = ""
@export var cost        : int    = 0
@export var reputation_change : int = 0
@export var urgency_time : int = 60
@export var images : Array[Texture2D]
