--[[
	Lotti's Menu - Updated Welcome Text + Exit Button Removed

	Place this LocalScript inside:
	StarterPlayer > StarterPlayerScripts
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local MENU_KEY = Enum.KeyCode.RightShift
local MENU_VERSION = "v2.3"
local CORNER_RADIUS = 18
local CARD_CORNER_RADIUS = 14
local BUTTON_CORNER_RADIUS = 12

-- Fonts
local FONT_LOGO = Enum.Font.FredokaOne
local FONT_TITLE = Enum.Font.GothamBlack
local FONT_SECTION = Enum.Font.Arcade
local FONT_HEADING = Enum.Font.GothamSemibold
local FONT_BODY = Enum.Font.SourceSansSemibold
local FONT_SMALL = Enum.Font.SourceSans
local FONT_BUTTON = Enum.Font.GothamBold

local ICONS = {
	Main = "⌂",
	Settings = "⚙",
	TB = "✦",
	ESP = "◉",
	Version = "★",
	Welcome = "✦",
	Player = "☻",
	Blur = "◌",
	Transparency = "◫",
	Theme = "✧",
	Dark = "☾",
	Light = "☀",
	Update = "⟲",
	Spark = "✦",
	Eye = "◉",
	Target = "◎",
}

local themes = {
	Dark = {
		Background = Color3.fromRGB(20, 22, 28),
		Sidebar = Color3.fromRGB(26, 29, 37),
		Card = Color3.fromRGB(32, 35, 45),
		Accent = Color3.fromRGB(124, 132, 173),
		AccentHover = Color3.fromRGB(146, 155, 194),
		TabActive = Color3.fromRGB(60, 68, 84),
		TabHover = Color3.fromRGB(48, 54, 68),
		Text = Color3.fromRGB(245, 247, 255),
		SubText = Color3.fromRGB(168, 174, 194),
		Stroke = Color3.fromRGB(58, 63, 78),
		Success = Color3.fromRGB(105, 186, 137),
		Glow = Color3.fromRGB(170, 180, 230),
	},
	Light = {
		Background = Color3.fromRGB(235, 238, 245),
		Sidebar = Color3.fromRGB(220, 224, 234),
		Card = Color3.fromRGB(250, 251, 255),
		Accent = Color3.fromRGB(140, 149, 168),
		AccentHover = Color3.fromRGB(120, 130, 150),
		TabActive = Color3.fromRGB(205, 211, 223),
		TabHover = Color3.fromRGB(220, 225, 235),
		Text = Color3.fromRGB(28, 31, 40),
		SubText = Color3.fromRGB(93, 99, 116),
		Stroke = Color3.fromRGB(190, 196, 210),
		Success = Color3.fromRGB(90, 165, 120),
		Glow = Color3.fromRGB(190, 198, 220),
	},
}

local state = {
	themeName = "Dark",
	theme = themes.Dark,
	menuTransparency = 0,
	menuOpen = true,
	blurEnabled = true,
	currentTab = "Main",
	originalWindowSize = UDim2.fromOffset(650, 410),
}

local registry = {
	Background = {},
	Sidebar = {},
	Card = {},
	Text = {},
	SubText = {},
	Stroke = {},
	Accent = {},
	Tab = {},
	ToggleTrack = {},
	LogoGlow = {},
}

local tabButtons = {}
local pages = {}

local function register(object, category)
	local bucket = registry[category]

	if bucket then
		bucket[#bucket + 1] = object
	end

	return object
end

local function create(className, props, parent)
	local object = Instance.new(className)

	for property, value in pairs(props) do
		object[property] = value
	end

	object.Parent = parent
	return object
end

local function tween(object, info, props)
	TweenService:Create(object, info, props):Play()
end

local function addCorner(object, radius)
	return create("UICorner", {
		CornerRadius = UDim.new(0, radius or CORNER_RADIUS),
	}, object)
end

local function addStroke(object, thickness)
	return register(create("UIStroke", {
		Color = state.theme.Stroke,
		Thickness = thickness or 1,
		Transparency = 0.25,
	}, object), "Stroke")
end

local function addPadding(object, left, right, top, bottom)
	return create("UIPadding", {
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
	}, object)
end

local function applyTransparency(value)
	state.menuTransparency = value

	for _, object in ipairs(registry.Background) do
		tween(object, TweenInfo.new(0.2), {
			BackgroundTransparency = value,
		})
	end

	for _, object in ipairs(registry.Sidebar) do
		tween(object, TweenInfo.new(0.2), {
			BackgroundTransparency = value,
		})
	end

	for _, object in ipairs(registry.Card) do
		tween(object, TweenInfo.new(0.2), {
			BackgroundTransparency = value,
		})
	end
end

local existingMenu = playerGui:FindFirstChild("TabbedMenu")

if existingMenu then
	existingMenu:Destroy()
end

local screenGui = create("ScreenGui", {
	Name = "TabbedMenu",
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local oldBlur = Lighting:FindFirstChild("MenuBlur")

if oldBlur then
	oldBlur:Destroy()
end

local blur = create("BlurEffect", {
	Name = "MenuBlur",
	Size = 10,
}, Lighting)

local window = register(create("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = state.originalWindowSize,
	BackgroundColor3 = state.theme.Background,
	BackgroundTransparency = state.menuTransparency,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, screenGui), "Background")

addCorner(window, CORNER_RADIUS)
addStroke(window, 1)

create("UISizeConstraint", {
	MinSize = Vector2.new(350, 300),
	MaxSize = Vector2.new(800, 520),
}, window)

local topBar = register(create("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 55),
	BackgroundColor3 = state.theme.Sidebar,
	BackgroundTransparency = state.menuTransparency,
	BorderSizePixel = 0,
}, window), "Sidebar")

addCorner(topBar, CORNER_RADIUS)

register(create("Frame", {
	Name = "TopBarCornerFill",
	Position = UDim2.new(0, 0, 1, -CORNER_RADIUS),
	Size = UDim2.new(1, 0, 0, CORNER_RADIUS),
	BackgroundColor3 = state.theme.Sidebar,
	BackgroundTransparency = state.menuTransparency,
	BorderSizePixel = 0,
}, topBar), "Sidebar")

local titleShadow = create("TextLabel", {
	Name = "TitleShadow",
	Position = UDim2.fromOffset(22, 1),
	Size = UDim2.new(0, 215, 1, 0),
	BackgroundTransparency = 1,
	Font = FONT_LOGO,
	Text = "✦ LOTTI'S MENU",
	TextColor3 = Color3.fromRGB(0, 0, 0),
	TextTransparency = 0.55,
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 1,
}, topBar)

local titleLabel = register(create("TextLabel", {
	Name = "Title",
	Position = UDim2.fromOffset(20, 0),
	Size = UDim2.new(0, 215, 1, 0),
	BackgroundTransparency = 1,
	Font = FONT_LOGO,
	Text = "✦ LOTTI'S MENU",
	TextColor3 = state.theme.Text,
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 2,
}, topBar), "Text")

local titleGlow = register(create("UIStroke", {
	Color = state.theme.Glow,
	Thickness = 1.6,
	Transparency = 0.35,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
}, titleLabel), "LogoGlow")

-- Exit button removed.
-- The tab bar now uses the extra available space.
local tabBar = register(create("Frame", {
	Name = "TabBar",
	Position = UDim2.fromOffset(222, 9),
	Size = UDim2.new(1, -236, 0, 37),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, topBar), "Sidebar")

create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Center,
}, tabBar)

local content = register(create("Frame", {
	Name = "Content",
	Position = UDim2.fromOffset(0, 55),
	Size = UDim2.new(1, 0, 1, -55),
	BackgroundColor3 = state.theme.Background,
	BackgroundTransparency = state.menuTransparency,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, window), "Background")

addCorner(content, CORNER_RADIUS)

register(create("Frame", {
	Name = "ContentTopCornerFill",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, CORNER_RADIUS),
	BackgroundColor3 = state.theme.Background,
	BackgroundTransparency = state.menuTransparency,
	BorderSizePixel = 0,
	ZIndex = 0,
}, content), "Background")

local function createTabButton(name, text, order, icon)
	local button = register(create("TextButton", {
		Name = name .. "TabButton",
		Size = UDim2.fromOffset(92, 36),
		BackgroundColor3 = state.theme.Card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT_BUTTON,
		Text = (icon and (icon .. "  ") or "") .. text,
		TextColor3 = state.theme.SubText,
		TextSize = 14,
		LayoutOrder = order,
	}, tabBar), "Tab")

	addCorner(button, BUTTON_CORNER_RADIUS)

	button.MouseEnter:Connect(function()
		if state.currentTab ~= name then
			tween(button, TweenInfo.new(0.15), {
				BackgroundTransparency = 0,
				BackgroundColor3 = state.theme.TabHover,
				TextColor3 = state.theme.Text,
			})
		end
	end)

	button.MouseLeave:Connect(function()
		if state.currentTab ~= name then
			tween(button, TweenInfo.new(0.15), {
				BackgroundTransparency = 1,
				BackgroundColor3 = state.theme.Card,
				TextColor3 = state.theme.SubText,
			})
		end
	end)

	tabButtons[name] = button
	return button
end

local function createPage(name)
	local page = create("ScrollingFrame", {
		Name = name .. "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = state.theme.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 1,
	}, content)

	addPadding(page, 20, 20, 18, 18)

	create("UIListLayout", {
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, page)

	pages[name] = page
	return page
end

local function createPageTitle(parent, titleText, descriptionText, order, icon)
	local holder = create("Frame", {
		Name = "PageHeader",
		Size = UDim2.new(1, 0, 0, 58),
		BackgroundTransparency = 1,
		LayoutOrder = order or 1,
	}, parent)

	register(create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Font = FONT_TITLE,
		Text = (icon and (icon .. "  ") or "") .. titleText,
		TextColor3 = state.theme.Text,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder), "Text")

	register(create("TextLabel", {
		Position = UDim2.fromOffset(0, 31),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Font = FONT_SMALL,
		Text = descriptionText,
		TextColor3 = state.theme.SubText,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder), "SubText")
end

local function createCard(parent, name, height, order)
	local card = register(create("Frame", {
		Name = name,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = state.theme.Card,
		BackgroundTransparency = state.menuTransparency,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, parent), "Card")

	addCorner(card, CARD_CORNER_RADIUS)
	addStroke(card, 1)

	return card
end

local function createActionButton(parent, text, position, size)
	local button = register(create("TextButton", {
		Position = position,
		Size = size,
		BackgroundColor3 = state.theme.Accent,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT_BUTTON,
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 13,
	}, parent), "Accent")

	addCorner(button, BUTTON_CORNER_RADIUS)

	button.MouseEnter:Connect(function()
		tween(button, TweenInfo.new(0.15), {
			BackgroundColor3 = state.theme.AccentHover,
		})
	end)

	button.MouseLeave:Connect(function()
		tween(button, TweenInfo.new(0.15), {
			BackgroundColor3 = state.theme.Accent,
		})
	end)

	return button
end

local function createToggle(
	parent,
	titleText,
	descriptionText,
	defaultValue,
	order,
	callback,
	icon
)
	local card = createCard(
		parent,
		titleText:gsub("%s+", "") .. "Toggle",
		74,
		order
	)

	register(create("TextLabel", {
		Position = UDim2.fromOffset(15, 10),
		Size = UDim2.new(1, -90, 0, 25),
		BackgroundTransparency = 1,
		Font = FONT_HEADING,
		Text = (icon and (icon .. "  ") or "") .. titleText,
		TextColor3 = state.theme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card), "Text")

	register(create("TextLabel", {
		Position = UDim2.fromOffset(15, 36),
		Size = UDim2.new(1, -90, 0, 20),
		BackgroundTransparency = 1,
		Font = FONT_SMALL,
		Text = descriptionText,
		TextColor3 = state.theme.SubText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card), "SubText")

	local toggleButton = register(create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -15, 0.5, 0),
		Size = UDim2.fromOffset(48, 26),
		BackgroundColor3 = defaultValue
			and state.theme.Accent
			or state.theme.Stroke,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
	}, card), "ToggleTrack")

	addCorner(toggleButton, 13)

	local circle = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = defaultValue
			and UDim2.new(1, -13, 0.5, 0)
			or UDim2.new(0, 13, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
	}, toggleButton)

	addCorner(circle, 10)

	local enabled = defaultValue

	local function updateToggle(animate)
		local targetPosition = enabled
			and UDim2.new(1, -13, 0.5, 0)
			or UDim2.new(0, 13, 0.5, 0)

		local targetColor = enabled
			and state.theme.Accent
			or state.theme.Stroke

		if animate then
			tween(circle, TweenInfo.new(0.18), {
				Position = targetPosition,
			})

			tween(toggleButton, TweenInfo.new(0.18), {
				BackgroundColor3 = targetColor,
			})
		else
			circle.Position = targetPosition
			toggleButton.BackgroundColor3 = targetColor
		end
	end

	toggleButton.MouseButton1Click:Connect(function()
		enabled = not enabled
		updateToggle(true)

		if callback then
			callback(enabled)
		end
	end)

	return {
		Refresh = function()
			updateToggle(false)
		end,

		GetValue = function()
			return enabled
		end,

		SetValue = function(value)
			enabled = value
			updateToggle(true)

			if callback then
				callback(enabled)
			end
		end,
	}
end

local mainTabButton = createTabButton("Main", "Main", 1, ICONS.Main)
local tbTabButton = createTabButton("TB", "TB", 2, ICONS.TB)
local espTabButton = createTabButton("ESP", "ESP", 3, ICONS.ESP)
local settingsTabButton = createTabButton(
	"Settings",
	"Settings",
	4,
	ICONS.Settings
)

local mainPage = createPage("Main")
local tbPage = createPage("TB")
local espPage = createPage("ESP")
local settingsPage = createPage("Settings")

createPageTitle(
	mainPage,
	"Main",
	"Quick info, cleaner styling, and more personality.",
	1,
	ICONS.Main
)

local versionCard = createCard(mainPage, "VersionCard", 62, 2)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 8),
	Size = UDim2.new(1, -30, 0, 23),
	BackgroundTransparency = 1,
	Font = FONT_SECTION,
	Text = ICONS.Version .. "  Build Info",
	TextColor3 = state.theme.Text,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
}, versionCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 31),
	Size = UDim2.new(1, -30, 0, 18),
	BackgroundTransparency = 1,
	Font = FONT_SMALL,
	Text = "Lotti's Menu is running version "
		.. MENU_VERSION
		.. ". New tabs, better welcome section, and more room to build on.",
	TextColor3 = state.theme.SubText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, versionCard), "SubText")

