/// OUi — Create (force 7-item catalog)
ui_scale  = 1;
slot_px   = round(64 * ui_scale);
slot_gap  = round(8  * ui_scale);
pad       = round(14 * ui_scale);

// Always use these 7 items (matches your asset list)
global.catalog = [
    {name:"Air",    spr:spr_air,      cost:6},
    {name:"Power",  spr:spr_power,    cost:6},
    {name:"Food",   spr:spr_food,     cost:6},
    {name:"Water",  spr:spr_water,    cost:6},
    {name:"Therm",  spr:spr_thermal,  cost:6},
    {name:"Rad",    spr:spr_rad,      cost:6},
    {name:"Med",    spr:spr_med,      cost:6}
];

// Build hotbar from catalog length (7)
hotbar_ids = [];
for (var i = 0; i < array_length(global.catalog); i++) array_push(hotbar_ids, i);
hotbar_sel = 0;
global.sel = hotbar_ids[0];

// (Optional debug)
show_debug_message("[OUi] catalog size=" + string(array_length(global.catalog)));

// drag state
dragging   = false;
drag_item  = -1;   // catalog index of the item being dragged
drag_from  = -1;   // slot index (optional)
