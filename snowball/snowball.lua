coin_pickup_sfx = {3, 4, 5} -- coin pickup sfx slots
function play_coin_pickup_sfx()
    sfx(coin_pickup_sfx[flr(rnd(3))+1])
end
num_stars = 120
stars = {}

num_star_layers = 4
star_layers = {
    {d=0.2, c=2}, {d=0.4, c=3}, {d=0.7, c=4}, {d=1.0, c=5}
}

player = {}
player_health = 10
player_invincible = false
player_invincible_timer = 0
bullets = {}
enemies = {}
explosions = {}
xpshards = {}

player_max_speed = 1.0
player_accel = 0.11
cam_lag = 0.04

bullet_speed = 0.8
bullet_interval = 1.6
next_bullet_time = 0

enemy_spawn_interval = 2
next_spawn_time = 0
enemies_per_wave = 1

enemy_speed = 0.5

player_xp = 0
pickup_radius = 10

player_stats = {
    speed = 1.0,
    control = 1.2,
    bullet_interval = 1.0,
    bullet_speed = 1.0,
    bullet_chance = 1.0,
    bullet_size = 1.0,
    pickup_radius = 1.0,
    zone_damage = 0.0,
    bullet_explode = 0.0
}

enhancements = {
    {name="SPEED", stat="speed"},
    {name="FIRE RATE", stat="bullet_interval"},
    {name="BULLET SPEED", stat="bullet_speed"},
    {name="BULLET CHANCE", stat="bullet_chance"},
    {name="BULLET SIZE", stat="bullet_size"},
    {name="PICKUP RADIUS", stat="pickup_radius"},
    {name="ZONE DAMAGE", stat="zone_damage"},
    {name="EXPLODE BULLETS", stat="bullet_explode"}
}

choose_enhancement = false
enhancement_choices = {}
selected_choice = 1

-- sound cycling setup
enemy_death_sfx = {0, 1, 2} -- enemy death sfx slots
function play_enemy_death_sfx()
    sfx(enemy_death_sfx[flr(rnd(3))+1])
end

player_hit_sfx = {9} -- player hit sfx slot
function play_player_hit_sfx()
    sfx(player_hit_sfx[1])
end

menu_open_sfx = {6} -- menu open sfx slot
function play_menu_open_sfx()
    sfx(menu_open_sfx[1])
end

menu_close_sfx = {7} -- menu close sfx slot
function play_menu_close_sfx()
    sfx(menu_close_sfx[1])
end

menu_select_sfx = {8} -- menu item selection sfx slot
function play_menu_select_sfx()
    sfx(menu_select_sfx[1])
end
player_hand_throw = 1
player_hand_anim = {left=0, right=0}
player_feet_anim = {left=0, right=0}

player_hand_drag = {leftx=0, lefty=0, rightx=0, righty=0}
player_feet_drag = {leftx=0, lefty=0, rightx=0, righty=0}

function _init()
    stars = {}
    for i=1,num_stars do
        local layer_idx = flr(rnd(num_star_layers))+1
        local layer = star_layers[layer_idx]
        add(stars, {x = rnd(256), y = rnd(256), d = layer.d, c = layer.c})
    end
    player = {
        x=64, y=64, dx=0, dy=0, vx=0, vy=0, r=4,
        eye_offx=2, eye_offy=0, mouth_anim=0,
        lookx=0, looky=0
    }
    player_health = 10
    player_invincible = false
    player_invincible_timer = 0
    cam_x = player.x
    cam_y = player.y
    bullets = {}
    enemies = {}
    explosions = {}
    xpshards = {}
    next_bullet_time = t() + bullet_interval
    next_spawn_time = t() + enemy_spawn_interval
    player_xp = 0
    player_stats = {
        speed = 1.0,
        control = 1.2,
        bullet_interval = 1.0,
        bullet_speed = 1.0,
        bullet_chance = 1.0,
        bullet_size = 1.0,
        pickup_radius = 1.0,
        zone_damage = 0.0,
        bullet_explode = 0.0
    }
    choose_enhancement = false
    enhancement_choices = {}
    selected_choice = 1
    player_hand_throw = 1
    player_hand_anim = {left=0, right=0}
    player_feet_anim = {left=0, right=0}
    player_hand_drag = {leftx=0, lefty=0, rightx=0, righty=0}
    player_feet_drag = {leftx=0, lefty=0, rightx=0, righty=0}
end