local updateLogCard = createCard(mainPage, "UpdateLogCard", 140, 3)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 24),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Update .. "  Update Log",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, updateLogCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 36),
	Size = UDim2.new(1, -30, 0, 88),
	BackgroundTransparency = 1,
	Font = FONT_BODY,
	Text = table.concat({
		"- Reworked the welcome card so it feels less plain",
		"- Added a dedicated TB tab",
		"- Added a dedicated ESP tab",
		"- Updated tab switching so all pages work cleanly",
		"- Kept blur, transparency, and theme controls intact",
	}, "\n"),
	TextColor3 = state.theme.SubText,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, updateLogCard), "SubText")

local welcomeCard = createCard(mainPage, "WelcomeCard", 146, 4)

-- Updated welcome heading
register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -125, 0, 26),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Welcome .. "  Welcome to Lotti's Menu",
	TextColor3 = state.theme.Text,
	TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, welcomeCard), "Text")

-- Updated welcome message
register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 38),
	Size = UDim2.new(1, -30, 0, 78),
	BackgroundTransparency = 1,
	Font = FONT_BODY,
	LineHeight = 1.15,
	Text = "Everything is loaded and ready.\n\nExplore the tabs, customize your visuals, and adjust the menu settings to create the experience you want.",
	TextWrapped = true,
	TextColor3 = state.theme.SubText,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, welcomeCard), "SubText")

