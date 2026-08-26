function dialog_start(_messages, _opts = {}) {
    if (instance_exists(obj_dialog)) return noone;
    
    var _inst = instance_create_depth(0, 0, 0, obj_dialog);
    _inst.messages = _messages;
    
    if (variable_struct_exists(_opts, "actions") && is_struct(_opts.actions)) {
        var _a = _opts.actions;
        _inst.actions.input  = _a[$ "input"]  ?? _inst.actions.input;
        _inst.actions.cancel = _a[$ "cancel"] ?? _inst.actions.cancel;
        _inst.actions.up     = _a[$ "up"]     ?? _inst.actions.up;
        _inst.actions.down   = _a[$ "down"]   ?? _inst.actions.down;
    }
    
    if (variable_struct_exists(_opts, "sprites") && is_struct(_opts.sprites)) {
        var _s = _opts.sprites;
        _inst.sprites.outer        = _s[$ "outer"]        ?? _inst.sprites.outer;
        _inst.sprites.name_box     = _s[$ "name_box"]     ?? _inst.sprites.name_box;
        _inst.sprites.message_box  = _s[$ "message_box"]  ?? _inst.sprites.message_box;
    }
    
    if (variable_struct_exists(_opts, "char_speed")) {
        _inst.char_speed = _opts.char_speed;
    }
    if (variable_struct_exists(_opts, "box_y_ratio")) {
        _inst.box_y_ratio = _opts.box_y_ratio;
    }
    
    _inst.start_message(0);
    return _inst;
}

function dialog_is_active() {
    return instance_exists(obj_dialog);
}

function dialog_close() {
    if (dialog_is_active()) {
        instance_destroy(obj_dialog);
    }
}

/// 幅 w で折り返した行配列を作る
function dialog_wrap_lines(_text, _w) {
    var _result = [];
    if (!is_string(_text)) _text = string(_text);
    
    // Windowsの改行にも対応
    _text = string_replace_all(_text, "\r\n", "\n");
    _text = string_replace_all(_text, "\r", "\n");
    
    var _paragraphs = string_split(_text, "\n");
    
    for (var p = 0; p < array_length(_paragraphs); p++) {
        var _para = _paragraphs[p];
        
        // 空行（手動改行だけ）も1行として残す
        if (_para == "") {
            array_push(_result, "");
            continue;
        }
        
        var _line = "";
        var _len = string_length(_para);
        
        for (var i = 1; i <= _len; i++) {
            var _ch = string_char_at(_para, i);
            var _try = _line + _ch;
            
            // まだ幅に収まる、または1文字目なら追加
            if (string_width(_try) <= _w || _line == "") {
                _line = _try;
            } else {
                array_push(_result, _line);
                _line = _ch;
            }
        }
        
        if (_line != "") array_push(_result, _line);
    }
    
    return _result;
}

/// 枠に収まるようにページ分割（折り返し後の行で積む）
function dialog_paginate(_text, _sep, _w, _max_h) {
    var _pages = [];
    var _lines = dialog_wrap_lines(_text, _w);
    
    var _page = "";
    for (var i = 0; i < array_length(_lines); i++) {
        var _try = (_page == "") ? _lines[i] : (_page + "\n" + _lines[i]);
        
        var _h = string_height_ext(_try, _sep, _w);
        
        if (_h <= _max_h || _page == "") {
            // 収まる / 1行だけで既に高い場合は仕方なくその行を置く
            _page = _try;
        } else {
            array_push(_pages, _page);
            _page = _lines[i];
        }
    }
    
    if (_page != "" || array_length(_pages) == 0) {
        array_push(_pages, _page);
    }
    
    return _pages;
}