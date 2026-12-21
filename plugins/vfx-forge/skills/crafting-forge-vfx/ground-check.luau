-- studio_execute_luau: the ground problems under ROOT that effect_lint does
-- not report, one line each. Point ROOT at the effect's Folder first.
local ROOT = workspace.MyEffect

local DIRECTIONS = {
  Top = Vector3.yAxis,
  Bottom = -Vector3.yAxis,
  Right = Vector3.xAxis,
  Left = -Vector3.xAxis,
  Back = Vector3.zAxis,
  Front = -Vector3.zAxis,
}

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local skipped = { ROOT }
params.FilterDescendantsInstances = skipped

local problems = {}

-- the first solid, visible surface below from, skipping effect parts and
-- characters
local function solidBelow(from: Vector3): number?
  for _ = 1, 30 do
    local hit = workspace:Raycast(from, Vector3.new(0, -1000, 0), params)

    if not hit then
      return nil
    end

    local part = hit.Instance
    local model = part:FindFirstAncestorWhichIsA("Model")
    local body = model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil

    if part:IsA("Terrain") or (part.CanCollide and part.Transparency < 0.95 and not body) then
      return hit.Position.Y
    end

    table.insert(skipped, part)
    params.FilterDescendantsInstances = skipped
  end

  return nil
end

local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.FilterDescendantsInstances = { ROOT }

-- whether a point sits inside solid ground: a solid part's box or solid
-- terrain. A ceiling or roof over the host is not ground
local function insideSolid(position: Vector3): boolean
  for _, part in workspace:GetPartBoundsInRadius(position, 0.05, overlap) do
    local model = part:FindFirstAncestorWhichIsA("Model")
    local body = model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil

    if part.CanCollide and part.Transparency < 0.95 and not body then
      return true
    end
  end

  local region = Region3.new(position - Vector3.one, position + Vector3.one):ExpandToGrid(4)
  local materials, occupancy = workspace.Terrain:ReadVoxels(region, 4)
  local size = materials.Size

  for x = 1, size.X do
    for y = 1, size.Y do
      for z = 1, size.Z do
        local material = materials[x][y][z]

        if material ~= Enum.Material.Air and material ~= Enum.Material.Water and occupancy[x][y][z] > 0.5 then
          return true
        end
      end
    end
  end

  return false
end

-- the ground at a host: the surface just under it, or, when the host is
-- inside solid ground, the surface over it
local function groundUnder(position: Vector3): number?
  if insideSolid(position) then
    local over = solidBelow(position + Vector3.new(0, 300, 0))

    if over and over > position.Y then
      return over
    end
  end

  return solidBelow(position + Vector3.new(0, 0.5, 0))
end

local function largest(sequence: NumberSequence): number
  local most = 0

  for _, k in sequence.Keypoints do
    most = math.max(most, k.Value + k.Envelope)
  end

  return most
end

local function report(instance: Instance, text: string)
  table.insert(problems, `{instance:GetFullName()}: {text}`)
end

-- the checks effect_lint does not make: its ground_cut covers camera facing
-- emitters. a Part host emits across its volume, so its lowest face is where
-- particles can start nearest the ground. Size is a radius
for _, d in ROOT:GetDescendants() do
  local host = d.Parent

  if d:IsA("ParticleEmitter") then
    local cf = if host:IsA("Attachment")
      then host.WorldCFrame
      elseif host:IsA("BasePart") then host.CFrame - Vector3.new(0, host.Size.Y / 2, 0)
      else nil

    local ground = cf and groundUnder(cf.Position)

    if cf and ground then
      local height = cf.Y - ground
      local direction = cf:VectorToWorldSpace(DIRECTIONS[d.EmissionDirection.Name])
      local vertical = math.abs(direction.Y) > 0.9
      local flat = d.Orientation == Enum.ParticleOrientation.VelocityPerpendicular and vertical
      local upright = d.Orientation == Enum.ParticleOrientation.VelocityParallel and vertical
      local size = largest(d.Size)

      if height < -0.05 then
        report(d, `its host is {string.format("%.2f", -height)} studs under the ground`)
      elseif flat and height < 1 and (height < 0.05 or height > 0.6) then
        report(d, `flat ground layer sits {string.format("%.2f", height)} above the ground (want 0.05 to 0.6)`)
      elseif upright and height < size then
        report(d, `an upright sheet of Size {string.format("%.1f", size)} at {string.format("%.2f", height)} above the ground: the ground cuts its lower half`)
      end

      if not flat and d.Speed.Max >= 2 and height < 3 and direction.Y < 0 and d.SpreadAngle.X < 90 then
        report(d, "emits downward into the ground")
      end
    end
  elseif d:IsA("Beam") then
    for _, a in { d.Attachment0, d.Attachment1 } do
      local ground = a and groundUnder(a.WorldPosition)

      if ground and a.WorldPosition.Y < ground - 0.05 then
        report(d, `attachment {a.Name} is under the ground`)
      end
    end
  end
end

if #problems == 0 then
  return "ground check: clean"
end

return table.concat(problems, "\n")