local welcomeBadge = register(create("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -15, 0, 12),
	Size = UDim2.fromOffset(88, 24),
	BackgroundColor3 = state.theme.Accent,
	BorderSizePixel = 0,
	Font = FONT_BUTTON,
	Text = "READY",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 11,
}, welcomeCard), "Accent")

addCorner(welcomeBadge, 10)

local playerCard = createCard(mainPage, "PlayerCard", 108, 5)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 25),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Player .. "  Player Snapshot",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, playerCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 40),
	Size = UDim2.new(1, -30, 0, 50),
	BackgroundTransparency = 1,
	Font = FONT_BODY,
	Text = "Username: "
		.. player.Name
		.. "\nUser ID: "
		.. tostring(player.UserId)
		.. "\nDisplay Name: "
		.. player.DisplayName,
	TextColor3 = state.theme.SubText,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, playerCard), "SubText")

createPageTitle(
	tbPage,
	"TB",
	"Place your TB features here and keep them separated from the main page.",
	1,
	ICONS.TB
)



local whitelist = {} -- shared with ESP (must exist before TB uses it)

local tbEnabled = false
local tbActive = false -- used in Toggle mode
local tbHolding = false -- used in Hold mode
local lastTBFire = 0

createToggle(
	tbPage,
	"Enable TB",
	"Turns your TB system on or off.",
	false,
	3,
	function(enabled)
		tbEnabled = enabled
		if not enabled then
			tbActive = false
			tbHolding = false
		end
	end,
	ICONS.Target
)local tbActivationMode = "Toggle"

