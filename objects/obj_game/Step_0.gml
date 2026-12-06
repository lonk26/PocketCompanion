/// @description Update Pocket Companion

// ---------------------------------------------------------------------------
// Frame-rate-independent time step, in seconds
// ---------------------------------------------------------------------------
var _dt = min(delta_time / 1000000, max_step_seconds);

anim_time += _dt;

// Care timers stand still while the Save & Quit / Save & Return prompt is open
if (!leave_prompt_open)
{
    hop_timer      = max(0, hop_timer - _dt);
    reaction_timer = max(0, reaction_timer - _dt);

    // Cooldowns keep counting on every screen, menus included, while the game
    // is open. They are saved as "seconds left", so they pause while it is closed.
    toy_cooldown_timer       = max(0, toy_cooldown_timer - _dt);
    free_meal_cooldown_timer = max(0, free_meal_cooldown_timer - _dt);
    // Short care cooldowns (not saved)
    feed_cooldown_timer = max(0, feed_cooldown_timer - _dt);
    pet_cooldown_timer  = max(0, pet_cooldown_timer  - _dt);
    rest_cooldown_timer = max(0, rest_cooldown_timer - _dt);
}
save_message_timer = max(0, save_message_timer - _dt);

// ---------------------------------------------------------------------------
// Button labels and availability that depend on the current state
// ---------------------------------------------------------------------------

