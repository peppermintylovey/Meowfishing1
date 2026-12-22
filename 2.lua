local myRun = _G.FishRun
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local fishingHud = playerGui:WaitForChild("FishingHud")
local castButton = fishingHud:WaitForChild("Cast") :: TextButton

local ok, virtualInput = pcall(function()
	local vi = UserInputService:CreateVirtualInput()
	vi.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	return vi
end)
local vimOk, vim = pcall(game.GetService, game, "VirtualInputManager")

local savedCastPos = castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5)
local function getCastText(): string
	local raw = castButton.ContentText ~= "" and castButton.ContentText or castButton.Text
	return string.lower(string.gsub(raw, "^%s*(.-)%s*$", "%1"))
end

-- Wait until Cast text becomes "hook!" (or Stage 1 restarts)
local waitStart = os.clock()
while _G.FishRun == myRun and getCastText() ~= "hook!" do
	if castButton.AbsoluteSize.X > 0 then
		savedCastPos = castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5)
	end
	if os.clock() - waitStart > 25 then break end
	RunService.RenderStepped:Wait()
end

-- Click Cast and refresh mobile buttons if still on the same run
if _G.FishRun == myRun and getCastText() == "hook!" and ok and virtualInput then
	fishingHud.Enabled = true
	castButton.Visible = true
	RunService.RenderStepped:Wait()

	if castButton.AbsoluteSize.X > 0 then
		savedCastPos = castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5)
	end

	pcall(function()
		virtualInput:SendMousePosition(savedCastPos)
		RunService.RenderStepped:Wait()
		virtualInput:SendMouseButton(savedCastPos, Enum.UserInputType.MouseButton1, true, 0)
		task.wait(0.1)
		virtualInput:SendMouseButton(savedCastPos, Enum.UserInputType.MouseButton1, false, 0)
	end)

	RunService.RenderStepped:Wait()
	local vp = workspace.CurrentCamera.ViewportSize
	local tapPos = Vector2.new(vp.X * 0.25, vp.Y * 0.5)
	pcall(function()
		if vimOk and vim then
			local inset = GuiService:GetGuiInset()
			vim:SendTouchEvent(99, 0, tapPos.X + inset.X, tapPos.Y + inset.Y)
			RunService.Heartbeat:Wait()
			vim:SendTouchEvent(99, 2, tapPos.X + inset.X, tapPos.Y + inset.Y)
		else
			virtualInput:SendTouch(99, tapPos, Enum.UserInputState.Begin)
			RunService.Heartbeat:Wait()
			virtualInput:SendTouch(99, tapPos, Enum.UserInputState.End)
		end
	end)
	castButton.Visible = true
end