local modeCard = createCard(tbPage, "TBActivationModeCard", 90, 4)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 22),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Target .. "  TB Activation Mode",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, modeCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 34),
	Size = UDim2.new(1, -30, 0, 18),
	BackgroundTransparency = 1,
	Font = FONT_SMALL,
	Text = "Choose how TB activation works.",
	TextColor3 = state.theme.SubText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, modeCard), "SubText")


local toggleModeButton = createActionButton(
	modeCard,
	"Toggle",
	UDim2.fromOffset(15, 58),
	UDim2.fromOffset(120, 26)
)

local holdModeButton = createActionButton(
	modeCard,
	"Hold",
	UDim2.fromOffset(145, 58),
	UDim2.fromOffset(120, 26)
)


local function updateTBModeButtons()
	if tbActivationMode == "Toggle" then
		toggleModeButton.Text = "✓ Toggle"
		holdModeButton.Text = "Hold"
	else
		toggleModeButton.Text = "Toggle"
		holdModeButton.Text = "✓ Hold"
	end
end


toggleModeButton.MouseButton1Click:Connect(function()
	tbActivationMode = "Toggle"
	updateTBModeButtons()

	print("TB Mode:", tbActivationMode)
end)


holdModeButton.MouseButton1Click:Connect(function()
	tbActivationMode = "Hold"
	updateTBModeButtons()

	print("TB Mode:", tbActivationMode)
end)


updateTBModeButtons()

-- PASTE TB ACTIVATION MODE CODE HERE


local tbDelay = 0.1

local tbDelayCard = createCard(tbPage, "TBDelayCard", 110, 5)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 22),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Target .. "  Delay: 0.1",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, tbDelayCard), "Text")

local delayLabel = tbDelayCard:FindFirstChildOfClass("TextLabel")

local sliderBack = create("Frame", {
	Position = UDim2.fromOffset(15, 55),
	Size = UDim2.new(1, -30, 0, 8),
	BackgroundColor3 = state.theme.Stroke,
	BorderSizePixel = 0,
}, tbDelayCard)

addCorner(sliderBack, 5)

local sliderFill = create("Frame", {
	Size = UDim2.new(0.1, 0, 1, 0),
	BackgroundColor3 = state.theme.Accent,
	BorderSizePixel = 0,
}, sliderBack)

addCorner(sliderFill, 5)

local sliderButton = create("TextButton", {
	Position = UDim2.new(0.1, -8, 0.5, -8),
	Size = UDim2.fromOffset(16,16),
	BackgroundColor3 = Color3.fromRGB(255,255,255),
	Text = "",
	BorderSizePixel = 0,
}, sliderBack)

addCorner(sliderButton, 8)

local draggingSlider = false

sliderButton.MouseButton1Down:Connect(function()
	draggingSlider = true
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		draggingSlider = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
		
		local x = math.clamp(
			input.Position.X - sliderBack.AbsolutePosition.X,
			0,
			sliderBack.AbsoluteSize.X
		)

		local percent = x / sliderBack.AbsoluteSize.X

		tbDelay = math.floor(percent * 100) / 100

		sliderFill.Size = UDim2.new(percent,0,1,0)
		sliderButton.Position = UDim2.new(percent,-8,0.5,-8)

		delayLabel.Text = ICONS.Target .. "  Delay: " .. tbDelay

		print("TB Delay:", tbDelay)
	end

end)


