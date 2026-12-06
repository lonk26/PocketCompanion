/// @description Draw Pocket Companion interface

draw_set_font(-1);
draw_set_alpha(1);
draw_set_circle_precision(48);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ---------------------------------------------------------------------------
// Colours
// ---------------------------------------------------------------------------
var _c_ink        = make_color_rgb(74, 52, 46);      // text and outlines
var _c_wall       = make_color_rgb(246, 228, 204);
var _c_stripe     = make_color_rgb(239, 216, 188);
var _c_baseboard  = make_color_rgb(150, 100, 70);
var _c_floor      = make_color_rgb(196, 144, 102);
var _c_plank      = make_color_rgb(172, 122, 84);
var _c_wood       = make_color_rgb(140, 92, 62);
var _c_sky_top    = make_color_rgb(150, 205, 240);
var _c_sky_bottom = make_color_rgb(214, 238, 250);
var _c_curtain    = make_color_rgb(232, 150, 150);
var _c_pot        = make_color_rgb(200, 110, 80);
var _c_pot_rim    = make_color_rgb(178, 92, 66);
var _c_soil       = make_color_rgb(92, 62, 44);
var _c_leaf       = make_color_rgb(110, 170, 100);
var _c_leaf_dark  = make_color_rgb(84, 140, 80);
// Mochi: dusty lavender fur so it stands out from the beige wall and wood
var _c_pet        = make_color_rgb(167, 138, 196);   // #A78AC4 main fur
var _c_pet_dark   = make_color_rgb(142, 111, 174);   // #8E6FAE paws
var _c_pet_belly  = make_color_rgb(255, 240, 220);   // #FFF0DC belly
var _c_pet_ear    = make_color_rgb(250, 170, 160);
var _c_bow        = make_color_rgb(196, 48, 92);     // Juvenile bow, deeper than the fur
var _c_scarf      = make_color_rgb(40, 122, 140);    // Adult scarf, teal on lavender
var _c_blush      = make_color_rgb(255, 140, 150);
var _c_heart      = make_color_rgb(240, 90, 110);
var _c_panel      = make_color_rgb(255, 248, 238);
var _c_button     = make_color_rgb(255, 214, 165);
var _c_button_hi  = make_color_rgb(255, 238, 205);
var _c_accent     = make_color_rgb(230, 120, 80);
var _c_bar_back   = make_color_rgb(225, 215, 205);
var _c_disabled_text = make_color_rgb(150, 135, 125);
var _c_fullness   = make_color_rgb(240, 160, 70);
var _c_happiness  = make_color_rgb(240, 120, 150);
var _c_energy     = make_color_rgb(100, 170, 220);
var _c_coin       = make_color_rgb(250, 200, 60);
var _c_crumb      = make_color_rgb(190, 130, 70);   // Chicken Bites crumbs
var _c_reward_bg   = make_color_rgb(222, 240, 212);  // Toy Catch reward round
var _c_practice_bg = make_color_rgb(218, 236, 250);  // Toy Catch practice round
var _c_danger      = make_color_rgb(178, 52, 52);    // Delete Profile text and outline
var _c_danger_bg   = make_color_rgb(250, 222, 216);
var _c_danger_hi   = make_color_rgb(255, 236, 232);

// ---------------------------------------------------------------------------
// Cozy room background (all screens)
// ---------------------------------------------------------------------------
var _floor_y = 470;

// Wall with soft stripes
draw_set_color(_c_wall);
draw_rectangle(0, 0, gui_width, _floor_y, false);
draw_set_color(_c_stripe);
for (var _sx = 0; _sx < gui_width; _sx += 80)
{
    draw_rectangle(_sx, 0, _sx + 30, _floor_y, false);
}

// Wooden floor with planks and a baseboard
draw_set_color(_c_floor);
draw_rectangle(0, _floor_y, gui_width, gui_height, false);
draw_set_color(_c_plank);
for (var _fy = _floor_y + 50; _fy < gui_height; _fy += 50)
{
    draw_line_width(0, _fy, gui_width, _fy, 2);
}
draw_set_color(_c_baseboard);
draw_rectangle(0, _floor_y - 10, gui_width, _floor_y + 4, false);

// Window with a sunny sky and a cloud
draw_set_color(_c_wood);
draw_rectangle(96, 66, 344, 304, false);
draw_rectangle_color(108, 78, 332, 292, _c_sky_top, _c_sky_top, _c_sky_bottom, _c_sky_bottom, false);
draw_set_color(_c_coin);
draw_circle(290, 120, 22, false);
draw_set_color(c_white);
draw_circle(160, 230, 20, false);
draw_circle(185, 220, 26, false);
draw_circle(212, 232, 18, false);
draw_set_color(_c_wood);
draw_rectangle(216, 78, 224, 292, false);
draw_rectangle(108, 181, 332, 189, false);
draw_rectangle(84, 300, 356, 316, false);

// Curtains and rod
draw_set_color(_c_curtain);
draw_rectangle(70, 58, 118, 330, false);
draw_rectangle(322, 58, 370, 330, false);
draw_set_color(_c_wood);
draw_line_width(56, 56, 384, 56, 6);

// Little picture frame with a flower
draw_set_color(_c_wood);
draw_rectangle(560, 110, 700, 210, false);
draw_set_color(_c_panel);
draw_rectangle(570, 120, 690, 200, false);
draw_set_color(_c_leaf);
draw_line_width(630, 160, 630, 194, 4);
draw_set_color(_c_happiness);
draw_circle(618, 152, 10, false);
draw_circle(642, 152, 10, false);
draw_circle(630, 140, 10, false);
draw_circle(630, 164, 10, false);
draw_set_color(_c_coin);
draw_circle(630, 152, 7, false);

// Potted plant: a tapered pot with a rim and a dark soil opening, and stems
// that grow up out of the soil. Every leaf sits above the rim, so nothing
// pokes through the pot walls.
var _pot_cx   = 760;
var _soil_y   = 405;                    // centre of the pot opening
draw_set_color(_c_pot);
draw_triangle(732, 418, 788, 418, 780, _floor_y, false);
draw_triangle(732, 418, 780, _floor_y, 740, _floor_y, false);
draw_set_color(_c_pot_rim);
draw_roundrect_ext(724, 400, 796, 422, 6, 6, false);
draw_set_color(_c_soil);
draw_ellipse(731, 399, 789, 411, false);

var _stem_dirs = [128, 108, 90, 72, 52];   // degrees, 90 = straight up
var _stem_lens = [42, 58, 66, 58, 42];
for (var _p = 0; _p < 5; _p++)
{
    var _dir = _stem_dirs[_p];
    var _base_x = _pot_cx + (_p - 2) * 6;
    var _end_x = _base_x + lengthdir_x(_stem_lens[_p], _dir);
    var _end_y = _soil_y + lengthdir_y(_stem_lens[_p], _dir);
    draw_set_color(_c_leaf_dark);
    draw_line_width(_base_x, _soil_y, _end_x, _end_y, 3);

    // Leaf: a pointed diamond continuing along the stem
    var _tip_x = _end_x + lengthdir_x(30, _dir);
    var _tip_y = _end_y + lengthdir_y(30, _dir);
    var _mid_x = _end_x + lengthdir_x(14, _dir);
    var _mid_y = _end_y + lengthdir_y(14, _dir);
    var _side_x = lengthdir_x(10, _dir + 90);
    var _side_y = lengthdir_y(10, _dir + 90);
    draw_set_color((_p mod 2 == 0) ? _c_leaf : _c_leaf_dark);
    draw_triangle(_end_x, _end_y, _mid_x + _side_x, _mid_y + _side_y, _tip_x, _tip_y, false);
    draw_triangle(_end_x, _end_y, _mid_x - _side_x, _mid_y - _side_y, _tip_x, _tip_y, false);
}

// Rim highlight
draw_set_color(_c_pot);
draw_line_width(728, 418, 792, 418, 2);

// ---------------------------------------------------------------------------
// Toy Dodge arena (under Mochi and the toys): a play mat inside four walls,
// green for a reward round and blue for practice, like the Toy Catch screens
// ---------------------------------------------------------------------------
if (game_state == "toy_play" && toy_game == "dodge")
{
    var _da = dodge_arena;
    var _dn = dodge_inner;
    draw_set_color(toy_is_practice ? _c_practice_bg : _c_reward_bg);
    draw_rectangle(_dn.x1, _dn.y1, _dn.x2, _dn.y2, false);
    draw_set_color(_c_wood);
    draw_rectangle(_da.x1, _da.y1, _da.x2, _dn.y1, false);     // top wall
    draw_rectangle(_da.x1, _dn.y2, _da.x2, _da.y2, false);     // bottom wall
    draw_rectangle(_da.x1, _da.y1, _dn.x1, _da.y2, false);     // left wall
    draw_rectangle(_dn.x2, _da.y1, _da.x2, _da.y2, false);     // right wall
    draw_set_color(_c_ink);
    draw_rectangle(_da.x1, _da.y1, _da.x2, _da.y2, true);
    draw_rectangle(_dn.x1, _dn.y1, _dn.x2, _dn.y2, true);
}

