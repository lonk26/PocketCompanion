/// @description Update Pocket Companion

// ---------------------------------------------------------------------------
// Frame-rate-independent time step, in seconds
// ---------------------------------------------------------------------------
var _dt = min(delta_time / 1000000, max_step_seconds);

anim_time     += _dt;
hop_timer      = max(0, hop_timer - _dt);
reaction_timer = max(0, reaction_timer - _dt);

// The Toy Catch cooldown keeps counting on every screen, menus included
toy_cooldown_timer = max(0, toy_cooldown_timer - _dt);

// ---------------------------------------------------------------------------
// Care button labels that depend on the current state
// ---------------------------------------------------------------------------
var _care_buttons = screen_buttons.care;
if (coins < feed_cost)
{
    _care_buttons[0].label = "Free Basic Meal (+" + string(free_meal_amount) + ")";
}
else
{
    _care_buttons[0].label = "Feed (" + string(feed_cost) + " coins)";
}
if (toy_cooldown_timer > 0)
{
    _care_buttons[3].label = "Play (practice, " + string(ceil(toy_cooldown_timer)) + "s)";
}
else
{
    _care_buttons[3].label = "Play";
}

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
// Input: Escape leaves Toy Catch, otherwise one button action per mouse press
// ---------------------------------------------------------------------------
var _state_before = game_state;
var _action = "";

if (keyboard_check_pressed(vk_escape))
{
    switch (game_state)
    {
        case "toy_ready":   _action = "toy_cancel"; break;
        case "toy_play":    _action = "toy_quit";   break;
        case "toy_results": _action = "toy_done";   break;
    }
}

if (_action == "" && hover_action != "" && mouse_check_button_pressed(mb_left))
{
    _action = hover_action;
}

switch (_action)
{
    // --- Title menu --------------------------------------------------------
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

    // --- Care screen -------------------------------------------------------
    case "feed":
        if (fullness >= stat_max)
        {
            set_reaction(pet_name + " is already full. No need to spend coins!", "okay", false);
        }
        else if (coins < feed_cost)
        {
            // Free basic meal so Mochi never goes hungry for lack of coins
            fullness = clamp(fullness + free_meal_amount, stat_min, stat_max);
            set_reaction(pet_name + " enjoys a free basic meal. (+" + string(free_meal_amount) + " Fullness)", "happy", true);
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
        game_state = "toy_ready";
        break;

    case "menu":
        // Pet state is left untouched, so it is still there after Play
        game_state = "title";
        break;

    // --- Toy Catch ---------------------------------------------------------
    case "toy_start":
        // Practice or reward is decided here and never changes mid-round
        toy_is_practice      = (toy_cooldown_timer > 0);
        toy_score            = 0;
        toy_time_left        = toy_round_seconds;
        toy_elapsed          = 0;
        toy_spawn_timer      = 0.6;
        toy_spawned          = 0;
        toys                 = [];
        toy_mochi_x          = (toy_field_min + toy_field_max) / 2;
        toy_rewards_applied  = false;
        toy_reward_coins     = 0;
        toy_reward_happiness = 0;
        game_state = "toy_play";
        break;

    case "toy_cancel":
        game_state = "care";
        break;

    case "toy_quit":
        // Unfinished round: no rewards and no cooldown
        toys = [];
        game_state = "care";
        set_reaction("Round stopped early, so no rewards this time.", "okay", false);
        break;

    case "toy_done":
        game_state = "care";
        if (toy_reward_coins > 0)
        {
            set_reaction(pet_name + " had a blast! +" + string(toy_reward_coins) + " coins earned.", "happy", true);
        }
        else if (toy_is_practice)
        {
            set_reaction(pet_name + " enjoyed the practice round!", "happy", true);
        }
        else
        {
            set_reaction(pet_name + " wants to try again!", "okay", false);
        }
        break;
}

// A new screen starts with nothing hovered until the next frame
if (game_state != _state_before)
{
    hover_action = "";
}

// ---------------------------------------------------------------------------
// Toy Catch round update (only while a round is running)
// ---------------------------------------------------------------------------
if (game_state == "toy_play" && _state_before == "toy_play")
{
    toy_elapsed   += _dt;
    toy_time_left -= _dt;

    // Move Mochi with A/D or the arrow keys
    var _move = (keyboard_check(ord("D")) || keyboard_check(vk_right))
              - (keyboard_check(ord("A")) || keyboard_check(vk_left));
    toy_mochi_x = clamp(toy_mochi_x + _move * toy_mochi_speed * _dt, toy_field_min, toy_field_max);

    // Spawn toys: a few easy ones first, then a slightly faster pace
    toy_spawn_timer -= _dt;
    if (toy_spawn_timer <= 0 && toy_time_left > 0)
    {
        var _progress = clamp(toy_elapsed / toy_round_seconds, 0, 1);
        var _easy  = (toy_spawned < toy_easy_count);
        var _speed = toy_easy_speed;
        var _tx    = clamp(toy_mochi_x + random_range(-toy_easy_offset, toy_easy_offset), toy_field_min, toy_field_max);
        if (!_easy)
        {
            _speed = lerp(toy_speed_start, toy_speed_end, _progress) * random_range(0.9, 1.1);
            _tx    = random_range(toy_field_min, toy_field_max);
        }
        array_push(toys, { tx: _tx, ty: toy_spawn_y, speed: _speed, kind: irandom(2), spin: random(360) });
        toy_spawned += 1;
        toy_spawn_timer = _easy ? toy_easy_interval : lerp(toy_interval_start, toy_interval_end, _progress);
    }

    // Move toys; a toy is caught when it crosses the top of Mochi's body
    // this frame while above Mochi (checked as a crossing, so a long frame
    // cannot skip over the catch line)
    var _catch_line = toy_ground_y - 2 * 74 * toy_mochi_scale;
    var _catch_half = 90 * toy_mochi_scale + toy_radius * 0.5;
    for (var _t = array_length(toys) - 1; _t >= 0; _t--)
    {
        var _toy = toys[_t];
        var _prev_bottom = _toy.ty + toy_radius;
        _toy.ty   += _toy.speed * _dt;
        _toy.spin += 120 * _dt;
        var _bottom = _toy.ty + toy_radius;

        if (_prev_bottom < _catch_line && _bottom >= _catch_line && abs(_toy.tx - toy_mochi_x) <= _catch_half)
        {
            toy_score += 1;
            hop_timer = hop_duration;
            array_delete(toys, _t, 1);
        }
        else if (_toy.ty - toy_radius > gui_height)
        {
            array_delete(toys, _t, 1);
        }
    }

    // End of round: rewards are applied exactly once, here
    if (toy_time_left <= 0)
    {
        toy_time_left = 0;
        toys = [];
        game_state = "toy_results";
        hover_action = "";

        if (!toy_rewards_applied)
        {
            toy_rewards_applied = true;
            if (!toy_is_practice && toy_score > 0)
            {
                toy_reward_coins = min(toy_score * toy_coins_per_toy, toy_coin_cap);
                var _happiness_before = happiness;
                happiness = clamp(happiness + min(toy_score * toy_happiness_per_toy, toy_happiness_cap), stat_min, stat_max);
                toy_reward_happiness = happiness - _happiness_before;
                coins += toy_reward_coins;
                toy_cooldown_timer = toy_cooldown_seconds;
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Gentle stat decline, only while the care screen is open
// (paused on the menus and during Toy Catch)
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

if (game_state == "toy_ready" || game_state == "toy_play" || game_state == "toy_results")
{
    pet_mood = "happy";
}
else if (reaction_timer > 0)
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