var _care_buttons = screen_buttons.care;
var _feed_button = _care_buttons[0];
if (coins >= feed_cost)
{
    // Chicken Bites whenever they can be afforded, after a short wait
    if (feed_cooldown_timer > 0)
    {
        _feed_button.label   = food_paid_name + " (" + string(ceil(feed_cooldown_timer)) + "s)";
        _feed_button.enabled = false;
    }
    else
    {
        _feed_button.label   = food_paid_name + " (" + string(feed_cost) + " coins)";
        _feed_button.enabled = true;
    }
}
else if (free_meal_cooldown_timer > 0)
{
    _feed_button.label   = food_free_name + " in " + string(ceil(free_meal_cooldown_timer)) + "s";
    _feed_button.enabled = false;
}
else
{
    _feed_button.label   = food_free_name + " (+" + string(free_meal_amount) + ")";
    _feed_button.enabled = true;
}
_care_buttons[1].label   = (pet_cooldown_timer > 0) ? "Pet (" + string(ceil(pet_cooldown_timer)) + "s)" : "Pet";
_care_buttons[1].enabled = (pet_cooldown_timer <= 0);
_care_buttons[2].label   = (rest_cooldown_timer > 0) ? "Rest (" + string(ceil(rest_cooldown_timer)) + "s)" : "Rest";
_care_buttons[2].enabled = (rest_cooldown_timer <= 0);
if (toy_cooldown_timer > 0)
{
    _care_buttons[3].label = "Play (practice, " + string(ceil(toy_cooldown_timer)) + "s)";
}
else
{
    _care_buttons[3].label = "Play";
}
// Mute Music follows the same Music setting as the Audio menu switch
for (var _mb = 0; _mb < array_length(_care_buttons); _mb++)
{
    if (_care_buttons[_mb].action == "music_toggle")
    {
        _care_buttons[_mb].label = music_enabled ? "Mute Music" : "Unmute Music";
    }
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

// The one-time Adult celebration shows on the care screen until dismissed
// (also right after Continue, if the save reached Adult but was not dismissed)
celebration_open = (game_state == "care"
    && growth_stage_index(growth_seconds) == 2
    && !adult_celebration_dismissed);

// While the Test Stats panel is open it takes all input, so nothing clicks
// through to the care controls underneath
var _modal = (debug_mode && debug_panel_open);

if (leave_prompt_open)
{
    // Save & Quit (or Save & Return) / ... Without Saving / Cancel. The prompt
    // takes all input, so nothing behind it can be clicked.
    hover_action = "";
    leave_prompt_hover = -1;
    for (var _lb = 0; _lb < array_length(leave_buttons); _lb++)
    {
        var _lbtn = leave_buttons[_lb];
        if (point_in_rectangle(_mx, _my, _lbtn.x1, _lbtn.y1, _lbtn.x2, _lbtn.y2))
        {
            leave_prompt_hover = _lb;
            hover_action = "leave_prompt";   // hand cursor
            break;
        }
    }

    var _leave_choice = "";
    if (keyboard_check_pressed(vk_escape))
    {
        _leave_choice = "cancel";
    }
    else if (leave_prompt_hover >= 0 && mouse_check_button_pressed(mb_left))
    {
        _leave_choice = leave_buttons[leave_prompt_hover].choice;
    }

    switch (_leave_choice)
    {
        case "save":
            if (save_game())
            {
                leave_now(leave_prompt_kind);
            }
            else
            {
                // Stay in the game: the player can retry or leave without saving
                leave_prompt_error = true;
                show_save_message("Save failed. Your last save was kept.", false);
            }
            break;

        case "discard":
            // Nothing is written; the profile's last save stays as it was
            leave_now(leave_prompt_kind);
            break;

        case "cancel":
            leave_prompt_open  = false;
            leave_prompt_error = false;
            break;
    }
    if (!leave_prompt_open)
    {
        hover_action = "";
        leave_prompt_hover = -1;
    }
}
else if (_modal)
{
    hover_action = "";
    debug_hover_index = -1;
    // The reset confirmation replaces the sliders and buttons while it shows
    var _dbg_list = debug_reset_confirm ? debug_confirm_buttons : debug_buttons;
    for (var _d = 0; _d < array_length(_dbg_list); _d++)
    {
        var _db = _dbg_list[_d];
        if (point_in_rectangle(_mx, _my, _db.x1, _db.y1, _db.x2, _db.y2))
        {
            debug_hover_index = _d;
            break;
        }
    }

    var _over_track = -1;
    for (var _row = 0; _row < 3 && !debug_reset_confirm; _row++)
    {
        var _track_y = debug_label_y[_row] + 40;
        if (point_in_rectangle(_mx, _my, debug_track_x1 - 12, _track_y - 16, debug_track_x2 + 12, _track_y + 16))
        {
            _over_track = _row;
        }
    }

    if (keyboard_check_pressed(vk_escape))
    {
        if (debug_reset_confirm)
        {
            // Same as Keep Save: back to the sliders
            debug_reset_confirm = false;
        }
        else
        {
            // Same as Cancel
            debug_panel_open = false;
            debug_drag_row = -1;
        }
    }
    else if (mouse_check_button_pressed(mb_left))
    {
        if (debug_hover_index >= 0)
        {
            var _pressed = _dbg_list[debug_hover_index];
            switch (_pressed.action)
            {
                case "dbg_minus":
                    debug_values[_pressed.row] = max(0, debug_values[_pressed.row] - 1);
                    break;

                case "dbg_plus":
                    debug_values[_pressed.row] = min(100, debug_values[_pressed.row] + 1);
                    break;

                case "dbg_apply":
                    // Write straight into the real stats that the care logic,
                    // the starving check and saving all read
                    fullness  = clamp(debug_values[0], stat_min, stat_max);
                    happiness = clamp(debug_values[1], stat_min, stat_max);
                    energy    = clamp(debug_values[2], stat_min, stat_max);
                    debug_panel_open = false;
                    debug_drag_row = -1;
                    _save_now = true;
                    break;

                case "dbg_cancel":
                    // Discard the working copy; real stats are untouched
                    debug_panel_open = false;
                    debug_drag_row = -1;
                    break;

                case "dbg_reset":
                    // Ask first; nothing changes until Yes, Reset
                    if (debug_mode)
                    {
                        debug_reset_confirm = true;
                        debug_drag_row = -1;
                    }
                    break;

                case "dbg_reset_no":
                    debug_reset_confirm = false;
                    break;

                case "dbg_reset_yes":
                    // Debug runs only, and only ever the open debug profile's
                    // file (pocket_companion_debug_profile_<id>.json). This
                    // confirmed reset is written right away, so the old Adult
                    // state is replaced on disk.
                    debug_reset_confirm = false;
                    if (debug_mode && profile_active
                        && string_pos("pocket_companion_debug_", save_file_name) == 1)
                    {
                        new_game_state();
                        debug_values = [start_stat, start_stat, start_stat];
                        debug_panel_open = false;
                        debug_drag_row = -1;
                        if (save_game())
                        {
                            show_save_message("Game saved", true);
                        }
                        else
                        {
                            show_save_message("Save failed. Your last save was kept.", false);
                        }
                        set_reaction("Debug save reset. " + pet_name + " is a Baby again!", "happy", true);
                        show_debug_message("Pocket Companion: debug save reset to a new game");
                    }
                    break;
            }
        }
        else if (_over_track >= 0)
        {
            debug_drag_row = _over_track;
        }
    }

    // Dragging a slider sets a whole number from 0 to 100
    if (debug_panel_open && debug_drag_row >= 0)
    {
        if (mouse_check_button(mb_left))
        {
            var _fraction = clamp((_mx - debug_track_x1) / (debug_track_x2 - debug_track_x1), 0, 1);
            debug_values[debug_drag_row] = round(_fraction * 100);
        }
        else
        {
            debug_drag_row = -1;
        }
    }

    // Hand cursor over panel controls
    if (debug_panel_open && (debug_hover_index >= 0 || _over_track >= 0 || debug_drag_row >= 0))
    {
        hover_action = "debug_panel";
    }
}
else if (food_menu_open && game_state == "care")
{
    // The Food Menu takes all input, so nothing clicks through to the care
    // controls underneath. Only foods that can be eaten right now are hovered.
    hover_action = "";
    food_menu_hover = -1;
    for (var _fi = 0; _fi < array_length(foods); _fi++)
    {
        var _row_y1 = food_menu_row_y + _fi * (food_menu_row_h + food_menu_row_gap);
        if (point_in_rectangle(_mx, _my, food_menu_row_x1, _row_y1, food_menu_row_x2, _row_y1 + food_menu_row_h)
            && food_block_reason(foods[_fi]) == "")
        {
            food_menu_hover = _fi;
            hover_action = "food_menu_row";   // hand cursor
        }
    }
    var _fmc = food_menu_close;
    food_menu_close_hover = point_in_rectangle(_mx, _my, _fmc.x1, _fmc.y1, _fmc.x2, _fmc.y2);
    if (food_menu_close_hover)
    {
        hover_action = "food_menu_close";
    }

    if (keyboard_check_pressed(vk_escape))
    {
        food_menu_open = false;
    }
    else if (mouse_check_button_pressed(mb_left))
    {
        if (food_menu_close_hover)
        {
            food_menu_open = false;
        }
        else if (food_menu_hover >= 0)
        {
            // Buy and eat at once, then close so the eating reaction shows.
            // The reason is checked again right before paying.
            var _menu_food = foods[food_menu_hover];
            if (food_block_reason(_menu_food) == "")
            {
                food_eat(_menu_food);
                food_menu_open = false;
                _save_now = true;
            }
        }
    }
    if (!food_menu_open)
    {
        hover_action = "";
        food_menu_hover = -1;
        food_menu_close_hover = false;
    }
}
else if (decor_open && game_state == "care")
{
    // The Decor Shop works like the Food Menu: it takes all input, so the
    // care controls behind it cannot be clicked. Only cards that can do
    // something (Buy & Equip, or Equip) are hovered.
    hover_action = "";
    decor_hover = -1;
    for (var _di = 0; _di < array_length(rugs); _di++)
    {
        var _card_y1 = food_menu_row_y + _di * (food_menu_row_h + food_menu_row_gap);
        var _card_state = rug_shop_state(_di);
        if (point_in_rectangle(_mx, _my, food_menu_row_x1, _card_y1, food_menu_row_x2, _card_y1 + food_menu_row_h)
            && (_card_state == "buy" || _card_state == "equip"))
        {
            decor_hover = _di;
            hover_action = "decor_card";   // hand cursor
        }
    }
    var _dcl = food_menu_close;
    decor_close_hover = point_in_rectangle(_mx, _my, _dcl.x1, _dcl.y1, _dcl.x2, _dcl.y2);
    if (decor_close_hover)
    {
        hover_action = "decor_close";
    }

    if (keyboard_check_pressed(vk_escape))
    {
        decor_open = false;
    }
    else if (mouse_check_button_pressed(mb_left))
    {
        if (decor_close_hover)
        {
            decor_open = false;
        }
        else if (decor_hover >= 0)
        {
            // Checked again right before paying, so the price is only ever
            // taken once and only when the coins are there
            var _rug_pick  = decor_hover;
            var _pick_state = rug_shop_state(_rug_pick);
            if (_pick_state == "buy")
            {
                coins -= rugs[_rug_pick].cost;
                rug_owned[_rug_pick] = true;
                rug_equipped = _rug_pick;
                set_reaction(pet_name + " loves the new " + rugs[_rug_pick].name + "!", "happy", true);
                _save_now = true;     // coins, ownership and the equipped rug together
                decor_open = false;   // close so the new rug shows in the room
            }
            else if (_pick_state == "equip")
            {
                rug_equipped = _rug_pick;
                set_reaction(pet_name + " settles onto the " + rugs[_rug_pick].name + ".", "happy", false);
                _save_now = true;
                decor_open = false;
            }
        }
    }
    if (!decor_open)
    {
        hover_action = "";
        decor_hover = -1;
        decor_close_hover = false;
    }
}else if (audio_panel_open && game_state == "title")
{
    // The audio panel takes all input, so the title buttons cannot be
    // clicked behind it. Each row toggles one setting.
    hover_action = "";
    audio_hover_row = -1;
    for (var _ar = 0; _ar < 2; _ar++)
    {
        if (point_in_rectangle(_mx, _my, audio_row_x1, audio_row_y[_ar] - audio_row_half_h,
                               audio_row_x2, audio_row_y[_ar] + audio_row_half_h))
        {
            audio_hover_row = _ar;
            hover_action = "audio_row";       // hand cursor
        }
    }
    var _ac = audio_close;
    audio_close_hover = point_in_rectangle(_mx, _my, _ac.x1, _ac.y1, _ac.x2, _ac.y2);
    if (audio_close_hover)
    {
        hover_action = "audio_close";
    }

    if (keyboard_check_pressed(vk_escape))
    {
        audio_panel_open = false;
    }
    else if (mouse_check_button_pressed(mb_left))
    {
        if (audio_close_hover)
        {
            audio_panel_open = false;
        }
        else if (audio_hover_row == 0)
        {
            // update_music (below) starts or stops both themes this frame
            music_enabled = !music_enabled;
            settings_save();
        }
        else if (audio_hover_row == 1)
        {
            sounds_enabled = !sounds_enabled;
            settings_save();
            // A short preview so the player hears that Sounds is on
            play_sfx(snd_pet_chime, sfx_gain_chime, 0);
        }
    }
    if (!audio_panel_open)
    {
        hover_action = "";
        audio_hover_row = -1;
        audio_close_hover = false;
    }
}
else if (celebration_open)
{
    // The celebration also takes all input; only Keep Playing works
    hover_action = "";
    celebration_hover_index = -1;
    for (var _c = 0; _c < array_length(celebration_buttons); _c++)
    {
        var _cb = celebration_buttons[_c];
        if (point_in_rectangle(_mx, _my, _cb.x1, _cb.y1, _cb.x2, _cb.y2))
        {
            celebration_hover_index = _c;
            hover_action = "celebration";   // hand cursor
            break;
        }
    }

    if (celebration_hover_index >= 0 && mouse_check_button_pressed(mb_left)
        && celebration_buttons[celebration_hover_index].action == "grow_dismiss")
    {
        adult_celebration_dismissed = true;
        celebration_open = false;
        hover_action = "";
        set_reaction(pet_name + " is all grown up and ready for more fun!", "happy", true);
        _save_now = true;
    }
}
else if (game_state == "profiles")
{
    // Choose Profile screen, with the New Profile name box on top while open
    hover_action = "";
    profile_hover = -1;
    profile_button_hover = "";

    if (profile_naming)
    {
        // keyboard_string collects typing (and handles Backspace and key
        // repeat). Only letters, digits, spaces, - and ' are kept, up to
        // profile_name_max characters.
        var _typed = keyboard_string;
        var _clean = "";
        for (var _ci = 1; _ci <= string_length(_typed); _ci++)
        {
            var _ch = string_char_at(_typed, _ci);
            var _code = ord(_ch);
            var _allowed = (_code >= ord("A") && _code <= ord("Z"))
                        || (_code >= ord("a") && _code <= ord("z"))
                        || (_code >= ord("0") && _code <= ord("9"))
                        || _ch == " " || _ch == "-" || _ch == "'";
            if (_allowed && string_length(_clean) < profile_name_max)
            {
                _clean += _ch;
            }
        }
        profile_new_name = _clean;
        if (keyboard_string != _clean)
        {
            keyboard_string = _clean;
        }

        var _trimmed_name = string_trim(profile_new_name);
        var _pcb = profile_create_button;
        var _pxb = profile_cancel_button;
        if (_trimmed_name != "" && point_in_rectangle(_mx, _my, _pcb.x1, _pcb.y1, _pcb.x2, _pcb.y2))
        {
            profile_button_hover = "create";
        }
        else if (point_in_rectangle(_mx, _my, _pxb.x1, _pxb.y1, _pxb.x2, _pxb.y2))
        {
            profile_button_hover = "cancel";
        }
        if (profile_button_hover != "")
        {
            hover_action = "profile_ui";   // hand cursor
        }

        var _click = mouse_check_button_pressed(mb_left);
        if (keyboard_check_pressed(vk_escape) || (_click && profile_button_hover == "cancel"))
        {
            profile_naming = false;
            profile_message = "";
            keyboard_string = "";
        }
        else if (_trimmed_name != "" && (keyboard_check_pressed(vk_enter) || (_click && profile_button_hover == "create")))
        {
            if (profile_create(_trimmed_name))
            {
                profile_naming = false;
                profile_message = "";
                keyboard_string = "";
            }
            else
            {
                profile_message = "Could not create the profile. Please try again.";
            }
        }
    }
    else if (profile_deleting)
    {
        // Delete confirmation. Cancel is the default: Esc or Enter cancel,
        // and only a click on Delete Profile deletes.
        var _dcb = profile_del_cancel_button;
        var _dyb = profile_del_yes_button;
        if (point_in_rectangle(_mx, _my, _dcb.x1, _dcb.y1, _dcb.x2, _dcb.y2))
        {
            profile_button_hover = "del_cancel";
            hover_action = "profile_ui";
        }
        else if (point_in_rectangle(_mx, _my, _dyb.x1, _dyb.y1, _dyb.x2, _dyb.y2))
        {
            profile_button_hover = "del_yes";
            hover_action = "profile_ui";
        }

        var _del_click = mouse_check_button_pressed(mb_left);
        if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_enter)
            || (_del_click && profile_button_hover == "del_cancel")
            || profile_selected < 0 || profile_selected >= array_length(profile_rows))
        {
            profile_deleting = false;
        }
        else if (_del_click && profile_button_hover == "del_yes")
        {
            profile_deleting = false;
            var _del_name  = profile_rows[profile_selected].name;
            var _del_error = profile_delete(profile_rows[profile_selected].id);
            // The list is rebuilt from what is saved, success or not
            profiles_refresh();
            profile_message = (_del_error == "") ? "\"" + _del_name + "\" was deleted." : _del_error;
        }
        if (!profile_deleting)
        {
            hover_action = "";
            profile_button_hover = "";
        }
    }
    else
    {
        var _row_count = array_length(profile_rows);
        if (profile_selected >= _row_count)
        {
            profile_selected = -1;
        }
        var _sel_ok = (profile_selected >= 0) && profile_rows[profile_selected].ok;
        for (var _pr = 0; _pr < _row_count; _pr++)
        {
            var _card_top = profile_card_y + _pr * (profile_card_h + profile_card_gap);
            if (point_in_rectangle(_mx, _my, profile_card_x1, _card_top, profile_card_x2, _card_top + profile_card_h))
            {
                profile_hover = _pr;
                hover_action = "profile_ui";
                break;
            }
        }
        // Load needs a readable selected profile; Delete any selected profile
        var _pf_hits = [
            { name: "load",   r: profile_load_button,   on: _sel_ok },
            { name: "new",    r: profile_new_button,    on: true },
            { name: "back",   r: profile_back_button,   on: true },
            { name: "delete", r: profile_delete_button, on: (profile_selected >= 0) }
        ];
        for (var _ph = 0; _ph < array_length(_pf_hits); _ph++)
        {
            var _phr = _pf_hits[_ph].r;
            if (_pf_hits[_ph].on && point_in_rectangle(_mx, _my, _phr.x1, _phr.y1, _phr.x2, _phr.y2))
            {
                profile_button_hover = _pf_hits[_ph].name;
                hover_action = "profile_ui";
                break;
            }
        }

        var _pf_click = mouse_check_button_pressed(mb_left);
        if (keyboard_check_pressed(vk_escape))
        {
            game_state = "title";
        }
        else if ((_pf_click && profile_button_hover == "load") || (_sel_ok && keyboard_check_pressed(vk_enter)))
        {
            var _pick = profile_rows[profile_selected];
            if (!profile_open(_pick.id, _pick.name))
            {
                profile_message = "\"" + _pick.name + "\" could not be loaded.";
            }
        }
        else if (_pf_click)
        {
            if (profile_hover >= 0)
            {
                // Clicking a card only selects it
                profile_selected = profile_hover;
                profile_message = "";
            }
            else if (profile_button_hover == "delete")
            {
                profile_deleting = true;
                profile_message = "";
                hover_action = "";
            }
            else if (profile_button_hover == "new")
            {
                if (_row_count >= profile_max)
                {
                    profile_message = "You can have up to " + string(profile_max) + " profiles.";
                }
                else
                {
                    profile_naming = true;
                    profile_new_name = "";
                    profile_message = "";
                    keyboard_string = "";
                }
            }
            else if (profile_button_hover == "back")
            {
                game_state = "title";
            }
        }
    }
}
else
{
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
}

