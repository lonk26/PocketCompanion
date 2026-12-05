/// @description Update Pocket Companion

// ---------------------------------------------------------------------------
// Frame-rate-independent time step, in seconds
// ---------------------------------------------------------------------------
var _dt = min(delta_time / 1000000, max_step_seconds);

anim_time     += _dt;
hop_timer      = max(0, hop_timer - _dt);
reaction_timer = max(0, reaction_timer - _dt);

// Cooldowns keep counting on every screen, menus included, while the game
// is open. They are saved as "seconds left", so they pause while it is closed.
toy_cooldown_timer       = max(0, toy_cooldown_timer - _dt);
free_meal_cooldown_timer = max(0, free_meal_cooldown_timer - _dt);

// ---------------------------------------------------------------------------
// Button labels and availability that depend on the current state
// ---------------------------------------------------------------------------
screen_buttons.title[0].label = has_save ? "Continue" : "Play";

var _care_buttons = screen_buttons.care;
var _feed_button = _care_buttons[0];
if (coins >= feed_cost)
{
    // Paid feeding is always available when it can be afforded
    _feed_button.label   = "Feed (" + string(feed_cost) + " coins)";
    _feed_button.enabled = true;
}
else if (free_meal_cooldown_timer > 0)
{
    _feed_button.label   = "Free Meal in " + string(ceil(free_meal_cooldown_timer)) + "s";
    _feed_button.enabled = false;
}
else
{
    _feed_button.label   = "Free Basic Meal (+" + string(free_meal_amount) + ")";
    _feed_button.enabled = true;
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
// Hover: find the enabled button under the mouse (GUI coordinates)
// ---------------------------------------------------------------------------
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _buttons = screen_buttons[$ game_state];

hover_action = "";
for (var _i = 0; _i < array_length(_buttons); _i++)
{
    var _b = _buttons[_i];
    if ((_b[$ "enabled"] ?? true) && point_in_rectangle(_mx, _my, _b.x1, _b.y1, _b.x2, _b.y2))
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
var _save_now = false;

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
        // Play on a fresh install, Continue when a save was loaded. Either
        // way the session resumes in the care room with no active minigame.
        game_state = "care";
        if (has_save)
        {
            set_reaction(pet_name + " is happy you came back!", "happy", true);
        }
        else
        {
            set_reaction(pet_name + " wiggles happily to see you!", "happy", true);
        }
        autosave_timer = autosave_interval;
        break;

    case "instructions":
        game_state = "instructions";
        break;

    case "credits":
        game_state = "credits";
        break;

    case "quit":
        save_game();
        game_end();
        break;

    case "back":
        game_state = "title";
        break;

    // --- Care screen -------------------------------------------------------
    case "feed":
        if (fullness >= stat_max)
        {
            // No charge and no free-meal cooldown when already full
            set_reaction(pet_name + " is already full. No need to spend coins!", "okay", false);
        }
        else if (coins >= feed_cost)
        {
            coins   -= feed_cost;
            fullness = clamp(fullness + feed_amount, stat_min, stat_max);
            set_reaction("Nom nom! " + pet_name + " munches the snack happily.", "happy", true);
            _save_now = true;
        }
        else if (free_meal_cooldown_timer <= 0)
        {
            // Free basic meal, then a wait before the next one
            fullness = clamp(fullness + free_meal_amount, stat_min, stat_max);
            free_meal_cooldown_timer = free_meal_cooldown_seconds;
            set_reaction(pet_name + " enjoys a free basic meal. (+" + string(free_meal_amount) + " Fullness)", "happy", true);
            _save_now = true;
        }
        break;

    case "pet":
        happiness = clamp(happiness + pet_amount, stat_min, stat_max);
        set_reaction(pet_name + " leans into your hand and purrs.", "happy", true);
        _save_now = true;
        break;

    case "rest":
        energy = clamp(energy + rest_amount, stat_min, stat_max);
        set_reaction(pet_name + " curls up for a cozy nap. Zzz...", "sleepy", false);
        _save_now = true;
        break;

    case "play":
        game_state = "toy_ready";
        break;

    case "menu":
        // Pet state is kept for the session and saved to disk
        game_state = "title";
        _save_now = true;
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
    var _prev_mochi_x = toy_mochi_x;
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

    // Mochi's body as it is drawn this frame (position, scale, breathing, hop)
    update_pet_layout();

    // Move toys. A toy is caught as soon as it overlaps Mochi's body at any
    // height, and is a miss once it reaches the floor. The movement is split
    // into small sub-steps (toy and Mochi together) so a long frame cannot
    // skip past an overlap. A caught toy is removed at once, so it counts once.
    var _substep_size = toy_radius * 0.5;
    var _mochi_move   = abs(toy_mochi_x - _prev_mochi_x);
    for (var _t = array_length(toys) - 1; _t >= 0; _t--)
    {
        var _toy     = toys[_t];
        var _start_y = _toy.ty;
        var _fall    = _toy.speed * _dt;
        var _steps   = max(1, ceil(max(_fall, _mochi_move) / _substep_size));
        var _result  = "falling";

        for (var _sub = 1; _sub <= _steps; _sub++)
        {
            var _f      = _sub / _steps;
            var _sub_y  = _start_y + _fall * _f;
            var _body_x = lerp(_prev_mochi_x, toy_mochi_x, _f);
            if (toy_hits_pet(_toy.tx, _sub_y, _body_x))
            {
                _result = "caught";
                break;
            }
            if (_sub_y + toy_radius >= toy_ground_y)
            {
                _result = "missed";
                break;
            }
        }

        if (_result == "caught")
        {
            toy_score += 1;
            hop_timer = hop_duration;
            array_delete(toys, _t, 1);
        }
        else if (_result == "missed")
        {
            array_delete(toys, _t, 1);
        }
        else
        {
            _toy.ty    = _start_y + _fall;
            _toy.spin += 120 * _dt;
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
                _save_now = true;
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
    var _happiness_rate = happiness_decay;
    if (fullness <= 0)
    {
        _happiness_rate *= starving_happiness_multiplier;
    }
    fullness  = clamp(fullness  - fullness_decay * _dt, stat_min, stat_max);
    happiness = clamp(happiness - _happiness_rate * _dt, stat_min, stat_max);
    energy    = clamp(energy    - energy_decay   * _dt, stat_min, stat_max);

    // Periodic save so closing the window loses at most a few seconds
    autosave_timer -= _dt;
    if (autosave_timer <= 0)
    {
        _save_now = true;
    }
}

// Critical hunger: any feeding raises Fullness above 0 and clears it
is_starving = (fullness <= 0);

if (_save_now)
{
    save_game();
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
else if (is_starving)
{
    pet_mood = "hungry";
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

if (is_starving)
{
    idle_text = pet_name + " is starving! Feed " + pet_name + " right away.";
}
else if (fullness < 30)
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
// Mochi's drawn position for this frame (used by Draw GUI)
// ---------------------------------------------------------------------------
update_pet_layout();

// ---------------------------------------------------------------------------
// Hand cursor over buttons (only changed when needed)
// ---------------------------------------------------------------------------
var _want_hand = (hover_action != "");
if (_want_hand != cursor_is_hand)
{
    cursor_is_hand = _want_hand;
    window_set_cursor(_want_hand ? cr_handpoint : cr_default);
}
