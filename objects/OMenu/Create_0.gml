/// OMenu — Create

// Build the planet list once (used by menu + gameplay)
if (!variable_global_exists("planets") || !is_array(global.planets)) {
    global.planets = [
        {   // 0 — Mars (Training)
            name: "Mars",
            diff: "Training",
            start_credits: 20,

            // how the environment scales module output
            mult:   { solar: 0.90, water: 0.55, heating: 0.90 },

            // per-second environmental drains (what your Step code uses)
            drains: { power: 0.012, o2: 0.018, water: 0.022, cold: 0.010, rad: 0.004 },

            // UI / presentation
            icon:  spr_house6,        // small thumbnail (any sprite is fine)
            tint:  make_color_rgb(200,140,120),
            bg:    spr_bg_mars,       // fullscreen background for rm_game
            music: snd_mars           // gameplay song for Mars
        },

        {   // 1 — Europa (Hard, Jovian system)
            name: "Europa",
            diff: "Hard",
            start_credits: 18,

            mult:   { solar: 0.25, water: 1.40, heating: 1.40 },
            drains: { power: 0.016, o2: 0.020, water: 0.006, cold: 0.020, rad: 0.012 },

            icon:  spr_house6,
            tint:  make_color_rgb(120,170,210),
            bg:    spr_bg_jupiter,
            music: snd_jupiter
        }
    ];
}

// menu state
selected = 0;   // which card is focused
hovered  = -1;  // set by Draw GUI hover logic

// make sure the menu song plays on this screen
global.music_want = snd_bg;
