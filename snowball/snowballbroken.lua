function spawn_enemy_wave()
    -- Ensure enemies table exists
    if not enemies then enemies = {} end
    -- Ensure player exists
    if not player or not player.x or not player.y then
        print("ERROR: player missing or invalid")
        return
    end
    local num = enemies_per_wave or 1
    for i=1,num do
        local px = player.x
        local py = player.y
        local angle = rnd(1)
        local dist = 40 + rnd(40)
        local ex = mid(16, px + cos(angle)*dist, 112)
        local ey = mid(16, py + sin(angle)*dist, 112)
        add(enemies, {x=ex, y=ey, speed=enemy_speed or 0.5, r=6, col=8})
    end
    end
    if num then
        print("spawn_enemy_wave: spawned "..num.." enemy(ies)")
    end
num_ice_layers = 2
num_stars = 20
ice_layers = {
    {c=0, d=0.08},   -- very dark, very slow/far
    {c=1, d=0.15}    -- dark blue, slow/far
}
num_ice_chunks = 8
num_snow_particles = 5
ice_chunks = {}
snow_particles = {}
stars = {}

num_star_layers = 4
star_layers = {
    {d=0.2, c=2}, {d=0.4, c=3}, {d=0.7, c=4}, {d=1.0, c=5}
}

player = {}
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
-- removed stray end
-- ...existing code...
-- ...existing code...
    ice_chunks = {}
    for i=1,num_ice_chunks do
        local layer_idx = flr(rnd(num_ice_layers))+1
        local layer = ice_layers[layer_idx]
        add(ice_chunks, {
            x = rnd(256),
            y = rnd(256),
            d = layer.d,
            c = layer.c,
            r = 8 + rnd(16)
        })
    end
    snow_particles = {}
    for i=1,num_snow_particles do
        add(snow_particles, {
            x = rnd(128),
            y = rnd(128),
            d = 0.3 + rnd(0.2),
            speed = 0.03 + rnd(0.04),
            c = 7
        })
    end
    player = {
        x=64, y=64, dx=0, dy=0, vx=0, vy=0, r=4,
        eye_offx=2, eye_offy=0, mouth_anim=0,
        lookx=0, looky=0
    }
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
    player_feet_drag = {leftx=0, lefty=0, rightx=0, righty=0}
    selected_choice = 1
    player_hand_throw = 1
    player_hand_anim = {left=0, right=0}
    player_feet_anim = {left=0, right=0}
    player_hand_drag = {leftx=0, lefty=0, rightx=0, righty=0}
    player_feet_drag = {leftx=0, lefty=0, rightx=0, righty=0}
end
function draw_frozen_lake_parallax()
    -- Draw static ice chunks (clouds)
    for s in all(ice_chunks) do
        circfill(s.x % 128, s.y % 128, s.r, s.c)
    end
    -- Dante's ninth circle: icy mountains, parallax, light snow
    local cam_dx = cam_x - 64
    local cam_dy = cam_y - 64
    -- Parallax mountain layers
    for layer=1,3 do
        local y_base = 32 + layer*12
        local color = layer == 1 and 6 or (layer == 2 and 12 or 1)
        local parallax = 0.2 + layer*0.15
        for i=0,4 do
            local x1 = (i*48 - cam_dx*parallax) % 128
            local x2 = ((i+1)*48 - cam_dx*parallax) % 128
            local peak = y_base - 8 - rnd(6)
            -- Draw mountain as filled triangle
            draw_triangle(x1, y_base, x2, y_base, (x1+x2)/2, peak, color)
        end
    end
