extends Panel
class_name ComputerWindow

var start : Vector2
var initialPosition : Vector2
var isMoving : bool
var isResizing : bool
var resizeX : bool
var resizeY : bool
var initialSize : Vector2

var resizingLeft : bool
var resizingTop : bool

var is_minimized : bool = false
var pre_minimized_size : Vector2

# Grab the nodes from the editor
@onready var title_bar = $VBoxContainer/TitleBar
@onready var content_area = $VBoxContainer/ContentArea
@onready var min_btn = $VBoxContainer/TitleBar/MinimizeButton
@onready var close_btn = $VBoxContainer/TitleBar/CloseButton

@export var ResizeThreshold := 5
var GrabThreshold := 32 # Will be set automatically

func _ready():
    # Automatically set the drag area to match whatever height you made the TitleBar
    if title_bar:
        GrabThreshold = title_bar.custom_minimum_size.y
        
    custom_minimum_size = Vector2(100, GrabThreshold)
    
    # Connect the buttons you made in the editor
    if min_btn:
        min_btn.pressed.connect(_on_minimize_pressed)
    if close_btn:
        close_btn.pressed.connect(_on_close_pressed)

func _on_close_pressed():
    queue_free()

func _on_minimize_pressed():
    if is_minimized:
        set_size(pre_minimized_size)
        is_minimized = false
        if content_area: 
            content_area.show()
    else:
        pre_minimized_size = get_size()
        set_size(Vector2(get_size().x, GrabThreshold))
        is_minimized = true
        if content_area: 
            content_area.hide()

func _gui_input(event):
    if event is InputEventMouseMotion:
        if isMoving or isResizing:
            return
            
        var localMousePos = event.position
        var rect_size = get_size()
        
        # Don't show move cursor if hovering over the buttons
        if localMousePos.x > rect_size.x - 50 and localMousePos.y < GrabThreshold:
            mouse_default_cursor_shape = Control.CURSOR_ARROW
            return
            
        var on_left = localMousePos.x < ResizeThreshold
        var on_right = abs(localMousePos.x - rect_size.x) < ResizeThreshold
        var on_top = localMousePos.y < ResizeThreshold
        var on_bottom = abs(localMousePos.y - rect_size.y) < ResizeThreshold
        
        if (on_left and on_top) or (on_right and on_bottom and not is_minimized):
            mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
        elif (on_right and on_top) or (on_left and on_bottom and not is_minimized):
            mouse_default_cursor_shape = Control.CURSOR_BDIAGSIZE
        elif on_left or on_right:
            mouse_default_cursor_shape = Control.CURSOR_HSIZE
        elif on_top or (on_bottom and not is_minimized):
            mouse_default_cursor_shape = Control.CURSOR_VSIZE
        elif localMousePos.y < GrabThreshold:
            mouse_default_cursor_shape = Control.CURSOR_MOVE
        else:
            mouse_default_cursor_shape = Control.CURSOR_ARROW

func _input(event):
    if Input.is_action_just_pressed("LeftMouseDown"):
        if get_global_rect().has_point(event.position):
            var localMousePos = event.position - get_global_position()
            
            # Ignore dragging if clicking the buttons
            if localMousePos.x > get_size().x - 50 and localMousePos.y < GrabThreshold:
                return 
            
            get_viewport().set_input_as_handled()
            move_to_front()
            
            var rect = get_global_rect()
            
            var on_left = localMousePos.x < ResizeThreshold
            var on_right = abs(localMousePos.x - rect.size.x) < ResizeThreshold
            var on_top = localMousePos.y < ResizeThreshold and not is_minimized
            var on_bottom = abs(localMousePos.y - rect.size.y) < ResizeThreshold and not is_minimized
            
            if on_left or on_right or on_top or on_bottom:
                if on_right:
                    start.x = event.position.x
                    initialSize.x = get_size().x
                    resizeX = true
                    isResizing = true
                if on_bottom:
                    start.y = event.position.y
                    initialSize.y = get_size().y
                    resizeY = true
                    isResizing = true
                if on_left:
                    start.x = event.position.x
                    initialPosition.x = get_global_position().x
                    initialSize.x = get_size().x
                    resizeX = true
                    isResizing = true
                    resizingLeft = true
                if on_top:
                    start.y = event.position.y
                    initialPosition.y = get_global_position().y
                    initialSize.y = get_size().y
                    resizeY = true
                    isResizing = true
                    resizingTop = true
            
            elif localMousePos.y < GrabThreshold:
                start = event.position
                initialPosition = get_global_position()
                isMoving = true
        
    if Input.is_action_pressed("LeftMouseDown"):
        if isMoving:
            set_position(initialPosition + (event.position - start))
        
        if isResizing:
            var newWidth = get_size().x
            var newHeight = get_size().y
            
            # Ask Godot how small the layout will physically allow the window to be
            var min_size = get_combined_minimum_size()
            min_size.x = max(min_size.x, 100)
            min_size.y = max(min_size.y, GrabThreshold)
            
            if resizeX:
                if resizingLeft:
                    newWidth = initialSize.x + (start.x - event.position.x)
                    if newWidth < min_size.x:
                        newWidth = min_size.x # Clamp size
                    # Only move position by the amount the size ACTUALLY changed
                    set_position(Vector2(initialPosition.x - (newWidth - initialSize.x), get_position().y))
                else:
                    newWidth = initialSize.x - (start.x - event.position.x)
                    if newWidth < min_size.x:
                        newWidth = min_size.x
                    
            if resizeY:
                if resizingTop:
                    newHeight = initialSize.y + (start.y - event.position.y)
                    if newHeight < min_size.y:
                        newHeight = min_size.y # Clamp size
                    # Only move position by the amount the size ACTUALLY changed
                    set_position(Vector2(get_position().x, initialPosition.y - (newHeight - initialSize.y)))
                else:
                    newHeight = initialSize.y - (start.y - event.position.y)
                    if newHeight < min_size.y:
                        newHeight = min_size.y
                        
            set_size(Vector2(newWidth, newHeight))
            
    if Input.is_action_just_released("LeftMouseDown"):
        isMoving = false
        isResizing = false
        resizeX = false
        resizeY = false
        resizingLeft = false
        resizingTop = false