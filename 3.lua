local myRun = _G.FishRun
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local fishingHud = playerGui:WaitForChild("FishingHud")
local castButton = fishingHud:WaitForChild("Cast")
local chatReel = playerGui:WaitForChild("ChatReel")
local gaugeFace = chatReel:WaitForChild("Gauge"):WaitForChild("Face")
local bobber = gaugeFace:WaitForChild("Bobber")
local band = bobber:WaitForChild("Ball"):WaitForChild("Extra"):WaitForChild("Band")
local green = gaugeFace:WaitForChild("Tension"):WaitForChild("Green")

local ok, virtualInput = pcall(function()
	local vi = UserInputService:CreateVirtualInput()
	vi.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	return vi
end)

local isHolding, hasStarted = false, false
local savedCastPos = castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5)

local function setHold(hold: boolean)
	if isHolding == hold or not (ok and virtualInput) then return end
	isHolding = hold
	if fishingHud.Enabled and castButton.Visible and castButton.AbsoluteSize.X > 0 then
		savedCastPos = castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5)
	end
	virtualInput:SendMousePosition(savedCastPos)
	virtualInput:SendMouseButton(savedCastPos, Enum.UserInputType.MouseButton1, hold, 0)
end

local function isActive(): boolean
	if not chatReel.Enabled or not band.Visible then return false end
	if (band:IsA("ImageLabel") or band:IsA("ImageButton")) and band.ImageTransparency >= 1 and band.BackgroundTransparency >= 1 then return false end
	if not (band:IsA("ImageLabel") or band:IsA("ImageButton")) and band.BackgroundTransparency >= 1 then return false end
	local cur: Instance? = band.Parent
	while cur and cur:IsA("GuiObject") do
		if not cur.Visible or (cur:IsA("CanvasGroup") and cur.GroupTransparency >= 1) then return false end
		cur = cur.Parent
	end
	local vp, pos, size = workspace.CurrentCamera.ViewportSize, bobber.AbsolutePosition, bobber.AbsoluteSize
	return not (pos.X + size.X < 0 or pos.X > vp.X or pos.Y + size.Y < 0 or pos.Y > vp.Y)
end

while _G.FishRun == myRun do
	if not isActive() then
		if hasStarted then break end
	else
		hasStarted = true
		local bandY = band.AbsolutePosition.Y + (band.AbsoluteSize.Y * 0.5)
		local greenY = green.AbsolutePosition.Y + (green.AbsoluteSize.Y * 0.5)
		if bandY <= greenY then setHold(false) elseif bandY > greenY + 2 then setHold(true) end
	end
	RunService.RenderStepped:Wait()
end

setHold(false)