// ---------------------------------------------------------------------------
// Pet (title, care and minigame screens)
// ---------------------------------------------------------------------------
if (game_state != "instructions" && game_state != "credits" && game_state != "profiles")
{
    // Position, scale, breathing and hop come from update_pet_layout() in
    // Step, the same values Toy Catch uses for catching toys
    var _px       = pet_x;
    var _s        = pet_scale;
    var _ground   = pet_ground;
    var _rx       = pet_rx;
    var _ry       = pet_ry;
    var _cy       = pet_cy;
    var _show_rug = pet_show_rug;

    // Equipped rug (not during Toy Catch, where Mochi runs around) and shadow.
    // Same size and place as the original rug.
    if (_show_rug)
    {
        draw_rug(rugs[rug_equipped].style, _px, _ground + 12.5 * _s, 170 * _s, 32.5 * _s);
    }
    draw_set_alpha(0.2);
    draw_set_color(c_black);
    draw_ellipse(_px - 75 * _s, _ground - 8 * _s, _px + 75 * _s, _ground + 10 * _s, false);
    draw_set_alpha(1);

    // Ears (drawn before the body so their bases tuck behind it). During a
    // window glance the ear tips swing left, the left one dipping, so the
    // head reads as tilted toward the window; during a stretch they perk up.
    var _tilt  = pet_glance * 7 * _s;
    var _perk  = pet_stretch * 6 * _s;
    var _lt_dx = -_tilt;
    var _lt_dy = _tilt * 0.8 - _perk;
    var _rt_dx = -_tilt;
    var _rt_dy = -_tilt * 0.6 - _perk;
    draw_set_color(_c_pet);
    draw_triangle(_px - 78 * _s, _cy - 30 * _s, _px - 28 * _s, _cy - 62 * _s, _px - 72 * _s + _lt_dx, _cy - 105 * _s + _lt_dy, false);
    draw_triangle(_px + 78 * _s, _cy - 30 * _s, _px + 28 * _s, _cy - 62 * _s, _px + 72 * _s + _rt_dx, _cy - 105 * _s + _rt_dy, false);
    draw_set_color(_c_pet_ear);
    draw_triangle(_px - 66 * _s, _cy - 42 * _s, _px - 40 * _s, _cy - 60 * _s, _px - 66 * _s + _lt_dx * 0.8, _cy - 88 * _s + _lt_dy * 0.8, false);
    draw_triangle(_px + 66 * _s, _cy - 42 * _s, _px + 40 * _s, _cy - 60 * _s, _px + 66 * _s + _rt_dx * 0.8, _cy - 88 * _s + _rt_dy * 0.8, false);

    // Body, belly and feet
    draw_set_color(_c_pet);
    draw_ellipse(_px - _rx, _cy - _ry, _px + _rx, _cy + _ry, false);
    draw_set_color(_c_pet_belly);
    draw_ellipse(_px - 50 * _s, _cy + 8 * _s, _px + 50 * _s, _cy + _ry - 6 * _s, false);
    // Front paws: normally resting on the ground line (on the rug). A stretch
    // reaches them forward and out, longer and a little lower; kneading
    // lifts one paw at a time and presses it back down onto the rug.
    draw_set_color(_c_pet_dark);
    var _paw_bottom = _cy + _ry + 4 * _s;
    for (var _pw = -1; _pw <= 1; _pw += 2)
    {
        var _pw_lift = (_pw < 0) ? pet_knead_l : pet_knead_r;
        var _pw_cx = _px + _pw * (40 * _s + 22 * _s * pet_stretch) - _pw * 3 * _s * _pw_lift;
        var _pw_hw = 18 * _s + 6 * _s * pet_stretch;
        var _pw_y2 = _paw_bottom + 6 * _s * pet_stretch - 11 * _s * _pw_lift;
        var _pw_y1 = _pw_y2 - 18 * _s - 2 * _s * pet_stretch;
        draw_ellipse(_pw_cx - _pw_hw, _pw_y1, _pw_cx + _pw_hw, _pw_y2, false);
        if (pet_stretch > 0.3 || _pw_lift > 0.05)
        {
            // Little toe lines while the paws are busy
            draw_set_color(_c_ink);
            draw_set_alpha(0.45);
            for (var _toe = -1; _toe <= 1; _toe += 2)
            {
                var _toe_x = _pw_cx + _toe * 5 * _s;
                draw_line_width(_toe_x, _pw_y2 - 7 * _s, _toe_x, _pw_y2 - 2 * _s, 2 * _s);
            }
            draw_set_alpha(1);
            draw_set_color(_c_pet_dark);
        }
    }

    // Cheeks (more opaque than before so they stay rosy on lavender fur)
    draw_set_alpha(0.75);
    draw_set_color(_c_blush);
    draw_ellipse(_px + pet_lean - 66 * _s, _cy + 2 * _s, _px + pet_lean - 44 * _s, _cy + 14 * _s, false);
    draw_ellipse(_px + pet_lean + 44 * _s, _cy + 2 * _s, _px + pet_lean + 66 * _s, _cy + 14 * _s, false);
    draw_set_alpha(1);

    // Stage accessory: Juvenile wears a bow, Adult wears a scarf with a tag
    var _stage_i = growth_stage;
    if (_stage_i == 1)
    {
        var _bow_x = _px;
        var _bow_y = _cy - _ry + 8 * _s;
        draw_set_color(_c_bow);
        draw_triangle(_bow_x, _bow_y, _bow_x - 17 * _s, _bow_y - 10 * _s, _bow_x - 17 * _s, _bow_y + 10 * _s, false);
        draw_triangle(_bow_x, _bow_y, _bow_x + 17 * _s, _bow_y - 10 * _s, _bow_x + 17 * _s, _bow_y + 10 * _s, false);
        draw_set_color(_c_happiness);
        draw_circle(_bow_x, _bow_y, 5 * _s, false);
    }
    else if (_stage_i == 2)
    {
        // The band's corners sit on the body outline, so it never sticks out
        var _top_y = _cy + 0.38 * _ry;
        var _bot_y = _cy + 0.54 * _ry;
        var _top_w = _rx * 0.925;
        var _bot_w = _rx * 0.842;
        draw_set_color(_c_scarf);
        draw_triangle(_px - _top_w, _top_y, _px + _top_w, _top_y, _px + _bot_w, _bot_y, false);
        draw_triangle(_px - _top_w, _top_y, _px + _bot_w, _bot_y, _px - _bot_w, _bot_y, false);
        draw_triangle(_px + 0.5 * _rx, _bot_y, _px + 0.75 * _rx, _bot_y, _px + 0.62 * _rx, _bot_y + 16 * _s, false);
        draw_set_color(_c_coin);
        draw_circle(_px, (_top_y + _bot_y) / 2 + 3 * _s, 6 * _s, false);
        draw_set_color(_c_ink);
        draw_circle(_px, (_top_y + _bot_y) / 2 + 3 * _s, 6 * _s, true);
    }

    // Face. Everything is relative to the body and scale, so it works at every
    // stage. _fx shifts the face sideways while Mochi leans into a pet.
    var _fx    = _px + pet_lean;
    var _eye_y = _cy - 12 * _s;
    var _blink = (anim_time mod 4) < 0.12;
    var _worried = (pet_mood == "hungry" || pet_mood == "starving");
    // Idle animation faces: eyes shut mid-stretch (with a yawn), a content
    // squint while kneading, and eyes turned toward the window in a glance
    var _stretch_shut = (pet_stretch > 0.6);
    var _kneading     = (game_state == "care" && idle_anim == "knead");
    var _glance_dx    = -5 * _s * pet_glance;
    var _glance_dy    = -4 * _s * pet_glance;
    draw_set_color(_c_ink);

    // Brows: worried, slanting up toward the middle, for low Fullness
    if (_worried)
    {
        draw_line_width(_fx - 46 * _s, _eye_y - 14 * _s, _fx - 22 * _s, _eye_y - 22 * _s, 3 * _s);
        draw_line_width(_fx + 22 * _s, _eye_y - 22 * _s, _fx + 46 * _s, _eye_y - 14 * _s, 3 * _s);
    }

    // Eyes
    if (pet_mood == "resting" || _stretch_shut)
    {
        // Peacefully closed: two downward curves
        for (var _rs = -1; _rs <= 1; _rs += 2)
        {
            var _rex = _fx + 32 * _rs * _s;
            draw_line_width(_rex - 10 * _s, _eye_y - 2 * _s, _rex - 4 * _s, _eye_y + 3 * _s, 3 * _s);
            draw_line_width(_rex - 4 * _s, _eye_y + 3 * _s, _rex + 4 * _s, _eye_y + 3 * _s, 3 * _s);
            draw_line_width(_rex + 4 * _s, _eye_y + 3 * _s, _rex + 10 * _s, _eye_y - 2 * _s, 3 * _s);
        }
    }
    else if (pet_mood == "loved" || _kneading)
    {
        // Happy squint: two upside-down "v" shapes
        for (var _ls = -1; _ls <= 1; _ls += 2)
        {
            var _lex = _fx + 32 * _ls * _s;
            draw_line_width(_lex - 10 * _s, _eye_y + 4 * _s, _lex, _eye_y - 5 * _s, 3 * _s);
            draw_line_width(_lex, _eye_y - 5 * _s, _lex + 10 * _s, _eye_y + 4 * _s, 3 * _s);
        }
    }
    else if (pet_mood == "tired")
    {
        // Droopy, half-closed eyes with a slow blink every 3 seconds: the
        // lids sink shut and lift again over 0.8 s, so Mochi is still awake
        var _phase = anim_time mod 3;
        var _lid = 0.5;
        if (_phase < 0.8)
        {
            _lid = 0.5 + 0.5 * sin(_phase / 0.8 * pi);
        }
        if (_lid > 0.92)
        {
            draw_line_width(_fx - 42 * _s, _eye_y + 2 * _s, _fx - 22 * _s, _eye_y + 2 * _s, 3 * _s);
            draw_line_width(_fx + 22 * _s, _eye_y + 2 * _s, _fx + 42 * _s, _eye_y + 2 * _s, 3 * _s);
        }
        else
        {
            var _lid_y = _eye_y - 10 * _s + 20 * _s * _lid;
            for (var _ts = -1; _ts <= 1; _ts += 2)
            {
                var _tex = _fx + 32 * _ts * _s;
                draw_set_color(_c_ink);
                draw_circle(_tex, _eye_y, 9 * _s, false);
                draw_set_color(c_white);
                draw_circle(_tex + 2 * _s, _eye_y + 3 * _s, 2 * _s, false);
                // Heavy upper lid in body colour, with an ink edge
                draw_set_color(_c_pet);
                draw_rectangle(_tex - 11 * _s, _eye_y - 11 * _s, _tex + 11 * _s, _lid_y, false);
                draw_set_color(_c_ink);
                draw_line_width(_tex - 11 * _s, _lid_y, _tex + 11 * _s, _lid_y, 3 * _s);
            }
        }
    }
    else if (_blink && !_worried)
    {
        draw_line_width(_fx - 42 * _s, _eye_y, _fx - 22 * _s, _eye_y, 3 * _s);
        draw_line_width(_fx + 22 * _s, _eye_y, _fx + 42 * _s, _eye_y, 3 * _s);
    }
    else
    {
        // Round eyes; lonely eyes look down toward the floor
        // A window glance turns both eyes up and to the left
        var _look = ((pet_mood == "lonely") ? 4 * _s : 0) + _glance_dy;
        draw_circle(_fx - 32 * _s + _glance_dx, _eye_y + _look, 9 * _s, false);
        draw_circle(_fx + 32 * _s + _glance_dx, _eye_y + _look, 9 * _s, false);
        draw_set_color(c_white);
        draw_circle(_fx - 29 * _s + _glance_dx, _eye_y - 3 * _s + _look, 3 * _s, false);
        draw_circle(_fx + 35 * _s + _glance_dx, _eye_y - 3 * _s + _look, 3 * _s, false);
    }

    // Mouth
    draw_set_color(_c_ink);
    if (_stretch_shut)
    {
        // Big wake-up yawn while the stretch is at its fullest
        var _yawn = (pet_stretch - 0.6) / 0.4;
        draw_ellipse(_fx - 8 * _s, _cy + 9 * _s, _fx + 8 * _s, _cy + 13 * _s + 12 * _s * _yawn, false);
    }
    else if (pet_mood == "starving")
    {
        // Open, wobbly mouth with a drop of drool
        var _wobble = sin(anim_time * 6) * 1.5 * _s;
        draw_ellipse(_fx - 10 * _s, _cy + 8 * _s + _wobble, _fx + 10 * _s, _cy + 26 * _s, false);
        draw_set_color(_c_energy);
        draw_circle(_fx + 8 * _s, _cy + 30 * _s, 3 * _s, false);

        // Tummy rumble beside the body
        draw_set_color(_c_accent);
        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        var _rumble_y = _cy + 30 * _s + sin(anim_time * 8) * 3 * _s;
        draw_text_transformed(_px + _rx + 6 * _s, _rumble_y, "grumble...", 1.2 * _s, 1.2 * _s, 0);
        draw_set_valign(fa_top);
    }
    else if (pet_mood == "hungry")
    {
        // Low but not starving: a smaller open mouth, no drool or rumble
        var _hwobble = sin(anim_time * 4) * 1 * _s;
        draw_ellipse(_fx - 7 * _s, _cy + 10 * _s + _hwobble, _fx + 7 * _s, _cy + 22 * _s, false);
    }
    else if (pet_mood == "eating")
    {
        // Chewing: the mouth opens and closes quickly, crumbs drop below it
        var _chew = abs(sin(anim_time * 12));
        draw_ellipse(_fx - 9 * _s, _cy + 12 * _s - 4 * _chew * _s, _fx + 9 * _s, _cy + 16 * _s + 4 * _chew * _s, false);
        draw_set_color(_c_crumb);
        for (var _cr = 0; _cr < 3; _cr++)
        {
            var _fall = ((anim_time * 1.6) + _cr / 3) mod 1;
            draw_set_alpha(1 - _fall);
            draw_circle(_fx + (_cr - 1) * 10 * _s, _cy + 24 * _s + _fall * 22 * _s, 2.5 * _s, false);
        }
        draw_set_alpha(1);
    }
    else if (pet_mood == "resting")
    {
        // Small relaxed smile
        draw_line_width(_fx - 6 * _s, _cy + 14 * _s, _fx, _cy + 17 * _s, 3 * _s);
        draw_line_width(_fx, _cy + 17 * _s, _fx + 6 * _s, _cy + 14 * _s, 3 * _s);
    }
    else if (pet_mood == "tired")
    {
        // Flat, slightly open mouth
        draw_line_width(_fx - 8 * _s, _cy + 15 * _s, _fx + 8 * _s, _cy + 15 * _s, 3 * _s);
    }
    else
    {
        var _mcx = _fx;
        var _mcy = _cy + 6 * _s;
        var _mr  = 12 * _s;
        var _a0  = 200;     // lower arc = smile
        var _a1  = 340;
        if (pet_mood == "okay")
        {
            _mr = 8 * _s;
            _a0 = 225;
            _a1 = 315;
            _mcy = _cy + 8 * _s;
        }
        else if (pet_mood == "lonely")
        {
            _mr = 7 * _s;   // small frown
            _a0 = 35;       // upper arc = frown
            _a1 = 145;
            _mcy = _cy + 22 * _s;
        }
        else if (pet_mood == "loved")
        {
            _mr = 14 * _s;  // wide smile
        }
        var _steps = 8;
        for (var _k = 0; _k < _steps; _k++)
        {
            var _aa = lerp(_a0, _a1, _k / _steps);
            var _ab = lerp(_a0, _a1, (_k + 1) / _steps);
            draw_line_width(_mcx + lengthdir_x(_mr, _aa), _mcy + lengthdir_y(_mr, _aa),
                            _mcx + lengthdir_x(_mr, _ab), _mcy + lengthdir_y(_mr, _ab), 3 * _s);
        }
    }

    // Rest: a short "Zzz" drifting up and fading while Mochi settles down
    if (pet_mood == "resting")
    {
        var _zt = clamp(1 - reaction_timer / reaction_duration, 0, 1);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(_c_ink);
        draw_set_alpha(clamp(reaction_timer / 0.6, 0, 1));
        var _zy = _cy - 90 * _s - _zt * 30 * _s;
        draw_text_transformed(_px + 75 * _s,  _zy,            "z", 1.6 * _s, 1.6 * _s, 0);
        draw_text_transformed(_px + 95 * _s,  _zy - 20 * _s,  "z", 2 * _s,   2 * _s,   0);
        draw_text_transformed(_px + 118 * _s, _zy - 44 * _s,  "Z", 2.5 * _s, 2.5 * _s, 0);
        draw_set_alpha(1);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }

    // Rising heart during a happy reaction or a pet on the care screen
    if (game_state == "care" && reaction_timer > 0 && (reaction_mood == "happy" || reaction_mood == "loved"))
    {
        var _hr = 8 * _s;
        var _hx = _px + 95 * _s;
        var _hy = _cy - 70 * _s - (1 - reaction_timer / reaction_duration) * 40;
        draw_set_alpha(clamp(reaction_timer / reaction_duration * 2, 0, 1));
        draw_set_color(_c_heart);
        draw_circle(_hx - _hr, _hy, _hr, false);
        draw_circle(_hx + _hr, _hy, _hr, false);
        draw_triangle(_hx - 2 * _hr, _hy + 0.3 * _hr, _hx + 2 * _hr, _hy + 0.3 * _hr, _hx, _hy + 2.4 * _hr, false);
        draw_set_alpha(1);
    }
}

