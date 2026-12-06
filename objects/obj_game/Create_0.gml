/// @description Initialize Pocket Companion

// ---------------------------------------------------------------------------
// Display: everything is drawn in GUI space on a fixed 1280 x 720 canvas.
// ---------------------------------------------------------------------------
gui_width  = 1280;
gui_height = 720;
display_set_gui_size(gui_width, gui_height);

// Different falling-toy positions each time the game is run
randomize();

// ---------------------------------------------------------------------------
// Screen state: "title", "instructions", "credits", "care",
// "toy_ready", "toy_play" or "toy_results"
// ---------------------------------------------------------------------------
game_state = "title";

// ---------------------------------------------------------------------------
// Pet state (kept for the whole session, including trips to the title menu)
// ---------------------------------------------------------------------------
pet_name  = "Mochi";
pet_stage = "Baby";         // derived from growth_seconds in Step

// ---------------------------------------------------------------------------
// Growth: Baby -> Juvenile -> Adult
// ---------------------------------------------------------------------------
// Qualifying care time only counts on the care screen while every need is at
// least growth_min_stat. Low needs pause growth; nothing is ever taken away.
growth_seconds          = 0;        // saved
growth_juvenile_seconds = 30;
growth_adult_seconds    = 75;
growth_min_stat         = 30;
growth_blocked_need     = "";       // lowest need below the minimum, or ""
growth_stage_names      = ["Baby", "Juvenile", "Adult"];
growth_stage_size       = [1, 1.08, 1.16];   // drawing size outside Toy Catch

adult_celebration_dismissed = false;   // saved; the celebration shows once
celebration_open            = false;   // set in Step while it is showing
celebration_hover_index     = -1;
celebration_buttons = [
    { label: "Keep Playing", action: "grow_dismiss", x1: 520, y1: 440, x2: 760, y2: 494 }
];

// Stage index (0, 1 or 2) for a given amount of growth time
growth_stage_index = function(_seconds)
{
    if (_seconds >= growth_adult_seconds)
    {
        return 2;
    }
    if (_seconds >= growth_juvenile_seconds)
    {
        return 1;
    }
    return 0;
};
// Starting values for a new game (also used by Reset Debug Save)
start_coins = 20;
start_stat  = 75;

coins     = start_coins;

stat_min  = 0;
stat_max  = 100;
fullness  = start_stat;
happiness = start_stat;
energy    = start_stat;

// Care action values. Paid food is Chicken Bites; the free meal offered when
// coins run short is Plain Kibble.
food_paid_name   = "Chicken Bites";
food_free_name   = "Plain Kibble";
feed_cost        = 2;
feed_amount      = 20;
free_meal_amount = 10;      // offered instead of Feed when coins < feed_cost
free_meal_cooldown_seconds = 60;
free_meal_cooldown_timer   = 0;     // seconds left; counts down on every screen
pet_amount       = 10;
rest_amount      = 20;

// Short wait after paid food, Pet or Rest, started only when the action
// actually raised a stat. feed_cooldown_timer is one timer shared by every
// paid food (quick feed and the Food Menu). Plain Kibble keeps its own
// free_meal_cooldown_timer. Not saved: these short timers start at 0 on
// every launch.
care_cooldown_seconds = 4;
feed_cooldown_timer   = 0;
pet_cooldown_timer    = 0;
rest_cooldown_timer   = 0;

// ---------------------------------------------------------------------------
// Foods. Index 0 is Plain Kibble (free, only with fewer than feed_cost coins)
// and index 1 is Chicken Bites; quick feed uses these two.
// ---------------------------------------------------------------------------
foods = [
    { name: food_free_name, cost: 0, free: true, mythic: false,
      fullness: free_meal_amount, happiness: 0, energy: 0,
      text: "%s crunches some " + food_free_name + ". (+" + string(free_meal_amount) + " Fullness)" },
    { name: food_paid_name, cost: feed_cost, free: false, mythic: false,
      fullness: feed_amount, happiness: 0, energy: 0,
      text: "Nom nom! %s munches the " + food_paid_name + "." },
    { name: "Salmon Morsels", cost: 8, free: false, mythic: false,
      fullness: 30, happiness: 15, energy: 0,
      text: "Yum! %s savors the Salmon Morsels." },
    { name: "Moon Feast", cost: 15, free: false, mythic: true,
      fullness: 55, happiness: 30, energy: 25,
      text: "%s feasts on the Moon Feast! What a treat!" }
];

