/// OAudio — Step (consume requests + crossfade)

// mute toggle
if (keyboard_check_pressed(ord("M"))) {
    muted = !muted;
    if (muted) audio_pause_all(); else audio_resume_all();
}

// consume global request (set by menu/game)
if (variable_global_exists("music_want")) {
    var want = global.music_want;
    global.music_want = -1;                    // consume
    if (is_real(want) && want != -1) music_request(want);
}

// crossfade
if (next_id != -1) {
    if (cur_id != -1) {
        cur_gain = max(0, cur_gain - fade_speed);
        audio_sound_gain(cur_id, cur_gain, 0);
    }
    next_gain = min(1, next_gain + fade_speed);
    audio_sound_gain(next_id, next_gain, 0);

    // swap when done
    if (next_gain >= 0.999 && (cur_id == -1 || cur_gain <= 0.001)) {
        if (cur_id != -1) audio_stop_sound(cur_id);
        cur_snd  = next_snd;
        cur_id   = next_id;
        cur_gain = 1;

        next_snd  = -1;
        next_id   = -1;
        next_gain = 0;
    }
}