switch (_action)
{
    // --- Title menu --------------------------------------------------------
    case "start":
        // Play opens Choose Profile; each profile is read fresh from disk
        profiles_refresh();
        profile_message = "";
        profile_naming = false;
        profile_deleting = false;
        game_state = "profiles";
        break;

    case "instructions":
        game_state = "instructions";
        break;

    case "credits":
        game_state = "credits";
        break;

    case "quit":
        // Title screen: no profile is open here, so there is nothing to save
        game_end();
        break;

    case "back":
        game_state = "title";
        break;

    case "music_toggle":
        // Same setting as the Audio menu's Music switch, saved the same way.
        // update_music (below) silences both themes at once, or brings the
        // room theme back with its 1-second fade.
        music_enabled = !music_enabled;
        settings_save();
        break;

    case "audio_open":
        audio_panel_open = true;
        audio_hover_row = -1;
        audio_close_hover = false;
        break;

    // --- Care screen -------------------------------------------------------
    case "feed":
        if (fullness >= stat_max)
        {
            // No charge and no free-meal cooldown when already full
            set_reaction(pet_name + " is already full. No need to spend coins!", "okay", false);
        }
        else
        {
            // Quick feed: Chicken Bites when affordable, Plain Kibble below
            // feed_cost coins. The button is disabled during either wait, and
            // food_block_reason repeats the check so a repeat click never
            // gets through.
            var _quick_food = foods[(coins >= feed_cost) ? 1 : 0];
            if (food_block_reason(_quick_food) == "")
            {
                food_eat(_quick_food);
                _save_now = true;
            }
        }
        break;

    case "decor_open":
        decor_open = true;
        decor_hover = -1;
        decor_close_hover = false;
        break;

    case "food_menu":
        food_menu_open = true;
        food_menu_hover = -1;
        food_menu_close_hover = false;
        break;

    case "pet":
        if (pet_cooldown_timer > 0)
        {
            break;
        }
        if (happiness >= stat_max)
        {
            // Nothing to gain, so no wait starts
            set_reaction(pet_name + " is already as happy as can be!", "okay", false);
        }
        else
        {
            happiness = clamp(happiness + pet_amount, stat_min, stat_max);
            pet_cooldown_timer = care_cooldown_seconds;
            set_reaction(pet_name + " leans into your hand and purrs.", "loved", false);
            play_sfx(snd_pet_chime, sfx_gain_chime, 0);
            _save_now = true;
        }
        break;

    case "rest":
        if (rest_cooldown_timer > 0)
        {
            break;
        }
        if (energy >= stat_max)
        {
            // Nothing to gain, so no wait starts
            set_reaction(pet_name + " is full of energy and doesn't want a nap.", "okay", false);
        }
        else
        {
            energy = clamp(energy + rest_amount, stat_min, stat_max);
            rest_cooldown_timer = care_cooldown_seconds;
            set_reaction(pet_name + " settles down for a cozy nap. Zzz...", "resting", false);
            play_sfx(snd_rest_tone, sfx_gain_rest, 0);
            _save_now = true;
        }
        break;

    case "play":
        game_state = "toy_ready";
        break;

    case "dbg_open":
        // The button only exists in debug runs; checked again here anyway
        if (debug_mode)
        {
            debug_panel_open = true;
            debug_reset_confirm = false;
            debug_values = [round(fullness), round(happiness), round(energy)];
            debug_drag_row = -1;
            debug_hover_index = -1;
        }
        break;

    case "save_game":
        // The only way progress reaches the disk during play
        if (save_game())
        {
            show_save_message("Game saved", true);
        }
        else
        {
            show_save_message("Save failed. Your last save was kept.", false);
        }
        break;

    case "profiles":
    case "care_quit":
        // With unsaved changes, ask first; otherwise leave straight away
        var _leave_kind = (_action == "care_quit") ? "quit" : "profiles";
        if (unsaved_changes || state_signature() != saved_signature)
        {
            unsaved_changes    = true;
            leave_prompt_open  = true;
            leave_prompt_kind  = _leave_kind;
            leave_prompt_error = false;
            leave_prompt_hover = -1;
        }
        else
        {
            leave_now(_leave_kind);
        }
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
        toy_coins_before     = coins;
        toy_coins_after      = coins;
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
            play_sfx(snd_toy_pop, sfx_gain_pop, 0.08);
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

            // The capped payout is calculated once, here. The same value is
            // added to the balance, shown on the results screen and used in
            // Mochi's reaction. Practice and zero-catch rounds pay nothing;
            // abandoned rounds never reach this point.
            var _payout_coins = 0;
            if (!toy_is_practice && toy_score > 0)
            {
                _payout_coins = min(toy_score * toy_coins_per_toy, toy_coin_cap);
            }
            toy_reward_coins      = _payout_coins;
            toy_coins_before      = coins;
            coins                 = toy_coins_before + _payout_coins;
            toy_coins_after       = coins;

            if (_payout_coins > 0)
            {
                var _happiness_before = happiness;
                happiness = clamp(happiness + min(toy_score * toy_happiness_per_toy, toy_happiness_cap), stat_min, stat_max);
                toy_reward_happiness = happiness - _happiness_before;   // actual increase
                toy_cooldown_timer = toy_cooldown_seconds;
                play_sfx(snd_reward_chime, sfx_gain_reward, 0);
                _save_now = true;
            }

            show_debug_message("Toy Catch payout: caught " + string(toy_score)
                + ", practice " + string(toy_is_practice)
                + ", coins " + string(toy_coins_before) + " -> " + string(toy_coins_after)
                + " (+" + string(_payout_coins) + ")");
        }
    }
}

