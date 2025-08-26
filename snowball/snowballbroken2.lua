player = {x=64, y=64, r=4, vx=0, vy=0}
enemies = {}
bullets = {}
xpshards = {}
player_xp = 0
player_total_xp = 0
player_speed = 1.0
player_accel = 0.11
bullet_speed = 1.5
next_bullet_time = 0
enemy_speed = 0.5
spawn_timer = 0

function _init()
    player = {x=64, y=64, r=4, vx=0, vy=0}
    enemies = {}
    bullets = {}
    xpshards = {}
    player_xp = 0
    player_total_xp = 0
    next_bullet_time = 0
    spawn_timer = 0
end

function _update()
    -- Player movement
    if btn(0) then player.vx -= player_accel end
    if btn(1) then player.vx += player_accel end
    if btn(2) then player.vy -= player_accel end
    if btn(3) then player.vy += player_accel end
    player.vx *= 0.9
    player.vy *= 0.9
    player.x += player.vx
    player.y += player.vy

    -- Fire bullets
    if t() > next_bullet_time then
        add(bullets, {x=player.x, y=player.y, dx=1, dy=0, r=2})
        next_bullet_time = t() + 0.5
    end
    -- Move bullets
    for b in all(bullets) do
        b.x += b.dx * bullet_speed
        b.y += b.dy * bullet_speed
    end
    -- Spawn enemies
    spawn_timer += 1
    if spawn_timer > 60 then
        local ex = rnd(128)
        local ey = rnd(128)
        add(enemies, {x=ex, y=ey, r=4})
        spawn_timer = 0
    end
    -- Move enemies toward player
    for e in all(enemies) do
        local dx = player.x - e.x
        local dy = player.y - e.y
        local dist = sqrt(dx*dx + dy*dy)
        if dist > 0 then
            e.x += dx/dist * enemy_speed
            e.y += dy/dist * enemy_speed
        end
    end
    -- Bullet/enemy collision
    for b in all(bullets) do
        for e in all(enemies) do
            if sqrt((e.x-b.x)^2+(e.y-b.y)^2) < e.r + b.r then
                add(xpshards, {x=e.x, y=e.y, r=2})
                del(enemies, e)
                del(bullets, b)
                break
            end
        end
    end
    -- Player/xpshard collision
    for s in all(xpshards) do
        if sqrt((player.x-s.x)^2+(player.y-s.y)^2) < player.r + s.r then
            player_xp = (player_xp + 1) % 11
            player_total_xp += 1
            del(xpshards, s)
        end
    end
end

function _draw()
    cls()
    -- Draw player
    circfill(player.x, player.y, player.r, 7)
    -- Draw enemies
    for e in all(enemies) do
        circfill(e.x, e.y, e.r, 8)
    end
    -- Draw bullets
    for b in all(bullets) do
        circfill(b.x, b.y, b.r, 6)
    end
    -- Draw XP shards
    for s in all(xpshards) do
        circfill(s.x, s.y, s.r, 10)
    end
    -- XP bar (green, fills as player_xp goes from 0 to 10)
    local bar_x = 0
    local bar_y = 0
    local bar_w = 128
    local bar_h = 6
    local fill = min(player_xp,10)/10 * bar_w
    rectfill(bar_x, bar_y, bar_x+bar_w-1, bar_y+bar_h-1, 3)
    rectfill(bar_x, bar_y, bar_x+fill-1, bar_y+bar_h-1, 11)
    -- XP text (total XP only)
    local xp_txt = "xp: "..player_total_xp
    print(xp_txt, 2, 2, 7)
end