// True if eating the food would raise at least one stat (stats stop at 100)
food_can_help = function(_food)
{
    return (_food.fullness  > 0 && fullness  < stat_max)
        || (_food.happiness > 0 && happiness < stat_max)
        || (_food.energy    > 0 && energy    < stat_max);
};

// Why a food cannot be eaten right now, or "" if it can
food_block_reason = function(_food)
{
    if (_food.free)
    {
        if (coins >= feed_cost)
        {
            return "Only under " + string(feed_cost) + " coins";
        }
        if (free_meal_cooldown_timer > 0)
        {
            return "Cooldown: " + string(ceil(free_meal_cooldown_timer)) + "s";
        }
    }
    else
    {
        // Coins first: a food you cannot afford says so even during the wait
        if (coins < _food.cost)
        {
            return "Not enough coins";
        }
        if (feed_cooldown_timer > 0)
        {
            return "Cooldown: " + string(ceil(feed_cooldown_timer)) + "s";
        }
    }
    if (!food_can_help(_food))
    {
        return "Stats already full";
    }
    return "";
};

// Eat a food: pay (or start the Plain Kibble wait), raise its stats up to
// 100, start the shared paid-food wait and show the eating reaction. The
// caller checks food_block_reason first and saves afterwards.
food_eat = function(_food)
{
    fullness  = clamp(fullness  + _food.fullness,  stat_min, stat_max);
    happiness = clamp(happiness + _food.happiness, stat_min, stat_max);
    energy    = clamp(energy    + _food.energy,    stat_min, stat_max);
    if (_food.free)
    {
        free_meal_cooldown_timer = free_meal_cooldown_seconds;
    }
    else
    {
        coins -= _food.cost;
        feed_cooldown_timer = care_cooldown_seconds;
    }
    set_reaction(string_replace(_food.text, "%s", pet_name), "eating", true);
    play_sfx(snd_feed_crunch, sfx_gain_crunch, 0.05);
};

// Food Menu panel (a modal on the care screen)
food_menu_open        = false;
food_menu_hover       = -1;     // row under the mouse (available rows only), or -1
food_menu_close_hover = false;
// Cards have three lines: name and badge | price, stat boosts, status.
// Step uses these same bounds for hover and clicks.
food_menu_panel       = { x1: 360, y1: 60, x2: 920, y2: 614 };
food_menu_row_x1      = 384;
food_menu_row_x2      = 896;
food_menu_row_y       = 178;    // top of the first card
food_menu_row_h       = 84;
food_menu_row_gap     = 8;
food_menu_close       = { x1: 560, y1: 552, x2: 720, y2: 596 };

// Gentle decline while the care screen is open, in points per second
fullness_decay  = 0.25;
happiness_decay = 0.20;
energy_decay    = 0.15;

// Below this a need counts as low: Mochi's face and idle message show it
low_need_threshold = 30;

// At 0 Fullness Mochi is starving and Happiness drops this many times faster
is_starving = false;
starving_happiness_multiplier = 3;

// Longest time step applied in one frame, so a stall (for example while the
// window is being dragged) cannot drain the stats in one big jump
max_step_seconds = 0.25;

// ---------------------------------------------------------------------------
// Reactions shown in the message area on the care screen
// ---------------------------------------------------------------------------
reaction_text     = "";
reaction_mood     = "happy";
reaction_timer    = 0;      // seconds left to show the current reaction
reaction_duration = 3;
idle_text         = "";

// Show a reaction for a few seconds and optionally make Mochi hop
set_reaction = function(_text, _mood, _hop)
{
    reaction_text  = _text;
    reaction_mood  = _mood;
    reaction_timer = reaction_duration;
    if (_hop)
    {
        hop_timer = hop_duration;
    }
};

// ---------------------------------------------------------------------------
// Pet animation
// ---------------------------------------------------------------------------
// Idle moods:     "happy", "okay", "hungry" (low Fullness), "starving"
//                 (0 Fullness), "tired" (low Energy), "lonely" (low Happiness)
// Action moods:   "eating" (food), "loved" (Pet), "resting" (Rest)
pet_mood     = "happy";
anim_time    = 0;           // seconds, drives idle breathing and blinking
hop_timer    = 0;           // seconds left in the current hop
hop_duration = 0.4;

