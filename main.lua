RNG = love.math.newRandomGenerator(os.time())
WIDTH, HEIGHT = love.graphics.getDimensions()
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

local function movePong(obj, dt)
  local rad = math.rad(obj.theta)
  obj.x = obj.x + math.cos(rad) * obj.speed * dt
  obj.y = obj.y - math.sin(rad) * obj.speed * dt
end

local function bouncePong(obj)
  -- Right Wall
  if obj.x + obj.radius >= WIDTH then
    obj.theta = 180 - obj.theta
    obj.x = WIDTH - obj.radius
  end
  -- Top Wall
  if obj.y - obj.radius <= 0 then
    obj.theta = 360 - obj.theta
    obj.y = obj.radius
  end
  -- Left Wall
  if obj.x - obj.radius <= 0 then
    obj.theta = 180 - obj.theta
    obj.x = obj.radius
  end
  -- Bottom Wall
  if obj.y + obj.radius >= HEIGHT then
    obj.theta = 360 - obj.theta
    obj.y = HEIGHT - obj.radius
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
    radius = 8,
    speed = 300,
    theta = 30,
  }
end

function love.update(dt)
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
  movePong(pong, dt)
  bouncePong(pong)
end

function love.draw()
  love.graphics.rectangle("fill", player.x, player.y, rect.width, rect.height)
  love.graphics.rectangle("fill", computer.x, computer.y, rect.width, rect.height)
  love.graphics.circle("fill", pong.x, pong.y, pong.radius)
  drawDottedLine(WIDTH/2, 0, 10, 15, HEIGHT, 10)
end
