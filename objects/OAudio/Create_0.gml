/// OAudio — Create (persistent cross-fade music manager)
// Make OAudio Persistent and put ONE instance in rm_menu.

audio_master_gain(0.85);

// current / next instances + which sound each is
cur_id   = -1;
next_id  = -1;
cur_gain = 0;
next_gain= 0;

cur_snd  = snd_bg;     // default to menu
next_snd = -1;

fade_speed = 0.02;     // ~0.6s fade; use 1.0 to snap while testing
muted = false;

// start menu music immediately
cur_id   = audio_play_sound(cur_snd, 0, true);
cur_gain = 1;
audio_sound_gain(cur_id, cur_gain, 0);

// helper to request a switch to a new track
/// robust request: handles "nothing playing", "same track", and "pending same"
function music_request(_snd) {
    if (_snd == -1) return;                 // invalid
    // start immediately if nothing is playing yet
    if (cur_id == -1) {
        cur_snd  = _snd;
        cur_id   = audio_play_sound(_snd, 0, true);
        cur_gain = 1;
        audio_sound_gain(cur_id, cur_gain, 0);
        next_id = -1; next_gain = 0; next_snd = -1;
        return;
    }
    // already on this track and no fade pending
    if (next_id == -1 && cur_snd == _snd) return;
    // already fading to this track
    if (next_id != -1 && next_snd == _snd) return;

    // start target at 0 gain and crossfade
    if (next_id != -1) audio_stop_sound(next_id);
    next_snd  = _snd;
    next_id   = audio_play_sound(_snd, 0, true);
    next_gain = 0;
    audio_sound_gain(next_id, next_gain, 0);
}

