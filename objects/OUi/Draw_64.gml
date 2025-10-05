/// OUi — Draw GUI (progress + labels + hotbar + credits + drag)

// ---------- SAFETY DEFAULTS (in case Create didn’t run) ----------
if (!variable_instance_exists(id,"ui_scale")) ui_scale = 1;
if (!variable_instance_exists(id,"slot_px"))  slot_px  = 56;
if (!variable_instance_exists(id,"slot_gap")) slot_gap = 8;
if (!variable_instance_exists(id,"bar_pad"))  bar_pad  = 12;

if (!variable_instance_exists(id,"hotbar_sel")) hotbar_sel = 0;
if (!variable_instance_exists(id,"dragging"))   dragging   = false;
if (!variable_instance_exists(id,"drag_item"))  drag_item  = -1;
if (!variable_instance_exists(id,"drag_from"))  drag_from  = -1;

var GW = display_get_gui_width();
var GH = display_get_gui_height();

// ---------- PROGRESS BAR ----------
var pb_w = round(420 * ui_scale);
var pb_h = round(14  * ui_scale);
var pb_x = GW*0.5 - pb_w*0.5;
var pb_y = round(28 * ui_scale);
var prog = clamp(variable_global_exists("progress") ? global.progress : 0, 0, 1);

// fill
draw_set_color(make_color_rgb(80,200,120));
draw_rectangle(pb_x, pb_y, pb_x + round(pb_w*prog), pb_y + pb_h, false);
// outline
draw_set_color(c_white);
draw_rectangle(pb_x, pb_y, pb_x + pb_w, pb_y + pb_h, true);

// label
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_color(c_white);
var bar_title = (variable_global_exists("planet_name") ? global.planet_name : "Mission");
draw_text(pb_x + pb_w*0.5, pb_y - round(16 * ui_scale), bar_title + " — " + string(floor(prog*100)) + "% mission progress");
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ---------- OPTIONAL DEBUG LINE (remove if you don’t want it) ----------
var dbg_y1 = pb_y + pb_h + round(10 * ui_scale);
draw_set_alpha(0.45);
draw_set_color(make_color_rgb(0,0,0));
draw_rectangle(12, dbg_y1, 520, dbg_y1+22, false); // filled shadow
draw_set_alpha(1);

draw_set_color(c_white);
draw_text(16, dbg_y1 + 4,
    "stab=" + string_format(variable_global_exists("dbg_stability")?global.dbg_stability:0,1,3) +
    "  P=" + string_format(variable_global_exists("res_power") ?  global.res_power  : 0,1,3) +
    " O2=" + string_format(variable_global_exists("res_o2")    ?  global.res_o2     : 0,1,3) +
    " W=" + string_format(variable_global_exists("res_water")  ?  global.res_water  : 0,1,3) +
    " T=" + string_format(variable_global_exists("res_temp")   ?  global.res_temp   : 0,1,3) +
    " R=" + string_format(variable_global_exists("res_rad")    ?  global.res_rad    : 0,1,3) +
    " M=" + string_format(variable_global_exists("res_morale") ?  global.res_morale : 0,1,3)
);

// ---------- HOTBAR ----------
if (!variable_global_exists("catalog") || !is_array(global.catalog)) {
    global.catalog = []; // draw nothing if missing
}

var cols = min(7, array_length(global.catalog));
var slot = slot_px, gap = slot_gap;
var hb_w = cols * slot + (cols - 1) * gap;
var x1   = GW*0.5 - hb_w*0.5;
var y1   = GH - (slot + bar_pad*2);

// fallback names (used if a catalog entry has no .name)
var fallback_names = ["Water","Power","Air","Food","Therm","Rad","Med"];

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