// ---------------------------------------------------------------------------
// Gentle stat decline, only while the care screen is open
// (paused on the menus, during Toy Catch, while Test Stats, the Food Menu or the
// Decor Shop is open and during the Adult celebration)
// ---------------------------------------------------------------------------
var _care_running = (game_state == "care" && !debug_panel_open && !celebration_open && !food_menu_open && !decor_open
    && !leave_prompt_open);
if (_care_running)
{
    var _happiness_rate = happiness_decay;
    if (fullness <= 0)
    {
        _happiness_rate *= starving_happiness_multiplier;
    }
    fullness  = clamp(fullness  - fullness_decay * _dt, stat_min, stat_max);
    happiness = clamp(happiness - _happiness_rate * _dt, stat_min, stat_max);
    energy    = clamp(energy    - energy_decay   * _dt, stat_min, stat_max);
}

// ---------------------------------------------------------------------------
// Growth: qualifying care time counts only while the care screen is running
// and every need is at least growth_min_stat. Low needs pause growth (nothing
// is taken away) and name the lowest need for the care panel.
// ---------------------------------------------------------------------------
growth_blocked_need = "";
var _stage_before = growth_stage_index(growth_seconds);
if (_care_running && _stage_before < 2)
{
    var _need_names  = ["Fullness", "Happiness", "Energy"];
    var _need_values = [fullness, happiness, energy];
    var _low = -1;
    for (var _k = 0; _k < 3; _k++)
    {
        if (_need_values[_k] < growth_min_stat && (_low == -1 || _need_values[_k] < _need_values[_low]))
        {
            _low = _k;
        }
    }

    if (_low >= 0)
    {
        growth_blocked_need = _need_names[_low];
    }
    else
    {
        growth_seconds = min(growth_seconds + _dt, growth_adult_seconds);
    }

    var _stage_after = growth_stage_index(growth_seconds);
    if (_stage_after != _stage_before)
    {
        _save_now = true;
        hop_timer = hop_duration;
        if (_stage_after == 1)
        {
            set_reaction(pet_name + " grew into a Juvenile! Keep caring to help " + pet_name + " grow up.", "happy", false);
            reaction_timer = 4;
        }
        else
        {
            // Adult: the one-time celebration opens from the next frame
            celebration_open = !adult_celebration_dismissed;
            play_sfx(snd_grow_sting, sfx_gain_sting, 0);
        }
    }
}
pet_stage = growth_stage_names[growth_stage_index(growth_seconds)];

