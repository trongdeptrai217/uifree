-- Dark 2-Column UI + Floating Toggle ImageButton (Executor Ready)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function normalizeAssetId(id)
    id = tostring(id or "")
    if id == "" then
        return ""
    end
    if id:match("^rbxassetid://") or id:match("^rbxasset://") or id:match("^https?://") then
        return id
    end
    return "rbxassetid://" .. id
end

local function getParentGui()
    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and coreGui then
        local testOk = pcall(function()
            local f = Instance.new("Folder")
            f.Name = "_UITest"
            f.Parent = coreGui
            f:Destroy()
        end)
        if testOk then
            return coreGui
        end
    end
    return PlayerGui
end

local parentGui = getParentGui()
if parentGui:FindFirstChild("CustomHubUI") then
    parentGui.CustomHubUI:Destroy()
end

local Theme = {
    Bg = Color3.fromRGB(22, 22, 24),
    Panel = Color3.fromRGB(30, 30, 33),
    Row = Color3.fromRGB(40, 40, 44),
    RowHover = Color3.fromRGB(48, 48, 53),
    Border = Color3.fromRGB(58, 58, 64),
    Text = Color3.fromRGB(235, 235, 240),
    SubText = Color3.fromRGB(165, 165, 175),
    TabActive = Color3.fromRGB(195, 198, 205),
    TabActiveText = Color3.fromRGB(25, 25, 28),
    Accent = Color3.fromRGB(24, 164, 240),
}

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
    return c
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function padding(obj, l, r, t, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 8)
    p.PaddingRight = UDim.new(0, r or 8)
    p.PaddingTop = UDim.new(0, t or 6)
    p.PaddingBottom = UDim.new(0, b or 6)
    p.Parent = obj
    return p
end

local function makeDraggable(dragHandle, target)
    local dragging, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Nút ImageButton nổi để mở/ẩn UI
local ToggleIconBtn = Instance.new("ImageButton")
ToggleIconBtn.Name = "ToggleIconBtn"
ToggleIconBtn.Size = UDim2.fromOffset(48, 48)
ToggleIconBtn.Position = UDim2.new(0, 16, 0.5, -24)
ToggleIconBtn.BackgroundColor3 = Theme.Panel
ToggleIconBtn.Image = normalizeAssetId("YOUR_LOGO_ASSET_ID")
ToggleIconBtn.ScaleType = Enum.ScaleType.Fit
ToggleIconBtn.Visible = false
ToggleIconBtn.Parent = ScreenGui
corner(ToggleIconBtn, 10)
stroke(ToggleIconBtn, Theme.Accent, 1.5)
makeDraggable(ToggleIconBtn, ToggleIconBtn)

-- Cửa sổ chính
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(720, 430)
Main.Position = UDim2.new(0.5, -360, 0.5, -215)
Main.BackgroundColor3 = Theme.Bg
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
corner(Main, 8)
stroke(Main, Theme.Border, 1)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = Theme.Panel
TopBar.BorderSizePixel = 0
TopBar.Parent = Main
corner(TopBar, 8)
makeDraggable(TopBar, Main)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.fromOffset(42, 48)
Logo.BackgroundTransparency = 1
Logo.Text = "M"
Logo.TextColor3 = Theme.Accent
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 22
Logo.Parent = TopBar

local TabHolder = Instance.new("Frame")
TabHolder.Position = UDim2.fromOffset(48, 8)
TabHolder.Size = UDim2.new(1, -96, 0, 32)
TabHolder.BackgroundTransparency = 1
TabHolder.Parent = TopBar

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 10)
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Parent = TabHolder

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -15)
CloseBtn.BackgroundColor3 = Theme.Row
CloseBtn.Text = "-"
CloseBtn.TextColor3 = Theme.Text
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.Parent = TopBar
corner(CloseBtn, 6)

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(10, 56)
Content.Size = UDim2.new(1, -20, 1, -66)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Tabs = {}
local Pages = {}