// Where Mochi is drawn this frame. Step fills these in with update_pet_layout()
// and Draw GUI uses them as-is, so Toy Catch collisions match what is drawn.
pet_x        = 430;
pet_scale    = 1.1;
pet_ground   = 450 + 74 * 1.1;   // y of Mochi's feet
pet_rx       = 90 * 1.1;         // body ellipse radii
pet_ry       = 74 * 1.1;
pet_cy       = 450;              // body ellipse centre
pet_show_rug = true;
pet_lean     = 0;                // sideways face offset while being petted

update_pet_layout = function()
{
    pet_x        = 430;
    pet_scale    = 1.1;
    pet_ground   = 450 + 74 * pet_scale;
    pet_show_rug = true;

    if (game_state == "title" || game_state == "toy_ready" || game_state == "toy_results")
    {
        pet_x      = 1080;
        pet_scale  = 0.9;
        pet_ground = 540 + 74 * pet_scale;
    }
    else if (game_state == "toy_play")
    {
        pet_x        = toy_mochi_x;
        pet_scale    = toy_mochi_scale;
        pet_ground   = toy_ground_y;
        pet_show_rug = false;
    }

    // Older stages are drawn a little bigger, with the feet staying on the
    // same ground line. Toy Catch keeps its original size so its difficulty
    // does not change; its hit area still follows whatever is drawn.
    if (game_state != "toy_play")
    {
        pet_scale *= growth_stage_size[growth_stage_index(growth_seconds)];
    }

    // Idle breathing (squash and stretch) and a hop after care actions
    var _breathe = sin(anim_time * 2.5) * 2 * pet_scale;
    var _hop = 0;
    if (hop_timer > 0)
    {
        _hop = sin((1 - hop_timer / hop_duration) * pi) * 24 * pet_scale;
    }
    // Care reactions on the care screen only: Rest settles Mochi a little
    // lower and wider, Pet leans the face toward the hand. Both ease in and
    // out over the reaction, and the feet stay on the ground line.
    var _settle = 0;
    pet_lean = 0;
    if (game_state == "care" && reaction_timer > 0)
    {
        var _t = clamp(1 - reaction_timer / reaction_duration, 0, 1);   // 0 -> 1 over the reaction
        if (reaction_mood == "resting")
        {
            _settle = min(1, _t / 0.15) * min(1, reaction_timer / 0.4);
        }
        else if (reaction_mood == "loved")
        {
            pet_lean = sin(min(1, _t / 0.25) * pi * 0.5) * min(1, reaction_timer / 0.4) * 10 * pet_scale;
        }
    }

    pet_rx = (90 * pet_scale - _breathe * 0.5) * (1 + 0.05 * _settle);
    pet_ry = (74 * pet_scale + _breathe) * (1 - 0.08 * _settle);
    pet_cy = pet_ground - pet_ry - _hop;
};

// ---------------------------------------------------------------------------
// Toy Catch minigame: settings
// ---------------------------------------------------------------------------
toy_round_seconds     = 20;
toy_cooldown_seconds  = 20;     // after a round that earned a reward
toy_coins_per_toy     = 1;
toy_coin_cap          = 10;
toy_happiness_per_toy = 2;
toy_happiness_cap     = 20;

toy_mochi_speed = 560;          // pixels per second
toy_mochi_scale = 0.75;         // Mochi's drawing scale during the round
toy_ground_y    = 660;          // where Mochi's feet rest during the round
toy_field_min   = 100;          // left and right limits for Mochi and toys
toy_field_max   = 1180;
toy_radius      = 22;
toy_spawn_y     = 110;          // just below the round's top bar

// The first few toys fall slowly and close to Mochi
toy_easy_count    = 3;
toy_easy_speed    = 150;
toy_easy_interval = 1.5;
toy_easy_offset   = 120;

// After that the pace rises slightly over the round
toy_speed_start    = 190;
toy_speed_end      = 300;
toy_interval_start = 1.2;
toy_interval_end   = 0.75;

// ---------------------------------------------------------------------------
// Toy Catch minigame: session and round state
// ---------------------------------------------------------------------------
toy_cooldown_timer = 0;         // seconds left; counts down on every screen

