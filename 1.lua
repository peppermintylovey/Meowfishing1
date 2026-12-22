_G.FishRun = (_G.FishRun or 0) + 1
local myRun = _G.FishRun

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local castButton = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("FishingHud"):WaitForChild("Cast")
local virtualInput = UserInputService:CreateVirtualInput()
virtualInput.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
local vimOk, vim = pcall(game.GetService, game, "VirtualInputManager")

local buttonCenter = castButton.AbsolutePosition + (castButton.AbsoluteSize * 0.5)
virtualInput:SendMousePosition(buttonCenter)
virtualInput:SendMouseButton(buttonCenter, Enum.UserInputType.MouseButton1, true, 0)
task.wait(0.65)
virtualInput:SendMouseButton(buttonCenter, Enum.UserInputType.MouseButton1, false, 0)

RunService.RenderStepped:Wait()
local center = workspace.CurrentCamera.ViewportSize * 0.5
pcall(function()
	if vimOk and vim then
		local inset = GuiService:GetGuiInset()
		vim:SendTouchEvent(99, 0, center.X + inset.X, center.Y + inset.Y)
		RunService.Heartbeat:Wait()
		vim:SendTouchEvent(99, 2, center.X + inset.X, center.Y + inset.Y)
	else
		virtualInput:SendTouch(99, center, Enum.UserInputState.Begin)
		RunService.Heartbeat:Wait()
		virtualInput:SendTouch(99, center, Enum.UserInputState.End)
	end
end)