function spawn_enemy_wave()
    enemies_per_wave = min(1 + flr(player_xp/2), 50)
    for i=1,enemies_per_wave do
        local edge = flr(rnd(4))
        local offset = function() return rnd(64) - 32 end
        local ex, ey
        if edge==0 then ex = player.x + offset(); ey = player.y-64-12
        elseif edge==1 then ex = player.x + offset(); ey = player.y+64+12
        elseif edge==2 then ex = player.x-64-12; ey = player.y + offset()
        else ex = player.x+64+12; ey = player.y + offset() end
        add(enemies, {x=ex, y=ey, speed=enemy_speed, r=4, col=8})
    end
end

function get_closest_enemy(px, py)
    local min_dist = 9999
    local target = nil
    for e in all(enemies) do
        local dist = sqrt((e.x-px)^2 + (e.y-py)^2)
        if dist < min_dist then min_dist = dist; target = e end
    end
    return target
end

function fire_bullet()
    local target = get_closest_enemy(player.x, player.y)
    local dx, dy = 1, 0
    if target then
        dx = target.x - player.x
        dy = target.y - player.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist == 0 then dist = 1 end
        dx = dx / dist
        dy = dy / dist
    end
    local hand_offset_x = player_hand_throw * (player.r + 2)
    local hand_offset_y = 0
    local bullet_r = get_bullet_size()
    local spawn_x = player.x + hand_offset_x
    local spawn_y = player.y + hand_offset_y
    add(bullets, {
        x=spawn_x, y=spawn_y,
        dx=dx*get_bullet_speed(),
        dy=dy*get_bullet_speed(),
        r=bullet_r
    })
    if player_hand_throw==1 then
        player_hand_anim.right = 1
    else
        player_hand_anim.left = 1
    end
    player_hand_throw *= -1
end

function spawn_explosion(x, y, col)
    for i=1,8 do
        local angle = rnd(1)
        local speed = rnd(2)+1
        add(explosions, {
            x=x, y=y,
            dx=cos(angle)*speed, dy=sin(angle)*speed,
            life=20+rnd(10), col=col or 9
        })
    end
end

function spawn_xpshard(x, y)
    local angle = rnd(1)
    local dist = rnd(8)+2
    local sx = x + cos(angle)*dist
    local sy = y + sin(angle)*dist
    add(xpshards, {
        x=sx, y=sy, r=1, shimmer=rnd(1), anim=rnd(1), collected=false
    })
end

