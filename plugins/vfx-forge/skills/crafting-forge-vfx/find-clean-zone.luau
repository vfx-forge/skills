-- studio_execute_luau: the nearest spot with ground under it and no other
-- content within CLEAR studs. Returns its ground point as x, y, z.
local CLEAR = 250
local STEP = 200
local REACH = 2000

local content = {}

local function note(position: Vector3)
  table.insert(content, position)
end

for _, d in workspace:GetDescendants() do
  pcall(function()
    if d:IsA("Terrain") or d:IsA("Camera") then
      return
    end

    if d:IsA("BasePart") and d.Size.Magnitude < 400 then
      note(d.Position)
    elseif d:IsA("Attachment") then
      note(d.WorldPosition)
    end
  end)
end

local best, bestScore = nil, math.huge

for x = -REACH, REACH, STEP do
  for z = -REACH, REACH, STEP do
    local hit = workspace:Raycast(Vector3.new(x, 2000, z), Vector3.new(0, -4000, 0))

    if hit then
      local clear = true

      for _, p in content do
        if (Vector3.new(p.X, hit.Position.Y, p.Z) - hit.Position).Magnitude < CLEAR then
          clear = false
          break
        end
      end

      local score = math.abs(x) + math.abs(z)

      if clear and score < bestScore then
        best, bestScore = hit.Position, score
      end
    end
  end
end

if not best then
  return "no clear ground found: lower CLEAR or raise REACH"
end

return best.X, best.Y, best.Z