toy_is_practice      = false;   // fixed when Start is pressed
toy_score            = 0;
toy_time_left        = 0;
toy_elapsed          = 0;
toy_spawn_timer      = 0;
toy_spawned          = 0;
toys                 = [];      // structs: { tx, ty, speed, kind, spin }
toy_mochi_x          = 640;
toy_rewards_applied  = false;   // guards the end-of-round reward
toy_reward_coins     = 0;       // the one capped payout for the last round
toy_reward_happiness = 0;       // actual Happiness increase (stops at 100)
toy_coins_before     = 0;       // balance just before and after the payout,
toy_coins_after      = 0;       // shown on the results screen

// True when a toy (a circle of toy_radius at _tx, _ty) overlaps Mochi's drawn
// body ellipse with its centre at _body_x. The test point on the ellipse
// edge is always a real point of the body, so it never counts a near miss.
toy_hits_pet = function(_tx, _ty, _body_x)
{
    var _nx  = (_tx - _body_x) / pet_rx;
    var _ny  = (_ty - pet_cy) / pet_ry;
    var _len = sqrt(_nx * _nx + _ny * _ny);
    if (_len <= 1)
    {
        return true;    // toy centre is inside the body
    }
    var _edge_x = _body_x + (_nx / _len) * pet_rx;
    var _edge_y = pet_cy  + (_ny / _len) * pet_ry;
    return point_distance(_tx, _ty, _edge_x, _edge_y) <= toy_radius;
};

// ---------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------
hover_action   = "";        // action of the button under the mouse, or ""
cursor_is_hand = false;

// ---------------------------------------------------------------------------
// Buttons for each screen (rectangles in GUI coordinates)
// ---------------------------------------------------------------------------
screen_buttons = {
    title: [
        { label: "Play",         action: "start",        x1: 510, y1: 200, x2: 770, y2: 254 },
        { label: "Instructions", action: "instructions", x1: 510, y1: 270, x2: 770, y2: 324 },
        { label: "Credits",      action: "credits",      x1: 510, y1: 340, x2: 770, y2: 394 },
        { label: "Audio",        action: "audio_open",   x1: 510, y1: 410, x2: 770, y2: 464 },
        { label: "Quit",         action: "quit",         x1: 510, y1: 480, x2: 770, y2: 534 }
    ],
    instructions: [
        { label: "Back", action: "back", x1: 540, y1: 580, x2: 740, y2: 634 }
    ],
    credits: [
        { label: "Back", action: "back", x1: 540, y1: 580, x2: 740, y2: 634 }
    ],
    // Feed (0), Pet (1), Rest (2) and Play (3) labels are updated in Step
    care: [
        { label: food_paid_name + " (" + string(feed_cost) + " coins)", action: "feed", x1: 890, y1: 370, x2: 1160, y2: 418 },
        { label: "Pet",  action: "pet",  x1: 890, y1: 428, x2: 1220, y2: 476 },
        { label: "Rest", action: "rest", x1: 890, y1: 486, x2: 1220, y2: 534 },
        { label: "Play", action: "play", x1: 890, y1: 544, x2: 1220, y2: 592 },
        { label: "Menu", action: "menu", x1: 890, y1: 610, x2: 1220, y2: 658 },
        // Food Menu: small square to the right of quick feed, drawn as a
        // three-line icon with a "Menu" tooltip
        { label: "", action: "food_menu", icon: "menu", x1: 1172, y1: 370, x2: 1220, y2: 418 },
        // Mute Music / Unmute Music (label set in Step from music_enabled)
        { label: "Mute Music", action: "music_toggle", x1: 1076, y1: 42, x2: 1236, y2: 78 }
    ],
    toy_ready: [
        { label: "Start",         action: "toy_start",  x1: 380, y1: 480, x2: 620, y2: 534 },
        { label: "Back to Mochi", action: "toy_cancel", x1: 640, y1: 480, x2: 880, y2: 534 }
    ],
    toy_play: [],
    toy_results: [
        { label: "Back to Mochi", action: "toy_done", x1: 510, y1: 480, x2: 750, y2: 534 }
    ]
};
// A button can also have "enabled: false" (set in Step); it then ignores
// hover and clicks and is drawn greyed out.