function get_enhancement_choices()
    local pool = {}
    for i=1,#enhancements do
        local enh = enhancements[i]
        local stat = enh.stat
        -- Don't show bullet_chance if already at max (2)
        if stat == "bullet_chance" and player_stats[stat] >= 2.0 then
            -- skip
        elseif (stat == "zone_damage" or stat == "bullet_explode") then
            if player_stats[stat] != 1 then
                add(pool, enh)
            end
        else
            add(pool, enh)
        end
    end
    local choices = {}
    for i=1,3 do
        if #pool == 0 then break end
        local idx = flr(rnd(#pool))+1
        add(choices, pool[idx]); deli(pool, idx)
    end
    return choices
end

function apply_enhancement(choice)
    local stat = choice.stat
    if stat == "zone_damage" or stat == "bullet_explode" then
        player_stats[stat] = 1
    else
        player_stats[stat] *= 1.5
    end
end

function get_player_speed() return player_max_speed * player_stats.speed end
function get_player_control() return player_stats.control end
function get_bullet_speed() return bullet_speed * player_stats.bullet_speed end
function get_bullet_interval()
    local val = bullet_interval / player_stats.bullet_interval
    return max(0.07, val)
end
function get_bullet_chance() return min(player_stats.bullet_chance, 2.0) end
function get_bullet_size()
    return min(1 * player_stats.bullet_size, 16)
end
function get_pickup_radius() return pickup_radius * player_stats.pickup_radius end

function check_enhancement()
    if not choose_enhancement and player_xp >= 10 then
    choose_enhancement = true
    enhancement_choices = get_enhancement_choices()
    selected_choice = 1
    play_menu_open_sfx() -- play menu open sound
    end
end

function _update()
    -- Update invincibility timer
    if player_invincible then
        player_invincible_timer -= 1
        if player_invincible_timer <= 0 then
            player_invincible = false
        end
    end

    if choose_enhancement then
        if btnp(0) or btnp(2) then
            selected_choice = (selected_choice-2)%#enhancement_choices+1
            play_menu_select_sfx()
        end
        if btnp(1) or btnp(3) then
            selected_choice = selected_choice%#enhancement_choices+1
            play_menu_select_sfx()
        end
        if btnp(4) or btnp(5) then
            apply_enhancement(enhancement_choices[selected_choice])
            choose_enhancement = false
            player_xp = 0
            play_menu_close_sfx()
        end
        return
    end

        -- PLAYER MOVEMENT INPUT
        local accel = player_accel * get_player_control()
        if btn(0) then player.vx -= accel end -- left
        if btn(1) then player.vx += accel end -- right
        if btn(2) then player.vy -= accel end -- up
        if btn(3) then player.vy += accel end -- down
    local control = get_player_control()
    local friction = 1 - (0.08 * control)
    player.vx *= friction
    player.vy *= friction
    if abs(player.vx) < 0.03 * control then player.vx = 0 end
    if abs(player.vy) < 0.03 * control then player.vy = 0 end
    local speed = sqrt(player.vx^2 + player.vy^2)
    local max_spd = get_player_speed()
    if speed > max_spd then
        player.vx *= max_spd/speed; player.vy *= max_spd/speed
    end
    player.x += player.vx; player.y += player.vy
    cam_x += (player.x - cam_x) * cam_lag
    cam_y += (player.y - cam_y) * cam_lag

    local drag_factor = 0.25
    player_hand_drag.leftx += ((-player.vx)*drag_factor - player_hand_drag.leftx)*0.25
    player_hand_drag.lefty += ((-player.vy)*drag_factor - player_hand_drag.lefty)*0.25
    player_hand_drag.rightx += ((-player.vx)*drag_factor - player_hand_drag.rightx)*0.25
    player_hand_drag.righty += ((-player.vy)*drag_factor - player_hand_drag.righty)*0.25
    player_feet_drag.leftx += ((-player.vx)*drag_factor - player_feet_drag.leftx)*0.25
    player_feet_drag.lefty += ((-player.vy)*drag_factor - player_feet_drag.lefty)*0.25
    player_feet_drag.rightx += ((-player.vx)*drag_factor - player_feet_drag.rightx)*0.25
    player_feet_drag.righty += ((-player.vy)*drag_factor - player_feet_drag.righty)*0.25

    -- SMOOTHER LOOK DIRECTION WITH DEAD ZONE
    local target = get_closest_enemy(player.x, player.y)
    local tx, ty = player.lookx, player.looky
    if target then
        local dx = target.x - player.x
        local dy = target.y - player.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist > 0.01 then
            local new_tx = dx / dist
            local new_ty = dy / dist
            -- dead zone: only update if direction changes enough
            local dot = player.lookx * new_tx + player.looky * new_ty
            if dot < 0.98 then -- about 11 degrees difference
                tx = new_tx
                ty = new_ty
            end
        end
    end
    local lerp_amt = 0.07 -- slower, smoother
    player.lookx = player.lookx + (tx - player.lookx) * lerp_amt
    player.looky = player.looky + (ty - player.looky) * lerp_amt
    player.eye_offx = 2 * player.lookx
    player.eye_offy = 1 * player.looky

    player.mouth_anim = abs(player.vx) + abs(player.vy) + sin(t()*0.5)*0.5

    player_hand_anim.left = max(0, player_hand_anim.left - 0.15)
    player_hand_anim.right = max(0, player_hand_anim.right - 0.15)

    local move_amt = sqrt(player.vx^2 + player.vy^2)
    local kick = min(1, move_amt * 2)
    if kick > 0.08 then
        player_feet_anim.left = min(0.4, kick)
        player_feet_anim.right = min(0.4, kick)
    else
        player_feet_anim.left = max(0, player_feet_anim.left - 0.1)
        player_feet_anim.right = max(0, player_feet_anim.right - 0.1)
    end

    while t() >= next_bullet_time do
        fire_bullet()
        if rnd(1) < (get_bullet_chance()-1) then fire_bullet() end
        next_bullet_time += get_bullet_interval()
    end
    if next_bullet_time < t() then
        next_bullet_time = t() + get_bullet_interval()
    end

    -- Robust bullet update: indexed loop, only delete on enemy hit or border
    local n_bullets = #bullets
    for i = n_bullets, 1, -1 do
        local b = bullets[i]
        b.x += b.dx
        b.y += b.dy
        local border = 256
        if abs(b.x - player.x) > border or abs(b.y - player.y) > border then
            deli(bullets, i)
        else
            for j = #enemies, 1, -1 do
                local e = enemies[j]
                if sqrt((e.x-b.x)^2+(e.y-b.y)^2) < (e.r + b.r) then
                    spawn_explosion(e.x, e.y, e.col)
                    spawn_xpshard(e.x, e.y)
                    play_enemy_death_sfx() -- enemy death sound
                    deli(enemies, j)
                    deli(bullets, i)
                    break
                end
            end
        end
    end

    while t() >= next_spawn_time do
        spawn_enemy_wave()
        next_spawn_time += enemy_spawn_interval
    end

    for e in all(enemies) do
        local dx = player.x - e.x
        local dy = player.y - e.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist > 0 then
            e.x += dx/dist * e.speed
            e.y += dy/dist * e.speed
        end
        -- Player collision with enemy
        if dist < player.r + e.r and not player_invincible then
            player_health -= 1
            player_invincible = true
            player_invincible_timer = 30 -- about 1 second at 30fps
            play_player_hit_sfx() -- player hit sound
        end
    end

    for ex in all(explosions) do
        ex.x += ex.dx; ex.y += ex.dy
        ex.life -= 1
        if ex.life < 0 then del(explosions, ex) end
    end

    local n=#xpshards
    for i=n,1,-1 do
        local s = xpshards[i]
        if not choose_enhancement and not s.collected then
            local dx = player.x - s.x
            local dy = player.y - s.y
            local dist = sqrt(dx*dx + dy*dy)
            if dist < get_pickup_radius() then
                player_xp += 1
                s.collected = true
                play_coin_pickup_sfx()
                check_enhancement()
                if choose_enhancement then
                    break
                end
            else
                s.anim = (s.anim + 0.008) % 1
            end
        elseif s.collected then
            deli(xpshards, i)
        end
    end
end

function draw_starfield()
    for s in all(stars) do
        local px = ((s.x - (cam_x-64)*s.d) % 128)
        local py = ((s.y - (cam_y-64)*s.d) % 128)
        pset(px, py, s.c)
    end
end

function draw_xpshard(s)
    local phase = (s.shimmer + t()*1 + s.anim) % 1
    local coin_color
    if phase > 0.5 then coin_color = 10 else coin_color = 9 end
    local grow = s.anim < 0.5 and s.anim*1.2 or (1-s.anim)*1.2
    circfill(s.x, s.y, s.r + grow*0.5, coin_color)
    if phase < 0.08+grow*0.04 then pset(s.x, s.y-s.r-1, 7) end
    if phase > 0.93 then circ(s.x, s.y, s.r+1, 10) end
end

function draw_player(p)
    -- Blinking effect if invincible
    if not player_invincible or (flr(t()*10)%2==0) then
        circfill(p.x, p.y, p.r, 7)
    end

    local hand_distance = p.r + 1.6
    local finger_len = 2.1
    for side=-1,1,2 do
        local hand_x = p.x + side*hand_distance + (side == -1 and player_hand_drag.leftx or player_hand_drag.rightx)
        local hand_y = p.y + (side == -1 and player_hand_drag.lefty or player_hand_drag.righty)
        circfill(hand_x, hand_y, 0.7, 7)
        circ(hand_x, hand_y, 0.7, 1)
        local flap = (side==1 and player_hand_anim.right or player_hand_anim.left) * 0.8
        for f=1,3 do
            local base_angle = side==1 and 0 or 1
            local spread = 0.5 + 0.25*(f-2)
            local finger_ang = base_angle + spread*(f-2) + flap
            local fx = hand_x + side*finger_len*cos(finger_ang)
            local fy = hand_y + finger_len*sin(finger_ang)
            line(hand_x, hand_y, fx, fy, 7)
            circfill(fx, fy, 0.3, 7)
        end
    end

    local foot_distance_x = p.r * 0.7
    local foot_distance_y = p.r + 2.1
    local toe_len = 2.1
    for side=-1,1,2 do
        local foot_x = p.x + side*foot_distance_x + (side == -1 and player_feet_drag.leftx or player_feet_drag.rightx)
        local foot_y = p.y + foot_distance_y + (side == -1 and player_feet_drag.lefty or player_feet_drag.righty)
        circfill(foot_x, foot_y, 0.7, 7)
        circ(foot_x, foot_y, 0.7, 1)
        local kick = (side==1 and player_feet_anim.right or player_feet_anim.left)
        for t=1,3 do
            local base_angle = 0.3 + 0.25*(t-2)
            local toe_ang = base_angle + kick
            local tx = foot_x + toe_len*sin(toe_ang)
            local ty = foot_y + toe_len*cos(toe_ang)
            line(foot_x, foot_y, tx, ty, 7)
            circfill(tx, ty, 0.3, 7)
        end
    end

    local eye_dist = 2.5
    local eye_y = -1 + p.eye_offy
    local eye_lx = p.x-eye_dist+p.eye_offx
    local eye_rx = p.x+eye_dist+p.eye_offx
    local eye_size = 1.2

    if not player_invincible or (flr(t()*10)%2==0) then
        circfill(eye_lx, p.y+eye_y, eye_size, 0)
        circfill(eye_rx, p.y+eye_y, eye_size, 0)
        local pupil_offx = p.eye_offx*0.8 + sin(t()*2)*0.3
        local pupil_offy = p.eye_offy*0.8 + cos(t()*2+p.x)*0.15
        circfill(eye_lx+pupil_offx, p.y+eye_y+pupil_offy, 0.5, 1)
        circfill(eye_rx+pupil_offx, p.y+eye_y+pupil_offy, 0.5, 1)
        circfill(eye_lx+pupil_offx*0.5, p.y+eye_y+pupil_offy*0.5, 0.22, 7)
        circfill(eye_rx+pupil_offx*0.5, p.y+eye_y+pupil_offy*0.5, 0.22, 7)
    end

    local mouth_w = 3
    local mouth_h = 1.2 + sin(t()*1.5+p.x)*0.5 + p.mouth_anim*0.3
    local mouth_y = p.y+2.5
    local mouth_x = p.x
    if not player_invincible or (flr(t()*10)%2==0) then
        oval(mouth_x-mouth_w/2, mouth_y-mouth_h/2, mouth_x+mouth_w/2, mouth_y+mouth_h/2, 1)
    end
end

function draw_explosion(ex)
    circfill(ex.x, ex.y, 1, ex.col or 9)
end

function draw_bullet(b)
    circfill(b.x, b.y, b.r, 7)
    circ(b.x, b.y, b.r, 7)
end

function _draw()
    cls()
    camera()
    draw_starfield()
    camera(cam_x-64, cam_y-64)

    for b in all(bullets) do
        draw_bullet(b)
    end

    for e in all(enemies) do
        -- Draw flame body (overlapping circles for a flame effect)
        circfill(e.x, e.y, e.r, 8) -- base red
        circfill(e.x, e.y - e.r*0.5, e.r*0.7, 9) -- orange
        circfill(e.x, e.y - e.r*0.9, e.r*0.4, 10) -- yellow tip
        -- Face
        local eye_y = e.y - e.r*0.2
        local eye_dx = e.r*0.3
        circfill(e.x-eye_dx, eye_y, 0.3, 0)
        circfill(e.x+eye_dx, eye_y, 0.3, 0)
        -- Mouth
        local mouth_y = e.y + e.r*0.2
        oval(e.x-0.5, mouth_y, e.x+0.5, mouth_y+0.4, 0)
    end

    for s in all(xpshards) do
        if not s.collected then draw_xpshard(s) end
    end

    for ex in all(explosions) do
        draw_explosion(ex)
    end

    draw_player(player)

    camera()
    if choose_enhancement then
        local box_x1 = 8
        local box_x2 = 120
        local box_y1 = 48
        local box_y2 = box_y1 + 3*14 + 6

        rectfill(box_x1,box_y1,box_x2,box_y2,1)
        rect(box_x1,box_y1,box_x2,box_y2,7)

        local option_count = #enhancement_choices
        local option_h = 14
        local start_y = box_y1+3

        for i=1,option_count do
            local y = start_y + (i-1)*option_h
            local selected = i==selected_choice
            if selected then
                rectfill(box_x1, y-2, box_x2, y+option_h-3, 11)
            end
            local enh = enhancement_choices[i]
            local stat = enh.stat
            local curr = player_stats[stat]
            local curr_txt, next_txt
            if stat=="zone_damage" or stat=="bullet_explode" then
                curr_txt = curr==1 and "ON" or "OFF"
                next_txt = "ON"
            else
                curr_txt = ""..flr(curr*100)/100
                next_txt = ""..flr(curr*1.5*100)/100
            end
            local name_x = box_x1+4
            local curr_x = name_x + #enh.name*4 + 4
            local dash_x = curr_x + #curr_txt*4
            local next_x = dash_x + 4
            if selected then
                print(enh.name, name_x, y, 0)
                print(curr_txt, curr_x, y, 8)
                print("-", dash_x, y, 7)
                print(next_txt, next_x, y, 7)
            else
                print(enh.name, name_x, y, 7)
                print(curr_txt, curr_x, y, 8)
                print("-", dash_x, y, 7)
                print(next_txt, next_x, y, 11)
            end
        end
    else
        print("xp: "..player_xp, 2, 2, 11)
    end
    -- Draw health
    print("health: "..player_health, 2, 10, 8)
end