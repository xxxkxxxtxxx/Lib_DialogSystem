if (!is_array(messages) || array_length(messages) == 0) return;
    
if (current_message < 0 || current_message >= array_length(messages)) return;
    
var _data = messages[current_message];
if (!is_struct(_data) || !variable_struct_exists(_data, "msg")) return;
    
var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

var _box_x = 0;
var _box_y = _gui_h * box_y_ratio;
var _box_w = _gui_w;
var _box_h = _gui_h - _box_y;

var _has_name = variable_struct_exists(_data, "name")
    && is_string(_data.name)
    && _data.name != "";

var _has_icon = variable_struct_exists(_data, "icon")
    && sprite_exists(_data.icon);

var _has_choices = variable_struct_exists(_data, "choices")
    && is_array(_data.choices)
    && array_length(_data.choices) > 0;

// レイアウト（比率）
var _pad = max(8, _box_h * 0.06);
var _name_h = _has_name ? _box_h * 0.18 : 0;
var _name_w = min(_box_w * 0.4, 280);
var _name_x = _box_x + _pad + 16;
var _name_y = _box_y + _pad;

// メッセージ枠（左端paddingから右端まで）
var _msg_x = _box_x + _pad;
var _msg_y = _has_name ? (_name_y + _name_h * 0.5) : (_box_y + _pad);
var _msg_w = _box_w - _pad * 2;
var _msg_h = (_box_y + _box_h - _pad) - _msg_y;

// アイコンはメッセージ枠の内側
var _inner_pad = max(8, _msg_h * 0.08);
var _icon_size = _has_icon ? (_msg_h - _inner_pad * 2) : 0;
var _icon_x = _msg_x + _inner_pad;
var _icon_y = _msg_y + _inner_pad;

// 本文はアイコンの右
var _text_x = _has_icon ? (_icon_x + _icon_size + _inner_pad) : (_msg_x + _inner_pad);
var _text_y = _has_name ? (_msg_y + _inner_pad * 2) : (_msg_y + _inner_pad);
var _text_w = (_msg_x + _msg_w - _inner_pad) - _text_x;

var _choice_line_h = 32;
var _choice_h = 0;
if (_has_choices) {
    _choice_h = _choice_line_h * array_length(_data.choices) + _inner_pad;
}

var _text_max_h = max(16, _msg_h - _inner_pad * 2 - _choice_h);
var _sep = -1;

// ページ分割（枠サイズ確定後）
if (!is_array(pages) || array_length(pages) == 0) {
    // フォントを合わせるために
    my_draw_text(0, -9999, "", { w: _text_w, sep: _sep });
    pages = dialog_paginate(_data.msg, _sep, _text_w, _text_max_h);
    current_page = 0;
    current_char = 0;
    draw_message = "";
}

if (current_page >= array_length(pages)) current_page = array_length(pages) - 1;

var _last_page = (current_page >= array_length(pages) - 1);
var _page_text = pages[current_page];
var _page_done = (current_char >= string_length(_page_text));

// 描画
if (sprite_exists(sprites.outer)) {
    draw_sprite_stretched(sprites.outer, 0, _box_x, _box_y, _box_w, _box_h);
}

if (sprite_exists(sprites.message_box)) {
    draw_sprite_stretched(sprites.message_box, 0, _msg_x, _msg_y, _msg_w, _msg_h);
}

if (_has_icon) {
    draw_sprite_stretched(_data.icon, 0, _icon_x, _icon_y, _icon_size, _icon_size);
}

if (_has_name) {
    if (sprite_exists(sprites.name_box)) {
        draw_sprite_stretched(sprites.name_box, 0, _name_x, _name_y, _name_w, _name_h);
    }
    my_draw_text(_name_x + _name_w * 0.5, _name_y + _name_h * 0.5, _data.name, {
        halign: fa_center,
        valign: fa_middle
    });
}

// 本文
my_draw_text(_text_x, _text_y, draw_message, {
    w: _text_w,
    sep: _sep
});

// 選択肢（最終ページ＆打ち終わり後）
if (_has_choices && _last_page && _page_done) {
    var _cy = _msg_y + _msg_h - _choice_h;
    for (var i = 0; i < array_length(_data.choices); i++) {
        var _prefix = (i == choice_index) ? "> " : "  ";
        my_draw_text(_text_x, _cy + i * _choice_line_h, _prefix + string(_data.choices[i].text));
    }
}

// 次ページあり＆打ち終わり
if (!_last_page && _page_done) {
    my_draw_text(_msg_x + _msg_w - _inner_pad, _msg_y + _msg_h - 8, "▼", {
        halign: fa_right,
        valign: fa_bottom
    });
}