// ---------------------------------------------------------------------------
// Test Stats panel (debug runs only)
// ---------------------------------------------------------------------------
// The care screen gets a "Test Stats" button only when debug_mode is true.
// It is added at the end of the list, so the Feed (0) and Play (3) indexes
// used in Step do not change.
if (debug_mode)
{
    array_push(screen_buttons.care,
        { label: "Test Stats", action: "dbg_open", x1: 40, y1: 16, x2: 220, y2: 60 });
}

debug_panel_open  = false;
debug_stat_names  = ["Fullness", "Happiness", "Energy"];
debug_values      = [75, 75, 75];   // working copy; real stats change on Apply
debug_drag_row    = -1;             // slider being dragged, or -1
debug_hover_index = -1;             // index into debug_buttons, or -1

debug_panel    = { x1: 390, y1: 150, x2: 890, y2: 550 };
debug_track_x1 = 476;
debug_track_x2 = 804;
debug_label_y  = [228, 303, 378];   // label row; the slider sits 40 px lower

debug_buttons = [];
for (var _r = 0; _r < 3; _r++)
{
    var _track_y = debug_label_y[_r] + 40;
    array_push(debug_buttons, { label: "-", action: "dbg_minus", row: _r, x1: 420, y1: _track_y - 18, x2: 456, y2: _track_y + 18 });
    array_push(debug_buttons, { label: "+", action: "dbg_plus",  row: _r, x1: 824, y1: _track_y - 18, x2: 860, y2: _track_y + 18 });
}
array_push(debug_buttons, { label: "Apply",  action: "dbg_apply",  row: -1, x1: 430, y1: 474, x2: 620, y2: 524 });
array_push(debug_buttons, { label: "Cancel", action: "dbg_cancel", row: -1, x1: 660, y1: 474, x2: 850, y2: 524 });

// Reset Debug Save: only added in debug runs. It opens a confirmation view
// inside the panel; the confirm buttons sit above the Reset button, so a
// double click on Reset cannot confirm by accident.
debug_reset_confirm = false;
debug_confirm_buttons = [];
if (debug_mode)
{
    debug_panel.y2 = 610;
    array_push(debug_buttons,
        { label: "Reset Debug Save", action: "dbg_reset", row: -1, danger: true, x1: 430, y1: 540, x2: 850, y2: 590 });
    debug_confirm_buttons = [
        { label: "Yes, Reset", action: "dbg_reset_yes", row: -1, danger: true, x1: 430, y1: 474, x2: 620, y2: 524 },
        { label: "Keep Save",  action: "dbg_reset_no",  row: -1, x1: 660, y1: 474, x2: 850, y2: 524 }
    ];
}

// ---------------------------------------------------------------------------
// Heading font
// ---------------------------------------------------------------------------
// Headings use the fnt_heading asset (Comic Sans MS Bold, 28 pt) at native
// size, so they stay sharp. Body text keeps the default font. The direct
// reference also makes sure the asset is always included in the build.
heading_font = fnt_heading;

// Draw a heading with the current colour and alignment, then restore the
// body font. Falls back to the scaled default font if the asset is unusable.
draw_heading = function(_x, _y, _text, _fallback_scale)
{
    if (font_exists(heading_font))
    {
        draw_set_font(heading_font);
        draw_text(_x, _y, _text);
        draw_set_font(-1);
    }
    else
    {
        draw_text_transformed(_x, _y, _text, _fallback_scale, _fallback_scale, 0);
    }
};

// ---------------------------------------------------------------------------
// Audio: two looping music themes and short sound effects
// ---------------------------------------------------------------------------
// Sound assets (created in the GameMaker IDE from audio_source/*.wav):
// snd_music_loop (room theme), snd_music_toy_catch (Toy Catch theme),
// snd_feed_crunch, snd_pet_chime, snd_rest_tone, snd_toy_pop,
// snd_reward_chime, snd_grow_sting.
music_enabled  = true;      // saved in the settings file, not the pet save
sounds_enabled = true;      // Music controls both themes; Sounds the effects

// Room theme: title, menus, care, and the Toy Catch ready and results
// screens. It keeps playing (silently) during a round, so it fades back in
// where it left off instead of restarting.
music_room_instance = -1;   // the one room theme instance, or -1
music_room_target   = -1;   // gain the room theme is fading toward
music_gain_room     = 0.5;