// Critical hunger: any feeding raises Fullness above 0 and clears it
is_starving = (fullness <= 0);

// Manual saves only: care actions, rewards, purchases and growth stay in
// memory and mark the profile as changed until the player clicks Save Game.
// Needs drifting and growth time count too, once they change the summary.
if (_save_now && profile_active)
{
    unsaved_changes = true;
}
if (profile_active && !unsaved_changes && state_signature() != saved_signature)
{
    unsaved_changes = true;
}

// ---------------------------------------------------------------------------
// Mood and idle message, based on the current stats
// ---------------------------------------------------------------------------
var _average = (fullness + happiness + energy) / 3;

// Priority: starving always shows (even over a care reaction), then a short
// care reaction, then the first low need in the same order as the idle
// message below: Fullness, then Energy, then Happiness.
if (game_state == "toy_ready" || game_state == "toy_play" || game_state == "toy_results" || celebration_open)
{
    pet_mood = "happy";
}
else if (is_starving)
{
    pet_mood = "starving";
}
else if (reaction_timer > 0)
{
    pet_mood = reaction_mood;
}
else if (fullness < low_need_threshold)
{
    pet_mood = "hungry";
}
else if (energy < low_need_threshold)
{
    pet_mood = "tired";
}
else if (happiness < low_need_threshold)
{
    pet_mood = "lonely";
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
else if (fullness < low_need_threshold)
{
    idle_text = pet_name + "'s tummy is rumbling... a snack would help.";
}
else if (energy < low_need_threshold)
{
    idle_text = pet_name + " keeps yawning. Time for a rest?";
}
else if (happiness < low_need_threshold)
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
// Background music: room theme, or the Toy Catch theme during a round
// ---------------------------------------------------------------------------
update_music(_dt);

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