// ---------------------------------------------------------------------------
// Screen-specific panels and text
// ---------------------------------------------------------------------------
switch (game_state)
{
    case "title":
        draw_set_alpha(0.94);
        draw_set_color(_c_panel);
        draw_roundrect_ext(380, 40, 900, 560, 24, 24, false);   // tall enough for the Audio button
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(380, 40, 900, 560, 24, 24, true);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_heading(640, 100, "Pocket Companion", 3);
        draw_text_transformed(640, 152, "A tiny friend who needs your care", 1.2, 1.2, 0);
        break;

    case "instructions":
    case "credits":
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(240, 60, 1040, 660, 24, 24, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(240, 60, 1040, 660, 24, 24, true);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        if (game_state == "instructions")
        {
            draw_heading(640, 110, "Instructions", 2.5);
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
            var _instructions =
                "Keep " + pet_name + " fed, happy and rested! Use Save Game to keep progress.\n\n" +
                "Feed: " + food_paid_name + " (" + string(feed_cost) + " coins, +" + string(feed_amount) + " Fullness), or " +
                food_free_name + " (free under " + string(feed_cost) + " coins, +" + string(free_meal_amount) + ", " +
                string(free_meal_cooldown_seconds) + "s wait).\n" +
                "The button beside Feed opens the Food Menu with bigger meals.\n" +
                "Pet: +" + string(pet_amount) + " Happiness. Rest: +" + string(rest_amount) + " Energy and a " + string(rest_nap_seconds) + "s nap. " +
                "Paid food, Pet and Rest each need a " + string(care_cooldown_seconds) + "-second break.\n" +
                "At 0 Fullness " + pet_name + " is starving and loses Happiness faster. Any meal fixes it.\n\n" +
                "Play: Toy Catch (" + string(toy_games[0].energy) + " Energy, A/D) pays +" + string(toy_coins_per_toy) +
                " coin and +" + string(toy_happiness_per_toy) + " Happiness per toy, up to " + string(toy_coin_cap) +
                " and " + string(toy_happiness_cap) + ". Toy Dodge (" + string(toy_games[1].energy) +
                " Energy, Juvenile+, WASD) pays +" + string(dodge_coins_per_step) + " coins and +" +
                string(dodge_happiness_per_step) + " Happiness per " + string(dodge_reward_step) + "s survived, up to " +
                string(dodge_coins_per_step * dodge_reward_steps_max) + " and " +
                string(dodge_happiness_per_step * dodge_reward_steps_max) + ". Rewards then pause for " +
                string(toy_cooldown_seconds) + "s in both. Esc: no rewards.\n\n" +
                "Grow: on the care screen, keep every need at " + string(growth_min_stat) + " or more and " + pet_name +
                " grows from Baby to Juvenile (" + string(growth_juvenile_seconds) + "s) to Adult (" +
                string(growth_adult_seconds) + "s, plus all 5 Growth Goals). Needs go down only on the care screen.";
            draw_text_ext_transformed(290, 160, _instructions, 20, 700 / 1.15, 1.15, 1.15, 0);
        }
        else
        {
            draw_heading(640, 110, "Credits", 2.5);
            var _credits =
                "Pocket Companion\n" +
                "A university capstone project\n\n" +
                "Design & Programming: Long Duong (Billy)\n\n" +
                "Art: simple shapes drawn with GameMaker's built-in functions\n" +
                "Fonts: Comic Sans MS (headings), GameMaker default font (text)\n" +
                "Music and sound effects: original, synthesized for Pocket Companion\n\n" +
                "Made with GameMaker LTS 2026";
            draw_set_valign(fa_top);
            draw_text_ext_transformed(640, 180, _credits, 20, 700 / 1.3, 1.3, 1.3, 0);
        }
        break;

    case "care":
        // Side panel
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(860, 30, 1250, 690, 24, 24, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(860, 30, 1250, 690, 24, 24, true);

        // Name, stage and coins
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_heading(890, 40, pet_name, 2.5);
        draw_text_transformed(890, 98, "Stage: " + pet_stage, 1.3, 1.3, 0);
        draw_set_color(_c_coin);
        draw_circle(900, 136, 9, false);
        draw_set_color(_c_ink);
        draw_circle(900, 136, 9, true);
        draw_text_transformed(916, 126, "Coins: " + string(coins), 1.3, 1.3, 0);

        // Growth progress toward the next stage, and why it is paused
        var _grow_stage = growth_stage;
        var _grow_fraction = 1;
        if (_grow_stage == 0)
        {
            _grow_fraction = growth_seconds / growth_juvenile_seconds;
        }
        else if (_grow_stage == 1)
        {
            _grow_fraction = (growth_seconds - growth_juvenile_seconds) / (growth_adult_seconds - growth_juvenile_seconds);
        }
        _grow_fraction = clamp(_grow_fraction, 0, 1);

        var _gx1 = 1070;
        var _gx2 = 1220;
        draw_set_color(_c_bar_back);
        draw_rectangle(_gx1, 103, _gx2, 115, false);
        if (_grow_fraction > 0)
        {
            draw_set_color((_grow_stage == 2) ? _c_coin : _c_leaf);
            draw_rectangle(_gx1, 103, _gx1 + (_gx2 - _gx1) * _grow_fraction, 115, false);
        }
        draw_set_color(_c_ink);
        draw_rectangle(_gx1, 103, _gx2, 115, true);

        // Growth status gets its own line under the coins, above the stat bars.
        // When growth is paused, tell the player which care action fixes it.
        var _grow_status = "Growing...";
        var _grow_color = _c_leaf_dark;
        if (_grow_stage == 2)
        {
            _grow_status = "Fully grown!";
        }
        else if (_grow_stage == 1 && growth_seconds >= growth_adult_seconds && !goals_all_done())
        {
            // Growth bar is full; Adult also needs every Growth Goal
            _grow_status = "Finish Growth Goals to reach Adult";
            _grow_color = _c_accent;
        }
        else if (growth_blocked_need != "")
        {
            var _grow_action = "Feed " + pet_name;
            if (growth_blocked_need == "Happiness")
            {
                _grow_action = "Pet " + pet_name;
            }
            else if (growth_blocked_need == "Energy")
            {
                _grow_action = "Let " + pet_name + " rest";
            }
            _grow_status = "Growth paused: " + _grow_action;
            _grow_color = _c_accent;
        }
        // Shrink only if a message would run past the panel's content width
        var _grow_scale = min(1.1, (_gx2 - 890) / max(1, string_width(_grow_status)));
        draw_set_halign(fa_left);
        draw_set_color(_grow_color);
        draw_text_transformed(890, 154, _grow_status, _grow_scale, _grow_scale, 0);
        draw_set_color(_c_ink);

        // Stat bars
        var _bar_names  = ["Fullness", "Happiness", "Energy"];
        var _bar_values = [fullness, happiness, energy];
        var _bar_colors = [_c_fullness, _c_happiness, _c_energy];
        var _bar_x1 = 890;
        var _bar_x2 = 1220;
        for (var _n = 0; _n < 3; _n++)
        {
            var _label_y = 184 + _n * 62;
            var _bar_y1  = _label_y + 22;
            var _bar_y2  = _bar_y1 + 22;
            var _value   = _bar_values[_n];

            draw_set_color(_c_ink);
            draw_set_halign(fa_left);
            if (_n == 0 && is_starving)
            {
                // Critical hunger warning on the Fullness bar
                draw_set_color(_c_accent);
                draw_text_transformed(_bar_x1, _label_y, "Fullness - STARVING!", 1.2, 1.2, 0);
                draw_set_color(_c_ink);
            }
            else
            {
                draw_text_transformed(_bar_x1, _label_y, _bar_names[_n], 1.2, 1.2, 0);
            }
            draw_set_halign(fa_right);
            draw_text_transformed(_bar_x2, _label_y, string(round(_value)) + " / " + string(stat_max), 1.2, 1.2, 0);

            draw_set_color(_c_bar_back);
            draw_rectangle(_bar_x1, _bar_y1, _bar_x2, _bar_y2, false);
            if (_value > 0)
            {
                draw_set_color(_bar_colors[_n]);
                draw_rectangle(_bar_x1, _bar_y1, _bar_x1 + (_bar_x2 - _bar_x1) * (_value / stat_max), _bar_y2, false);
            }
            draw_set_color(_c_ink);
            draw_rectangle(_bar_x1, _bar_y1, _bar_x2, _bar_y2, true);
        }

        // Reaction message area
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(40, 610, 820, 690, 20, 20, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(40, 610, 820, 690, 20, 20, true);

        var _message = (reaction_timer > 0) ? reaction_text : idle_text;
        if (rest_nap_timer > 0)
        {
            // One countdown for the whole nap (the font has no middle dot)
            _message = pet_name + " is resting - " + string(ceil(rest_nap_timer)) + "s";
        }
        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        draw_text_ext_transformed(64, 650, _message, 20, (820 - 64 - 24) / 1.3, 1.3, 1.3, 0);

        // Profile name and save status, beside Save Game and Quit
        if (profile_active)
        {
            var _sv_status   = "Saved";
            var _sv_status_c = _c_disabled_text;
            if (save_message_timer > 0)
            {
                _sv_status   = save_message;
                _sv_status_c = save_message_ok ? _c_leaf_dark : _c_accent;
            }
            else if (unsaved_changes)
            {
                _sv_status   = "Unsaved changes";
                _sv_status_c = _c_accent;
            }
            var _sv_gap    = "  -  ";
            var _sv_text_w = string_width(profile_name + _sv_gap + _sv_status);
            var _sv_scale  = min(1.2, (850 - 324 - 28) / max(1, _sv_text_w));
            var _sv_x1 = 324;
            var _sv_x2 = _sv_x1 + 28 + _sv_text_w * _sv_scale;
            draw_set_alpha(0.95);
            draw_set_color(_c_panel);
            draw_roundrect_ext(_sv_x1, 20, _sv_x2, 52, 14, 14, false);
            draw_set_alpha(1);
            draw_set_color(_c_ink);
            draw_roundrect_ext(_sv_x1, 20, _sv_x2, 52, 14, 14, true);
            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            draw_text_transformed(_sv_x1 + 14, 36, profile_name + _sv_gap, _sv_scale, _sv_scale, 0);
            draw_set_color(_sv_status_c);
            draw_text_transformed(_sv_x1 + 14 + string_width(profile_name + _sv_gap) * _sv_scale, 36,
                                  _sv_status, _sv_scale, _sv_scale, 0);
            draw_set_color(_c_ink);
        }
        break;

    // --- Choose Profile ----------------------------------------------------
    case "profiles":
        var _pp = profile_panel;
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(_pp.x1, _pp.y1, _pp.x2, _pp.y2, 24, 24, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(_pp.x1, _pp.y1, _pp.x2, _pp.y2, 24, 24, true);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_heading(640, _pp.y1 + 36, "Choose Profile", 2.5);
        draw_text_transformed(640, _pp.y1 + 80, string(array_length(profile_rows)) + " of "
                              + string(profile_max) + " profiles", 1.1, 1.1, 0);

        if (array_length(profile_rows) == 0)
        {
            draw_text_ext_transformed(640, 320, "No profiles yet.\nClick New Profile to meet your own "
                                      + pet_name + "!", 22, 440 / 1.3, 1.3, 1.3, 0);
        }

        for (var _pr = 0; _pr < array_length(profile_rows); _pr++)
        {
            var _prow   = profile_rows[_pr];
            var _pc_y1  = profile_card_y + _pr * (profile_card_h + profile_card_gap);
            var _pc_y2  = _pc_y1 + profile_card_h;
            var _pc_hot = (_pr == profile_hover) && !profile_naming && !profile_deleting;
            var _pc_sel = (_pr == profile_selected);

            // Card: highlighted on hover, filled and outlined while selected,
            // greyed out when its save cannot be read
            if (!_prow.ok)
            {
                draw_set_color(_c_bar_back);
            }
            else
            {
                draw_set_color(_pc_sel ? _c_button : (_pc_hot ? _c_button_hi : c_white));
            }
            draw_roundrect_ext(profile_card_x1, _pc_y1, profile_card_x2, _pc_y2, 14, 14, false);
            draw_set_color((_pc_hot || _pc_sel) ? _c_accent : _c_ink);
            draw_roundrect_ext(profile_card_x1, _pc_y1, profile_card_x2, _pc_y2, 14, 14, true);
            if (_pc_hot || _pc_sel)
            {
                draw_roundrect_ext(profile_card_x1 + 1, _pc_y1 + 1, profile_card_x2 - 1, _pc_y2 - 1, 13, 13, true);
            }
            if (_pc_sel)
            {
                draw_roundrect_ext(profile_card_x1 + 2, _pc_y1 + 2, profile_card_x2 - 2, _pc_y2 - 2, 12, 12, true);
            }

            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            draw_set_color(_prow.ok ? _c_ink : _c_disabled_text);
            draw_text_transformed(profile_card_x1 + 18, _pc_y1 + 19, _prow.name, 1.5, 1.5, 0);
            if (_prow.ok)
            {
                draw_text_transformed(profile_card_x1 + 18, _pc_y1 + 42, "Stage: " + _prow.stage
                                      + "     Coins: " + string(_prow.coins), 1.1, 1.1, 0);
            }
            else
            {
                draw_text_transformed(profile_card_x1 + 18, _pc_y1 + 42, "This save could not be read", 1.1, 1.1, 0);
            }
            if (_pc_sel || _pc_hot)
            {
                draw_set_halign(fa_right);
                draw_set_color(_c_accent);
                draw_text_transformed(profile_card_x2 - 18, (_pc_y1 + _pc_y2) / 2, _pc_sel ? "Selected" : "Select", 1.3, 1.3, 0);
            }
        }

        // A problem or result from the last click (just above the buttons)
        if (profile_message != "" && !profile_naming)
        {
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(_c_accent);
            draw_text_transformed(640, 504, profile_message, 1.1, 1.1, 0);
        }

        // Load Profile and New Profile, then Back and Delete Profile. Delete
        // uses a red style so it is never mistaken for Load.
        var _pf_sel_ok = (profile_selected >= 0 && profile_selected < array_length(profile_rows)
                          && profile_rows[profile_selected].ok);
        var _pf_buttons = [
            { b: profile_load_button,   label: "Load Profile",   hot: (profile_button_hover == "load"),
              enabled: _pf_sel_ok, danger: false },
            { b: profile_new_button,    label: "New Profile",    hot: (profile_button_hover == "new"),
              enabled: (array_length(profile_rows) < profile_max), danger: false },
            { b: profile_back_button,   label: "Back",           hot: (profile_button_hover == "back"),
              enabled: true, danger: false },
            { b: profile_delete_button, label: "Delete Profile", hot: (profile_button_hover == "delete"),
              enabled: (profile_selected >= 0 && profile_selected < array_length(profile_rows)), danger: true }
        ];
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        for (var _pfb = 0; _pfb < array_length(_pf_buttons); _pfb++)
        {
            var _pfs  = _pf_buttons[_pfb];
            var _pfr  = _pfs.b;
            var _pf_hot  = _pfs.hot && _pfs.enabled && !profile_naming && !profile_deleting;
            var _pf_lift = _pf_hot ? 3 : 0;
            var _pf_face = _pfs.danger ? (_pf_hot ? _c_danger_hi : _c_danger_bg) : (_pf_hot ? _c_button_hi : _c_button);
            var _pf_line = _pfs.danger ? _c_danger : (_pf_hot ? _c_accent : _c_ink);
            draw_set_alpha(_pfs.enabled ? 0.25 : 0.1);
            draw_set_color(c_black);
            draw_roundrect_ext(_pfr.x1, _pfr.y1 + 4, _pfr.x2, _pfr.y2 + 4, 16, 16, false);
            draw_set_alpha(1);
            draw_set_color(!_pfs.enabled ? _c_bar_back : _pf_face);
            draw_roundrect_ext(_pfr.x1, _pfr.y1 - _pf_lift, _pfr.x2, _pfr.y2 - _pf_lift, 16, 16, false);
            draw_set_color(!_pfs.enabled ? _c_disabled_text : _pf_line);
            draw_roundrect_ext(_pfr.x1, _pfr.y1 - _pf_lift, _pfr.x2, _pfr.y2 - _pf_lift, 16, 16, true);
            if (_pf_hot)
            {
                draw_roundrect_ext(_pfr.x1 + 1, _pfr.y1 - _pf_lift + 1, _pfr.x2 - 1, _pfr.y2 - _pf_lift - 1, 15, 15, true);
            }
            draw_set_color(!_pfs.enabled ? _c_disabled_text : (_pfs.danger ? _c_danger : _c_ink));
            draw_text_transformed((_pfr.x1 + _pfr.x2) / 2, (_pfr.y1 + _pfr.y2) / 2 - _pf_lift, _pfs.label, 1.5, 1.5, 0);
        }
        draw_set_color(_c_ink);
        break;

    // --- Minigame chooser ---------------------------------------------------
    case "toy_choose":
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(300, 50, 960, 560, 24, 24, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(300, 50, 960, 560, 24, 24, true);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_heading(630, 100, "Choose a Game", 3);
        draw_text_transformed(630, 152, pet_name + "'s Energy: " + string(round(energy)) + " / " + string(stat_max)
            + ((toy_cooldown_timer > 0) ? "     Rewards in " + string(ceil(toy_cooldown_timer)) + "s" : ""), 1.2, 1.2, 0);

        for (var _gc = 0; _gc < array_length(toy_games); _gc++)
        {
            var _gi      = toy_games[_gc];
            var _g_open  = toy_game_unlocked(_gi);
            var _g_hot   = _g_open && (_gc == toy_choose_hover);
            var _g_x1    = toy_choose_card_x[_gc];
            var _g_x2    = _g_x1 + toy_choose_card_w;
            var _g_y1    = toy_choose_card_y1;
            var _g_y2    = toy_choose_card_y2;
            var _g_cx    = (_g_x1 + _g_x2) / 2;

            // Card: lifted on hover, grey while locked
            draw_set_color(!_g_open ? _c_bar_back : (_g_hot ? _c_button_hi : c_white));
            draw_roundrect_ext(_g_x1, _g_y1, _g_x2, _g_y2, 18, 18, false);
            draw_set_color(!_g_open ? _c_disabled_text : (_g_hot ? _c_accent : _c_ink));
            draw_roundrect_ext(_g_x1, _g_y1, _g_x2, _g_y2, 18, 18, true);
            if (_g_hot)
            {
                draw_roundrect_ext(_g_x1 + 1, _g_y1 + 1, _g_x2 - 1, _g_y2 - 1, 17, 17, true);
                draw_roundrect_ext(_g_x1 + 2, _g_y1 + 2, _g_x2 - 2, _g_y2 - 2, 16, 16, true);
            }

            // Small picture: falling toys for Catch, a walled box for Dodge
            var _pic_y = _g_y1 + 62;
            if (_gi.id == "catch")
            {
                draw_set_color(_g_open ? _c_happiness : _c_disabled_text);
                draw_circle(_g_cx - 34, _pic_y - 16, 14, false);
                draw_set_color(_g_open ? _c_energy : _c_disabled_text);
                draw_circle(_g_cx + 30, _pic_y + 6, 14, false);
                draw_set_color(_c_ink);
                draw_circle(_g_cx - 34, _pic_y - 16, 14, true);
                draw_circle(_g_cx + 30, _pic_y + 6, 14, true);
                draw_line_width(_g_cx - 34, _pic_y + 4, _g_cx - 34, _pic_y + 22, 2);
                draw_line_width(_g_cx + 30, _pic_y + 26, _g_cx + 30, _pic_y + 38, 2);
            }
            else
            {
                draw_set_color(_g_open ? _c_wood : _c_disabled_text);
                draw_rectangle(_g_cx - 60, _pic_y - 34, _g_cx + 60, _pic_y + 34, false);
                draw_set_color(_g_open ? _c_reward_bg : c_white);
                draw_rectangle(_g_cx - 54, _pic_y - 28, _g_cx + 54, _pic_y + 28, false);
                draw_set_color(_g_open ? _c_fullness : _c_disabled_text);
                draw_circle(_g_cx - 22, _pic_y - 8, 10, false);
                draw_set_color(_c_ink);
                draw_circle(_g_cx - 22, _pic_y - 8, 10, true);
                draw_rectangle(_g_cx - 60, _pic_y - 34, _g_cx + 60, _pic_y + 34, true);
                draw_line_width(_g_cx - 12, _pic_y + 2, _g_cx + 18, _pic_y + 20, 2);
            }

            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(_g_open ? _c_ink : _c_disabled_text);
            draw_heading(_g_cx, _g_y1 + 132, _gi.name, 2);
            draw_text_ext_transformed(_g_cx, _g_y1 + 172, _gi.blurb, 18, (toy_choose_card_w - 30) / 1.05, 1.05, 1.05, 0);

            // Energy cost, or the unlock stage while locked
            if (_g_open)
            {
                var _g_short = !toy_game_affordable(_gi);
                draw_set_color(_g_short ? _c_accent : _c_energy);
                draw_text_transformed(_g_cx, _g_y2 - 26, string(_gi.energy) + " Energy", 1.4, 1.4, 0);
            }
            else
            {
                draw_set_color(_c_disabled_text);
                draw_text_transformed(_g_cx, _g_y2 - 26, "Unlocks at " + growth_stage_names[_gi.unlock_stage], 1.3, 1.3, 0);
            }
        }
        draw_set_color(_c_ink);
        break;

    // --- Minigame ready screen (Toy Catch or Toy Dodge) ---------------------
    case "toy_ready":
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(300, 50, 960, 560, 24, 24, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(300, 50, 960, 560, 24, 24, true);

        var _ready_info = toy_game_info(toy_game);
        var _is_dodge   = (toy_game == "dodge");
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_heading(630, 100, _ready_info.name, 3);

        draw_set_valign(fa_top);
        var _controls =
            "Move " + pet_name + ": A / D or Left / Right arrow keys\n" +
            "Catch as many falling toys as you can in " + string(toy_round_seconds) + " seconds.\n" +
            "Esc: leave the round (no rewards; the Energy stays spent)";
        if (_is_dodge)
        {
            _controls =
                "Move " + pet_name + ": W A S D or the arrow keys\n" +
                "Dodge the bouncing toys. One bump ends the round!\n" +
                "From " + string(dodge_spawn_times[0]) + "s, more toys join and speed up (up to " + string(dodge_max_toys) + ").\n" +
                "Esc: leave the round (no rewards; the Energy stays spent)";
        }
        draw_text_ext_transformed(630, 140, _controls, 20, 600 / 1.1, 1.1, 1.1, 0);

        // Practice or reward, shown live until Start locks it in
        var _practice_now = (toy_cooldown_timer > 0);
        var _mode_title = "REWARD ROUND";
        var _mode_text =
            "Each toy caught: +" + string(toy_coins_per_toy) + " coin and +" + string(toy_happiness_per_toy) + " Happiness\n" +
            "(up to " + string(toy_coin_cap) + " coins and " + string(toy_happiness_cap) + " Happiness per round)";
        if (_is_dodge)
        {
            _mode_text =
                "Every full " + string(dodge_reward_step) + " seconds: +" + string(dodge_coins_per_step) + " coins and +"
                + string(dodge_happiness_per_step) + " Happiness\n(up to " + string(dodge_coins_per_step * dodge_reward_steps_max)
                + " coins and " + string(dodge_happiness_per_step * dodge_reward_steps_max) + " Happiness at "
                + string(dodge_reward_step * dodge_reward_steps_max) + " seconds)";
        }
        if (_practice_now)
        {
            _mode_title = "PRACTICE ROUND";
            _mode_text =
                "Minigame rewards are cooling down, so this round gives no rewards.\n" +
                "Rewards return in " + string(ceil(toy_cooldown_timer)) + "s.";
        }
        draw_set_color(_practice_now ? _c_practice_bg : _c_reward_bg);
        draw_roundrect_ext(340, 262, 920, 412, 18, 18, false);
        draw_set_color(_practice_now ? _c_energy : _c_leaf);
        draw_roundrect_ext(340, 262, 920, 412, 18, 18, true);
        draw_roundrect_ext(341, 263, 919, 411, 17, 17, true);
        draw_set_color(_c_ink);
        draw_set_valign(fa_middle);
        draw_heading(630, 296, _mode_title, 2);
        draw_set_valign(fa_top);
        draw_text_ext_transformed(630, 326, _mode_text, 22, 540 / 1.15, 1.15, 1.15, 0);

        // Energy: the cost, or what is missing (Start is disabled then)
        draw_set_valign(fa_middle);
        var _ready_energy = round(energy);
        if (toy_game_affordable(_ready_info))
        {
            draw_set_color(_c_ink);
            draw_text_transformed(630, 444, "Start costs " + string(_ready_info.energy) + " Energy ("
                + pet_name + " has " + string(_ready_energy) + ")", 1.25, 1.25, 0);
        }
        else
        {
            draw_set_color(_c_accent);
            draw_text_transformed(630, 444, "Needs " + string(_ready_info.energy) + " Energy (" + pet_name
                + " has " + string(_ready_energy) + "). Rest first!", 1.25, 1.25, 0);
        }
        draw_set_color(_c_ink);
        break;

    // --- Toy Catch: round in progress --------------------------------------
    case "toy_play":
        if (toy_game == "dodge")
        {
            // Toy Dodge: the walls and mat are drawn under Mochi (above).
            // Five toy shapes, each filling its collision circle: ball, yarn,
            // block, star and ring.
            var _qr = dodge_toy_radius;
            var _q_list = dodge_toys;
            var _q_count = array_length(_q_list) + (is_undefined(dodge_pending) ? 0 : 1);
            for (var _qi = 0; _qi < _q_count; _qi++)
            {
                var _q_is_pending = (_qi >= array_length(_q_list));
                var _qt  = _q_is_pending ? dodge_pending : _q_list[_qi];
                var _dqx  = _qt.x;
                var _dqy  = _qt.y;
                var _qsp = _qt.spin;

                if (_q_is_pending)
                {
                    // Entry marker: a pulsing ring, an arrow showing where the
                    // toy will head, and a faint preview of the toy itself
                    var _q_pulse = 0.5 + 0.5 * sin(current_time / 90);
                    draw_set_color(_c_accent);
                    draw_circle(_dqx, _dqy, _qr + 8 + 4 * _q_pulse, true);
                    draw_circle(_dqx, _dqy, _qr + 9 + 4 * _q_pulse, true);
                    var _q_dir = point_direction(0, 0, _qt.vx, _qt.vy);
                    var _q_tip_x = _dqx + lengthdir_x(_qr + 40, _q_dir);
                    var _q_tip_y = _dqy + lengthdir_y(_qr + 40, _q_dir);
                    draw_line_width(_dqx + lengthdir_x(_qr + 14, _q_dir), _dqy + lengthdir_y(_qr + 14, _q_dir), _q_tip_x, _q_tip_y, 3);
                    draw_triangle(_q_tip_x + lengthdir_x(10, _q_dir), _q_tip_y + lengthdir_y(10, _q_dir),
                                  _q_tip_x + lengthdir_x(8, _q_dir + 120), _q_tip_y + lengthdir_y(8, _q_dir + 120),
                                  _q_tip_x + lengthdir_x(8, _q_dir - 120), _q_tip_y + lengthdir_y(8, _q_dir - 120), false);
                    draw_set_alpha(0.35);
                }

                switch (_qt.kind)
                {
                    case 0:     // ball with a stripe
                        draw_set_color(_c_happiness);
                        draw_circle(_dqx, _dqy, _qr, false);
                        draw_set_color(c_white);
                        draw_line_width(_dqx + lengthdir_x(_qr, _qsp), _dqy + lengthdir_y(_qr, _qsp),
                                        _dqx - lengthdir_x(_qr, _qsp), _dqy - lengthdir_y(_qr, _qsp), 5);
                        draw_set_color(_c_ink);
                        draw_circle(_dqx, _dqy, _qr, true);
                        break;

                    case 1:     // ball of yarn
                        draw_set_color(_c_energy);
                        draw_circle(_dqx, _dqy, _qr, false);
                        draw_set_color(_c_panel);
                        for (var _qw = -1; _qw <= 1; _qw++)
                        {
                            var _qox = lengthdir_x(_qw * 8, _qsp + 90);
                            var _qoy = lengthdir_y(_qw * 8, _qsp + 90);
                            var _qhalf = sqrt(sqr(_qr) - sqr(_qw * 8)) - 3;
                            draw_line_width(_dqx + _qox - lengthdir_x(_qhalf, _qsp), _dqy + _qoy - lengthdir_y(_qhalf, _qsp),
                                            _dqx + _qox + lengthdir_x(_qhalf, _qsp), _dqy + _qoy + lengthdir_y(_qhalf, _qsp), 2);
                        }
                        draw_set_color(_c_ink);
                        draw_circle(_dqx, _dqy, _qr, true);
                        break;

                    case 2:     // toy block (corners just past the circle)
                        var _qcx = [];
                        var _qcy = [];
                        for (var _qc = 0; _qc < 4; _qc++)
                        {
                            _qcx[_qc] = _dqx + lengthdir_x(_qr * 1.1, _qsp + 45 + 90 * _qc);
                            _qcy[_qc] = _dqy + lengthdir_y(_qr * 1.1, _qsp + 45 + 90 * _qc);
                        }
                        draw_set_color(_c_fullness);
                        draw_triangle(_qcx[0], _qcy[0], _qcx[1], _qcy[1], _qcx[2], _qcy[2], false);
                        draw_triangle(_qcx[0], _qcy[0], _qcx[2], _qcy[2], _qcx[3], _qcy[3], false);
                        draw_set_color(_c_ink);
                        for (var _qe = 0; _qe < 4; _qe++)
                        {
                            var _qn = (_qe + 1) mod 4;
                            draw_line_width(_qcx[_qe], _qcy[_qe], _qcx[_qn], _qcy[_qn], 2);
                        }
                        break;

                    case 3:     // star
                        draw_set_color(_c_coin);
                        for (var _qs = 0; _qs < 5; _qs++)
                        {
                            var _qa = _qsp + 90 + _qs * 72;
                            draw_triangle(_dqx, _dqy,
                                _dqx + lengthdir_x(_qr * 1.15, _qa), _dqy + lengthdir_y(_qr * 1.15, _qa),
                                _dqx + lengthdir_x(_qr * 0.5, _qa + 36), _dqy + lengthdir_y(_qr * 0.5, _qa + 36), false);
                            draw_triangle(_dqx, _dqy,
                                _dqx + lengthdir_x(_qr * 1.15, _qa), _dqy + lengthdir_y(_qr * 1.15, _qa),
                                _dqx + lengthdir_x(_qr * 0.5, _qa - 36), _dqy + lengthdir_y(_qr * 0.5, _qa - 36), false);
                        }
                        draw_set_color(_c_ink);
                        for (var _qs2 = 0; _qs2 < 5; _qs2++)
                        {
                            var _qa2 = _qsp + 90 + _qs2 * 72;
                            draw_line_width(_dqx + lengthdir_x(_qr * 1.15, _qa2), _dqy + lengthdir_y(_qr * 1.15, _qa2),
                                            _dqx + lengthdir_x(_qr * 0.5, _qa2 + 36), _dqy + lengthdir_y(_qr * 0.5, _qa2 + 36), 2);
                            draw_line_width(_dqx + lengthdir_x(_qr * 0.5, _qa2 + 36), _dqy + lengthdir_y(_qr * 0.5, _qa2 + 36),
                                            _dqx + lengthdir_x(_qr * 1.15, _qa2 + 72), _dqy + lengthdir_y(_qr * 1.15, _qa2 + 72), 2);
                        }
                        break;

                    default:    // ring
                        draw_set_color(_c_leaf);
                        draw_circle(_dqx, _dqy, _qr, false);
                        draw_set_color(toy_is_practice ? _c_practice_bg : _c_reward_bg);
                        draw_circle(_dqx, _dqy, _qr * 0.45, false);
                        draw_set_color(_c_ink);
                        draw_circle(_dqx, _dqy, _qr, true);
                        draw_circle(_dqx, _dqy, _qr * 0.45, true);
                        break;
                }
                draw_set_alpha(1);
            }

            // Top bar: time survived, reward progress and round type
            draw_set_alpha(0.95);
            draw_set_color(_c_panel);
            draw_roundrect_ext(40, 16, 1240, 96, 20, 20, false);
            draw_set_alpha(1);
            draw_set_color(_c_ink);
            draw_roundrect_ext(40, 16, 1240, 96, 20, 20, true);

            draw_set_valign(fa_middle);
            draw_set_halign(fa_left);
            draw_heading(70, 56, "Time: " + string_format(dodge_elapsed, 1, 1) + "s", 2);

            draw_set_halign(fa_center);
            if (toy_is_practice)
            {
                draw_text_transformed(640, 44, "Practice round", 1.4, 1.4, 0);
                draw_text_transformed(640, 74, "No rewards this time", 1.1, 1.1, 0);
            }
            else
            {
                var _q_steps = dodge_steps_for(dodge_elapsed);
                draw_text_transformed(640, 44, "Reward so far: " + string(_q_steps * dodge_coins_per_step) + " coins", 1.4, 1.4, 0);
                if (_q_steps >= dodge_reward_steps_max)
                {
                    draw_set_color(_c_leaf_dark);
                    draw_text_transformed(640, 74, "Max reward reached!", 1.2, 1.2, 0);
                }
                else
                {
                    var _q_next_at = (_q_steps + 1) * dodge_reward_step;
                    var _q_wait    = max(0, _q_next_at - dodge_elapsed);
                    draw_set_color((_q_wait <= 2) ? _c_accent : _c_ink);
                    draw_text_transformed(640, 74, "Next +" + string(dodge_coins_per_step) + " coins at " + string(_q_next_at)
                        + "s (in " + string(ceil(_q_wait)) + "s)", 1.1, 1.1, 0);
                }
                draw_set_color(_c_ink);
            }

            draw_set_halign(fa_right);
            draw_set_color(toy_is_practice ? _c_energy : _c_leaf);
            draw_text_transformed(1210, 44, toy_is_practice ? "PRACTICE" : "REWARD ROUND", 1.5, 1.5, 0);
            draw_set_color(_c_ink);
            draw_text_transformed(1210, 74, "Esc: leave (no rewards)", 1, 1, 0);
            break;
        }

        // Toy Catch: falling toys: a ball, a ball of yarn and a toy block
        var _r = toy_radius;
        for (var _t = 0; _t < array_length(toys); _t++)
        {
            var _toy  = toys[_t];
            var _tx   = _toy.tx;
            var _ty   = _toy.ty;
            var _spin = _toy.spin;
            switch (_toy.kind)
            {
                case 0:
                    draw_set_color(_c_happiness);
                    draw_circle(_tx, _ty, _r, false);
                    draw_set_color(c_white);
                    draw_line_width(_tx + lengthdir_x(_r, _spin), _ty + lengthdir_y(_r, _spin),
                                    _tx - lengthdir_x(_r, _spin), _ty - lengthdir_y(_r, _spin), 5);
                    draw_set_color(_c_ink);
                    draw_circle(_tx, _ty, _r, true);
                    break;

                case 1:
                    draw_set_color(_c_energy);
                    draw_circle(_tx, _ty, _r, false);
                    draw_set_color(_c_panel);
                    for (var _w = -1; _w <= 1; _w++)
                    {
                        var _ox = lengthdir_x(_w * 9, _spin + 90);
                        var _oy = lengthdir_y(_w * 9, _spin + 90);
                        var _half = sqrt(sqr(_r) - sqr(_w * 9)) - 3;
                        draw_line_width(_tx + _ox - lengthdir_x(_half, _spin), _ty + _oy - lengthdir_y(_half, _spin),
                                        _tx + _ox + lengthdir_x(_half, _spin), _ty + _oy + lengthdir_y(_half, _spin), 2);
                    }
                    draw_set_color(_c_ink);
                    draw_circle(_tx, _ty, _r, true);
                    break;

                default:
                    var _corner_x = [];
                    var _corner_y = [];
                    for (var _c = 0; _c < 4; _c++)
                    {
                        _corner_x[_c] = _tx + lengthdir_x(_r * 1.1, _spin + 45 + 90 * _c);
                        _corner_y[_c] = _ty + lengthdir_y(_r * 1.1, _spin + 45 + 90 * _c);
                    }
                    draw_set_color(_c_fullness);
                    draw_triangle(_corner_x[0], _corner_y[0], _corner_x[1], _corner_y[1], _corner_x[2], _corner_y[2], false);
                    draw_triangle(_corner_x[0], _corner_y[0], _corner_x[2], _corner_y[2], _corner_x[3], _corner_y[3], false);
                    draw_set_color(_c_ink);
                    for (var _e = 0; _e < 4; _e++)
                    {
                        var _next = (_e + 1) mod 4;
                        draw_line_width(_corner_x[_e], _corner_y[_e], _corner_x[_next], _corner_y[_next], 2);
                    }
                    break;
            }
        }

        // Top bar: time, score and round type
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(40, 16, 1240, 96, 20, 20, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(40, 16, 1240, 96, 20, 20, true);

        draw_set_valign(fa_middle);
        draw_set_halign(fa_left);
        draw_set_color(toy_time_left <= 5 ? _c_accent : _c_ink);
        draw_heading(70, 56, "Time: " + string(ceil(toy_time_left)), 2);
        draw_set_color(_c_ink);
        draw_set_halign(fa_center);
        draw_heading(640, 56, "Toys caught: " + string(toy_score), 2);
        draw_set_halign(fa_right);
        draw_set_color(toy_is_practice ? _c_energy : _c_leaf);
        draw_text_transformed(1210, 44, toy_is_practice ? "PRACTICE" : "REWARD ROUND", 1.5, 1.5, 0);
        draw_set_color(_c_ink);
        draw_text_transformed(1210, 74, "Esc: leave (no rewards)", 1, 1, 0);
        break;

    // --- Toy Catch: results screen -----------------------------------------
    case "toy_results":
        draw_set_alpha(0.95);
        draw_set_color(_c_panel);
        draw_roundrect_ext(300, 50, 960, 560, 24, 24, false);
        draw_set_alpha(1);
        draw_set_color(_c_ink);
        draw_roundrect_ext(300, 50, 960, 560, 24, 24, true);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        var _res_dodge = (toy_game == "dodge");
        var _res_title = toy_is_practice ? "Practice Complete!" : "Time's Up!";
        var _res_score = "Toys caught: " + string(toy_score);
        if (_res_dodge)
        {
            _res_title = "Bonk! Round Over";
            _res_score = "Time survived: " + string_format(dodge_elapsed, 1, 1) + " seconds";
        }
        draw_heading(630, 105, _res_title, 3);
        // Score line: same playful font and 75% size as the reward line, so
        // the headline above stays the largest text (reward and practice
        // results share this line)
        if (font_exists(heading_font))
        {
            draw_set_font(heading_font);
            draw_text_transformed(630, 172, _res_score, 0.75, 0.75, 0);
            draw_set_font(-1);
        }
        else
        {
            draw_text_transformed(630, 172, _res_score, 1.5, 1.5, 0);
        }

        draw_set_color(toy_is_practice ? _c_practice_bg : _c_reward_bg);
        draw_roundrect_ext(340, 220, 920, 450, 18, 18, false);
        draw_set_color(toy_is_practice ? _c_energy : _c_leaf);
        draw_roundrect_ext(340, 220, 920, 450, 18, 18, true);
        draw_roundrect_ext(341, 221, 919, 449, 17, 17, true);

        draw_set_color(_c_ink);
        if (toy_is_practice)
        {
            draw_heading(630, 265, "Practice round", 2);
            var _practice_note = "No rewards for practice rounds.\n";
            if (toy_cooldown_timer > 0)
            {
                _practice_note += "Rewards return in " + string(ceil(toy_cooldown_timer)) + "s.";
            }
            else
            {
                _practice_note += "Rewards are ready again!";
            }
            draw_set_valign(fa_top);
            draw_text_ext_transformed(630, 305, _practice_note, 22, 540 / 1.2, 1.2, 1.2, 0);
        }
        else if (toy_reward_coins > 0)
        {
            draw_heading(630, 265, "Reward", 2);

            // Reward line: a coin icon and a heart icon, each with its
            // amount, in the heading font at 75% so it sits below "Reward"
            var _reward_scale = 0.75;
            if (font_exists(heading_font))
            {
                draw_set_font(heading_font);
            }
            else
            {
                _reward_scale = 1.5;    // fallback: scaled default font
            }
            var _coin_text  = "+" + string(toy_reward_coins) + " coins";
            var _happy_text = "+" + string(round(toy_reward_happiness)) + " Happiness";
            var _icon_r     = 11;
            var _icon_gap   = 8;
            var _group_gap  = 36;
            var _coin_w     = string_width(_coin_text) * _reward_scale;
            var _happy_w    = string_width(_happy_text) * _reward_scale;
            var _line_w     = (_icon_r * 2 + _icon_gap + _coin_w) + _group_gap + (_icon_r * 2 + _icon_gap + _happy_w);
            var _line_x     = 630 - _line_w / 2;
            var _line_y     = 316;

            // Coin
            draw_set_color(_c_coin);
            draw_circle(_line_x + _icon_r, _line_y, _icon_r, false);
            draw_set_color(_c_ink);
            draw_circle(_line_x + _icon_r, _line_y, _icon_r, true);
            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            draw_text_transformed(_line_x + _icon_r * 2 + _icon_gap, _line_y, _coin_text, _reward_scale, _reward_scale, 0);

            // Heart
            var _heart_x = _line_x + _icon_r * 2 + _icon_gap + _coin_w + _group_gap + _icon_r;
            var _hh = _icon_r * 0.55;
            draw_set_color(_c_heart);
            draw_circle(_heart_x - _hh, _line_y - _hh * 0.6, _hh, false);
            draw_circle(_heart_x + _hh, _line_y - _hh * 0.6, _hh, false);
            draw_triangle(_heart_x - 2 * _hh, _line_y - _hh * 0.3, _heart_x + 2 * _hh, _line_y - _hh * 0.3,
                          _heart_x, _line_y + 1.8 * _hh, false);
            draw_set_color(_c_ink);
            draw_text_transformed(_heart_x + _icon_r + _icon_gap, _line_y, _happy_text, _reward_scale, _reward_scale, 0);
            draw_set_font(-1);

            // Balance change, cap and cooldown in body text
            var _reward_note = "Coins: " + string(toy_coins_before) + " -> " + string(toy_coins_after);
            // Happiness the round earned before the 100 limit
            var _happy_earned = min(toy_score * toy_happiness_per_toy, toy_happiness_cap);
            if (_res_dodge)
            {
                _happy_earned = (toy_reward_coins / dodge_coins_per_step) * dodge_happiness_per_step;
                if (toy_reward_coins >= dodge_coins_per_step * dodge_reward_steps_max)
                {
                    _reward_note += " (max reward)";
                }
            }
            else if (toy_score * toy_coins_per_toy > toy_coin_cap)
            {
                _reward_note += " (max " + string(toy_coin_cap) + " per round)";
            }
            _reward_note += "\n";
            if (round(toy_reward_happiness) < _happy_earned)
            {
                _reward_note += pet_name + "'s Happiness is full!\n";
            }
            _reward_note += "Both games are practice only for the next " + string(toy_cooldown_seconds) + "s.";
            draw_set_halign(fa_center);
            draw_set_valign(fa_top);
            draw_text_ext_transformed(630, 350, _reward_note, 22, 540 / 1.2, 1.2, 1.2, 0);
        }
        else
        {
            draw_heading(630, 265, "No reward", 2);
            draw_set_valign(fa_top);
            draw_text_ext_transformed(630, 305,
                (_res_dodge ? "Survive " + string(dodge_reward_step) + " seconds to earn a reward."
                            : "No toys caught this time.")
                + "\nNo cooldown started, so you can try again right away.",
                22, 540 / 1.2, 1.2, 1.2, 0);
        }
        break;
}

// ---------------------------------------------------------------------------
// Buttons for the current screen, with hover feedback
// ---------------------------------------------------------------------------
var _buttons = screen_buttons[$ game_state];
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
for (var _i = 0; _i < array_length(_buttons); _i++)
{
    var _b = _buttons[_i];
    if (!(_b[$ "visible"] ?? true))
    {
        continue;   // e.g. Adopt Another Pal before Adult
    }
    var _enabled = (_b[$ "enabled"] ?? true);
    var _hover = _enabled && (_b.action == hover_action);
    var _lift = _hover ? 3 : 0;

    // Drop shadow (fainter when disabled)
    draw_set_alpha(_enabled ? 0.25 : 0.1);
    draw_set_color(c_black);
    draw_roundrect_ext(_b.x1, _b.y1 + 4, _b.x2, _b.y2 + 4, 16, 16, false);
    draw_set_alpha(1);

    // Face, lifted and lighter when hovered, grey when disabled
    if (!_enabled)
    {
        draw_set_color(_c_bar_back);
    }
    else
    {
        draw_set_color(_hover ? _c_button_hi : _c_button);
    }
    draw_roundrect_ext(_b.x1, _b.y1 - _lift, _b.x2, _b.y2 - _lift, 16, 16, false);

    // Outline, thicker and accent-coloured when hovered
    if (!_enabled)
    {
        draw_set_color(_c_disabled_text);
    }
    else
    {
        draw_set_color(_hover ? _c_accent : _c_ink);
    }
    draw_roundrect_ext(_b.x1, _b.y1 - _lift, _b.x2, _b.y2 - _lift, 16, 16, true);
    if (_hover)
    {
        draw_roundrect_ext(_b.x1 + 1, _b.y1 - _lift + 1, _b.x2 - 1, _b.y2 - _lift - 1, 15, 15, true);
        draw_roundrect_ext(_b.x1 + 2, _b.y1 - _lift + 2, _b.x2 - 2, _b.y2 - _lift - 2, 14, 14, true);
    }

    // Labels are drawn at 1.5x, smaller only if one would not fit the button
    draw_set_color(_enabled ? _c_ink : _c_disabled_text);
    var _btn_text_scale = min(1.5, (_b.x2 - _b.x1 - 24) / max(1, string_width(_b.label)));
    draw_text_transformed((_b.x1 + _b.x2) / 2, (_b.y1 + _b.y2) / 2 - _lift, _b.label, _btn_text_scale, _btn_text_scale, 0);

    // Icon buttons: three-line menu icon
    if ((_b[$ "icon"] ?? "") == "menu")
    {
        var _icx = (_b.x1 + _b.x2) / 2;
        var _icy = (_b.y1 + _b.y2) / 2 - _lift;
        for (var _il = -1; _il <= 1; _il++)
        {
            draw_line_width(_icx - 12, _icy + _il * 8, _icx + 12, _icy + _il * 8, 3);
        }
    }
}

// "Menu" tooltip above the Food Menu button while it is hovered
if (game_state == "care" && hover_action == "food_menu")
{
    var _tip_text = "Menu";
    var _tip_w = string_width(_tip_text) + 16;
    var _tip_cx = 1196;
    var _tip_y2 = 360;
    var _tip_y1 = _tip_y2 - 24;
    draw_set_color(_c_ink);
    draw_roundrect_ext(_tip_cx - _tip_w / 2, _tip_y1, _tip_cx + _tip_w / 2, _tip_y2, 8, 8, false);
    draw_triangle(_tip_cx - 6, _tip_y2, _tip_cx + 6, _tip_y2, _tip_cx, _tip_y2 + 6, false);
    draw_set_color(_c_panel);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_tip_cx, (_tip_y1 + _tip_y2) / 2, _tip_text);
}

// ---------------------------------------------------------------------------
// Audio panel (title screen): Music and Sounds toggles
// ---------------------------------------------------------------------------
if (audio_panel_open && game_state == "title")
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _ap = audio_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_ap.x1, _ap.y1, _ap.x2, _ap.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_ap.x1, _ap.y1, _ap.x2, _ap.y2, 24, 24, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_heading((_ap.x1 + _ap.x2) / 2, _ap.y1 + 40, "Audio", 2.5);

    var _au_labels = ["Music", "Sounds"];
    var _au_values = [music_enabled, sounds_enabled];
    for (var _au = 0; _au < 2; _au++)
    {
        var _au_y   = audio_row_y[_au];
        var _au_hot = (_au == audio_hover_row);
        var _au_on  = _au_values[_au];

        // Row, styled like the other buttons
        draw_set_color(_au_hot ? _c_button_hi : _c_button);
        draw_roundrect_ext(audio_row_x1, _au_y - audio_row_half_h, audio_row_x2, _au_y + audio_row_half_h, 14, 14, false);
        draw_set_color(_au_hot ? _c_accent : _c_ink);
        draw_roundrect_ext(audio_row_x1, _au_y - audio_row_half_h, audio_row_x2, _au_y + audio_row_half_h, 14, 14, true);
        if (_au_hot)
        {
            draw_roundrect_ext(audio_row_x1 + 1, _au_y - audio_row_half_h + 1, audio_row_x2 - 1, _au_y + audio_row_half_h - 1, 13, 13, true);
        }

        draw_set_color(_c_ink);
        draw_set_halign(fa_left);
        draw_text_transformed(audio_row_x1 + 20, _au_y, _au_labels[_au], 1.3, 1.3, 0);
        draw_set_halign(fa_right);
        draw_text_transformed(audio_row_x2 - 92, _au_y, _au_on ? "On" : "Off", 1.2, 1.2, 0);

        // Switch: green with the knob on the right when on, grey when off
        var _sw_x1 = audio_row_x2 - 80;
        var _sw_x2 = audio_row_x2 - 20;
        draw_set_color(_au_on ? _c_leaf : _c_bar_back);
        draw_roundrect_ext(_sw_x1, _au_y - 14, _sw_x2, _au_y + 14, 28, 28, false);
        draw_set_color(_c_ink);
        draw_roundrect_ext(_sw_x1, _au_y - 14, _sw_x2, _au_y + 14, 28, 28, true);
        var _knob = _au_on ? _sw_x2 - 14 : _sw_x1 + 14;
        draw_set_color(c_white);
        draw_circle(_knob, _au_y, 11, false);
        draw_set_color(_c_ink);
        draw_circle(_knob, _au_y, 11, true);
    }

    // Close button
    var _acl = audio_close;
    var _acl_lift = audio_close_hover ? 3 : 0;
    draw_set_alpha(0.25);
    draw_set_color(c_black);
    draw_roundrect_ext(_acl.x1, _acl.y1 + 4, _acl.x2, _acl.y2 + 4, 16, 16, false);
    draw_set_alpha(1);
    draw_set_color(audio_close_hover ? _c_button_hi : _c_button);
    draw_roundrect_ext(_acl.x1, _acl.y1 - _acl_lift, _acl.x2, _acl.y2 - _acl_lift, 16, 16, false);
    draw_set_color(audio_close_hover ? _c_accent : _c_ink);
    draw_roundrect_ext(_acl.x1, _acl.y1 - _acl_lift, _acl.x2, _acl.y2 - _acl_lift, 16, 16, true);
    draw_set_color(_c_ink);
    draw_set_halign(fa_center);
    draw_text_transformed((_acl.x1 + _acl.x2) / 2, (_acl.y1 + _acl.y2) / 2 - _acl_lift, "Close", 1.5, 1.5, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------------------------------------------------------------------
// Food Menu panel (care screen), drawn over the care controls
// ---------------------------------------------------------------------------
if (food_menu_open && game_state == "care")
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _fmp = food_menu_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_fmp.x1, _fmp.y1, _fmp.x2, _fmp.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_fmp.x1, _fmp.y1, _fmp.x2, _fmp.y2, 24, 24, true);

    var _fm_cx = (_fmp.x1 + _fmp.x2) / 2;
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_heading(_fm_cx, _fmp.y1 + 38, "Food Menu", 2.5);

    // Coin balance, centred under the title
    var _fm_coin_text = "Coins: " + string(coins);
    var _fm_coin_w = 24 + string_width(_fm_coin_text) * 1.3;
    var _fm_coin_x = _fm_cx - _fm_coin_w / 2;
    var _fm_coin_y = _fmp.y1 + 84;
    draw_set_color(_c_coin);
    draw_circle(_fm_coin_x + 9, _fm_coin_y, 9, false);
    draw_set_color(_c_ink);
    draw_circle(_fm_coin_x + 9, _fm_coin_y, 9, true);
    draw_set_halign(fa_left);
    draw_text_transformed(_fm_coin_x + 24, _fm_coin_y, _fm_coin_text, 1.3, 1.3, 0);

    for (var _fr = 0; _fr < array_length(foods); _fr++)
    {
        var _food    = foods[_fr];
        var _fm_why  = food_block_reason(_food);
        var _fm_ok   = (_fm_why == "");
        var _fm_hot  = (_fr == food_menu_hover);
        var _fm_x1   = food_menu_row_x1;
        var _fm_x2   = food_menu_row_x2;
        var _fm_y1   = food_menu_row_y + _fr * (food_menu_row_h + food_menu_row_gap);
        var _fm_y2   = _fm_y1 + food_menu_row_h;

        // Row background and outline, matching the regular buttons
        draw_set_color(!_fm_ok ? _c_bar_back : (_fm_hot ? _c_button_hi : _c_button));
        draw_roundrect_ext(_fm_x1, _fm_y1, _fm_x2, _fm_y2, 14, 14, false);
        draw_set_color(!_fm_ok ? _c_disabled_text : (_fm_hot ? _c_accent : _c_ink));
        draw_roundrect_ext(_fm_x1, _fm_y1, _fm_x2, _fm_y2, 14, 14, true);
        if (_fm_hot)
        {
            draw_roundrect_ext(_fm_x1 + 1, _fm_y1 + 1, _fm_x2 - 1, _fm_y2 - 1, 13, 13, true);
        }

        // Three lines, each centred on its own y: name | price, boosts, status
        var _fm_text_c = _fm_ok ? _c_ink : _c_disabled_text;
        var _fm_top_y  = _fm_y1 + 18;
        var _fm_mid_y  = _fm_y1 + 44;
        var _fm_low_y  = _fm_y1 + 68;

        // Name
        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        draw_set_color(_fm_text_c);
        draw_text_transformed(_fm_x1 + 16, _fm_top_y, _food.name, 1.3, 1.3, 0);

        // Mythic badge: gold tag with a star, right after the name
        if (_food.mythic)
        {
            var _bd_x1 = _fm_x1 + 16 + string_width(_food.name) * 1.3 + 10;
            var _bd_x2 = _bd_x1 + 30 + string_width("Mythic");
            draw_set_color(_c_coin);
            draw_roundrect_ext(_bd_x1, _fm_top_y - 11, _bd_x2, _fm_top_y + 11, 10, 10, false);
            draw_set_color(_c_ink);
            draw_roundrect_ext(_bd_x1, _fm_top_y - 11, _bd_x2, _fm_top_y + 11, 10, 10, true);
            var _st_x = _bd_x1 + 13;
            for (var _sp = 0; _sp < 5; _sp++)
            {
                var _sa = 90 + _sp * 72;
                var _so_x = _st_x + lengthdir_x(8, _sa);
                var _so_y = _fm_top_y + lengthdir_y(8, _sa);
                draw_triangle(_st_x, _fm_top_y, _so_x, _so_y,
                              _st_x + lengthdir_x(3.5, _sa - 36), _fm_top_y + lengthdir_y(3.5, _sa - 36), false);
                draw_triangle(_st_x, _fm_top_y, _so_x, _so_y,
                              _st_x + lengthdir_x(3.5, _sa + 36), _fm_top_y + lengthdir_y(3.5, _sa + 36), false);
            }
            draw_text(_bd_x1 + 24, _fm_top_y, "Mythic");
        }

        // Price on the top line, right-aligned
        draw_set_halign(fa_right);
        draw_set_color(_fm_text_c);
        var _fm_price = _food.free ? "Free" : string(_food.cost) + " coins";
        draw_text_transformed(_fm_x2 - 16, _fm_top_y, _fm_price, 1.3, 1.3, 0);

        // Middle line: stat boosts across the card, separated by a drawn
        // middle dot (the default font may not include the dot character)
        draw_set_halign(fa_left);
        draw_set_color(_fm_text_c);
        var _fm_amounts = [_food.fullness, _food.happiness, _food.energy];
        var _fm_stat_names = ["Fullness", "Happiness", "Energy"];
        var _fm_bx = _fm_x1 + 16;
        var _fm_first = true;
        for (var _fa = 0; _fa < 3; _fa++)
        {
            if (_fm_amounts[_fa] > 0)
            {
                if (!_fm_first)
                {
                    draw_circle(_fm_bx + 9, _fm_mid_y, 2, false);
                    _fm_bx += 18;
                }
                var _fm_part = "+" + string(_fm_amounts[_fa]) + " " + _fm_stat_names[_fa];
                draw_text(_fm_bx, _fm_mid_y, _fm_part);
                _fm_bx += string_width(_fm_part);
                _fm_first = false;
            }
        }

        // Bottom line, right-aligned: one status at a time. Recomputed every
        // frame, so cooldown countdowns stay live while the menu is open.
        draw_set_halign(fa_right);
        draw_set_color(_fm_ok ? _c_leaf_dark : _c_accent);
        draw_text(_fm_x2 - 16, _fm_low_y, _fm_ok ? "Click to feed" : _fm_why);
    }

    // Close button
    var _fmc = food_menu_close;
    var _fmc_lift = food_menu_close_hover ? 3 : 0;
    draw_set_alpha(0.25);
    draw_set_color(c_black);
    draw_roundrect_ext(_fmc.x1, _fmc.y1 + 4, _fmc.x2, _fmc.y2 + 4, 16, 16, false);
    draw_set_alpha(1);
    draw_set_color(food_menu_close_hover ? _c_button_hi : _c_button);
    draw_roundrect_ext(_fmc.x1, _fmc.y1 - _fmc_lift, _fmc.x2, _fmc.y2 - _fmc_lift, 16, 16, false);
    draw_set_color(food_menu_close_hover ? _c_accent : _c_ink);
    draw_roundrect_ext(_fmc.x1, _fmc.y1 - _fmc_lift, _fmc.x2, _fmc.y2 - _fmc_lift, 16, 16, true);
    draw_set_color(_c_ink);
    draw_set_halign(fa_center);
    draw_text_transformed((_fmc.x1 + _fmc.x2) / 2, (_fmc.y1 + _fmc.y2) / 2 - _fmc_lift, "Close", 1.5, 1.5, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------------------------------------------------------------------
// One-time Adult celebration
// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// Growth Goals checklist and the Adopt Another Pal teaser (care screen)
// ---------------------------------------------------------------------------
if ((goals_open || adopt_open) && game_state == "care")
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _ip = goals_open ? goals_panel : adopt_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_ip.x1, _ip.y1, _ip.x2, _ip.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_ip.x1, _ip.y1, _ip.x2, _ip.y2, 24, 24, true);
    var _ip_mid = (_ip.x1 + _ip.x2) / 2;

    if (goals_open)
    {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(_c_ink);
        draw_heading(_ip_mid, _ip.y1 + 40, "Growth Goals", 2.5);
        draw_set_color(_c_leaf_dark);
        draw_text_transformed(_ip_mid, _ip.y1 + 84,
            string(goals_done_count()) + " of 5 done - Adult needs all five and a full growth bar", 1, 1, 0);

        var _gl = goals_list();
        for (var _gr = 0; _gr < array_length(_gl); _gr++)
        {
            var _goal = _gl[_gr];
            var _g_done = (_goal.have >= _goal.target);
            var _gy1 = goals_row_y + _gr * (goals_row_h + goals_row_gap);
            var _gy2 = _gy1 + goals_row_h;
            var _gcy = (_gy1 + _gy2) / 2;

            // Goal card
            draw_set_color(_g_done ? _c_bar_back : c_white);
            draw_roundrect_ext(_ip.x1 + 30, _gy1, _ip.x2 - 30, _gy2, 14, 14, false);
            draw_set_color(_g_done ? _c_leaf_dark : _c_ink);
            draw_roundrect_ext(_ip.x1 + 30, _gy1, _ip.x2 - 30, _gy2, 14, 14, true);

            // Check circle, ticked when done
            var _gcx = _ip.x1 + 64;
            if (_g_done)
            {
                draw_set_color(_c_leaf);
                draw_circle(_gcx, _gcy, 15, false);
                draw_set_color(c_white);
                draw_line_width(_gcx - 7, _gcy, _gcx - 2, _gcy + 6, 4);
                draw_line_width(_gcx - 2, _gcy + 6, _gcx + 8, _gcy - 7, 4);
            }
            draw_set_color(_g_done ? _c_leaf_dark : _c_ink);
            draw_circle(_gcx, _gcy, 15, true);

            // Name and requirement
            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            draw_set_color(_c_ink);
            draw_text_transformed(_ip.x1 + 96, _gcy - 13, _goal.name, 1.3, 1.3, 0);
            draw_set_color(_c_disabled_text);
            draw_text_transformed(_ip.x1 + 96, _gcy + 14, _goal.need, 1, 1, 0);

            // Counter
            draw_set_halign(fa_right);
            draw_set_color(_g_done ? _c_leaf_dark : _c_ink);
            draw_text_transformed(_ip.x2 - 50, _gcy - 13,
                string(min(_goal.have, _goal.target)) + "/" + string(_goal.target), 1.4, 1.4, 0);
        }
    }
    else
    {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(_c_ink);
        draw_heading(_ip_mid, _ip.y1 + 56, "Coming Soon", 2.5);
        draw_text_ext_transformed(_ip_mid, _ip.y1 + 116, "A new pal will be available in a future update.",
            22, (_ip.x2 - _ip.x1 - 60) / 1.2, 1.2, 1.2, 0);
    }

    // Close button
    var _ic = goals_open ? goals_close : adopt_close;
    var _ic_hover = goals_open ? goals_close_hover : adopt_close_hover;
    var _ic_lift = _ic_hover ? 3 : 0;
    draw_set_alpha(0.25);
    draw_set_color(c_black);
    draw_roundrect_ext(_ic.x1, _ic.y1 + 4, _ic.x2, _ic.y2 + 4, 16, 16, false);
    draw_set_alpha(1);
    draw_set_color(_ic_hover ? _c_button_hi : _c_button);
    draw_roundrect_ext(_ic.x1, _ic.y1 - _ic_lift, _ic.x2, _ic.y2 - _ic_lift, 16, 16, false);
    draw_set_color(_ic_hover ? _c_accent : _c_ink);
    draw_roundrect_ext(_ic.x1, _ic.y1 - _ic_lift, _ic.x2, _ic.y2 - _ic_lift, 16, 16, true);
    if (_ic_hover)
    {
        draw_roundrect_ext(_ic.x1 + 1, _ic.y1 - _ic_lift + 1, _ic.x2 - 1, _ic.y2 - _ic_lift - 1, 15, 15, true);
    }
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_c_ink);
    draw_text_transformed((_ic.x1 + _ic.x2) / 2, (_ic.y1 + _ic.y2) / 2 - _ic_lift, "Close", 1.5, 1.5, 0);
}

if (celebration_open)
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    draw_set_color(_c_panel);
    draw_roundrect_ext(340, 170, 940, 530, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(340, 170, 940, 530, 24, 24, true);

    // Confetti drifting down inside the panel
    var _confetti_colors = [_c_coin, _c_happiness, _c_energy, _c_leaf, _c_fullness];
    for (var _q = 0; _q < 24; _q++)
    {
        var _qx = 365 + ((_q * 97) mod 550);
        var _qy = 185 + ((_q * 53 + anim_time * 50) mod 330);
        draw_set_color(_confetti_colors[_q mod 5]);
        draw_circle(_qx, _qy, 4, false);
    }

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_c_ink);
    draw_heading(640, 230, pet_name + " grew up!", 3);

    draw_set_valign(fa_top);
    var _celebrate_text =
        "Thanks to your care, " + pet_name + " is now an Adult.\n" +
        "Keep feeding, petting and playing Toy Catch together!";
    draw_text_ext_transformed(640, 290, _celebrate_text, 22, 520 / 1.2, 1.2, 1.2, 0);

    // Keep Playing button
    draw_set_valign(fa_middle);
    for (var _cel = 0; _cel < array_length(celebration_buttons); _cel++)
    {
        var _cb = celebration_buttons[_cel];
        var _cb_hover = (_cel == celebration_hover_index);
        var _cb_lift = _cb_hover ? 3 : 0;
        draw_set_alpha(0.25);
        draw_set_color(c_black);
        draw_roundrect_ext(_cb.x1, _cb.y1 + 4, _cb.x2, _cb.y2 + 4, 16, 16, false);
        draw_set_alpha(1);
        draw_set_color(_cb_hover ? _c_button_hi : _c_button);
        draw_roundrect_ext(_cb.x1, _cb.y1 - _cb_lift, _cb.x2, _cb.y2 - _cb_lift, 16, 16, false);
        draw_set_color(_cb_hover ? _c_accent : _c_ink);
        draw_roundrect_ext(_cb.x1, _cb.y1 - _cb_lift, _cb.x2, _cb.y2 - _cb_lift, 16, 16, true);
        if (_cb_hover)
        {
            draw_roundrect_ext(_cb.x1 + 1, _cb.y1 - _cb_lift + 1, _cb.x2 - 1, _cb.y2 - _cb_lift - 1, 15, 15, true);
        }
        draw_set_color(_c_ink);
        draw_text_transformed((_cb.x1 + _cb.x2) / 2, (_cb.y1 + _cb.y2) / 2 - _cb_lift, _cb.label, 1.5, 1.5, 0);
    }
}

// ---------------------------------------------------------------------------
// Test Stats panel (debug runs only), drawn over everything
// ---------------------------------------------------------------------------
if (debug_mode && debug_panel_open)
{
    // Dim the screen behind the modal
    draw_set_alpha(0.45);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _dp = debug_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_dp.x1, _dp.y1, _dp.x2, _dp.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_dp.x1, _dp.y1, _dp.x2, _dp.y2, 24, 24, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_heading((_dp.x1 + _dp.x2) / 2, _dp.y1 + 38, debug_reset_confirm ? "Reset Debug Save?" : "Test Stats", 2.5);

    if (debug_reset_confirm)
    {
        // Confirmation view in place of the sliders
        draw_set_color(_c_ink);
        draw_set_valign(fa_top);
        var _reset_text =
            pet_name + " goes back to a Baby with no growth, " + string(start_coins) + " coins, every need at "
            + string(start_stat) + " and no cooldowns. The Adult celebration can show again.\n\n"
            + "Only the debug save is changed. The normal save is not touched.";
        draw_text_ext_transformed((_dp.x1 + _dp.x2) / 2, 200, _reset_text, 24, 600 / 1.3, 1.3, 1.3, 0);
    }
    else
    {
        // Column titles, the divider between the columns, and the lines above
        // the footer and the Reset area
        draw_set_valign(fa_middle);
        draw_set_halign(fa_left);
        draw_set_color(_c_disabled_text);
        draw_text_transformed(debug_left_x1, debug_column_y, "NEEDS", 1.1, 1.1, 0);
        draw_text_transformed(debug_right_x1, debug_column_y, "GROWTH, COINS AND MINIGAMES", 1.1, 1.1, 0);
        draw_set_color(_c_bar_back);
        var _dbg_mid_x = (debug_left_x2 + debug_right_x1) / 2;
        draw_line_width(_dbg_mid_x, debug_column_y - 10, _dbg_mid_x, debug_footer_y - 16, 2);
        draw_line_width(debug_left_x1, debug_footer_y, debug_right_x2, debug_footer_y, 2);
        draw_line_width(debug_left_x1, debug_reset_line_y, debug_right_x2, debug_reset_line_y, 2);
        draw_set_color(_c_disabled_text);
        draw_text_transformed(debug_left_x1 + 228, 612, "Debug profile only. Asks before resetting.", 1, 1, 0);
    }

    var _dbg_colors = [_c_fullness, _c_happiness, _c_energy];
    for (var _row = 0; _row < 3 && !debug_reset_confirm; _row++)
    {
        var _dbg_value   = debug_values[_row];
        var _dbg_label_y = debug_label_y[_row];
        var _dbg_track_y = _dbg_label_y + debug_track_dy;

        // Name and live value
        draw_set_color(_c_ink);
        draw_set_valign(fa_top);
        draw_set_halign(fa_left);
        draw_text_transformed(debug_left_x1, _dbg_label_y, debug_stat_names[_row], 1.3, 1.3, 0);
        draw_set_halign(fa_right);
        draw_text_transformed(debug_left_x2, _dbg_label_y, string(_dbg_value) + " / 100", 1.3, 1.3, 0);

        // Slider track, fill and knob
        draw_set_color(_c_bar_back);
        draw_rectangle(debug_track_x1, _dbg_track_y - 6, debug_track_x2, _dbg_track_y + 6, false);
        var _knob_x = debug_track_x1 + (debug_track_x2 - debug_track_x1) * (_dbg_value / 100);
        if (_dbg_value > 0)
        {
            draw_set_color(_dbg_colors[_row]);
            draw_rectangle(debug_track_x1, _dbg_track_y - 6, _knob_x, _dbg_track_y + 6, false);
        }
        draw_set_color(_c_ink);
        draw_rectangle(debug_track_x1, _dbg_track_y - 6, debug_track_x2, _dbg_track_y + 6, true);
        draw_set_color((debug_drag_row == _row) ? _c_button_hi : _c_button);
        draw_circle(_knob_x, _dbg_track_y, 12, false);
        draw_set_color(_c_ink);
        draw_circle(_knob_x, _dbg_track_y, 12, true);
    }

    // Right column label rows: the name on the left, what Mochi has right
    // now on the right (same layout as the needs)
    if (!debug_reset_confirm)
    {
        var _right_names = ["Stage", "Coins (0 or more)", "Reward cooldown"];
        var _right_now   = [
            "Now: " + growth_stage_names[growth_stage],
            "Now: " + string(coins),
            (toy_cooldown_timer > 0) ? "Now: " + string(ceil(toy_cooldown_timer)) + "s left" : "Now: none"
        ];
        var _right_y = [debug_stage_label_y, debug_coins_label_y, debug_cool_label_y];
        draw_set_valign(fa_top);
        for (var _rr = 0; _rr < 3; _rr++)
        {
            draw_set_halign(fa_left);
            draw_set_color(_c_ink);
            draw_text_transformed(debug_right_x1, _right_y[_rr], _right_names[_rr], 1.3, 1.3, 0);
            draw_set_halign(fa_right);
            draw_set_color(_c_disabled_text);
            draw_text_transformed(debug_right_x2, _right_y[_rr] + 2, _right_now[_rr], 1.1, 1.1, 0);
        }
    }

    // -, +, Stage, Coins box, cooldown tick box, Apply, Cancel and Reset
    // Debug Save, or the confirm buttons
    var _dbg_draw_list = debug_reset_confirm ? debug_confirm_buttons : debug_buttons;
    for (var _d = 0; _d < array_length(_dbg_draw_list); _d++)
    {
        var _db = _dbg_draw_list[_d];
        var _db_hover = (_d == debug_hover_index);
        var _db_kind  = (_db[$ "kind"] ?? "");
        var _db_on    = true;       // drawn as usable
        if (_db.action == "dbg_apply" && debug_coins_text == "")
        {
            _db_on = false;
        }
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);

        if (_db_kind == "field")
        {
            // Coins box: white, accent outline while typing, blinking caret
            draw_set_color(c_white);
            draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 10, 10, false);
            draw_set_color((debug_coins_focus || _db_hover) ? _c_accent : _c_ink);
            draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 10, 10, true);
            if (debug_coins_focus)
            {
                draw_roundrect_ext(_db.x1 + 1, _db.y1 + 1, _db.x2 - 1, _db.y2 - 1, 9, 9, true);
            }
            draw_set_halign(fa_left);
            var _field_y = (_db.y1 + _db.y2) / 2;
            if (debug_coins_text == "")
            {
                draw_set_color(_c_accent);
                draw_text_transformed(_db.x1 + 12, _field_y, debug_coins_focus ? "" : "Type a number", 1.2, 1.2, 0);
            }
            else
            {
                draw_set_color(_c_ink);
                draw_text_transformed(_db.x1 + 12, _field_y, debug_coins_text, 1.4, 1.4, 0);
            }
            if (debug_coins_focus && (current_time div 500) mod 2 == 0)
            {
                var _caret_dx = _db.x1 + 12 + string_width(debug_coins_text) * 1.4 + 2;
                draw_set_color(_c_ink);
                draw_line_width(_caret_dx, _field_y - 11, _caret_dx, _field_y + 11, 2);
            }
            continue;
        }

        if (_db_kind == "toggle")
        {
            // Tick box with the cooldown left, so it is clear what it clears
            draw_set_color(_db_hover ? _c_button_hi : _c_panel);
            draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 10, 10, false);
            draw_set_color(_db_hover ? _c_accent : _c_ink);
            draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 10, 10, true);
            var _box_y = (_db.y1 + _db.y2) / 2;
            draw_set_color(c_white);
            draw_rectangle(_db.x1 + 12, _box_y - 10, _db.x1 + 32, _box_y + 10, false);
            draw_set_color(_c_ink);
            draw_rectangle(_db.x1 + 12, _box_y - 10, _db.x1 + 32, _box_y + 10, true);
            if (debug_clear_cooldown)
            {
                draw_set_color(_c_leaf_dark);
                draw_line_width(_db.x1 + 15, _box_y, _db.x1 + 21, _box_y + 6, 3);
                draw_line_width(_db.x1 + 21, _box_y + 6, _db.x1 + 30, _box_y - 7, 3);
            }
            draw_set_halign(fa_left);
            draw_set_color(_c_ink);
            draw_text_transformed(_db.x1 + 44, _box_y, _db.label, 1.2, 1.2, 0);
            draw_set_halign(fa_right);
            draw_set_color(debug_clear_cooldown ? _c_leaf_dark : _c_disabled_text);
            draw_text_transformed(_db.x2 - 12, _box_y, debug_clear_cooldown ? "on Apply" : "off", 1.1, 1.1, 0);
            continue;
        }

        if (_db_kind == "quiet")
        {
            // Reset Debug Save: small, no fill, thin outline, so it never
            // reads like the Apply button
            if (_db_hover)
            {
                draw_set_color(_c_danger_hi);
                draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 10, 10, false);
            }
            draw_set_color(_db_hover ? _c_danger : _c_disabled_text);
            draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 10, 10, true);
            draw_set_color(_c_danger);
            draw_text_transformed((_db.x1 + _db.x2) / 2, (_db.y1 + _db.y2) / 2, _db.label, 1.15, 1.15, 0);
            continue;
        }

        // Stage buttons: the chosen stage is filled with a heavy accent
        // outline; the others are plain and grey until hovered
        var _db_stage    = (_db_kind == "stage");
        var _db_selected = _db_stage && (_db.row == debug_stage);
        if (!_db_on)
        {
            draw_set_color(_c_bar_back);
        }
        else if (_db_selected)
        {
            draw_set_color(_c_button);
        }
        else
        {
            draw_set_color(_db_hover ? _c_button_hi : (_db_stage ? _c_panel : _c_button));
        }
        draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 12, 12, false);
        if (!_db_on)
        {
            draw_set_color(_c_disabled_text);
        }
        else if (_db_hover || _db_selected)
        {
            draw_set_color(_c_accent);
        }
        else
        {
            draw_set_color(_db_stage ? _c_disabled_text : _c_ink);
        }
        draw_roundrect_ext(_db.x1, _db.y1, _db.x2, _db.y2, 12, 12, true);
        if (_db_hover || _db_selected)
        {
            draw_roundrect_ext(_db.x1 + 1, _db.y1 + 1, _db.x2 - 1, _db.y2 - 1, 11, 11, true);
        }
        if (_db_selected)
        {
            draw_roundrect_ext(_db.x1 + 2, _db.y1 + 2, _db.x2 - 2, _db.y2 - 2, 10, 10, true);
        }
        // Reset actions are labelled in the warning colour
        if (!_db_on || (_db_stage && !_db_selected && !_db_hover))
        {
            draw_set_color(_c_disabled_text);
        }
        else
        {
            draw_set_color((_db[$ "danger"] ?? false) ? _c_accent : _c_ink);
        }
        var _db_scale = _db_stage ? 1.3 : 1.5;
        draw_text_transformed((_db.x1 + _db.x2) / 2, (_db.y1 + _db.y2) / 2, _db.label, _db_scale, _db_scale, 0);
    }
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------------------------------------------------------------------
// Decor Shop panel (care screen): same panel, cards and Close button as the
// Food Menu, with a small preview of each rug on its card
// ---------------------------------------------------------------------------
if (decor_open && game_state == "care")
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _dsp = food_menu_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_dsp.x1, _dsp.y1, _dsp.x2, _dsp.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_dsp.x1, _dsp.y1, _dsp.x2, _dsp.y2, 24, 24, true);

    var _ds_cx = (_dsp.x1 + _dsp.x2) / 2;
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_heading(_ds_cx, _dsp.y1 + 38, "Decor Shop", 2.5);

    // Coin balance, centred under the title
    var _ds_coin_text = "Coins: " + string(coins);
    var _ds_coin_w = 24 + string_width(_ds_coin_text) * 1.3;
    var _ds_coin_x = _ds_cx - _ds_coin_w / 2;
    var _ds_coin_y = _dsp.y1 + 84;
    draw_set_color(_c_coin);
    draw_circle(_ds_coin_x + 9, _ds_coin_y, 9, false);
    draw_set_color(_c_ink);
    draw_circle(_ds_coin_x + 9, _ds_coin_y, 9, true);
    draw_set_halign(fa_left);
    draw_text_transformed(_ds_coin_x + 24, _ds_coin_y, _ds_coin_text, 1.3, 1.3, 0);

    for (var _dr = 0; _dr < array_length(rugs); _dr++)
    {
        var _rug      = rugs[_dr];
        var _ds_state = rug_shop_state(_dr);
        var _ds_short = (_ds_state == "short");
        var _ds_hot   = (_dr == decor_hover);
        var _ds_x1    = food_menu_row_x1;
        var _ds_x2    = food_menu_row_x2;
        var _ds_y1    = food_menu_row_y + _dr * (food_menu_row_h + food_menu_row_gap);
        var _ds_y2    = _ds_y1 + food_menu_row_h;

        // Card: greyed out when it cannot be afforded, highlighted on hover,
        // and outlined in green while equipped
        draw_set_color(_ds_short ? _c_bar_back : (_ds_hot ? _c_button_hi : _c_button));
        draw_roundrect_ext(_ds_x1, _ds_y1, _ds_x2, _ds_y2, 14, 14, false);
        if (_ds_short)
        {
            draw_set_color(_c_disabled_text);
        }
        else if (_ds_hot)
        {
            draw_set_color(_c_accent);
        }
        else if (_ds_state == "equipped")
        {
            draw_set_color(_c_leaf_dark);
        }
        else
        {
            draw_set_color(_c_ink);
        }
        draw_roundrect_ext(_ds_x1, _ds_y1, _ds_x2, _ds_y2, 14, 14, true);
        if (_ds_hot || _ds_state == "equipped")
        {
            draw_roundrect_ext(_ds_x1 + 1, _ds_y1 + 1, _ds_x2 - 1, _ds_y2 - 1, 13, 13, true);
        }

        // Preview: the same rug drawing as the room, on a little floor tile
        var _pv_x1 = _ds_x1 + 10;
        var _pv_x2 = _ds_x1 + 114;
        var _pv_y1 = _ds_y1 + 10;
        var _pv_y2 = _ds_y2 - 10;
        draw_set_color(_c_floor);
        draw_roundrect_ext(_pv_x1, _pv_y1, _pv_x2, _pv_y2, 10, 10, false);
        draw_rug(_rug.style, (_pv_x1 + _pv_x2) / 2, (_pv_y1 + _pv_y2) / 2, 48, 26);
        draw_set_color(_c_ink);
        draw_roundrect_ext(_pv_x1, _pv_y1, _pv_x2, _pv_y2, 10, 10, true);

        var _ds_text_c = _ds_short ? _c_disabled_text : _c_ink;
        var _ds_tx     = _pv_x2 + 14;
        var _ds_top_y  = _ds_y1 + 18;
        var _ds_mid_y  = _ds_y1 + 44;
        var _ds_low_y  = _ds_y1 + 68;

        // Top line: name, and the price (or Owned) on the right
        draw_set_valign(fa_middle);
        draw_set_halign(fa_left);
        draw_set_color(_ds_text_c);
        draw_text_transformed(_ds_tx, _ds_top_y, _rug.name, 1.3, 1.3, 0);
        draw_set_halign(fa_right);
        var _ds_price = "Owned";
        if (!rug_owned[_dr])
        {
            _ds_price = string(_rug.cost) + " coins";
        }
        draw_text_transformed(_ds_x2 - 16, _ds_top_y, _ds_price, 1.3, 1.3, 0);

        // Middle line: the design
        draw_set_halign(fa_left);
        draw_text(_ds_tx, _ds_mid_y, _rug.about);

        // Bottom line, right-aligned: what clicking does, or why it can't
        var _ds_status = "Equipped";
        var _ds_status_c = _c_leaf_dark;
        if (_ds_state == "equip")
        {
            _ds_status = "Equip";
        }
        else if (_ds_state == "buy")
        {
            _ds_status = "Buy & Equip";
        }
        else if (_ds_short)
        {
            _ds_status = "Need " + string(_rug.cost - coins) + " more coins";
            _ds_status_c = _c_accent;
        }
        draw_set_halign(fa_right);
        draw_set_color(_ds_status_c);
        draw_text(_ds_x2 - 16, _ds_low_y, _ds_status);
    }

    // Close button
    var _dsc = food_menu_close;
    var _dsc_lift = decor_close_hover ? 3 : 0;
    draw_set_alpha(0.25);
    draw_set_color(c_black);
    draw_roundrect_ext(_dsc.x1, _dsc.y1 + 4, _dsc.x2, _dsc.y2 + 4, 16, 16, false);
    draw_set_alpha(1);
    draw_set_color(decor_close_hover ? _c_button_hi : _c_button);
    draw_roundrect_ext(_dsc.x1, _dsc.y1 - _dsc_lift, _dsc.x2, _dsc.y2 - _dsc_lift, 16, 16, false);
    draw_set_color(decor_close_hover ? _c_accent : _c_ink);
    draw_roundrect_ext(_dsc.x1, _dsc.y1 - _dsc_lift, _dsc.x2, _dsc.y2 - _dsc_lift, 16, 16, true);
    draw_set_color(_c_ink);
    draw_set_halign(fa_center);
    draw_text_transformed((_dsc.x1 + _dsc.x2) / 2, (_dsc.y1 + _dsc.y2) / 2 - _dsc_lift, "Close", 1.5, 1.5, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ---------------------------------------------------------------------------
// Overlay buttons for the New Profile box and the leave prompt. Each entry is
// { b: rectangle, label, hot, enabled }; filled in by the panels below.
// ---------------------------------------------------------------------------
var _ov_buttons = [];

// ---------------------------------------------------------------------------
// New Profile: type a name, then Create (or Enter) / Cancel (or Esc)
// ---------------------------------------------------------------------------
if (game_state == "profiles" && profile_naming)
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _np = profile_name_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_np.x1, _np.y1, _np.x2, _np.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_np.x1, _np.y1, _np.x2, _np.y2, 24, 24, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_heading(640, _np.y1 + 40, "New Profile", 2.2);

    // Name box with a blinking caret, or a hint while it is empty
    var _nb = profile_name_box;
    var _nb_y = (_nb.y1 + _nb.y2) / 2;
    draw_set_color(c_white);
    draw_roundrect_ext(_nb.x1, _nb.y1, _nb.x2, _nb.y2, 12, 12, false);
    draw_set_color(_c_accent);
    draw_roundrect_ext(_nb.x1, _nb.y1, _nb.x2, _nb.y2, 12, 12, true);
    draw_roundrect_ext(_nb.x1 + 1, _nb.y1 + 1, _nb.x2 - 1, _nb.y2 - 1, 11, 11, true);
    draw_set_halign(fa_left);
    if (profile_new_name == "")
    {
        draw_set_color(_c_disabled_text);
        draw_text_transformed(_nb.x1 + 16, _nb_y, "Type a name for this profile", 1.3, 1.3, 0);
    }
    else
    {
        draw_set_color(_c_ink);
        draw_text_transformed(_nb.x1 + 16, _nb_y, profile_new_name, 1.5, 1.5, 0);
    }
    if ((current_time div 500) mod 2 == 0)
    {
        var _caret_x = _nb.x1 + 16 + string_width(profile_new_name) * 1.5 + 2;
        draw_set_color(_c_ink);
        draw_line_width(_caret_x, _nb_y - 13, _caret_x, _nb_y + 13, 2);
    }

    draw_set_halign(fa_center);
    draw_set_color(_c_ink);
    draw_text_transformed(640, _nb.y2 + 20, "Letters, numbers, spaces, - and '   ("
                          + string(string_length(profile_new_name)) + "/" + string(profile_name_max) + ")", 1, 1, 0);
    if (profile_message != "")
    {
        draw_set_color(_c_accent);
        draw_text_transformed(640, _nb.y2 + 46, profile_message, 1.1, 1.1, 0);
    }

    _ov_buttons = [
        { b: profile_create_button, label: "Create", hot: (profile_button_hover == "create"),
          enabled: (string_trim(profile_new_name) != "") },
        { b: profile_cancel_button, label: "Cancel", hot: (profile_button_hover == "cancel"), enabled: true }
    ];
}