// Toy Catch theme: only while a round is running (practice or reward). A new
// instance starts at the top of each round so its melody begins right away.
music_toy_instance   = -1;  // the one Toy Catch theme instance, or -1
music_toy_active     = false;
music_toy_stop_timer = 0;   // seconds until a faded-out theme is stopped
music_gain_toy_theme = 0.38;    // under the catch pops and reward chime

music_fade_in_ms   = 1000;  // room theme start: launch, or Music turned back on
music_fade_down_ms = 400;   // room theme out as a round starts
music_fade_back_ms = 1200;  // room theme back after a round
music_toy_in_ms    = 250;   // Toy Catch theme in, quickly
music_toy_out_ms   = 800;   // Toy Catch theme out after a round

sfx_gain_crunch = 0.7;
sfx_gain_chime  = 0.6;
sfx_gain_rest   = 0.55;
sfx_gain_pop    = 0.3;      // quiet: catches can come quickly
sfx_gain_reward = 0.7;
sfx_gain_sting  = 0.8;

// Play a sound effect once, if Sounds is on. A small random pitch change
// keeps repeated sounds (like quick catches) from sounding identical.
play_sfx = function(_sound, _gain, _pitch_jitter)
{
    if (!sounds_enabled)
    {
        return -1;
    }
    var _inst = audio_play_sound(_sound, 5, false);
    if (_inst >= 0)
    {
        audio_sound_gain(_inst, _gain, 0);
        if (_pitch_jitter > 0)
        {
            audio_sound_pitch(_inst, 1 + random_range(-_pitch_jitter, _pitch_jitter));
        }
    }
    return _inst;
};

// Stop both themes and forget their instances (Music switched off)
stop_music = function()
{
    if (music_room_instance >= 0)
    {
        audio_stop_sound(music_room_instance);
    }
    if (music_toy_instance >= 0)
    {
        audio_stop_sound(music_toy_instance);
    }
    music_room_instance  = -1;
    music_room_target    = -1;
    music_toy_instance   = -1;
    music_toy_active     = false;
    music_toy_stop_timer = 0;
};

// Called every Step. While Music is on there is at most one instance of each
// theme: the room theme plays everywhere and fades out while a Toy Catch
// round runs; the Toy Catch theme starts fresh with each round and fades out
// and stops when the round ends (time up or Escape).
update_music = function(_dt)
{
    if (!music_enabled)
    {
        stop_music();
        return;
    }

    var _in_round = (game_state == "toy_play");

    // Room theme: (re)start if needed, then fade toward its target
    var _room_target = _in_round ? 0 : music_gain_room;
    if (music_room_instance < 0 || !audio_is_playing(music_room_instance))
    {
        // Start at zero gain from the very first sample (the gain argument of
        // audio_play_sound applies before any audio is heard), then fade up.
        // This one gain command is not repeated on later frames, so the fade
        // runs to the end on its own; stop_music cuts it off at once.
        music_room_instance = audio_play_sound(snd_music_loop, 10, true, 0);
        if (music_room_instance >= 0)
        {
            audio_sound_gain(music_room_instance, _room_target, music_fade_in_ms);
        }
        music_room_target = _room_target;
    }
    else if (_room_target != music_room_target)
    {
        audio_sound_gain(music_room_instance, _room_target, _in_round ? music_fade_down_ms : music_fade_back_ms);
        music_room_target = _room_target;
    }

    // Toy Catch theme
    if (_in_round && !music_toy_active)
    {
        // A round just started. Stop any theme still fading out from the
        // last round first, so there is never more than one instance.
        if (music_toy_instance >= 0)
        {
            audio_stop_sound(music_toy_instance);
        }
        music_toy_instance = audio_play_sound(snd_music_toy_catch, 10, true);
        if (music_toy_instance >= 0)
        {
            audio_sound_gain(music_toy_instance, 0, 0);
            audio_sound_gain(music_toy_instance, music_gain_toy_theme, music_toy_in_ms);
        }
        music_toy_active = true;
        music_toy_stop_timer = 0;
    }
    else if (!_in_round && music_toy_active)
    {
        // The round ended: fade the theme out, then stop it
        if (music_toy_instance >= 0)
        {
            audio_sound_gain(music_toy_instance, 0, music_toy_out_ms);
        }
        music_toy_active = false;
        music_toy_stop_timer = music_toy_out_ms / 1000 + 0.1;
    }

    if (music_toy_stop_timer > 0)
    {
        music_toy_stop_timer -= _dt;
        if (music_toy_stop_timer <= 0)
        {
            if (music_toy_instance >= 0)
            {
                audio_stop_sound(music_toy_instance);
            }
            music_toy_instance = -1;
            music_toy_stop_timer = 0;
        }
    }
};

