messages = [];
current_message = -1;
pages = [];
current_page = 0;
current_char = 0;
draw_message = "";
choice_index = 0;

char_speed = 0.5;

// event name of input system
actions = {
    input: "confirm",
    cancel: "cancel",
    up: "up",
    down: "down",
}

sprites = {
    outer: -1,
    name_box: -1,
    message_box: -1,
}

box_y_ratio = 0.7;

__reset = function() {
    current_page = 0;
    current_char = 0;
    choice_index = 0;
    draw_message = "";
    pages = [];
}

start_message = function(_index) {
    current_message = _index;
    __reset();
}