local tbKeyCard = createCard(tbPage, "TBKeyCard", 86, 6)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 22),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Target .. "  TB Keybind",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, tbKeyCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 34),
	Size = UDim2.new(1, -150, 0, 18),
	BackgroundTransparency = 1,
	Font = FONT_SMALL,
	Text = "Select a key to enable your TB system.",
	TextColor3 = state.theme.SubText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, tbKeyCard), "SubText")

local tbKey = Enum.KeyCode.Q

local tbKeyButton = createActionButton(
	tbKeyCard,
	tbKey.Name,
	UDim2.new(1, -115, 0, 28),
	UDim2.fromOffset(100, 32)
)

tbKeyButton.MouseButton1Click:Connect(function()
	tbKeyButton.Text = "Press key..."

	local connection
	connection = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end

		if input.KeyCode ~= Enum.KeyCode.Unknown then
			tbKey = input.KeyCode
			tbKeyButton.Text = tbKey.Name
			connection:Disconnect()
		end
	end)
end)
-- ===================== TB (TRIGGERBOT) SYSTEM =====================
local function getTargetPlayer()
	local cam = workspace.CurrentCamera
	if not cam then return nil end

	local function checkRay(ray)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character }
		params.IgnoreWater = true

		local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
		if not result or not result.Instance then return nil end

		local model = result.Instance:FindFirstAncestorOfClass("Model")
		if not model then return nil end

		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return nil end

		local targetPlayer = Players:GetPlayerFromCharacter(model)
		if not targetPlayer or targetPlayer == player then return nil end

		-- Never target whitelisted players
		if whitelist[targetPlayer.UserId] == true then return nil end

		return targetPlayer
	end

	-- 1) Mouse cursor (3rd person)
	local mousePos = UserInputService:GetMouseLocation()
	local hit = checkRay(cam:ViewportPointToRay(mousePos.X, mousePos.Y))
	if hit then return hit end

	-- 2) Screen center (1st person / shift-lock)
	local vp = cam.ViewportSize
	hit = checkRay(cam:ViewportPointToRay(vp.X / 2, vp.Y / 2))
	if hit then return hit end

	return nil
end
local mouseHeld = false

local function pressMouse()
	if mouseHeld then return end
	mouseHeld = true
	local vim = game:GetService("VirtualInputManager")
	local pos = UserInputService:GetMouseLocation()
	vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
end

local function releaseMouse()
	if not mouseHeld then return end
	mouseHeld = false
	local vim = game:GetService("VirtualInputManager")
	local pos = UserInputService:GetMouseLocation()
	vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
end

local function fireTB()
	local now = tick()
	if now - lastTBFire < math.max(tbDelay, 0.03) then return end
	lastTBFire = now

	local character = player.Character
	if not character then return end

	local tool = character:FindFirstChildOfClass("Tool")
	if tool then
		tool:Activate()
	end

	-- Click at real mouse position so it works while mouse is still
	local vim = game:GetService("VirtualInputManager")
	local pos = UserInputService:GetMouseLocation()
	vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
	task.delay(0.02, function()
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
	end)
end

local function tbShouldRun()
	if not tbEnabled then return false end
	if tbActivationMode == "Toggle" then
		return tbActive
	else
		return tbHolding
	end
end

-- Main TB loop — keeps firing while aimed at a player (no mouse move needed)
RunService.Heartbeat:Connect(function()
	if not tbShouldRun() then
		releaseMouse()
		return
	end

	if getTargetPlayer() then
		fireTB()
	else
		releaseMouse()
	end
end)

-- Key handling (Toggle / Hold)
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode ~= tbKey then return end
	if not tbEnabled then return end

	if tbActivationMode == "Toggle" then
		-- Toggle: ignore if chat/UI ate the key
		if processed then return end
		tbActive = not tbActive
		if not tbActive then
			releaseMouse()
		end
	else
		-- Hold: start immediately even if processed
		tbHolding = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode ~= tbKey then return end
	if tbActivationMode == "Hold" then
		tbHolding = false
		releaseMouse()
	end
end)createPageTitle(
	espPage,
	"ESP",
	"A clean place for player ESP and visual tracking options.",
	1,
	ICONS.ESP
)






-- ===================== ESP SYSTEM =====================
local espEnabled = false
local showNames = false
local showHealth = false
-- whitelist is defined earlier (shared with TB)
local espObjects = {} -- [player] = data
local lastTry = {} -- throttle recreate attempts

local function getAdornPart(character)
	if not character then return nil end
	return character:FindFirstChild("Head")
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChildWhichIsA("BasePart")
end

local function clearESP(plr)
	local data = espObjects[plr]
	if not data then return end
	if data.billboard then
		pcall(function() data.billboard:Destroy() end)
	end
	espObjects[plr] = nil
end

local function clearAllESP()
	local list = {}
	for plr in pairs(espObjects) do
		table.insert(list, plr)
	end
	for _, plr in ipairs(list) do
		clearESP(plr)
	end
end

