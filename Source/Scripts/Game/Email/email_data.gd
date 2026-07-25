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

@export var costs_per_second : int
@export var next_email_on_accept: EmailEventData = null
@export var next_email_on_decline: EmailEventData = null
@export var repeatable: bool = false
@export var appears_at_reply_count: int = 0
@export var disapears_at_reply_count: int = INT32_MAX
@export var accept_message: String = ""
@export var decline_message: String = ""

func get_next_email(accepted: bool) -> EmailEventData:
	return next_email_on_accept if accepted else next_email_on_decline