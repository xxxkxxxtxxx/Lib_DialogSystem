if (!is_array(messages) || array_length(messages) == 0) return;
    
if (current_message < 0 || current_message >= array_length(messages)) {
    instance_destroy();
    return;
}

var _data = messages[current_message];
if (!variable_struct_exists(_data, "msg")) return;
    
var _full = _data.msg;

// Draw GUI で分割されるのを待つ
if (!is_array(pages) || array_length(pages) == 0) {
    return;
}

if (current_page < 0) current_page = 0;
    
if (current_page >= array_length(pages)) current_page = array_length(pages) - 1;
    
var _page_text = pages[current_page];
var _page_len = string_length(_page_text);
var _last_page = (current_page >= array_length(pages) - 1);

var _has_choices = variable_struct_exists(_data, "choices")
    && is_array(_data.choices)
    && array_length(_data.choices) > 0;

var _confirm = input_check_pressed(actions.input);
var _confirm_hold = input_check(actions.input);

// 1. タイピング中
if (current_char < _page_len) {
    if (_confirm) {
        current_char = _page_len;
    }
    else {
        current_char += char_speed * (1 + real(_confirm_hold));
        if (current_char > _page_len) current_char = _page_len;
    }
    
    draw_message = string_copy(_page_text, 1, floor(current_char));
    return;
}

// このページは出し切り
draw_message = _page_text;
current_char = _page_len;

// 2. 最終ページ + 選択肢
if (_last_page && _has_choices) {
    var _choices = _data.choices;
    var _max = array_length(_choices) - 1;
    
    if (input_check_pressed(actions.up)) {
        choice_index -= 1;
        if (choice_index < 0) choice_index = _max;
    }
    if (input_check_pressed(actions.down)) {
        choice_index += 1;
        if (choice_index > _max) choice_index = 0;
    }
    
    if (_confirm) {
        var _choice = _choices[choice_index];
        if (
            is_struct(_choice)
            && variable_struct_exists(_choice, "on_select")
            && is_callable(_choice.on_select)
        ) {
            _choice.on_select();
        }
        
        // 続きの会話がある
        if (is_struct(_choice)
            && variable_struct_exists(_choice, "next")
            && is_array(_choice.next)
            && array_length(_choice.next) > 0) {
            
            messages = _choice.next;
            start_message(0);
            return;
        }
        
        // 続きがなければ閉じる
        instance_destroy();
    }
    return;
}

// 3. 次ページ / 次メッセージ / 終了
if (!_confirm) return;
    
// 次ページへ
if (!_last_page) {
    current_page += 1;
    current_char = 0;
    draw_message = "";
    return;
}

// 次メッセージへ
current_message += 1;
if (current_message >= array_length(messages)) {
    instance_destroy();
    return;
}

__reset();