local function createESP(plr)
	if plr == player then return end
	clearESP(plr)

	local character = plr.Character
	if not character then return end

	local adorn = getAdornPart(character)
	if not adorn then return end

	-- Parent to PlayerGui so it survives respawns / streaming
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "LottiESP_" .. plr.UserId
	billboard.Adornee = adorn
	billboard.Size = UDim2.fromOffset(160, 50)
	billboard.StudsOffset = Vector3.new(0, 2.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 20000
	billboard.Parent = playerGui

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(1, 0, 0, 20)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = FONT_BUTTON
	nameLabel.TextSize = 14
	nameLabel.TextStrokeTransparency = 0.35
	nameLabel.Text = plr.DisplayName
	nameLabel.Parent = billboard

	local healthBack = Instance.new("Frame")
	healthBack.Name = "HealthBack"
	healthBack.Position = UDim2.fromOffset(20, 24)
	healthBack.Size = UDim2.new(1, -40, 0, 6)
	healthBack.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	healthBack.BorderSizePixel = 0
	healthBack.Visible = false
	healthBack.Parent = billboard
	Instance.new("UICorner", healthBack).CornerRadius = UDim.new(1, 0)

	local healthFill = Instance.new("Frame")
	healthFill.Name = "HealthFill"
	healthFill.Size = UDim2.new(1, 0, 1, 0)
	healthFill.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
	healthFill.BorderSizePixel = 0
	healthFill.Parent = healthBack
	Instance.new("UICorner", healthFill).CornerRadius = UDim.new(1, 0)

	espObjects[plr] = {
		billboard = billboard,
		nameLabel = nameLabel,
		healthBack = healthBack,
		healthFill = healthFill,
		adorn = adorn,
	}

	local isWhitelisted = whitelist[plr.UserId] == true
	nameLabel.TextColor3 = isWhitelisted and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(245, 247, 255)
	billboard.Enabled = showNames or showHealth
	nameLabel.Visible = showNames
	healthBack.Visible = showHealth
end
local function refreshESP()
	clearAllESP()
	if not espEnabled then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			createESP(plr)
		end)
	end
end

local function updateESPVisuals()
	for plr, data in pairs(espObjects) do
		if data.billboard and data.billboard.Parent then
			local isWhitelisted = whitelist[plr.UserId] == true
			data.nameLabel.TextColor3 = isWhitelisted and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(245, 247, 255)
			data.billboard.Enabled = showNames or showHealth
			data.nameLabel.Visible = showNames
			data.healthBack.Visible = showHealth
		end
	end
end

local espConnection

local function startESPLoop()
	if espConnection then return end

	local accum = 0

	espConnection = RunService.Heartbeat:Connect(function(dt)
		if not espEnabled then return end

		accum += dt

		-- Every frame: keep Adornee updated + health
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local data = espObjects[plr]
				local char = plr.Character
				local adorn = getAdornPart(char)

				if data and data.billboard and data.billboard.Parent then
					if adorn and data.billboard.Adornee ~= adorn then
						data.billboard.Adornee = adorn
						data.adorn = adorn
					end

					if showHealth and data.healthFill then
						local humanoid = char and char:FindFirstChildOfClass("Humanoid")
						if humanoid and humanoid.MaxHealth > 0 then
							local percent = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
							data.healthFill.Size = UDim2.new(percent, 0, 1, 0)
						end
					end
				end
			end
		end

		-- Every 0.5s: create ESP for anyone missing it
		if accum >= 0.5 then
			accum = 0
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player then
					local data = espObjects[plr]
					local adorn = getAdornPart(plr.Character)
					local missing = not data or not data.billboard or not data.billboard.Parent
					if adorn and missing then
						createESP(plr)
					end
				end
			end
		end
	end)
end

local function stopESPLoop()
	if espConnection then
		espConnection:Disconnect()
		espConnection = nil
	end
end

local function onPlayerAdded(plr)	plr.CharacterAdded:Connect(function()
		task.delay(0.5, function()
			if espEnabled and plr.Parent then
				createESP(plr)
			end
		end)
	end)

	if plr.Character and espEnabled then
		task.delay(0.5, function()
			if espEnabled and plr.Parent then
				createESP(plr)
			end
		end)
	end
end

for _, plr in ipairs(Players:GetPlayers()) do
	onPlayerAdded(plr)
end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(plr)
	clearESP(plr)
	whitelist[plr.UserId] = nil
	lastTry[plr] = nil
end)

-- ===================== ESP UI CONTROLS =====================
createToggle(
	espPage,
	"Enable ESP",
	"Turns the whole ESP system on or off.",
	false,
	3,
	function(enabled)
		espEnabled = enabled
		if enabled then
			refreshESP()
			startESPLoop()
		else
			clearAllESP()
			stopESPLoop()
		end
	end,
	ICONS.Eye
)

createToggle(
	espPage,
	"Show Names",
	"Shows player names above their head.",
	false,
	4,
	function(enabled)
		showNames = enabled
		updateESPVisuals()
	end,
	ICONS.Player
)

createToggle(
	espPage,
	"Show Health",
	"Shows a green health bar under the name.",
	false,
	5,
	function(enabled)
		showHealth = enabled
		updateESPVisuals()
	end,
	ICONS.Target
)

-- ========== WHITELIST DROPDOWN ==========
local whitelistCard = createCard(espPage, "ESPWhitelistCard", 200, 6)
register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 22),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Player .. "  Whitelist",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, whitelistCard), "Text")
register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 32),
	Size = UDim2.new(1, -30, 0, 16),
	BackgroundTransparency = 1,
	Font = FONT_SMALL,
	Text = "Click players to whitelist (name turns yellow). Multiple allowed.",
	TextColor3 = state.theme.SubText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, whitelistCard), "SubText")

