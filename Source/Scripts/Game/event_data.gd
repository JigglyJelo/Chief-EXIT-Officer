extends Resource
class_name EmailEventData


@export var subject  : String = ""
@export var sender : String = ""
@export var email_content : String = ""
@export var accept_stock_percentage: float = 0
@export var accept_money_gain: int = 0
@export var accept_reputation_gain: int = 0
@export var decline_stock_percentage: float = 0
@export var decline_money_gain: int = 0
@export var decline_reputation_gain : int = 0
@export var images : Array[Texture2D]