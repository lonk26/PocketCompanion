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
pet_stage = "Baby";
coins     = 20;

stat_min  = 0;
stat_max  = 100;
fullness  = 75;
happiness = 75;
energy    = 75;

// Care action values
feed_cost        = 2;
feed_amount      = 20;
free_meal_amount = 10;      // offered instead of Feed when coins < feed_cost
pet_amount       = 10;
rest_amount      = 20;

// Gentle decline while the care screen is open, in points per second
fullness_decay  = 0.25;
happiness_decay = 0.20;
energy_decay    = 0.15;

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
pet_mood     = "happy";     // "happy", "okay", "sad" or "sleepy"
anim_time    = 0;           // seconds, drives idle breathing and blinking
hop_timer    = 0;           // seconds left in the current hop
hop_duration = 0.4;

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
toy_reward_coins     = 0;
toy_reward_happiness = 0;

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
        { label: "Quit",         action: "quit",         x1: 510, y1: 410, x2: 770, y2: 464 }
    ],
    instructions: [
        { label: "Back", action: "back", x1: 540, y1: 580, x2: 740, y2: 634 }
    ],
    credits: [
        { label: "Back", action: "back", x1: 540, y1: 580, x2: 740, y2: 634 }
    ],
    // Feed (index 0) and Play (index 3) labels are updated in Step
    care: [
        { label: "Feed (" + string(feed_cost) + " coins)", action: "feed", x1: 890, y1: 370, x2: 1220, y2: 418 },
        { label: "Pet",  action: "pet",  x1: 890, y1: 428, x2: 1220, y2: 476 },
        { label: "Rest", action: "rest", x1: 890, y1: 486, x2: 1220, y2: 534 },
        { label: "Play", action: "play", x1: 890, y1: 544, x2: 1220, y2: 592 },
        { label: "Menu", action: "menu", x1: 890, y1: 610, x2: 1220, y2: 658 }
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