end
-- Draw a filled triangle using lines (Pico-8 has no tri function)
function draw_triangle(x1, y1, x2, y2, x3, y3, col)
    -- Simple filled triangle using fillp and line
        -- Draw jagged mountain silhouette
        local prev_x = 0
        local prev_y = y_base
        for i=0,8 do
            local x = (i*16 - cam_dx*parallax) % 128
            local peak_y = y_base - 8 - rnd(8)
            line(prev_x, prev_y, x, peak_y, color)
            circfill(x, peak_y, 2+rnd(2), color)
            prev_x = x
            prev_y = peak_y
        end
    -- Connect last peak to right edge
    line(prev_x, prev_y, 128, y_base, color)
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
    local dx, dy
    if target then
        dx = target.x - player.x
        dy = target.y - player.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist == 0 then dist = 1 end
        dx = dx / dist
        dy = dy / dist
    else
        -- fire in direction of movement if no enemy
        local mv = sqrt(player.vx^2 + player.vy^2)
        if mv > 0.01 then
            dx = player.vx / mv
            dy = player.vy / mv
        else
            dx = cos(0.25) -- default slight angle
            dy = sin(0.25)
        end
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
    end
end

function _update()
    if choose_enhancement then
        if btnp(0) or btnp(2) then selected_choice = (selected_choice-2)%#enhancement_choices+1 end
        if btnp(1) or btnp(3) then selected_choice = selected_choice%#enhancement_choices+1 end
        if btnp(4) or btnp(5) then
            apply_enhancement(enhancement_choices[selected_choice])
            choose_enhancement = false
            player_xp = 0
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
    player.x = mid(8, player.x + player.vx, 120)
    player.y = mid(8, player.y + player.vy, 120)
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

    -- SMOOTH LOOK DIRECTION
    local target = get_closest_enemy(player.x, player.y)
    local dx, dy, tx, ty
    if target then
        dx = target.x - player.x
        dy = target.y - player.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist == 0 then dist = 1 end
        dx = dx / dist
        dy = dy / dist
    else
        -- fire in direction of movement if no enemy
        local mv = sqrt(player.vx^2 + player.vy^2)
        if mv > 0.01 then
            dx = player.vx / mv
            dy = player.vy / mv
        else
            dx = cos(0.25) -- default slight angle
            dy = sin(0.25)
        end
    end
    tx = dx
    ty = dy
    local lerp_amt = 0.13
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
                    deli(enemies, j)
                    deli(bullets, i)
                    break
                end
            end
        end
    end

    local max_loops = 10
    local loops = 0
    while t() >= next_spawn_time and loops < max_loops do
        spawn_enemy_wave()
        next_spawn_time += enemy_spawn_interval
        loops += 1
    end
    if next_spawn_time < t() then
        next_spawn_time = t() + enemy_spawn_interval
    end

    for e in all(enemies) do
        local dx = player.x - e.x
        local dy = player.y - e.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist > 0 then
            e.x += dx/dist * e.speed
            e.y += dy/dist * e.speed
        end
    -- removed debug print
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
    -- Black border for visibility
    circfill(p.x, p.y, p.r+1.2, 0)
    circfill(p.x, p.y, p.r, 7)
    -- Thinner outline for hands, outline whole hand shape
    local finger_len = 2.1
    for side=-1,1,2 do
        local hand_x = p.x + side*hand_distance + (side == -1 and player_hand_drag.leftx or player_hand_drag.rightx)
        local hand_y = p.y + (side == -1 and player_hand_drag.lefty or player_hand_drag.righty)
        circ(hand_x, hand_y, 0.8, 0) -- thin outline
        circfill(hand_x, hand_y, 0.7, 7)
        circ(hand_x, hand_y, 0.7, 1)
        local flap = (side==1 and player_hand_anim.right or player_hand_anim.left) * 0.8
    -- ...existing code...
    -- Thinner outline for feet, outline whole foot shape
    local foot_distance_x = p.r * 0.7
    local foot_distance_y = p.r + 2.1
    local toe_len = 2.1
    for side=-1,1,2 do
        local foot_x = p.x + side*foot_distance_x + (side == -1 and player_feet_drag.leftx or player_feet_drag.rightx)
        local foot_y = p.y + foot_distance_y + (side == -1 and player_feet_drag.lefty or player_feet_drag.righty)
        circ(foot_x, foot_y, 0.8, 0) -- thin outline
        circfill(foot_x, foot_y, 0.7, 7)
        circ(foot_x, foot_y, 0.7, 1)
        local kick = (side==1 and player_feet_anim.right or player_feet_anim.left)
        for t=1,3 do
            local base_angle = 0.3 + 0.25*(t-2)
            local toe_ang = base_angle + kick
            local tx = foot_x + toe_len*sin(toe_ang)
            local ty = foot_y + toe_len*cos(toe_ang)
            circ(tx, ty, 0.32, 0) -- thin outline for toes
            line(foot_x, foot_y, tx, ty, 7)
            circfill(tx, ty, 0.3, 7)
        end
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

    circfill(eye_lx, p.y+eye_y, eye_size, 0)
    circfill(eye_rx, p.y+eye_y, eye_size, 0)
    local pupil_offx = p.eye_offx*0.8 + sin(t()*2)*0.3
    local pupil_offy = p.eye_offy*0.8 + cos(t()*2+p.x)*0.15
    circfill(eye_lx+pupil_offx, p.y+eye_y+pupil_offy, 0.5, 1)
    circfill(eye_rx+pupil_offx, p.y+eye_y+pupil_offy, 0.5, 1)
    circfill(eye_lx+pupil_offx*0.5, p.y+eye_y+pupil_offy*0.5, 0.22, 7)
    circfill(eye_rx+pupil_offx*0.5, p.y+eye_y+pupil_offy*0.5, 0.22, 7)

    local mouth_w = 3
    local mouth_h = 1.2 + sin(t()*1.5+p.x)*0.5 + p.mouth_anim*0.3
    local mouth_y = p.y+2.5
    local mouth_x = p.x
    oval(mouth_x-mouth_w/2, mouth_y-mouth_h/2, mouth_x+mouth_w/2, mouth_y+mouth_h/2, 1)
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
    rectfill(0,0,127,127,12) -- simple blue background
    -- removed forced player position assignment
    print("UPDATE LOOP RUNNING")
    circfill(player.x, player.y, 6, 8) -- draw player as a red circle
    print("DRAW LOOP RUNNING", 32, 60, 7)