// ---------------------------------------------------------------------------
// Delete Profile confirmation: Cancel is the default (Enter or Esc)
// ---------------------------------------------------------------------------
if (game_state == "profiles" && profile_deleting
    && profile_selected >= 0 && profile_selected < array_length(profile_rows))
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _dlp = profile_delete_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_dlp.x1, _dlp.y1, _dlp.x2, _dlp.y2, 24, 24, false);
    draw_set_color(_c_danger);
    draw_roundrect_ext(_dlp.x1, _dlp.y1, _dlp.x2, _dlp.y2, 24, 24, true);
    draw_roundrect_ext(_dlp.x1 + 1, _dlp.y1 + 1, _dlp.x2 - 1, _dlp.y2 - 1, 23, 23, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _del_title = "Delete " + profile_rows[profile_selected].name + "?";
    var _del_scale = min(2, (_dlp.x2 - _dlp.x1 - 48) / max(1, string_width(_del_title)));
    draw_text_transformed(640, _dlp.y1 + 48, _del_title, _del_scale, _del_scale, 0);
    draw_set_color(_c_ink);
    draw_text_ext_transformed(640, _dlp.y1 + 140, "This profile's " + pet_name + ", progress, coins and rugs "
        + "will be permanently removed. This cannot be undone.", 22, 400 / 1.2, 1.2, 1.2, 0);

    _ov_buttons = [
        { b: profile_del_cancel_button, label: "Cancel", hot: (profile_button_hover == "del_cancel"),
          enabled: true, is_default: true },
        { b: profile_del_yes_button, label: "Delete Profile", hot: (profile_button_hover == "del_yes"),
          enabled: true, danger: true }
    ];
}

