/// @description Update Pocket Companion

// ---------------------------------------------------------------------------
// Frame-rate-independent time step, in seconds
// ---------------------------------------------------------------------------
var _dt = min(delta_time / 1000000, max_step_seconds);

anim_time     += _dt;
hop_timer      = max(0, hop_timer - _dt);
reaction_timer = max(0, reaction_timer - _dt);

// ---------------------------------------------------------------------------
// Hover: find the button under the mouse (GUI coordinates)
// ---------------------------------------------------------------------------
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _buttons = screen_buttons[$ game_state];

hover_action = "";
for (var _i = 0; _i < array_length(_buttons); _i++)
{
    var _b = _buttons[_i];
    if (point_in_rectangle(_mx, _my, _b.x1, _b.y1, _b.x2, _b.y2))
    {
        hover_action = _b.action;
        break;
    }
}

// ---------------------------------------------------------------------------
// Click: one action per mouse press
// ---------------------------------------------------------------------------
if (hover_action != "" && mouse_check_button_pressed(mb_left))
{
    var _state_before = game_state;

    switch (hover_action)
    {
        // --- Title menu ----------------------------------------------------
        case "start":
            game_state = "care";
            set_reaction(pet_name + " wiggles happily to see you!", "happy", true);
            break;

        case "instructions":
            game_state = "instructions";
            break;

        case "credits":
            game_state = "credits";
            break;

        case "quit":
            game_end();
            break;

        case "back":
            game_state = "title";
            break;

        // --- Care screen ---------------------------------------------------
        case "feed":
            if (fullness >= stat_max)
            {
                set_reaction(pet_name + " is already full. No need to spend coins!", "okay", false);
            }
            else if (coins < feed_cost)
            {
                set_reaction("Not enough coins! Feeding costs " + string(feed_cost) + " coins.", "sad", false);
            }
            else
            {
                coins   -= feed_cost;
                fullness = clamp(fullness + feed_amount, stat_min, stat_max);
                set_reaction("Nom nom! " + pet_name + " munches the snack happily.", "happy", true);
            }
            break;

        case "pet":
            happiness = clamp(happiness + pet_amount, stat_min, stat_max);
            set_reaction(pet_name + " leans into your hand and purrs.", "happy", true);
            break;

        case "rest":
            energy = clamp(energy + rest_amount, stat_min, stat_max);
            set_reaction(pet_name + " curls up for a cozy nap. Zzz...", "sleepy", false);
            break;

        case "play":
            happiness = clamp(happiness + play_happiness, stat_min, stat_max);
            energy    = clamp(energy - play_energy_cost, stat_min, stat_max);
            set_reaction(pet_name + " bounces around with joy!", "happy", true);
            break;

        case "menu":
            // Pet state is left untouched, so it is still there after Play
            game_state = "title";
            break;
    }

    // A new screen starts with nothing hovered until the next frame
    if (game_state != _state_before)
    {
        hover_action = "";
    }
}

// ---------------------------------------------------------------------------
// Gentle stat decline, only while the care screen is open
// ---------------------------------------------------------------------------
if (game_state == "care")
{
    fullness  = clamp(fullness  - fullness_decay  * _dt, stat_min, stat_max);
    happiness = clamp(happiness - happiness_decay * _dt, stat_min, stat_max);
    energy    = clamp(energy    - energy_decay    * _dt, stat_min, stat_max);
}

// ---------------------------------------------------------------------------
// Mood and idle message, based on the current stats
// ---------------------------------------------------------------------------
var _lowest  = min(fullness, happiness, energy);
var _average = (fullness + happiness + energy) / 3;

if (reaction_timer > 0)
{
    pet_mood = reaction_mood;
}
else if (energy < 25)
{
    pet_mood = "sleepy";
}
else if (_lowest < 30)
{
    pet_mood = "sad";
}
else if (_average >= 60)
{
    pet_mood = "happy";
}
else
{
    pet_mood = "okay";
}

if (fullness < 30)
{
    idle_text = pet_name + "'s tummy is rumbling... a snack would help.";
}
else if (energy < 30)
{
    idle_text = pet_name + " keeps yawning. Time for a rest?";
}
else if (happiness < 30)
{
    idle_text = pet_name + " looks a little lonely.";
}
else if (_average >= 60)
{
    idle_text = pet_name + " is cozy and content.";
}
else
{
    idle_text = pet_name + " is doing okay. A little care would be nice.";
}

// ---------------------------------------------------------------------------
// Hand cursor over buttons (only changed when needed)
// ---------------------------------------------------------------------------
var _want_hand = (hover_action != "");
if (_want_hand != cursor_is_hand)
{
    cursor_is_hand = _want_hand;
    window_set_cursor(_want_hand ? cr_handpoint : cr_default);
}
