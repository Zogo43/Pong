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

local function bouncePong()
  -- Player Collision
  if pong.x + pong.radius >= player.x and pong.x + pong.radius <= player.x + rect.width then
    if pong.y >= player.y and pong.y <= player.y + rect.height then
      pong.theta = 180 - pong.theta
      pong.x = player.x - pong.radius
      -- obj.has_bounced = obj.has_bounced + 1
    end
  end
  -- Top Wall
  if pong.y - pong.radius <= 0 then
    pong.theta = 360 - pong.theta
    pong.y = pong.radius
  end
  -- Computer Collision  
  if pong.x <= computer.x + rect.width and pong.x >= computer.x then
    if pong.y >= computer.y and pong.y <= computer.y + rect.height then
      pong.theta = 180 - pong.theta
      pong.x = computer.x + rect.width
      -- obj.has_bounced = obj.has_bounced + 1
    end
  end
  -- Bottom Wall
  if pong.y + pong.radius >= HEIGHT then
    pong.theta = 360 - pong.theta
    pong.y = HEIGHT - pong.radius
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
  movePong(dt)
  bouncePong()
end

local function computer_behaviour()
  if pong.y - rect.height/2 >= 0 then
    if pong.y + rect.height/2 <= HEIGHT then
    	computer.y = pong.y - rect.height/2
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
    x = WIDTH/2-5,
    y = HEIGHT/2,
    radius = 7,
    init_speed = 225,
    speed = 400,
    theta = 30,
    has_bounced = 0,
  }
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
end
