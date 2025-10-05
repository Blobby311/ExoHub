/// OIntro — Step
var GW = display_get_gui_width();
var GH = display_get_gui_height();

// convert normalized fractions to GUI pixels
btn_x1 = GW * btn_l;  btn_x2 = GW * btn_r;
btn_y1 = GH * btn_t;  btn_y2 = GH * btn_b;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);
var over_btn = point_in_rectangle(mx, my, btn_x1, btn_y1, btn_x2, btn_y2);

// click (or Enter/Space) goes to the planet select menu
if ((over_btn && mouse_check_button_pressed(mb_left))
 || keyboard_check_pressed(vk_enter)
 || keyboard_check_pressed(vk_space)) {
    room_goto(rm_menu);
}
