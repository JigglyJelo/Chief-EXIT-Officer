extends Resource
class_name EmailEventData


@export var email_name  : String = ""
@export var sender_name : String = ""
@export var email_content : String = ""
@export var money_cost    : int = 0
@export var reputation_cost : int = 0
@export var money_reward : int 
@export var reputation_reward : int = 0
@export var money_decline_reward : int = 0
@export var reputation_decline_reward : int = 0
@export var urgency_time : int = 60
@export var images : Array[Texture2D]