local dropdownButton = createActionButton(
	whitelistCard,
	"Select Players ▼",
	UDim2.fromOffset(15, 55),
	UDim2.new(1, -30, 0, 30)
)

local dropdownOpen = false
local dropdownFrame = create("ScrollingFrame", {
	Name = "WhitelistDropdown",
	Position = UDim2.fromOffset(15, 90),
	Size = UDim2.new(1, -30, 0, 0),
	BackgroundColor3 = state.theme.Sidebar,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = state.theme.Accent,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = false,
	ZIndex = 10,
	ClipsDescendants = true,
}, whitelistCard)
addCorner(dropdownFrame, 8)
addStroke(dropdownFrame, 1)
create("UIListLayout", {
	Padding = UDim.new(0, 2),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, dropdownFrame)
addPadding(dropdownFrame, 4, 4, 4, 4)

local function rebuildDropdown()
	for _, child in ipairs(dropdownFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			count += 1
			local isWhitelisted = whitelist[plr.UserId] == true
			local btn = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = isWhitelisted and state.theme.Accent or state.theme.Card,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = FONT_BUTTON,
				Text = (isWhitelisted and "✓  " or "   ") .. plr.DisplayName .. "  (@" .. plr.Name .. ")",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = count,
				ZIndex = 11,
			}, dropdownFrame)
			addCorner(btn, 6)
			addPadding(btn, 8, 8, 0, 0)

			btn.MouseButton1Click:Connect(function()
				if whitelist[plr.UserId] then
					whitelist[plr.UserId] = nil
				else
					whitelist[plr.UserId] = true
				end
				rebuildDropdown()
				updateESPVisuals()
			end)
		end
	end

	if count == 0 then
		create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			Font = FONT_SMALL,
			Text = "No other players in game",
			TextColor3 = state.theme.SubText,
			TextSize = 12,
		}, dropdownFrame)
	end
end

dropdownButton.MouseButton1Click:Connect(function()
	dropdownOpen = not dropdownOpen
	if dropdownOpen then
		rebuildDropdown()
		dropdownFrame.Visible = true
		tween(dropdownFrame, TweenInfo.new(0.18), { Size = UDim2.new(1, -30, 0, 120) })
		dropdownButton.Text = "Select Players ▲"
		whitelistCard.Size = UDim2.new(1, 0, 0, 230)
	else
		tween(dropdownFrame, TweenInfo.new(0.15), { Size = UDim2.new(1, -30, 0, 0) })
		task.delay(0.16, function()
			if not dropdownOpen then
				dropdownFrame.Visible = false
			end
		end)
		dropdownButton.Text = "Select Players ▼"
		whitelistCard.Size = UDim2.new(1, 0, 0, 200)
	end
end)

Players.PlayerAdded:Connect(function()
	if dropdownOpen then rebuildDropdown() end
end)
Players.PlayerRemoving:Connect(function()
	if dropdownOpen then rebuildDropdown() end
end)
local blurToggle = createToggle(
	settingsPage,
	"Background Blur",
	"Softens the game behind the menu for a cleaner focus.",
	true,
	2,
	function(enabled)
		state.blurEnabled = enabled

		tween(blur, TweenInfo.new(0.2), {
			Size = enabled and 10 or 0,
		})
	end,
	ICONS.Blur

)

createPageTitle(
	settingsPage,
	"Settings",
	"Tune the mood, polish the look, and make the menu feel like yours.",
	1,
	ICONS.Settings
)
-- Force Reset Character Button

local resetCard = createCard(settingsPage, "ResetCharacterCard", 90, 4)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -150, 0, 24),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Player .. "  Force Reset Character",
	TextColor3 = state.theme.Text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, resetCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 36),
	Size = UDim2.new(1, -170, 0, 18),
	BackgroundTransparency = 1,
	Font = FONT_SMALL,
	Text = "Respawns your character instantly.",
	TextColor3 = state.theme.SubText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, resetCard), "SubText")


local resetButton = createActionButton(
	resetCard,
	"Reset",
	UDim2.new(1, -110, 0.5, -15),
	UDim2.fromOffset(90, 30)
)

resetButton.MouseButton1Click:Connect(function()
	local character = player.Character

	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid.Health = 0
		end
	end
end)
local themeCard = createCard(settingsPage, "ThemeCard", 105, 4)

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 10),
	Size = UDim2.new(1, -30, 0, 25),
	BackgroundTransparency = 1,
	Font = FONT_HEADING,
	Text = ICONS.Theme .. "  Theme Style",
	TextColor3 = state.theme.Text,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
}, themeCard), "Text")