// ---------------------------------------------------------------------------
// Leave prompt: unsaved changes when quitting or returning to Profiles
// ---------------------------------------------------------------------------
if (leave_prompt_open)
{
    draw_set_alpha(0.4);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_width, gui_height, false);
    draw_set_alpha(1);

    var _lp = leave_panel;
    draw_set_color(_c_panel);
    draw_roundrect_ext(_lp.x1, _lp.y1, _lp.x2, _lp.y2, 24, 24, false);
    draw_set_color(_c_ink);
    draw_roundrect_ext(_lp.x1, _lp.y1, _lp.x2, _lp.y2, 24, 24, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_heading(640, _lp.y1 + 40, "Unsaved Changes", 2.2);

    var _lp_quit = (leave_prompt_kind == "quit");
    var _lp_body = profile_name + " has progress that is not saved yet.\n"
        + (_lp_quit ? "Save before quitting?" : "Save before returning to Profiles?");
    draw_text_ext_transformed(640, _lp.y1 + 112, _lp_body, 22, 420 / 1.2, 1.2, 1.2, 0);
    if (leave_prompt_error)
    {
        draw_set_color(_c_accent);
        draw_text_ext_transformed(640, _lp.y1 + 168, "Save failed. Your last save was kept.\n"
            + "Try again, or leave without saving.", 18, 440, 1, 1, 0);
        draw_set_color(_c_ink);
    }

    var _lp_labels = _lp_quit
        ? ["Save & Quit",   "Quit Without Saving",   "Cancel"]
        : ["Save & Return", "Return Without Saving", "Cancel"];
    _ov_buttons = [];
    for (var _lpb = 0; _lpb < array_length(leave_buttons); _lpb++)
    {
        array_push(_ov_buttons, { b: leave_buttons[_lpb], label: _lp_labels[_lpb],
                                  hot: (_lpb == leave_prompt_hover), enabled: true });
    }
}

