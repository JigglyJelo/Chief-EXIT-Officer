extends Control

@onready var balance_label: Label = $CurrentBalanceLabel

func _ready() -> void:
    balance_label.text = format_with_commas(Game.money)

func _process(_delta: float) -> void:
    var formatted_money := "$" + format_with_commas(Game.money)
    
    if balance_label.text != formatted_money:
        balance_label.text = formatted_money

func format_with_commas(number: int) -> String:
    var s := str(number)
    var min_index := 2 if number < 0 else 1
    var i := s.length() - 3
    
    while i >= min_index:
        s = s.insert(i, ",")
        i -= 3
        
    return s