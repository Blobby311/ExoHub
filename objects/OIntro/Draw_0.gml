// OIntro — Draw (world) so it shows even if GUI isn’t visible
var cam = view_camera[0];
var vw  = camera_get_view_width(cam);
var vh  = camera_get_view_height(cam);

// fill the application surface
draw_clear(c_black);

// draw the intro art to the whole view
if (intro_spr != -1 && sprite_exists(intro_spr)) {
    draw_sprite_stretched(intro_spr, 0, 0, 0, vw, vh);
} else {
    draw_set_color(c_white);
    draw_text(20, 20, "Missing sprite: spr_intro");
}