// Buttons of whichever overlay is open, in the same style as screen buttons
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
for (var _ovb = 0; _ovb < array_length(_ov_buttons); _ovb++)
{
    var _ovs  = _ov_buttons[_ovb];
    var _ovr  = _ovs.b;
    var _ov_hot  = _ovs.hot && _ovs.enabled;
    var _ov_lift = _ov_hot ? 3 : 0;
    var _ov_danger  = (_ovs[$ "danger"] ?? false);
    var _ov_default = (_ovs[$ "is_default"] ?? false);   // keyboard default: always outlined
    var _ov_face = _ov_danger ? (_ov_hot ? _c_danger_hi : _c_danger_bg) : (_ov_hot ? _c_button_hi : _c_button);
    var _ov_line = _ov_danger ? _c_danger : ((_ov_hot || _ov_default) ? _c_accent : _c_ink);
    draw_set_alpha(_ovs.enabled ? 0.25 : 0.1);
    draw_set_color(c_black);
    draw_roundrect_ext(_ovr.x1, _ovr.y1 + 4, _ovr.x2, _ovr.y2 + 4, 16, 16, false);
    draw_set_alpha(1);
    draw_set_color(!_ovs.enabled ? _c_bar_back : _ov_face);
    draw_roundrect_ext(_ovr.x1, _ovr.y1 - _ov_lift, _ovr.x2, _ovr.y2 - _ov_lift, 16, 16, false);
    draw_set_color(!_ovs.enabled ? _c_disabled_text : _ov_line);
    draw_roundrect_ext(_ovr.x1, _ovr.y1 - _ov_lift, _ovr.x2, _ovr.y2 - _ov_lift, 16, 16, true);
    if (_ov_hot || (_ov_default && _ovs.enabled))
    {
        draw_roundrect_ext(_ovr.x1 + 1, _ovr.y1 - _ov_lift + 1, _ovr.x2 - 1, _ovr.y2 - _ov_lift - 1, 15, 15, true);
    }
    draw_set_color(!_ovs.enabled ? _c_disabled_text : (_ov_danger ? _c_danger : _c_ink));
    var _ov_scale = min(1.5, (_ovr.x2 - _ovr.x1 - 24) / max(1, string_width(_ovs.label)));
    draw_text_transformed((_ovr.x1 + _ovr.x2) / 2, (_ovr.y1 + _ovr.y2) / 2 - _ov_lift, _ovs.label, _ov_scale, _ov_scale, 0);
}

// Reset draw state for anything drawn after this event
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_color(c_white);
