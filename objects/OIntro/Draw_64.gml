/// OIntro — Draw GUI
var GW = display_get_gui_width();
var GH = display_get_gui_height();

// draw the intro image full-screen
if (sprite_exists(intro_spr)) {
    draw_sprite_stretched(intro_spr, 0, 0, 0, GW, GH);
} else {
    draw_clear(c_black);
}

// (hitbox is invisible by design—no outline/hover drawing)