local function createColumn(parent, posScale, sizeScale)
    local col = Instance.new("ScrollingFrame")
    col.Position = UDim2.fromScale(posScale, 0)
    col.Size = UDim2.fromScale(sizeScale, 1)
    col.BackgroundColor3 = Theme.Panel
    col.BorderSizePixel = 0
    col.ScrollBarThickness = 3
    col.CanvasSize = UDim2.new(0, 0, 0, 0)
    col.AutomaticCanvasSize = Enum.AutomaticSize.Y
    col.Parent = parent
    corner(col, 6)
    stroke(col, Theme.Border, 1)
    padding(col, 10, 10, 10, 10)

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = col

    return col
end

local function addSection(col, title)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextColor3 = Theme.Text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.Parent = col
end

local function addToggle(col, text, default, callback)
    local state = default or false

    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = Theme.Row
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = col
    corner(row, 6)
    stroke(row, Theme.Border, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.Size = UDim2.new(1, -64, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = state and Theme.Text or Theme.SubText
    lbl.Font = state and Enum.Font.GothamBold or Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.Parent = row

    local box = Instance.new("Frame")
    box.Size = UDim2.fromOffset(24, 24)
    box.Position = UDim2.new(1, -36, 0.5, -12)
    box.BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(68, 68, 74)
    box.Parent = row
    corner(box, 12)

    local check = Instance.new("TextLabel")
    check.Size = UDim2.fromScale(1, 1)
    check.BackgroundTransparency = 1
    check.Text = state and "✓" or ""
    check.TextColor3 = Color3.new(1, 1, 1)
    check.Font = Enum.Font.GothamBold
    check.TextSize = 14
    check.Parent = box

    local function setState(v, fire)
        state = v
        TweenService:Create(box, TweenInfo.new(0.14), {
            BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(68, 68, 74)
        }):Play()
        check.Text = state and "✓" or ""
        lbl.TextColor3 = state and Theme.Text or Theme.SubText
        lbl.Font = state and Enum.Font.GothamBold or Enum.Font.GothamMedium
        if fire and callback then
            task.spawn(callback, state)
        end
    end

    row.MouseEnter:Connect(function() row.BackgroundColor3 = Theme.RowHover end)
    row.MouseLeave:Connect(function() row.BackgroundColor3 = Theme.Row end)
    row.MouseButton1Click:Connect(function() setState(not state, true) end)

    return {
        Set = function(v) setState(v, false) end,
        Get = function() return state end
    }
end

local function addDropdown(col, placeholder, options, default, callback)
    local selected = default or (options[1] or "None")
    local open = false

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 44)
    holder.BackgroundTransparency = 1
    holder.ClipsDescendants = true
    holder.Parent = col

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 44)
    btn.BackgroundColor3 = Theme.Row
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = holder
    corner(btn, 6)
    stroke(btn, Theme.Border, 1)

    local pLbl = Instance.new("TextLabel")
    pLbl.Position = UDim2.fromOffset(12, 0)
    pLbl.Size = UDim2.new(0.6, 0, 1, 0)
    pLbl.BackgroundTransparency = 1
    pLbl.Text = placeholder
    pLbl.TextXAlignment = Enum.TextXAlignment.Left
    pLbl.TextColor3 = Theme.SubText
    pLbl.Font = Enum.Font.GothamMedium
    pLbl.TextSize = 12
    pLbl.Parent = btn

    local vLbl = Instance.new("TextLabel")
    vLbl.Position = UDim2.new(0.55, 0, 0, 0)
    vLbl.Size = UDim2.new(0.45, -34, 1, 0)
    vLbl.BackgroundTransparency = 1
    vLbl.Text = selected
    vLbl.TextXAlignment = Enum.TextXAlignment.Right
    vLbl.TextColor3 = Theme.Text
    vLbl.Font = Enum.Font.GothamBold
    vLbl.TextSize = 12
    vLbl.Parent = btn

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.fromOffset(24, 44)
    arrow.Position = UDim2.new(1, -28, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = "v"
    arrow.TextColor3 = Theme.SubText
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 13
    arrow.Parent = btn

    local menu = Instance.new("Frame")
    menu.Position = UDim2.fromOffset(0, 48)
    menu.Size = UDim2.new(1, 0, 0, #options * 32)
    menu.BackgroundColor3 = Theme.Bg
    menu.Parent = holder
    corner(menu, 6)
    stroke(menu, Theme.Border, 1)

    local mLayout = Instance.new("UIListLayout")
    mLayout.Parent = menu

    for _, opt in ipairs(options) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 32)
        item.BackgroundColor3 = Theme.Bg
        item.Text = opt
        item.TextColor3 = Theme.Text
        item.Font = Enum.Font.GothamMedium
        item.TextSize = 12
        item.Parent = menu
        item.MouseButton1Click:Connect(function()
            selected = opt
            vLbl.Text = opt
            open = false
            holder.Size = UDim2.new(1, 0, 0, 44)
            arrow.Text = "v"
            if callback then
                task.spawn(callback, opt)
            end
        end)
    end

    btn.MouseButton1Click:Connect(function()
        open = not open
        holder.Size = open and UDim2.new(1, 0, 0, 52 + #options * 32) or UDim2.new(1, 0, 0, 44)
        arrow.Text = open and "^" or "v"
    end)
end

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(125, 30)
    btn.BackgroundColor3 = Theme.Row
    btn.Text = name
    btn.TextColor3 = Theme.Text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = TabHolder
    corner(btn, 6)

    local page = Instance.new("Frame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = Content

    local left = createColumn(page, 0, 0.49)
    local right = createColumn(page, 0.51, 0.49)

    btn.MouseButton1Click:Connect(function()
        for tName, tBtn in pairs(Tabs) do
            local active = (tName == name)
            tBtn.BackgroundColor3 = active and Theme.TabActive or Theme.Row
            tBtn.TextColor3 = active and Theme.TabActiveText or Theme.Text
            Pages[tName].Visible = active
        end
    end)

    Tabs[name] = btn
    Pages[name] = page
    return left, right
end

-- Tabs
local genLeft, genRight = createTab("General")
createTab("Farm")
createTab("Items")
createTab("Combat")

-- Cột trái
addSection(genLeft, "Home Menu")
addToggle(genLeft, "Auto Farm Level", false, function(v) print("Auto Farm Level:", v) end)
addToggle(genLeft, "Enabled Dressrosa Quests", false, function(v) print("Dressrosa Quests:", v) end)
addToggle(genLeft, "Enabled Zou Quests", false, function(v) print("Zou Quests:", v) end)

addSection(genLeft, "Mix Functions")
addToggle(genLeft, "Enabled Castle Raid", false, function(v) print("Castle Raid:", v) end)
addToggle(genLeft, "Enabled Race Transformation", false, function(v) print("Race Transformation:", v) end)

-- Cột phải
addSection(genRight, "Settings")
local timerLbl = Instance.new("TextLabel")
timerLbl.Size = UDim2.new(1, 0, 0, 20)
timerLbl.BackgroundTransparency = 1
timerLbl.Text = "31 Second(s)"
timerLbl.TextColor3 = Theme.Text
timerLbl.Font = Enum.Font.GothamBold
timerLbl.TextSize = 12
timerLbl.Parent = genRight

addDropdown(genRight, "Select Combat / Weapon", { "Melee", "Sword", "Fruit", "Gun" }, "Melee", function(v)
    print("Weapon:", v)
end)
addToggle(genRight, "Enabled Fast Attack", true, function(v) print("Fast Attack:", v) end)
addToggle(genRight, "Enabled Bypass TP", false, function(v) print("Bypass TP:", v) end)
addToggle(genRight, "Disabled Damage Text", false, function(v) print("Disabled Damage Text:", v) end)

-- Kích hoạt tab đầu
Tabs.General.BackgroundColor3 = Theme.TabActive
Tabs.General.TextColor3 = Theme.TabActiveText
Pages.General.Visible = true

-- Ẩn/hiện UI
local function setUIVisible(v)
    Main.Visible = v
    ToggleIconBtn.Visible = not v
end

CloseBtn.MouseButton1Click:Connect(function() setUIVisible(false) end)
ToggleIconBtn.MouseButton1Click:Connect(function() setUIVisible(true) end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightControl then
        setUIVisible(not Main.Visible)
    end
end)