// Keep selection in sync
hotbar_sel = clamp(global.sel, 0, array_length(hotbar_ids)-1);

// Mouse wheel cycle
var dw = mouse_wheel_down() - mouse_wheel_up();
if (dw != 0) {
    hotbar_sel = (hotbar_sel + dw + array_length(hotbar_ids)) mod array_length(hotbar_ids);
    global.sel = hotbar_ids[hotbar_sel];
}
