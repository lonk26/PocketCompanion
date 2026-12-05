/// @description Initialize Pocket Companion

// ---------------------------------------------------------------------------
// Display: everything is drawn in GUI space on a fixed 1280 x 720 canvas.
// ---------------------------------------------------------------------------
gui_width  = 1280;
gui_height = 720;
display_set_gui_size(gui_width, gui_height);

// ---------------------------------------------------------------------------
// Screen state: "title", "instructions", "credits" or "care"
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
pet_amount       = 10;
rest_amount      = 20;
play_happiness   = 15;
play_energy_cost = 5;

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
    care: [
        { label: "Feed (" + string(feed_cost) + " coins)", action: "feed", x1: 890, y1: 370, x2: 1220, y2: 418 },
        { label: "Pet",  action: "pet",  x1: 890, y1: 428, x2: 1220, y2: 476 },
        { label: "Rest", action: "rest", x1: 890, y1: 486, x2: 1220, y2: 534 },
        { label: "Play", action: "play", x1: 890, y1: 544, x2: 1220, y2: 592 },
        { label: "Menu", action: "menu", x1: 890, y1: 610, x2: 1220, y2: 658 }
    ]
};
