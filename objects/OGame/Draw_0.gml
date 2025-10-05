/// OGame — Draw (BG + house + grid + modules + ghost), animated

// 0) Planet background
if (variable_global_exists("bg_spr") && sprite_exists(global.bg_spr)) {
    draw_sprite_stretched(global.bg_spr, 0, 0, 0, room_width, room_height);
    // Soft dim so gameplay pops
    draw_set_alpha(0.35); draw_set_color(c_black);
    draw_rectangle(0,0,room_width,room_height,true);
    draw_set_alpha(1);
} else {
    draw_clear(c_black);
}

// 1) Choose play-area rect (inner floor if available)
var fx, fy, fcell, fw, fh;
if (variable_instance_exists(id, "floor_x")) {
    fx = floor_x;  fy = floor_y;  fcell = floor_cell;  fw = floor_w;  fh = floor_h;
} else {
    fx = house_x;  fy = house_y;  fcell = cell;        fw = house_w;  fh = house_h;
}

// 2) House background sprite
if (sprite_exists(spr_house6))      draw_sprite_stretched(spr_house6, 0, house_x, house_y, house_w, house_h);
else if (sprite_exists(spr_house))  draw_sprite_stretched(spr_house,  0, house_x, house_y, house_w, house_h);
else { draw_set_color(make_color_rgb(20,20,28)); draw_rectangle(house_x, house_y, house_x+house_w, house_y+house_h, true); }

// 3) Grid lines over play area
draw_set_color(make_color_rgb(60,60,70));
for (var ix = 0; ix <= gw; ix++) draw_line(fx + ix*fcell, fy,             fx + ix*fcell, fy + fh);
for (var iy = 0; iy <= gh; iy++) draw_line(fx,             fy + iy*fcell, fx + fw,       fy + iy*fcell);

// 4) Placed modules (animated)
for (var gy = 0; gy < gh; gy++) for (var gx = 0; gx < gw; gx++) {
    var sx = fx + gx*fcell;
    var sy = fy + gy*fcell;
    var m  = grid[scr_idx(gx,gy,gw)];
    if (m != -1) {
        var spr_mod = global.catalog[m].spr;
        if (sprite_exists(spr_mod)) {
            var fi = global.anim_frame mod sprite_get_number(spr_mod);
            draw_sprite_stretched(spr_mod, fi, sx, sy, fcell, fcell);
        }
    }
}

// 5) Ghost preview (drag OR selection), animated
var cgx = clamp((mouse_x - fx) div fcell, 0, gw-1);
var cgy = clamp((mouse_y - fy) div fcell, 0, gh-1);
var ck  = scr_idx(cgx,cgy,gw);

var ghost_item = (variable_global_exists("drag_active") && global.drag_active) ? global.drag_item : global.sel;
ghost_item = clamp(ghost_item, 0, array_length(global.catalog)-1);

if (grid[ck] == -1) {
    var cost = global.catalog[ghost_item].cost;
    if (variable_global_exists("credits") && global.credits >= cost) {
        var gspr = global.catalog[ghost_item].spr;
        if (sprite_exists(gspr)) {
            var ffi = global.anim_frame mod sprite_get_number(gspr);
            draw_set_alpha(0.35);
            draw_sprite_stretched(gspr, ffi, fx + cgx*fcell, fy + cgy*fcell, fcell, fcell);
            draw_set_alpha(1);
        }
    }
}
