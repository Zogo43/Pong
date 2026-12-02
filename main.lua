RNG = love.math.newRandomGenerator(os.time())
WIDTH, HEIGHT = love.graphics.getDimensions()
PLAYER_SCORE = 0
COMPUTER_SCORE = 0
GAME_START = false
GAME_OVER = false

local rect
local player
local computer
local pong
local font
local beeep
local peeeeeep
local plop

--- Draws a vertical dotted line using recursion.
local function drawDottedLine(x, start, length, space, height, width)
  love.graphics.setLineWidth(width)
  if start + length >= height then
     return
  else
  love.graphics.line(x, start, x, start+length)
  drawDottedLine(x, start+length+space, length, space, height, width)
  end
end

local function movePong(dt)
  local rad = math.rad(pong.theta)
  pong.x = pong.x + math.cos(rad) * pong.speed * dt
  pong.y = pong.y - math.sin(rad) * pong.speed * dt
end

local function mirrorAngle()
  local mirrored_angle = 180 - pong.theta
  if mirrored_angle < 0 then
    mirrored_angle = 360 + mirrored_angle
  end
  if mirrored_angle >= 270 and mirrored_angle < 330 then
    mirrored_angle = 330
  end
  if mirrored_angle <= 270 and mirrored_angle > 210 then
    mirrored_angle = 210
  end
  if mirrored_angle >= 90 and mirrored_angle < 150 then
    mirrored_angle = 150
  end
  if mirrored_angle <= 90 and mirrored_angle < 30 then
    mirrored_angle = 30
  end
  return mirrored_angle
end

local function bouncePong()
  -- Player Collision
  if pong.x + pong.radius >= player.x and pong.x + pong.radius <= player.x + rect.width then
    if pong.y >= player.y and pong.y <= player.y + rect.height then
      pong.theta = 180 - pong.theta + math.random(-20,20)
      pong.x = player.x - pong.radius
      pong.has_bounced = true
      love.audio.play(plop)
    end
  end
  -- Computer Collision  
  if pong.x <= computer.x + rect.width and pong.x >= computer.x then
    if pong.y >= computer.y and pong.y <= computer.y + rect.height then
      pong.theta = 180 - pong.theta + math.random(-20,20)
      pong.x = computer.x + rect.width
      pong.has_bounced = true
      love.audio.play(plop)
    end
  end
  -- Right Wall
  if pong.x + pong.radius >= WIDTH then
    COMPUTER_SCORE = COMPUTER_SCORE + 1
    pong.has_bounced = false
    pong.x = pong.init_x
    pong.y = pong.init_y + math.random(-150,150)
    pong.theta = mirrorAngle()
    love.audio.play(peeeeeep)
  end
  -- Top Wall
  if pong.y - pong.radius <= 0 then
    pong.theta = 360 - pong.theta
    pong.y = pong.radius
    love.audio.play(beeep)
  end
  -- Left Wall
  if pong.x <= 0 then
    PLAYER_SCORE = PLAYER_SCORE + 1
    pong.has_bounced = false
    pong.x = pong.init_x
    pong.y = pong.init_y + math.random(-150,150)
    pong.theta = mirrorAngle()
    love.audio.play(peeeeeep)
  end
  -- Bottom Wall
  if pong.y + pong.radius >= HEIGHT then
    pong.theta = 360 - pong.theta
    pong.y = HEIGHT - pong.radius
    love.audio.play(beeep)
  end
end

local function player_behaviour(dt)
  if love.keyboard.isDown("up") then
    if 0 <= player.y then
      player.y = player.y - 300 * dt
    end
  end
  if love.keyboard.isDown("down") then
    if player.y + rect.height <= HEIGHT then
      player.y = player.y + 300 * dt
    end
  end
end

local function pong_behaviour(dt)
  if pong.has_bounced then
    pong.speed = 600
  else
    pong.speed = pong.init_speed
  end
  movePong(dt)
  bouncePong()
end

local function moveTowardsPong()
  local increment = 4
  if pong.y > computer.y + rect.height/2 then
  	computer.y = computer.y + increment
  end
  if pong.y < computer.y + rect.height/2 then
  	computer.y = computer.y - increment
  end
end

local function computer_behaviour()
  if pong.y - rect.height/2 >= 0 then
    if pong.y + rect.height/2 <= HEIGHT then
      moveTowardsPong()
    end
  end
end

-- local function gameStart(state)
--   if love.keyboard.isDown("space") then
--     state = true
--   end
-- end

function love.load()
  rect = {
    width = 15,
    height = 100
  }
  player = {
    x = WIDTH-80,
    y = HEIGHT/2 - rect.height/2
  }
  computer = {
    x = 80,
    y = player.y
  }
  pong = {
    init_x = WIDTH/2-5,
    x = WIDTH/2-5,
    init_y = HEIGHT/2,
    y = HEIGHT/2,
    radius = 7,
    init_speed = 225,
    speed = 400,
    theta = 30,
    has_bounced = false,
  }
  font = love.graphics.newFont("Assets/Font/pong-score.otf", 60)
  beeep = love.audio.newSource("Assets/SFX/ping_pong_8bit_beeep.ogg", "static")
  peeeeeep = love.audio.newSource("Assets/SFX/ping_pong_8bit_peeeeeep.ogg", "static")
  plop = love.audio.newSource("Assets/SFX/ping_pong_8bit_plop.ogg", "static")
end

function love.update(dt)
  player_behaviour(dt)
  pong_behaviour(dt)
  computer_behaviour()
end

function love.draw()
  love.graphics.rectangle("fill", player.x, player.y, rect.width, rect.height)
  love.graphics.rectangle("fill", computer.x, computer.y, rect.width, rect.height)
  love.graphics.rectangle("fill", pong.x, pong.y, pong.radius*2, pong.radius*2)
  drawDottedLine(WIDTH/2, 0, 10, 15, HEIGHT, 10)
  love.graphics.print(COMPUTER_SCORE, font, WIDTH/4, 50)
  love.graphics.print(PLAYER_SCORE, font, WIDTH*3/4, 50)
end