for (var c = 0; c < cols; c++) {

    var item_id = (is_array(hotbar_ids) && c < array_length(hotbar_ids)) ? hotbar_ids[c] : c;
    var sx1 = x1 + c*(slot + gap);
    var sy1 = y1;
    var sx2 = sx1 + slot;
    var sy2 = sy1 + slot;

    // cell frame (outline)
    draw_set_color(c_white);
    draw_rectangle(sx1, sy1, sx2, sy2, true);

    // selected double outline (drawn outside so it doesn’t cover icon)
    if (hotbar_sel == c) {
        draw_set_color(make_color_rgb(60,140,255));
        draw_rectangle(sx1-2, sy1-2, sx2+2, sy2+2, true);
        draw_rectangle(sx1-4, sy1-4, sx2+4, sy2+4, true);
    }

    // ----- LABEL ABOVE THE SLOT -----
    var label = "";
    if (item_id >= 0 && item_id < array_length(global.catalog)) {
        var ent_for_name = global.catalog[item_id];
        if (is_struct(ent_for_name) && variable_struct_exists(ent_for_name,"name")) {
            label = string(ent_for_name.name);
        }
    }
    if (label == "") {
        var idx = clamp(item_id, 0, array_length(fallback_names)-1);
        label = fallback_names[idx];
    }
    if (string_length(label) > 12) label = string_copy(label, 1, 12);

    var label_y = sy1 - round(6 * ui_scale);

    // soft strip behind label (for readability)
    draw_set_alpha(0.6);
    draw_set_color(make_color_rgb(16,18,24));
    draw_rectangle(sx1, label_y - round(12*ui_scale) + 2, sx1 + slot, label_y + 2, false); // filled
    draw_set_alpha(1);

    // shadow + text (centered)
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(c_black);  draw_text(sx1 + slot*0.5 + 1, label_y + 1, label);
    draw_set_color(c_white);  draw_text(sx1 + slot*0.5,     label_y,     label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    // ----- end label -----

    // icon + cost
    var spr_icon = -1, price = 0;
    if (item_id >= 0 && item_id < array_length(global.catalog)) {
        var ent = global.catalog[item_id];
        if (is_struct(ent)) {
            if (variable_struct_exists(ent,"spr"))  spr_icon = ent.spr;
            if (variable_struct_exists(ent,"cost")) price    = ent.cost;
        }
    }

    var affordable = (variable_global_exists("credits") && global.credits >= price);

    if (spr_icon != -1 && sprite_exists(spr_icon)) {
        var ip = round(10 * ui_scale);
        var aw = slot - 2*ip, ah = slot - 2*ip;
        var sw = sprite_get_width(spr_icon), sh = sprite_get_height(spr_icon);
        var xo = sprite_get_xoffset(spr_icon), yo = sprite_get_yoffset(spr_icon);
        var sc = min(aw/sw, ah/sh);
        var cx = sx1 + slot*0.5, cy = sy1 + slot*0.5;
        var xdraw = cx - (sw*0.5 - xo)*sc;
        var ydraw = cy - (sh*0.5 - yo)*sc;

        draw_set_alpha(affordable ? 1 : 0.45);
        var fi = (variable_global_exists("anim_frame") ? global.anim_frame : 0) mod sprite_get_number(spr_icon);
        draw_sprite_ext(spr_icon, fi, xdraw, ydraw, sc, sc, 0, c_white, 1);
        draw_set_alpha(1);
    } else {
        draw_set_color(c_white);
        draw_text(sx1 + 6, sy1 + 6, "No spr");
    }

    // cost (red if unaffordable)
    draw_set_color(affordable ? c_white : c_red);
    draw_text(sx1 + 6, sy2 - 12, "¢" + string(price));
    draw_set_color(c_white);

    // small index badge
    draw_set_halign(fa_right);
    draw_set_valign(fa_bottom);
    draw_set_color(make_color_rgb(90,90,90));
    draw_text(sx2 - 4, sy2 - 2, string(c + 1));
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    // hover highlight + click-to-drag/select
    if (point_in_rectangle(mx, my, sx1, sy1, sx2, sy2)) {
        draw_set_color(make_color_rgb(60,140,255));
        draw_set_alpha(0.12);
        draw_rectangle(sx1, sy1, sx2, sy2, false); // filled translucent
        draw_set_alpha(1);

        if (mouse_check_button_pressed(mb_left)) {
            if (affordable) {
                dragging   = true;
                drag_item  = item_id;
                drag_from  = c;
                hotbar_sel = c;
                global.sel = item_id;
            } else {
                global.drop_msg   = "Need " + string(price - (variable_global_exists("credits") ? global.credits : 0)) + " more credits";
                global.drop_msg_t = current_time + 1400; // ms
            }
        }
    }
}

// ---------- CREDITS PILL ----------
var pad    = round(12 * ui_scale);
var pill_h = round(28 * ui_scale);
var pill_w = round(168 * ui_scale);
var px     = GW - pill_w - pad;
var py     = y1  - pill_h - pad;

// background (filled) and outline
draw_set_color(make_color_rgb(22,24,30));
draw_rectangle(px, py, px + pill_w, py + pill_h, false);
draw_set_color(c_white);
draw_rectangle(px, py, px + pill_w, py + pill_h, true);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text(px + pill_w*0.5, py + pill_h*0.5, "Credits: " + string(variable_global_exists("credits") ? global.credits : 0));
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ---------- DRAG VISUAL + DROP REQUEST ----------
if (dragging && drag_item >= 0) {
    var di_spr = global.catalog[drag_item].spr;
    if (sprite_exists(di_spr)) {
        var fi2 = (variable_global_exists("anim_frame") ? global.anim_frame : 0) mod sprite_get_number(di_spr);
        draw_set_alpha(0.85);
        draw_sprite_ext(di_spr, fi2, mx, my, 0.75, 0.75, 0, c_white, 1);
        draw_set_alpha(1);
    }

    // release → send drop request in ROOM coords
    if (mouse_check_button_released(mb_left)) {
        global.drop_request = {
            item: drag_item,
            mx:   device_mouse_x(0),
            my:   device_mouse_y(0)
        };
        dragging  = false;
        drag_item = -1;
    }
}

// ---------- TOAST ----------
if (variable_global_exists("drop_msg_t") && current_time < global.drop_msg_t) {
    draw_set_halign(fa_center);
    draw_text(GW*0.5, y1 - 40, global.drop_msg);
    draw_set_halign(fa_left);
}