register(create("TextLabel", {
	Position = UDim2.fromOffset(15, 34),
	Size = UDim2.new(1, -30, 0, 18),
	BackgroundTransparency = 1,
	Font = FONT_SMALL,
	Text = "Pick the vibe that fits best: moody dark or bright clean light.",
	TextColor3 = state.theme.SubText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, themeCard), "SubText")

local darkThemeButton = createActionButton(
	themeCard,
	ICONS.Dark .. "  Dark",
	UDim2.fromOffset(15, 62),
	UDim2.new(0.5, -22, 0, 28)
)

local lightThemeButton = createActionButton(
	themeCard,
	ICONS.Light .. "  Light",
	UDim2.new(0.5, 7, 0, 62),
	UDim2.new(0.5, -22, 0, 28)
)

local function setActiveTab(tabName)
	state.currentTab = tabName

	for name, page in pairs(pages) do
		page.Visible = name == tabName
	end

	for name, button in pairs(tabButtons) do
		local selected = name == tabName

		tween(button, TweenInfo.new(0.15), {
			BackgroundTransparency = selected and 0 or 1,
			BackgroundColor3 = selected
				and state.theme.TabActive
				or state.theme.Card,
			TextColor3 = selected
				and state.theme.Text
				or state.theme.SubText,
		})
	end
end

local function applyTheme(themeName)
	state.themeName = themeName
	state.theme = themes[themeName]

	for _, object in ipairs(registry.Background) do
		object.BackgroundColor3 = state.theme.Background
	end

	for _, object in ipairs(registry.Sidebar) do
		object.BackgroundColor3 = state.theme.Sidebar
	end

	for _, object in ipairs(registry.Card) do
		object.BackgroundColor3 = state.theme.Card
	end

	for _, object in ipairs(registry.Text) do
		object.TextColor3 = state.theme.Text
	end

	for _, object in ipairs(registry.SubText) do
		if object:IsA("TextLabel") or object:IsA("TextButton") then
			object.TextColor3 = state.theme.SubText
		end
	end

	for _, object in ipairs(registry.Stroke) do
		object.Color = state.theme.Stroke
	end

	for _, object in ipairs(registry.Accent) do
		object.BackgroundColor3 = state.theme.Accent
	end

	for _, object in ipairs(registry.LogoGlow) do
		object.Color = state.theme.Glow
	end

	titleShadow.TextTransparency = themeName == "Light" and 0.72 or 0.55

	for _, page in pairs(pages) do
		page.ScrollBarImageColor3 = state.theme.Accent
	end

	blurToggle.Refresh()
setActiveTab(state.currentTab)
end

local function animateTitlePop()
	titleLabel.TextSize = 20
	titleGlow.Thickness = 0.8
	titleGlow.Transparency = 0.55

	tween(
		titleLabel,
		TweenInfo.new(
			0.28,
			Enum.EasingStyle.Back,
			Enum.EasingDirection.Out
		),
		{
			TextSize = 22,
		}
	)

	tween(
		titleGlow,
		TweenInfo.new(
			0.32,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		),
		{
			Thickness = 1.6,
			Transparency = 0.35,
		}
	)
end

local function setMenuOpen(open)
	state.menuOpen = open

	if open then
		screenGui.Enabled = true
		window.Visible = true
		window.Size = UDim2.fromOffset(580, 365)
		window.BackgroundTransparency = 1

		tween(
			window,
			TweenInfo.new(
				0.22,
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			),
			{
				Size = state.originalWindowSize,
				BackgroundTransparency = state.menuTransparency,
			}
		)

		animateTitlePop()

		if state.blurEnabled then
			tween(blur, TweenInfo.new(0.2), {
				Size = 10,
			})
		end
	else
		tween(
			window,
			TweenInfo.new(
				0.16,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			),
			{
				Size = UDim2.fromOffset(580, 365),
				BackgroundTransparency = 1,
			}
		)

		tween(blur, TweenInfo.new(0.16), {
			Size = 0,
		})

		task.delay(0.17, function()
			if not state.menuOpen then
				window.Visible = false
			end
		end)
	end
end

local function updateWindowSize()
	if not camera then
		return
	end

	local viewport = camera.ViewportSize

	if viewport.X < 700 or viewport.Y < 500 then
		state.originalWindowSize = UDim2.fromOffset(
			math.clamp(viewport.X - 30, 350, 650),
			math.clamp(viewport.Y - 60, 300, 410)
		)
	else
		state.originalWindowSize = UDim2.fromOffset(650, 410)
	end

	if state.menuOpen then
		window.Size = state.originalWindowSize
	end
end

mainTabButton.MouseButton1Click:Connect(function()
	setActiveTab("Main")
end)

tbTabButton.MouseButton1Click:Connect(function()
	setActiveTab("TB")
end)

espTabButton.MouseButton1Click:Connect(function()
	setActiveTab("ESP")
end)

settingsTabButton.MouseButton1Click:Connect(function()
	setActiveTab("Settings")
end)

darkThemeButton.MouseButton1Click:Connect(function()
	applyTheme("Dark")
end)

lightThemeButton.MouseButton1Click:Connect(function()
	applyTheme("Light")
end)

-- Right Shift is now the only way to hide or reopen the menu.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end

	if input.KeyCode == MENU_KEY then
		setMenuOpen(not state.menuOpen)
	end
end)

local dragging = false
local dragInput
local dragStart
local startPos

local function updateDrag(input)
	local delta = input.Position - dragStart

	window.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = true
		dragStart = input.Position
		startPos = window.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

topBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		updateDrag(input)
	end
end)

if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(
		updateWindowSize
	)
end

screenGui.Destroying:Connect(function()
	if blur and blur.Parent then
		blur:Destroy()
	end
end)

updateWindowSize()
applyTheme("Dark")
setActiveTab("Main")
animateTitlePop()