end

    for b in all(bullets) do
        draw_bullet(b)
    end

    for e in all(enemies) do
        -- Red devil body (classic)
        circfill(e.x, e.y, e.r, 8) -- always red
        -- Eyes that look toward player
        local px = player.x
        local py = player.y
        local dx = px - e.x
        local dy = py - e.y
        local dist = sqrt(dx*dx + dy*dy)
    local eye_offset = 2
    local eye_y = 1 -- lowered eyes
        local pupil_mag = 0.4
        local pupil_x = dist > 0 and dx/dist*pupil_mag or 0
        local pupil_y = dist > 0 and dy/dist*pupil_mag or 0
    -- Indent at top center to suggest horns
    local indent_w = 4
    local indent_h = 2
    local indent_x1 = e.x - indent_w/2
    local indent_x2 = e.x + indent_w/2
    local indent_y = e.y - e.r
    rectfill(indent_x1, indent_y, indent_x2, indent_y + indent_h, 0)
    circfill(e.x-eye_offset, e.y+eye_y, 0.7, 0)
    circfill(e.x+eye_offset, e.y+eye_y, 0.7, 0)
    circfill(e.x-eye_offset+pupil_x, e.y+eye_y+pupil_y, 0.3, 7)
    circfill(e.x+eye_offset+pupil_x, e.y+eye_y+pupil_y, 0.3, 7)
    -- Menacing mouth: sharp frown with fangs
    local mouth_y = e.y+5
    oval(e.x-2, mouth_y, e.x+2, mouth_y+2, 7)
    line(e.x-2, mouth_y+1, e.x+2, mouth_y+1, 0)
    -- Fangs
    line(e.x-1, mouth_y+2, e.x-1, mouth_y+3, 7)
    line(e.x+1, mouth_y+2, e.x+1, mouth_y+3, 7)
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
end
