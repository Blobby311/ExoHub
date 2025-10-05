/// OIntro — Create
// (optional) make sure audio object exists, and request menu music
if (!instance_exists(OAudio)) instance_create_layer(0,0,"Instances", OAudio);
global.music_want = snd_bg;

// your background sprite with the START button baked in
intro_spr = spr_intro;

// --- normalized (0..1) hitbox that matches the blue START button ---
// tuned to your image layout; tweak slightly if needed
btn_l = 0.365;   // left
btn_r = 0.635;   // right
btn_t = 0.805;   // top
btn_b = 0.905;   // bottom

// pixel rect (computed each Step)
btn_x1 = 0;
btn_y1 = 0;
btn_x2 = 0;
btn_y2 = 0;
