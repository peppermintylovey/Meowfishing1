local myRun = _G.FishRun
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local fishingHud = playerGui:WaitForChild("FishingHud")
local castButton = fishingHud:WaitForChild("Cast") :: TextButton
local catchBox = playerGui:WaitForChild("CatchBox")

local ok, virtualInput = pcall(function()
	local vi = UserInputService:CreateVirtualInput()
	vi.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	return vi
end)
local vimOk, vim = pcall(game.GetService, game, "VirtualInputManager")

local function safeRefreshTouch()
	local vp = workspace.CurrentCamera.ViewportSize
	local tapPos = Vector2.new(vp.X * 0.25, vp.Y * 0.5)
	pcall(function()
		if vimOk and vim then
			local inset = GuiService:GetGuiInset()
			vim:SendTouchEvent(99, 0, tapPos.X + inset.X, tapPos.Y + inset.Y)
			RunService.Heartbeat:Wait()
			vim:SendTouchEvent(99, 2, tapPos.X + inset.X, tapPos.Y + inset.Y)
		elseif ok and virtualInput then
			virtualInput:SendTouch(99, tapPos, Enum.UserInputState.Begin)
			RunService.Heartbeat:Wait()
			virtualInput:SendTouch(99, tapPos, Enum.UserInputState.End)
		end
	end)
end

local function clickAtPos(pos: Vector2, holdTime: number?)
	if not (ok and virtualInput) then return end
	pcall(function()
		virtualInput:SendMousePosition(pos)
		RunService.RenderStepped:Wait()
		virtualInput:SendMouseButton(pos, Enum.UserInputType.MouseButton1, true, 0)
		task.wait(holdTime or 0.08)
		virtualInput:SendMouseButton(pos, Enum.UserInputType.MouseButton1, false, 0)
	end)
end

local function isCatchOpen(): boolean
	if not catchBox.Enabled then return false end
	local low = catchBox:FindFirstChild("Low")
	local box = low and low:FindFirstChild("Box")
	if box and box:IsA("GuiObject") and box.Visible then return true end
	local btn = catchBox:FindFirstChild("Catch", true)
	return btn ~= nil and btn:IsA("GuiObject") and btn.Visible
end

local function getCastText(): string
	local raw = castButton.ContentText ~= "" and castButton.ContentText or castButton.Text
	return string.lower(string.gsub(raw, "^%s*(.-)%s*$", "%1"))
end

-- Wait up to 3s for CatchBox or "bag it" to appear
local waitStart = os.clock()
while _G.FishRun == myRun and not isCatchOpen() and getCastText() ~= "bag it" and (os.clock() - waitStart) < 3 do
	RunService.RenderStepped:Wait()
end

-- 1. Dismiss CatchBox dialogue after 1.0s delay
if _G.FishRun == myRun and isCatchOpen() then
	task.wait(1)
	local attempts = 0
	while _G.FishRun == myRun and isCatchOpen() and attempts < 8 do
		attempts += 1
		local catchBtn = catchBox:FindFirstChild("Catch", true)
		local low = catchBox:FindFirstChild("Low")
		local box = low and low:FindFirstChild("Box")
		local targetPos = workspace.CurrentCamera.ViewportSize * 0.5
		if catchBtn and catchBtn:IsA("GuiObject") and catchBtn.Visible and catchBtn.AbsoluteSize.X > 0 then
			targetPos = catchBtn.AbsolutePosition + (catchBtn.AbsoluteSize * 0.5)
		elseif box and box:IsA("GuiObject") and box.Visible and box.AbsoluteSize.X > 0 then
			targetPos = box.AbsolutePosition + (box.AbsoluteSize * 0.5)
		end
		clickAtPos(targetPos, 0.08)
		task.wait(0.15)
	end
	RunService.RenderStepped:Wait()
	safeRefreshTouch()
	task.wait(0.15)
end

-- 2. Wait for "bag it" and press Cast
local bagWaitStart = os.clock()
while _G.FishRun == myRun and getCastText() ~= "bag it" and (os.clock() - bagWaitStart) < 2 do
	RunService.RenderStepped:Wait()
end

if _G.FishRun == myRun and getCastText() == "bag it" and castButton.AbsoluteSize.X > 0 then
	clickAtPos(castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5), 0.1)
end

-- 3. Final touch refresh before Stage 1 repeats
if _G.FishRun == myRun then
	task.wait(0.15)
	safeRefreshTouch()
end