// Audio preferences live in their own small file, shared by normal and debug
// runs, so Reset Debug Save (which only touches the debug pet save) keeps them.
settings_file_name = "pocket_companion_settings.json";
settings_temp_name = "pocket_companion_settings.tmp";

settings_save = function()
{
    var _saved = false;
    try
    {
        var _json = json_stringify({ version: 1, music: music_enabled, sounds: sounds_enabled });
        var _buffer = buffer_create(string_byte_length(_json) + 1, buffer_fixed, 1);
        buffer_write(_buffer, buffer_string, _json);
        buffer_save(_buffer, settings_temp_name);
        buffer_delete(_buffer);
        if (file_exists(settings_temp_name))
        {
            if (file_exists(settings_file_name))
            {
                file_delete(settings_file_name);
            }
            _saved = file_rename(settings_temp_name, settings_file_name);
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: settings save failed: " + string(_error));
    }
    return _saved;
};

// Missing or unreadable settings leave both toggles on
settings_load = function()
{
    var _file = file_exists(settings_file_name) ? settings_file_name : settings_temp_name;
    if (!file_exists(_file))
    {
        return;
    }
    try
    {
        var _buffer = buffer_load(_file);
        if (buffer_exists(_buffer))
        {
            var _json = "";
            if (buffer_get_size(_buffer) > 0)
            {
                _json = buffer_read(_buffer, buffer_string);
            }
            buffer_delete(_buffer);
            var _data = json_parse(_json);
            if (is_struct(_data))
            {
                var _music  = _data[$ "music"];
                var _sounds = _data[$ "sounds"];
                if (!is_undefined(_music) && is_numeric(_music))
                {
                    music_enabled = (_music >= 0.5);
                }
                if (!is_undefined(_sounds) && is_numeric(_sounds))
                {
                    sounds_enabled = (_sounds >= 0.5);
                }
            }
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: settings could not be read: " + string(_error));
    }
};

// Audio panel (a small modal on the title screen)
audio_panel_open   = false;
audio_hover_row    = -1;    // 0 = Music, 1 = Sounds, -1 = none
audio_close_hover  = false;
audio_panel        = { x1: 460, y1: 196, x2: 820, y2: 476 };
audio_row_x1       = 484;
audio_row_x2       = 796;
audio_row_y        = [296, 360];   // centre of each toggle row
audio_row_half_h   = 26;
audio_close        = { x1: 560, y1: 412, x2: 720, y2: 456 };

// ---------------------------------------------------------------------------
// Local save (GameMaker's normal save area for this game)
// ---------------------------------------------------------------------------
save_version   = 2;         // 2 adds growth; version 1 saves still load
save_file_name = "pocket_companion_save.json";
save_temp_name = "pocket_companion_save.tmp";
if (debug_mode)
{
    // Debug runs (F6) use their own save, so testing extreme values or a
    // corrupt file never touches the normal save
    save_file_name = "pocket_companion_save_debug.json";
    save_temp_name = "pocket_companion_save_debug.tmp";
}
has_save       = false;     // true when a valid save exists on disk

autosave_interval = 10;     // seconds between saves while caring for Mochi
autosave_timer    = autosave_interval;

// Write the session to disk. Writes a temporary file first, then swaps it in,
// so a failed write cannot leave a half-written save behind.
save_game = function()
{
    var _data = {
        version:            save_version,
        fullness:           fullness,
        happiness:          happiness,
        energy:             energy,
        coins:              coins,
        toy_cooldown:       toy_cooldown_timer,
        free_meal_cooldown: free_meal_cooldown_timer,
        growth_seconds:     growth_seconds,
        adult_celebration_dismissed: adult_celebration_dismissed
    };

    var _saved = false;
    try
    {
        var _json = json_stringify(_data);
        var _buffer = buffer_create(string_byte_length(_json) + 1, buffer_fixed, 1);
        buffer_write(_buffer, buffer_string, _json);
        buffer_save(_buffer, save_temp_name);
        buffer_delete(_buffer);

        if (file_exists(save_temp_name))
        {
            if (file_exists(save_file_name))
            {
                file_delete(save_file_name);
            }
            _saved = file_rename(save_temp_name, save_file_name);
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: save failed: " + string(_error));
    }

    if (_saved)
    {
        has_save = true;
    }
    autosave_timer = autosave_interval;
    return _saved;
};

// Read a number from loaded save data, or undefined if missing or invalid
save_read_number = function(_data, _name, _min, _max)
{
    var _value = _data[$ _name];
    if (is_undefined(_value) || !is_numeric(_value) || is_nan(_value) || is_infinity(_value))
    {
        return undefined;
    }
    return clamp(_value, _min, _max);
};

// Load the save if it is valid. Returns true on success. On any problem the
// defaults set above stay in place, so the game is always playable.
load_game = function()
{
    var _file = save_file_name;
    if (!file_exists(_file))
    {
        // A save interrupted between writing and swapping leaves only the
        // temporary file behind
        _file = save_temp_name;
    }
    if (!file_exists(_file))
    {
        return false;
    }

    var _data = undefined;
    try
    {
        var _buffer = buffer_load(_file);
        if (buffer_exists(_buffer))
        {
            var _json = "";
            if (buffer_get_size(_buffer) > 0)
            {
                _json = buffer_read(_buffer, buffer_string);
            }
            buffer_delete(_buffer);
            _data = json_parse(_json);
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: save could not be read: " + string(_error));
        _data = undefined;
    }

    if (!is_struct(_data))
    {
        return false;
    }

    var _version   = save_read_number(_data, "version", 0, 1000000);
    var _fullness  = save_read_number(_data, "fullness", stat_min, stat_max);
    var _happiness = save_read_number(_data, "happiness", stat_min, stat_max);
    var _energy    = save_read_number(_data, "energy", stat_min, stat_max);
    var _coins     = save_read_number(_data, "coins", 0, 999999);
    var _toy_cd    = save_read_number(_data, "toy_cooldown", 0, toy_cooldown_seconds);
    var _meal_cd   = save_read_number(_data, "free_meal_cooldown", 0, free_meal_cooldown_seconds);

    // Optional growth fields: older saves (version 1) do not have them, so a
    // missing or unreadable value means Baby with no growth and no celebration
    var _growth    = save_read_number(_data, "growth_seconds", 0, growth_adult_seconds);
    var _dismissed = save_read_number(_data, "adult_celebration_dismissed", 0, 1);

    if (is_undefined(_version) || (_version != 1 && _version != save_version)
        || is_undefined(_fullness) || is_undefined(_happiness)
        || is_undefined(_energy) || is_undefined(_coins) || is_undefined(_toy_cd) || is_undefined(_meal_cd))
    {
        show_debug_message("Pocket Companion: save is invalid, starting fresh");
        return false;
    }

    fullness  = _fullness;
    happiness = _happiness;
    energy    = _energy;
    coins     = floor(_coins);
    toy_cooldown_timer       = _toy_cd;
    free_meal_cooldown_timer = _meal_cd;
    growth_seconds              = is_undefined(_growth) ? 0 : _growth;
    adult_celebration_dismissed = !is_undefined(_dismissed) && (_dismissed >= 0.5);
    pet_stage = growth_stage_names[growth_stage_index(growth_seconds)];
    return true;
};

// Fresh-game state: Baby with no growth, starting needs and coins, no
// cooldowns, and the Adult celebration not yet seen. Used on launch before
// loading, and by Reset Debug Save.
new_game_state = function()
{
    coins     = start_coins;
    fullness  = start_stat;
    happiness = start_stat;
    energy    = start_stat;
    toy_cooldown_timer       = 0;
    free_meal_cooldown_timer = 0;
    feed_cooldown_timer      = 0;
    pet_cooldown_timer       = 0;
    rest_cooldown_timer      = 0;
    growth_seconds              = 0;
    growth_blocked_need         = "";
    adult_celebration_dismissed = false;
    celebration_open            = false;
    food_menu_open              = false;
    pet_stage   = growth_stage_names[0];
    is_starving = false;
    reaction_text  = "";
    reaction_timer = 0;
    hop_timer      = 0;
    autosave_timer = autosave_interval;
};

// Load on launch. Needs, cooldowns and growth were frozen while closed.
new_game_state();
has_save = load_game();

// Audio preferences are loaded separately; music starts in the first Step
settings_load();
