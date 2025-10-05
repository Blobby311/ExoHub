// keyboard change
if (keyboard_check_pressed(vk_left))  selected = max(0, selected-1);
if (keyboard_check_pressed(vk_right)) selected = min(1, selected+1);

// start if Enter or mouse-clicked a card (hovered set in Draw GUI)
var start = keyboard_check_pressed(vk_enter);
if (mouse_check_button_pressed(mb_left) && hovered != -1) { selected = hovered; start = true; }

if (start) {
    // push selection into globals used by OGame/OUi
    var P = global.planets[selected];
    global.planet       = P;               // keep whole struct around
    global.planet_name  = P.name;
    global.credits      = P.start_credits;

    // init resources (0..1) — tweak if you want different starts
    global.res_power  = 0.6;
    global.res_o2     = 0.6;
    global.res_water  = (selected==0) ? 0.35 : 0.8; // dry vs wet start
    global.res_temp   = 0.5;
    global.res_rad    = 0.2;
    global.res_morale = 0.5;

    room_goto(rm_game);
}
