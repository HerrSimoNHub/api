KullanExecuteOk, KullanExecuteError = xpcall(function()
pcall(function()
    local LP = game:GetService("Players").LocalPlayer
    local CG = game:GetService("CoreGui")
    local targets = {}
    if gethui then pcall(function() table.insert(targets, gethui()) end) end
    if CG then pcall(function() table.insert(targets, CG) end) end
    if LP then pcall(function() table.insert(targets, LP:FindFirstChildOfClass("PlayerGui")) end) end
    for _, parent in ipairs(targets) do
        if parent then
            for _, child in ipairs(parent:GetChildren()) do
                if child:IsA("ScreenGui") and (child.Name:find("KV_UI") or child.Name:find("KullanVibe")) then
                    child:Destroy()
                end
            end
        end
    end
end)
for _, k in ipairs({"KullanVibe", "KV"}) do
    if shared[k] and shared[k].Destroy then pcall(shared[k].Destroy) end
    shared[k] = nil
end
local Engine, Connections = {}, {}
shared.KV = Engine
function SafeConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(Connections, c)
    return c
end
local P = game:GetService("Players")
local LP = P.LocalPlayer
if not LP then error("LocalPlayer unavailable") end
local UIS = game:GetService("UserInputService")
local VIM = game:GetService(string.reverse("reganaMtupnIlautriV"))
local CG = game:GetService("CoreGui")
local HS = game:GetService("HttpService")
local RS = game:GetService("RunService")
local GS = game:GetService("GuiService")
local t_ins = table.insert
local o_clk = (os and os.clock) or tick or time
local m_max = math.max
local m_min = math.min
local m_abs = math.abs
local m_floor = math.floor
local t_wait = task.wait
local t_spwn = task.spawn
local t_canc = task.cancel
local t_dly = task.delay
local THEME = {
    BG       = Color3.fromRGB(15,24,14),
    PANEL    = Color3.fromRGB(38,30,22),
    BORDER   = Color3.fromRGB(48,68,44),
    TEXT     = Color3.fromRGB(180,195,170),
    ALERT    = Color3.fromRGB(225,115,45),
    ACTIVE   = Color3.fromRGB(60,180,80),
    DANGER   = Color3.fromRGB(220,60,60),
    TAB_INAC = Color3.fromRGB(25,35,24),
    GRID1    = Color3.fromRGB(162,209,73),
    GRID2    = Color3.fromRGB(170,215,81),
    SNAKE_H  = Color3.fromRGB(70,115,232),
    SNAKE_B  = Color3.fromRGB(60,100,210),
    APPLE    = Color3.fromRGB(231,71,29)
}
local cand = {}
pcall(function() if gethui then t_ins(cand,gethui()) end end)
pcall(function() if CG then t_ins(cand,CG) end end)
pcall(function() local pg = LP:FindFirstChildOfClass("PlayerGui") if pg then t_ins(cand,pg) end end)
local mData, isRec, isPlay, loopEn, isPaused, sTime, pThr, inPb, pSpd = {}, false, false, false, false, 0, nil, false, 1.0
local macroName, macroNotes, macroSavedAt = "Untitled Macro", "", nil
renameSlotId = nil
local playbackSession = 0
local playbackKind = nil
local S_FILE, K_FILE, sData = "KullanVibe_Slots.json", "KullanVibe_Keys.json", {}
local SLOT_SCHEMA_VERSION = 2
local MAX_SAVED_FILE_BYTES = 2 * 1024 * 1024
local MAX_EVENTS_PER_MACRO = 30000
local SG = Instance.new("ScreenGui")
SG.Name = "KV_UI_"..HS:GenerateGUID(false):sub(1,6)
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.DisplayOrder = 1000000
SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
local aCont
for _, container in ipairs(cand) do
    if pcall(function() SG.Parent = container end) and SG.Parent == container then aCont = container; break end
end
if not aCont then error("No compatible GUI container") end
Engine.SG = SG
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0,300,0,185)
baseWidth, baseHeight = 300, 185
minWidth, minHeight = 240, 145
maxWidth, maxHeight = 520, 320
normalWidth, normalHeight = baseWidth, baseHeight
Main.AnchorPoint = Vector2.new(0,0)
Main.Position = UDim2.new(0.5,-baseWidth/2,0.4,-baseHeight/2)
Main.BackgroundColor3 = THEME.BG
Main.BorderSizePixel = 0
Main.Active = true
Main.ClipsDescendants = true
Main.ZIndex = 1
Main.Parent = SG
LayoutScale = Instance.new("UIScale")
LayoutScale.Name = "LayoutScale"
LayoutScale.Scale = 1
LayoutScale.Parent = Main
UpdateLayoutScale = function()
    local sx = normalWidth / baseWidth
    local sy = normalHeight / baseHeight
    local sc = m_min(sx, sy)
    sc = m_min(maxWidth / baseWidth, m_max(minWidth / baseWidth, sc))
    normalWidth, normalHeight = baseWidth * sc, baseHeight * sc
    LayoutScale.Scale = sc
    Main.Size = UDim2.new(0, baseWidth, 0, baseHeight)
end
do
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,8); c.Parent = Main
    local s = Instance.new("UIStroke"); s.Color = THEME.BORDER; s.Thickness = 1.5; s.Parent = Main
end
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0,110,0,30)
Title.Position = UDim2.new(0,10,0,0)
Title.BackgroundTransparency = 1
Title.Text = "KULLAN VIBE"
Title.TextColor3 = THEME.TEXT
Title.TextSize = 13
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Active = true
Title.ZIndex = 2
Title.Parent = Main
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0,24,0,24)
MinBtn.Position = UDim2.new(1,-56,0,3)
MinBtn.BackgroundColor3 = THEME.PANEL
MinBtn.BorderSizePixel = 0
MinBtn.Text = "-"
MinBtn.TextColor3 = THEME.TEXT
MinBtn.TextSize = 16
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.ZIndex = 2
MinBtn.Parent = Main
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = MinBtn end
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0,24,0,24)
CloseBtn.Position = UDim2.new(1,-28,0,3)
CloseBtn.BackgroundColor3 = THEME.PANEL
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "X"
CloseBtn.TextColor3 = THEME.DANGER
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.ZIndex = 2
CloseBtn.Parent = Main
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = CloseBtn end
SizeGrip = Instance.new("TextButton")
SizeGrip.Name = "ResizeGrip"
SizeGrip.Size = UDim2.new(0,34,0,34)
SizeGrip.Position = UDim2.new(1,-35,1,-35)
SizeGrip.BackgroundColor3 = THEME.TAB_INAC
SizeGrip.BackgroundTransparency = 1
SizeGrip.BorderSizePixel = 0
SizeGrip.Text = "↘"
SizeGrip.TextColor3 = THEME.TEXT
SizeGrip.TextSize = 24
SizeGrip.Font = Enum.Font.SourceSansBold
SizeGrip.ZIndex = 10
SizeGrip.Active = true
SizeGrip.AutoButtonColor = false
SizeGrip.Parent = Main
local PlayTimer = Instance.new("TextLabel")
PlayTimer.Size = UDim2.new(1,-150,0,18)
PlayTimer.Position = UDim2.new(0,10,0,154)
PlayTimer.BackgroundTransparency = 1
PlayTimer.Text = "0:00 / 0:00"
PlayTimer.TextColor3 = THEME.TEXT
PlayTimer.TextSize = 11
PlayTimer.Font = Enum.Font.Code
PlayTimer.TextXAlignment = Enum.TextXAlignment.Left
PlayTimer.Visible = false
PlayTimer.ZIndex = 22
PlayTimer.Parent = Main
local PausePlayBtn = Instance.new("TextButton")
PausePlayBtn.Size = UDim2.new(0,62,0,20)
PausePlayBtn.Position = UDim2.new(1,-140,0,153)
PausePlayBtn.BackgroundColor3 = THEME.PANEL
PausePlayBtn.BorderSizePixel = 0
PausePlayBtn.Text = "PAUSE"
PausePlayBtn.TextColor3 = THEME.TEXT
PausePlayBtn.TextSize = 10
PausePlayBtn.Font = Enum.Font.SourceSansBold
PausePlayBtn.Visible = false
PausePlayBtn.ZIndex = 22
PausePlayBtn.Parent = Main
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = PausePlayBtn end
local StopPlayBtn = Instance.new("TextButton")
StopPlayBtn.Size = UDim2.new(0,56,0,20)
StopPlayBtn.Position = UDim2.new(1,-72,0,153)
StopPlayBtn.BackgroundColor3 = THEME.PANEL
StopPlayBtn.BorderSizePixel = 0
StopPlayBtn.Text = "STOP"
StopPlayBtn.TextColor3 = THEME.DANGER
StopPlayBtn.TextSize = 10
StopPlayBtn.Font = Enum.Font.SourceSansBold
StopPlayBtn.Visible = false
StopPlayBtn.ZIndex = 22
StopPlayBtn.Parent = Main
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = StopPlayBtn end
FlappyBoard = Instance.new("TextButton")
FlappyBoard.Name = "FlappyBoard"
FlappyBoard.Size = UDim2.new(1,-20,0,86)
FlappyBoard.Position = UDim2.new(0,10,0,60)
FlappyBoard.BackgroundColor3 = THEME.BG
FlappyBoard.BackgroundTransparency = 0
FlappyBoard.BorderSizePixel = 0
FlappyBoard.Text = ""
FlappyBoard.TextSize = 1
FlappyBoard.Font = Enum.Font.Arial
FlappyBoard.TextXAlignment = Enum.TextXAlignment.Center
FlappyBoard.TextYAlignment = Enum.TextYAlignment.Center
FlappyBoard.AutoButtonColor = false
FlappyBoard.Visible = false
FlappyBoard.ZIndex = 20
FlappyBoard.Parent = Main
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = FlappyBoard end
FlappyTitle = Instance.new("TextLabel")
FlappyTitle.Size = UDim2.new(1,-8,0,14)
FlappyTitle.Position = UDim2.new(0,4,0,2)
FlappyTitle.BackgroundTransparency = 1
FlappyTitle.Text = "FLAPPY  •  AUTO PLAY"
FlappyTitle.TextColor3 = THEME.TEXT
FlappyTitle.TextSize = 9
FlappyTitle.Font = Enum.Font.SourceSansBold
FlappyTitle.ZIndex = 21
FlappyTitle.Parent = FlappyBoard
FlappyTitle.Visible = false
FlappyScore = Instance.new("TextLabel")
FlappyScore.Size = UDim2.new(0,45,0,14)
FlappyScore.Position = UDim2.new(1,-49,0,2)
FlappyScore.BackgroundTransparency = 1
FlappyScore.Text = "0"
FlappyScore.TextColor3 = THEME.ACTIVE
FlappyScore.TextSize = 10
FlappyScore.Font = Enum.Font.Code
FlappyScore.TextXAlignment = Enum.TextXAlignment.Right
FlappyScore.ZIndex = 22
FlappyScore.Parent = FlappyBoard
FlappyScore.Visible = false
FlappyBird = Instance.new("TextLabel")
FlappyBird.Size = UDim2.new(0,12,0,12)
FlappyBird.Position = UDim2.new(0,48,0,36)
FlappyBird.BackgroundColor3 = Color3.fromRGB(235,195,60)
FlappyBird.BorderSizePixel = 0
FlappyBird.Text = ""
FlappyBird.ZIndex = 22
FlappyBird.Parent = FlappyBoard
FlappyBird.Visible = false
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1,0); c.Parent = FlappyBird end
FlappyPipes = {}
FlappyBars = {}
function CreatePlaybackBar(index)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0,17,0,18)
    bar.Position = UDim2.new(0,22+(index-1)*29,1,-26)
    bar.BackgroundColor3 = index % 2 == 0 and THEME.ACTIVE or THEME.BORDER
    bar.BorderSizePixel = 0
    bar.ZIndex = 22
    bar.Parent = FlappyBoard
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,4)
    c.Parent = bar
    return bar
end
for i = 1, 9 do FlappyBars[i] = CreatePlaybackBar(i) end
local TabHolder = Instance.new("Frame")
TabHolder.Size = UDim2.new(1,-20,0,25)
TabHolder.Position = UDim2.new(0,10,0,32)
TabHolder.BackgroundTransparency = 1
TabHolder.ZIndex = 2
TabHolder.Parent = Main
local Pages, Tabs = {}, {}
function CreateTab(name, text, pos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25,-4,0,25)
    btn.Position = pos
    btn.BackgroundColor3 = THEME.TAB_INAC
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = THEME.TEXT
    btn.TextSize = 12
    btn.Font = Enum.Font.SourceSansBold
    btn.ZIndex = 3
    btn.Parent = TabHolder
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = btn end
    local page = Instance.new("Frame")
    page.Size = UDim2.new(1,0,0,135)
    page.Position = UDim2.new(0,0,0,60)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.ZIndex = 2
    page.Parent = Main
    SafeConn(btn.MouseButton1Down, function()
        for _, p in pairs(Pages) do p.Visible = false end
        for _, t in pairs(Tabs) do t.BackgroundColor3 = THEME.TAB_INAC end
        page.Visible = true
        btn.BackgroundColor3 = THEME.PANEL
    end)
    Pages[name] = page
    Tabs[name] = btn
    return page
end
local MainPage   = CreateTab("Main", "MAIN", UDim2.new(0,0,0,0))
local ManagePage = CreateTab("Manage", "SLOTS", UDim2.new(0.25,1,0,0))
EditPage = Instance.new("Frame")
EditPage.Name = "EditRemoved"
EditPage.Size = UDim2.new(1,0,0,135)
EditPage.Position = UDim2.new(0,0,0,60)
EditPage.BackgroundTransparency = 1
EditPage.Visible = false
EditPage.Parent = Main
local ConfigPage = CreateTab("Config", "CONFIG", UDim2.new(0.5,2,0,0))
NotifyPage = CreateTab("Notify", "ALERT", UDim2.new(0.75,3,0,0))
Tabs["Main"].BackgroundColor3 = THEME.PANEL
Pages["Main"].Visible = true
function MakeBtn(name, text, pos, parent, size)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = size or UDim2.new(0,76,0,30)
    b.Position = pos
    b.BackgroundColor3 = THEME.PANEL
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = THEME.TEXT
    b.TextSize = 12
    b.Font = Enum.Font.SourceSansBold
    b.ZIndex = 3
    b.Parent = parent or MainPage
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = b end
    do local s = Instance.new("UIStroke"); s.Color = THEME.BORDER; s.Thickness = 1; s.Parent = b end
    return b
end
local RecBtn   = MakeBtn("RecBtn", "REC", UDim2.new(0,10,0,0), MainPage, UDim2.new(0.333,-14,0,30))
local LoopBtn  = MakeBtn("LoopBtn", "LOOP", UDim2.new(0.333,5,0,0), MainPage, UDim2.new(0.333,-14,0,30))
local StopBtn  = MakeBtn("StopBtn", "STOP", UDim2.new(0.667,0,0,0), MainPage, UDim2.new(0.333,-10,0,30))
local OnceBtn  = MakeBtn("OnceBtn", "PLAY ONCE", UDim2.new(0,10,0,34), MainPage, UDim2.new(1,-20,0,28))
local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1,-20,0,24)
Status.Position = UDim2.new(0,10,0,66)
Status.BackgroundColor3 = THEME.PANEL
Status.BorderSizePixel = 0
Status.Text = "IDLE"
Status.TextColor3 = THEME.ALERT
Status.TextSize = 12
Status.Font = Enum.Font.Code
Status.ZIndex = 3
Status.Parent = MainPage
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = Status end
local StatLabel = Instance.new("TextLabel")
StatLabel.Size = UDim2.new(1,-20,0,18)
StatLabel.Position = UDim2.new(0,10,0,94)
StatLabel.BackgroundTransparency = 1
StatLabel.ZIndex = 3
StatLabel.Parent = MainPage
StatLabel.Text = "events: 0  |  loop: OFF  |  spd: 1.0x"
StatLabel.TextColor3 = THEME.TEXT
StatLabel.TextSize = 11
StatLabel.Font = Enum.Font.Code
local slotRows = {}
DEFAULT_SLOT_COUNT = 20
local SlotsList = Instance.new("ScrollingFrame")
SlotsList.Name = "SlotsList"
SlotsList.Size = UDim2.new(1,-20,0,70)
SlotsList.Position = UDim2.new(0,10,0,0)
SlotsList.BackgroundTransparency = 1
SlotsList.BorderSizePixel = 0
SlotsList.ScrollBarThickness = 4
SlotsList.CanvasSize = UDim2.new()
SlotsList.ZIndex = 3
SlotsList.Parent = ManagePage
for i = 1, DEFAULT_SLOT_COUNT do
    local yPos = (i-1)*24
    local lbl = Instance.new("TextButton")
    lbl.Size = UDim2.new(1,-155,0,21)
    lbl.Position = UDim2.new(0,10,0,yPos)
    lbl.BackgroundColor3 = THEME.PANEL
    lbl.BorderSizePixel = 0
    lbl.ZIndex = 3
    lbl.Parent = SlotsList
    lbl.Text = string.format("Slot %d: Empty", i)
    lbl.TextColor3 = THEME.TEXT
    lbl.TextSize = 11
    lbl.Font = Enum.Font.SourceSansBold
    lbl.AutoButtonColor = false
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = lbl end
    local loadB = MakeBtn("Load"..i, "LOAD", UDim2.new(1,-145,0,yPos), SlotsList, UDim2.new(0,42,0,21))
    local saveB = MakeBtn("Save"..i, "SAVE", UDim2.new(1,-100,0,yPos), SlotsList, UDim2.new(0,45,0,21))
    local delB  = MakeBtn("Del"..i,  "DEL",  UDim2.new(1,-52,0,yPos), SlotsList, UDim2.new(0,42,0,21))
    delB.TextColor3 = THEME.DANGER
    slotRows[i] = {
        SlotId = i,
        Label = lbl,
        LoadBtn = loadB,
        SaveBtn = saveB,
        DelBtn = delB
    }
end
MakeBox = function(name, placeholder, pos, parent, size)
    local box = Instance.new("TextBox")
    box.Name = name
    box.Size = size
    box.Position = pos
    box.BackgroundColor3 = THEME.PANEL
    box.BorderSizePixel = 0
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = Color3.fromRGB(110,140,100)
    box.Text = ""
    box.TextColor3 = THEME.TEXT
    box.TextSize = 10
    box.Font = Enum.Font.Code
    box.ClearTextOnFocus = false
    box.ZIndex = 3
    box.Parent = parent
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = box end
    return box
end
local MacroNameBox = MakeBox("MacroName", "Macro name", UDim2.new(0,10,0,73), ManagePage, UDim2.new(1,-20,0,18))
local ClearBtn = MakeBtn("ClrBtn", "CLEAR", UDim2.new(0,10,0,96), ManagePage, UDim2.new(0,58,0,18))
local AddSlotBtn = MakeBtn("AddSlot", "NEW", UDim2.new(0,72,0,96), ManagePage, UDim2.new(0,58,0,18))
local MacroMetaLabel = Instance.new("TextLabel")
MacroMetaLabel.Size = UDim2.new(1,-146,0,16)
MacroMetaLabel.Position = UDim2.new(0,136,0,96)
MacroMetaLabel.Size = UDim2.new(1,-146,0,18)
MacroMetaLabel.BackgroundTransparency = 1
MacroMetaLabel.Text = "0 events | 0.0s"
MacroMetaLabel.TextColor3 = Color3.fromRGB(110,140,100)
MacroMetaLabel.TextSize = 10
MacroMetaLabel.Font = Enum.Font.Code
MacroMetaLabel.TextXAlignment = Enum.TextXAlignment.Left
MacroMetaLabel.ZIndex = 3
MacroMetaLabel.Parent = ManagePage
local TimelineTitle = Instance.new("TextLabel")
TimelineTitle.Size = UDim2.new(0,190,0,14)
TimelineTitle.Position = UDim2.new(0,10,0,0)
TimelineTitle.BackgroundTransparency = 1
TimelineTitle.Text = "Timeline: 0 events"
TimelineTitle.TextColor3 = THEME.TEXT
TimelineTitle.TextSize = 10
TimelineTitle.Font = Enum.Font.Code
TimelineTitle.TextXAlignment = Enum.TextXAlignment.Left
TimelineTitle.ZIndex = 3
TimelineTitle.Parent = EditPage
local TimelineList = Instance.new("ScrollingFrame")
TimelineList.Name = "TimelineList"
TimelineList.Size = UDim2.new(0,240,0,60)
TimelineList.Position = UDim2.new(0,10,0,15)
TimelineList.BackgroundColor3 = THEME.PANEL
TimelineList.BorderSizePixel = 0
TimelineList.ScrollBarThickness = 4
TimelineList.CanvasSize = UDim2.new()
TimelineList.ZIndex = 3
TimelineList.Parent = EditPage
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = TimelineList end
local TrimBeforeBtn = MakeBtn("TrimBefore", "", UDim2.new(0,0,0,0), EditPage, UDim2.new(0,0,0,0))
local DeleteEventBtn = MakeBtn("DeleteEvent", "DEL", UDim2.new(0,204,0,0), EditPage, UDim2.new(0,46,0,14))
DeleteEventBtn.TextSize = 8
local TrimAfterBtn = MakeBtn("TrimAfter", "", UDim2.new(0,0,0,0), EditPage, UDim2.new(0,0,0,0))
local CustomActionBtn = MakeBtn("CustomAction", "", UDim2.new(0,0,0,0), EditPage, UDim2.new(0,0,0,0))
local TimeMinusBtn = MakeBtn("TimeMinus", "", UDim2.new(0,0,0,0), EditPage, UDim2.new(0,0,0,0))
local TimePlusBtn = MakeBtn("TimePlus", "", UDim2.new(0,0,0,0), EditPage, UDim2.new(0,0,0,0))
TrimBeforeBtn.Visible, TrimAfterBtn.Visible, CustomActionBtn.Visible, TimeMinusBtn.Visible, TimePlusBtn.Visible = false, false, false, false, false
ActionBuilder = Instance.new("Frame")
ActionBuilder.Name = "ActionBuilder"
ActionBuilder.Size = UDim2.new(0,240,0,57)
ActionBuilder.Position = UDim2.new(0,10,0,78)
ActionBuilder.BackgroundTransparency = 1
ActionBuilder.BorderSizePixel = 0
ActionBuilder.ZIndex = 8
ActionBuilder.Visible = true
ActionBuilder.Parent = EditPage
ActionMode = "Click"
CaptureArmed = nil
BuilderX, BuilderY, BuilderDelta = 0, 0, 1
BuilderHold, BuilderDuration, BuilderDelay = false, 0.1, 0
BuilderScrollDirection = 1
BuilderTitle = Instance.new("TextLabel")
BuilderTitle.Size = UDim2.new(0,240,0,0); BuilderTitle.Visible = false; BuilderTitle.Parent = ActionBuilder
BuilderClickBtn = MakeBtn("BuilderClick", "CLICK", UDim2.new(0,0,0,0), ActionBuilder, UDim2.new(0,76,0,17))
BuilderKeyBtn = MakeBtn("BuilderKey", "KEY", UDim2.new(0,82,0,0), ActionBuilder, UDim2.new(0,76,0,17))
BuilderScrollBtn = MakeBtn("BuilderScroll", "SCROLL", UDim2.new(0,164,0,0), ActionBuilder, UDim2.new(0,76,0,17))
BuilderCaptureBtn = MakeBtn("BuilderCapture", "RIGHT-CLICK TO CAPTURE", UDim2.new(0,0,0,20), ActionBuilder, UDim2.new(0,116,0,17))
BuilderValueBox = MakeBox("BuilderValue", "Key / amount", UDim2.new(0,122,0,20), ActionBuilder, UDim2.new(0,118,0,17))
BuilderDurationBox = MakeBox("BuilderDuration", "hold sec", UDim2.new(0,82,0,39), ActionBuilder, UDim2.new(0,76,0,17))
BuilderHoldBtn = MakeBtn("BuilderHold", "HOLD:OFF", UDim2.new(0,0,0,39), ActionBuilder, UDim2.new(0,76,0,17))
BuilderAddBtn = MakeBtn("BuilderAdd", "ADD", UDim2.new(0,164,0,39), ActionBuilder, UDim2.new(0,76,0,17))
BuilderCloseBtn = MakeBtn("BuilderClose", "", UDim2.new(0,0,0,0), ActionBuilder, UDim2.new(0,0,0,0))
BuilderCloseBtn.Visible = false
local SpdDown  = MakeBtn("SpdDn", "-", UDim2.new(0,10,0,0), ConfigPage, UDim2.new(0,35,0,30))
local SpdLabel = Instance.new("TextLabel")
SpdLabel.Size = UDim2.new(1,-100,0,30)
SpdLabel.Position = UDim2.new(0,50,0,0)
SpdLabel.BackgroundColor3 = THEME.BG
SpdLabel.BorderSizePixel = 0
SpdLabel.ZIndex = 3
SpdLabel.Parent = ConfigPage
SpdLabel.Text = "1.0x"
SpdLabel.TextColor3 = THEME.ACTIVE
SpdLabel.TextSize = 14
SpdLabel.Font = Enum.Font.Code
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = SpdLabel end
local SpdUp = MakeBtn("SpdUp", "+", UDim2.new(1,-45,0,0), ConfigPage, UDim2.new(0,35,0,30))
local ConfigHint = Instance.new("TextLabel")
ConfigHint.Size = UDim2.new(1,-20,0,14)
ConfigHint.Position = UDim2.new(0,10,0,32)
ConfigHint.BackgroundTransparency = 1
ConfigHint.ZIndex = 3
ConfigHint.Parent = ConfigPage
ConfigHint.Text = "Click a key tag, then press a new key."
ConfigHint.TextColor3 = Color3.fromRGB(110,140,100)
ConfigHint.TextSize = 10
ConfigHint.Font = Enum.Font.SourceSansItalic
local Keybinds = {
    Rec = Enum.KeyCode.F3,
    Loop = Enum.KeyCode.F4,
    Stop = Enum.KeyCode.F5,
    Once = Enum.KeyCode.F6,
    Pause = Enum.KeyCode.F2,
    Toggle = Enum.KeyCode.Insert
}
local RecordFilters = {Move = true, Keys = true, Touch = true, Wheel = true}
local KeyFilterText = ""
local WebhookUrl, WebhookUserId = "", ""
WebhookVerified = false
local KeyBtns, pendingBind = {}, nil
function KeyName(k) return k and k.Name or "NONE" end
function KeyFromName(name)
    if type(name) ~= "string" then return nil end
    local ok, key = pcall(function() return Enum.KeyCode[name] end)
    if ok and key and key ~= Enum.KeyCode.Unknown then return key end
    return nil
end
function SaveKeys()
    if not writefile then return end
    local out = {}
    for name, key in pairs(Keybinds) do out[name] = KeyName(key) end
    out.RecordFilters = RecordFilters
    out.KeyFilterText = KeyFilterText
    out.WebhookUrl = WebhookUrl
    out.WebhookUserId = WebhookUserId
    out.WebhookVerified = WebhookVerified
    pcall(function() writefile(K_FILE, HS:JSONEncode(out)) end)
end
function RefreshKeyBtns()
    for name, btn in pairs(KeyBtns) do
        btn.Text = string.format("%s:%s", name:upper(), KeyName(Keybinds[name]))
        btn.TextColor3 = THEME.TEXT
    end
end
function LoadKeys()
    if readfile and isfile(K_FILE) then
        pcall(function()
            local contents = readfile(K_FILE)
            if type(contents) ~= "string" or #contents > 262144 then return end
            local raw = HS:JSONDecode(contents)
            if type(raw) == "table" then
                for name, keyName in pairs(raw) do
                    local key = KeyFromName(keyName)
                    if key and Keybinds[name] ~= nil then Keybinds[name] = key end
                end
                if type(raw.RecordFilters) == "table" then
                    for name, enabled in pairs(raw.RecordFilters) do
                        if RecordFilters[name] ~= nil then RecordFilters[name] = enabled == true end
                    end
                end
                if type(raw.KeyFilterText) == "string" then KeyFilterText = raw.KeyFilterText end
                if type(raw.WebhookUrl) == "string" then WebhookUrl = raw.WebhookUrl end
                if type(raw.WebhookUserId) == "string" then WebhookUserId = raw.WebhookUserId end
                WebhookVerified = raw.WebhookVerified == true
            end
        end)
    end
    RefreshKeyBtns()
end
function MakeKeyBtn(name, pos)
    local b = MakeBtn("Key"..name, "", pos, ConfigPage, UDim2.new(0.333,-14,0,18))
    b.TextSize = 9
    SafeConn(b.MouseButton1Down, function()
        pendingBind = name
        b.Text = name:upper()..":..."
        b.TextColor3 = THEME.ALERT
    end)
    KeyBtns[name] = b
end
MakeKeyBtn("Rec", UDim2.new(0,10,0,48))
MakeKeyBtn("Loop", UDim2.new(0.333,5,0,48))
MakeKeyBtn("Stop", UDim2.new(0.667,0,0,48))
MakeKeyBtn("Once", UDim2.new(0,10,0,70))
MakeKeyBtn("Pause", UDim2.new(0.333,5,0,70))
MakeKeyBtn("Toggle", UDim2.new(0.667,0,0,70))
local FilterBtns = {}
function RefreshFilterBtns()
    for name, button in pairs(FilterBtns) do
        button.Text = string.format("%s:%s", name:upper(), RecordFilters[name] and "ON" or "OFF")
        button.TextColor3 = RecordFilters[name] and THEME.ACTIVE or THEME.ALERT
    end
end
function MakeFilterBtn(name, pos)
    local button = MakeBtn("Filter"..name, "", pos, ConfigPage, UDim2.new(0.25,-13,0,18))
    button.TextSize = 9
    FilterBtns[name] = button
    SafeConn(button.MouseButton1Down, function()
        RecordFilters[name] = not RecordFilters[name]
        RefreshFilterBtns()
        SaveKeys()
    end)
end
MakeFilterBtn("Move", UDim2.new(0,10,0,93))
MakeFilterBtn("Keys", UDim2.new(0.25,5,0,93))
MakeFilterBtn("Touch", UDim2.new(0.5,0,0,93))
MakeFilterBtn("Wheel", UDim2.new(0.75,-5,0,93))
local KeyFilterBox = MakeBox("KeyFilter", "Keys only: W,A,S,D (blank = all)", UDim2.new(0,10,0,115), ConfigPage, UDim2.new(0,240,0,18))
KeyFilterBox.Visible = false
local WebhookBox = MakeBox("WebhookUrl", "Discord webhook URL (optional)", UDim2.new(0,10,0,0), NotifyPage, UDim2.new(1,-20,0,20))
local WebhookUserBox = MakeBox("WebhookUser", "Discord user ID to mention (optional)", UDim2.new(0,10,0,26), NotifyPage, UDim2.new(1,-20,0,20))
WebhookTestBtn = MakeBtn("WebhookTest", "TEST WEBHOOK", UDim2.new(0,10,0,52), NotifyPage, UDim2.new(0.5,-15,0,20))
WebhookEditBtn = MakeBtn("WebhookEdit", "EDIT WEBHOOK", UDim2.new(0.5,5,0,52), NotifyPage, UDim2.new(0.5,-15,0,20))
WebhookStatusLabel = Instance.new("TextLabel")
WebhookStatusLabel.Size = UDim2.new(1,-20,0,18); WebhookStatusLabel.Position = UDim2.new(0,10,0,78); WebhookStatusLabel.BackgroundTransparency = 1; WebhookStatusLabel.TextColor3 = THEME.ALERT; WebhookStatusLabel.TextSize = 10; WebhookStatusLabel.Font = Enum.Font.Code; WebhookStatusLabel.TextXAlignment = Enum.TextXAlignment.Left; WebhookStatusLabel.ZIndex = 3; WebhookStatusLabel.Parent = NotifyPage
RefreshWebhookControls = function()
    KeyFilterBox.Text = KeyFilterText
    WebhookBox.Text = WebhookUrl
    WebhookUserBox.Text = WebhookUserId
    WebhookBox.Visible = not WebhookVerified
    WebhookTestBtn.Visible = not WebhookVerified
    WebhookEditBtn.Visible = WebhookVerified
    WebhookStatusLabel.Text = WebhookVerified and "WEBHOOK OK" or "Webhook not tested"
    WebhookStatusLabel.TextColor3 = WebhookVerified and THEME.ACTIVE or THEME.ALERT
end
SafeConn(KeyFilterBox.FocusLost, function() KeyFilterText = KeyFilterBox.Text; SaveKeys() end)
SafeConn(WebhookBox.FocusLost, function() WebhookUrl = WebhookBox.Text; WebhookVerified = false; RefreshWebhookControls(); TestWebhook() end)
SafeConn(WebhookUserBox.FocusLost, function() WebhookUserId = WebhookUserBox.Text; SaveKeys() end)
SafeConn(WebhookTestBtn.MouseButton1Down, function() TestWebhook() end)
SafeConn(WebhookEditBtn.MouseButton1Down, function() WebhookVerified = false; RefreshWebhookControls(); WebhookBox:CaptureFocus() end)
LoadKeys()
KeyFilterText = ""
RefreshFilterBtns()
RefreshWebhookControls()
local isMin, pbView = false, false
local CheckSnakeAnim = function() end
FlappyRunning, FlappyCrashed = false, false
FlappyVelocity, FlappyY, FlappyPoints = 0, 36, 0
FlappyConn = nil
FlappyEmojiClock, FlappyEmojiPhase = 0, 0
FlappyEmojiGaps, FlappyEmojiBirdRow = {4,3,3}, 3
FlappyRng = Random.new()
FlappyFullscreen = false
function RandomizeFlappyEmoji()
    for index = 1, 3 do FlappyEmojiGaps[index] = FlappyRng:NextInteger(1,5) end
    FlappyEmojiBirdRow = FlappyRng:NextInteger(1,5)
end
function RenderFlappyEmoji()
    local lines = {}
    local pipeColumns = {2,4,7}
    for row = 1, 5 do
        local cells = {}
        for col = 1, 7 do
            local cell = "🟫"
            for pipeIndex, baseCol in ipairs(pipeColumns) do
                local pipeCol = ((baseCol - 1 - FlappyEmojiPhase) % 7) + 1
                if col == pipeCol and row ~= FlappyEmojiGaps[pipeIndex] then
                    cell = "🟩"
                end
            end
            if col == 5 and row == FlappyEmojiBirdRow then cell = "🟨" end
            cells[#cells+1] = cell
        end
        lines[#lines+1] = table.concat(cells)
    end
    FlappyBoard.Text = table.concat(lines, "\n")
end
function SetFlappyFullscreen(on)
    FlappyFullscreen = false
    FlappyBoard.Parent = Main
    FlappyBoard.Size = UDim2.new(1,-20,0,86)
    FlappyBoard.Position = UDim2.new(0,10,0,60)
    FlappyBoard.TextScaled = false
    FlappyBoard.TextSize = 1
    FlappyBoard.ZIndex = 20
    Title.ZIndex, MinBtn.ZIndex, CloseBtn.ZIndex = 2, 2, 2
end
function CreateFlappyPipe()
    local top = Instance.new("Frame")
    top.BackgroundColor3 = THEME.ACTIVE
    top.BorderSizePixel = 0
    top.Visible = false
    top.ZIndex = 21
    top.Parent = FlappyBoard
    local bottom = Instance.new("Frame")
    bottom.BackgroundColor3 = THEME.ACTIVE
    bottom.BorderSizePixel = 0
    bottom.Visible = false
    bottom.ZIndex = 21
    bottom.Parent = FlappyBoard
    local pipe = {Top=top, Bottom=bottom, X=0, Gap=20, Passed=false}
    FlappyPipes[#FlappyPipes+1] = pipe
    return pipe
end
function PlaceFlappyPipe(pipe, x, gap)
    pipe.X, pipe.Gap, pipe.Passed = x, gap, false
    pipe.Top.Position = UDim2.new(0,x,0,16)
    pipe.Top.Size = UDim2.new(0,14,0,gap)
    pipe.Bottom.Position = UDim2.new(0,x,0,42+gap)
    pipe.Bottom.Size = UDim2.new(0,14,0,44-gap)
end
function ResetFlappy()
    FlappyEmojiClock = 0
    FlappyBoard.Text = ""
end
function CrashFlappy()
    FlappyCrashed = true
    FlappyVelocity = 0
    FlappyTitle.Text = "CRASHED  •  CLICK TO RESTART"
    FlappyTitle.TextColor3 = THEME.ALERT
end
function UpdateFlappy(dt)
    if not FlappyRunning or isPaused then return end
    FlappyEmojiClock = FlappyEmojiClock + dt*4
    for index, bar in ipairs(FlappyBars) do
        local height = 16 + m_floor((math.sin(FlappyEmojiClock + index*0.62) + 1) * 15)
        bar.Size = UDim2.new(0,17,0,height)
        bar.Position = UDim2.new(0,22+(index-1)*29,1,-height-8)
    end
end
function FlappyFlap()
end
function StartFlappy()
    if FlappyRunning then return end
    FlappyRunning = true
    FlappyBoard.Visible = true
    FlappyTitle.TextColor3 = THEME.TEXT
    ResetFlappy()
    FlappyConn = RS.Heartbeat:Connect(UpdateFlappy)
    t_ins(Connections, FlappyConn)
end
function StopFlappy()
    FlappyRunning = false
    FlappyBoard.Visible = false
    if FlappyConn then FlappyConn:Disconnect(); FlappyConn = nil end
    if FlappyFullscreen then SetFlappyFullscreen(false) end
end
SafeConn(FlappyBoard.MouseButton1Down, FlappyFlap)
function SetPlaybackView(on)
    pbView = on
    if on then
        SetFlappyFullscreen(false)
        isMin = false
        UpdateLayoutScale()
        MinBtn.Text = "-"
    end
    TabHolder.Visible = not on and not isMin
    SizeGrip.Visible = not on and not isMin
    PlayTimer.Visible = on
    PausePlayBtn.Visible = on
    StopPlayBtn.Visible = on
    if on then
        for _, p in pairs(Pages) do p.Visible = false end
        PausePlayBtn.Text = "PAUSE"
        PausePlayBtn.TextColor3 = THEME.TEXT
    else
        if not isMin then
            for _, p in pairs(Pages) do p.Visible = false end
            for _, t in pairs(Tabs) do t.BackgroundColor3 = THEME.TAB_INAC end
            Tabs["Main"].BackgroundColor3 = THEME.PANEL
            Pages["Main"].Visible = true
        end
        PlayTimer.Text = "0:00 / 0:00"
    end
    if on then StartFlappy() else StopFlappy() end
    CheckSnakeAnim()
end
local drag, ds, dp = false, nil, nil
resizing, resizeStart, resizeSize = false, nil, nil
SafeConn(Title.InputBegan, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag=true; ds=i.Position; dp=Main.Position end end)
SafeConn(UIS.InputChanged, function(i) if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local d=i.Position-ds; Main.Position=UDim2.new(dp.X.Scale,dp.X.Offset+d.X,dp.Y.Scale,dp.Y.Offset+d.Y) end end)
SafeConn(UIS.InputEnded, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag=false end end)
SafeConn(SizeGrip.InputBegan, function(i)
    if not isMin and not pbView and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
        resizing, resizeStart, resizeSize = true, i.Position, Main.AbsoluteSize
    end
end)
SafeConn(UIS.InputChanged, function(i)
    if resizing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local delta = i.Position - resizeStart
        local widthScale = (resizeSize.X + delta.X) / baseWidth
        local heightScale = (resizeSize.Y + delta.Y) / baseHeight
        local requestedScale = (delta.X < 0 or delta.Y < 0)
            and m_min(widthScale, heightScale)
            or m_max(widthScale, heightScale)
        local minScale = m_max(minWidth / baseWidth, minHeight / baseHeight)
        local maxScale = m_min(maxWidth / baseWidth, maxHeight / baseHeight)
        local scale = m_min(maxScale, m_max(minScale, requestedScale))
        local newW = m_floor(baseWidth * scale + 0.5)
        local newH = m_floor(baseHeight * scale + 0.5)
        local oldW, oldH = normalWidth, normalHeight
        if newW ~= oldW or newH ~= oldH then
            normalWidth, normalHeight = newW, newH
            UpdateLayoutScale()
        end
    end
end)
SafeConn(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then resizing = false end
end)
SafeConn(MinBtn.MouseButton1Down, function()
    isMin = not isMin
    if isMin then
        LayoutScale.Scale = 1
        Main.Size = UDim2.new(0,baseWidth,0,165)
        MinBtn.Text = "+"
        SizeGrip.Visible = false
        TabHolder.Visible = false
        for _, p in pairs(Pages) do p.Visible = false end
        if pbView and FlappyRunning then FlappyBoard.Visible = true end
    else
        UpdateLayoutScale()
        if not pbView then StopFlappy() end
        MinBtn.Text = "-"
        SizeGrip.Visible = not pbView
        TabHolder.Visible = not pbView
        if not pbView then
            for name, t in pairs(Tabs) do
                if t.BackgroundColor3 == THEME.PANEL then
                    Pages[name].Visible = true
                end
            end
        end
    end
    CheckSnakeAnim()
end)
SafeConn(CloseBtn.MouseButton1Down, function()
    Engine.Destroy()
end)
local EVENT_TYPES = {
    KB=true, KE=true, MM=true,
    M1B=true, M1E=true, M2B=true, M2E=true, M3B=true, M3E=true,
    M1C=true, M2C=true, M3C=true, KC=true, SC=true,
    TB=true, TM=true, TE=true, MW=true
}
local RefreshMacroViews
function CopyMacro(data)
    local count = m_min(#data, MAX_EVENTS_PER_MACRO)
    local copy = table.create and table.create(count) or {}
    for i = 1, count do
        local event, eventCopy = data[i], {}
        for key, value in pairs(event) do eventCopy[key] = value end
        copy[i] = eventCopy
    end
    return copy
end
local SanitizeMacro
function UnixTime() return DateTime.now().UnixTimestamp end
function CleanMacroText(value, fallback, limit)
    if type(value) ~= "string" then return fallback end
    value = value:gsub("[%c]", " "):sub(1, limit)
    return value ~= "" and value or fallback
end
function MakeMacroRecord(events, name, notes, createdAt, updatedAt)
    return {
        name = CleanMacroText(name, "Untitled Macro", 40),
        notes = CleanMacroText(notes, "", 120),
        createdAt = type(createdAt) == "number" and createdAt or UnixTime(),
        updatedAt = type(updatedAt) == "number" and updatedAt or UnixTime(),
        events = CopyMacro(SanitizeMacro(events))
    }
end
function NormalizeMacroRecord(raw, slotIndex)
    if type(raw) ~= "table" then return nil end
    if raw.events then
        local record = MakeMacroRecord(raw.events, raw.name, raw.notes, raw.createdAt, raw.updatedAt)
        return record
    else
        local record = MakeMacroRecord(raw, string.format("Slot %d", slotIndex), "")
        if #record.events > 0 then return record end
    end
    return nil
end
function IsFiniteNumber(value)
    return type(value) == "number" and value == value and value > -1000000 and value < 1000000
end
SanitizeMacro = function(data)
    if type(data) ~= "table" then return {} end
    local count = m_min(#data, MAX_EVENTS_PER_MACRO)
    local clean = table.create and table.create(count) or {}
    local lastTime = 0
    for i = 1, count do
        local event = data[i]
        if type(event) == "table" and EVENT_TYPES[event.Type] and IsFiniteNumber(event.Time) then
            local time = m_max(lastTime, event.Time)
            local out = {Type = event.Type, Time = time}
            if type(event.Key) == "string" then out.Key = event.Key end
            if type(event.Beh) == "string" then out.Beh = event.Beh end
            if IsFiniteNumber(event.Touch) then out.Touch = event.Touch end
            for _, key in ipairs({"X", "Y", "AbsX", "AbsY", "VX", "VY", "RX", "RY", "dX", "dY", "Delta", "Hold"}) do
                if IsFiniteNumber(event[key]) then out[key] = event[key] end
            end
            clean[#clean + 1] = out
            lastTime = time
        end
    end
    return clean
end
UpdateSlotsUI = function()
    for i, row in ipairs(slotRows) do
        local slotId = row.SlotId or i
        local record = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
        if record then
            row.Label.Text = string.format("%s (%dev)",record.name,#record.events)
            row.Label.TextColor3 = THEME.ACTIVE
        else
            row.Label.Text = string.format("Slot %d: Empty",slotId)
            row.Label.TextColor3 = THEME.TEXT
        end
    end
    SlotsList.CanvasSize = UDim2.new(0,0,0,#slotRows*24)
end
SaveSlots = function()
    if not writefile then return end
    local slots = {}
    for key, raw in pairs(sData) do
        local slotId = tonumber(key)
        local record = slotId and NormalizeMacroRecord(raw, slotId)
        if record then slots[tostring(slotId)] = record end
    end
    pcall(function() writefile(S_FILE, HS:JSONEncode({version = SLOT_SCHEMA_VERSION, slots = slots})) end)
end
LoadSlots = function()
    if readfile and isfile(S_FILE) then
        pcall(function()
            local contents = readfile(S_FILE)
            if type(contents) ~= "string" or #contents > MAX_SAVED_FILE_BYTES then return end
            local raw = HS:JSONDecode(contents)
            local slots = type(raw) == "table" and (raw.slots or raw) or {}
            sData = {}
            for key, raw in pairs(slots) do
                local slotId = tonumber(key)
                local record = slotId and NormalizeMacroRecord(raw, slotId)
                if record and slotId and slotId > 0 then sData[tostring(slotId)] = record end
            end
        end)
    end
    UpdateSlotsUI()
end
PushHist = function(d)
    if not d or #d==0 then return end
    local nextId = 1
    for key in pairs(sData) do
        local id = tonumber(key)
        if id and id >= nextId then nextId = id + 1 end
    end
    sData[tostring(nextId)] = MakeMacroRecord(d, macroName, macroNotes)
    if AppendSlotRow then AppendSlotRow(nextId) end
    SaveSlots()
    UpdateSlotsUI()
end
BeginSlotRename = function(row)
    if row.RenameBox then return end
    local slotId = row.SlotId
    local record = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
    local box = Instance.new("TextBox")
    box.Name = "SlotRename"
    box.Size = row.Label.Size
    box.Position = row.Label.Position
    box.BackgroundColor3 = THEME.PANEL
    box.BorderSizePixel = 0
    box.Text = ""
    box.PlaceholderText = record and record.name or "Type a slot name"
    box.PlaceholderColor3 = Color3.fromRGB(140,170,130)
    box.TextColor3 = THEME.TEXT
    box.TextSize = row.Label.TextSize
    box.Font = row.Label.Font
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.ZIndex = 5
    box.Parent = SlotsList
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = box end
    row.Label.Visible = false
    row.RenameBox = box
    box:CaptureFocus()
    SafeConn(box.FocusLost, function()
        local name = CleanMacroText(box.Text, "", 40)
        if name ~= "" then
            local saved = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
            if saved then
                saved.name = name
                saved.updatedAt = UnixTime()
            else
                saved = MakeMacroRecord({}, name, "")
            end
            sData[tostring(slotId)] = saved
            SaveSlots()
        end
        if row.RenameBox == box then row.RenameBox = nil end
        if box.Parent then box:Destroy() end
        row.Label.Visible = true
        UpdateSlotsUI()
    end)
end
for i=1,DEFAULT_SLOT_COUNT do
    local row = slotRows[i]
    local slotId = row.SlotId
    SafeConn(slotRows[i].SaveBtn.MouseButton1Down, function()
        if #mData>0 then
            macroName = CleanMacroText(MacroNameBox.Text, "Untitled Macro", 40)
            macroNotes = ""
            MacroNameBox.Text = macroName
            local existing = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
            local slotName = existing and existing.name or macroName
            local slotNotes = existing and existing.notes or macroNotes
            sData[tostring(slotId)] = MakeMacroRecord(mData, slotName, slotNotes, existing and existing.createdAt)
            macroSavedAt = UnixTime()
            SaveSlots()
            UpdateSlotsUI()
            Status.Text = string.format("SAVED SLOT %d",slotId)
            Status.TextColor3 = THEME.ACTIVE
        end
    end)
    SafeConn(slotRows[i].LoadBtn.MouseButton1Down, function()
        local record = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
        if record then
            mData = CopyMacro(record.events)
            macroName, macroNotes = record.name, record.notes
            macroSavedAt = record.updatedAt
            MacroNameBox.Text = macroName
            RefreshMacroViews()
            Status.Text = string.format("LOADED SLOT %d",slotId)
            Status.TextColor3 = THEME.ACTIVE
        end
    end)
    SafeConn(slotRows[i].DelBtn.MouseButton1Down, function()
        local existing = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
        if existing then
            existing.events = {}
            existing.updatedAt = UnixTime()
            sData[tostring(slotId)] = existing
        else
            sData[tostring(slotId)] = nil
            sData[slotId] = nil
        end
        SaveSlots()
        UpdateSlotsUI()
        Status.Text = string.format("CLEARED SLOT %d",slotId)
        Status.TextColor3 = THEME.ALERT
    end)
    local lastClick = 0
    SafeConn(row.Label.MouseButton1Down, function()
        local now = o_clk()
        if now - lastClick < 0.35 then
            BeginSlotRename(row)
        end
        lastClick = now
    end)
end
LoadSlots()
MacroNameBox.Text = macroName
SafeConn(MacroNameBox.FocusLost, function()
    macroName = CleanMacroText(MacroNameBox.Text, "Untitled Macro", 40); MacroNameBox.Text = macroName
    if renameSlotId then
        local record = NormalizeMacroRecord(sData[tostring(renameSlotId)] or sData[renameSlotId], renameSlotId)
        if record then record.name = macroName; record.updatedAt = UnixTime(); sData[tostring(renameSlotId)] = record; SaveSlots(); UpdateSlotsUI() end
        renameSlotId = nil
    end
end)
AppendSlotRow = function(slotId)
    for _, existing in ipairs(slotRows) do if existing.SlotId == slotId then return end end
    local yPos = (#slotRows) * 24
    local lbl = Instance.new("TextButton")
    lbl.Size = UDim2.new(1,-155,0,21)
    lbl.Position = UDim2.new(0,10,0,yPos)
    lbl.BackgroundColor3 = THEME.PANEL
    lbl.BorderSizePixel = 0
    lbl.AutoButtonColor = false
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 3
    lbl.Parent = SlotsList
    lbl.TextColor3 = THEME.TEXT
    lbl.TextSize = 11
    lbl.Font = Enum.Font.SourceSansBold
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,4); c.Parent = lbl end
    local loadB = MakeBtn("Load"..slotId, "LOAD", UDim2.new(1,-145,0,yPos), SlotsList, UDim2.new(0,42,0,21))
    local saveB = MakeBtn("Save"..slotId, "SAVE", UDim2.new(1,-100,0,yPos), SlotsList, UDim2.new(0,45,0,21))
    local delB = MakeBtn("Del"..slotId, "DEL", UDim2.new(1,-52,0,yPos), SlotsList, UDim2.new(0,42,0,21))
    delB.TextColor3 = THEME.DANGER
    local row = {SlotId=slotId, Label=lbl, LoadBtn=loadB, SaveBtn=saveB, DelBtn=delB}
    slotRows[#slotRows+1] = row
    SafeConn(saveB.MouseButton1Down, function()
        if #mData == 0 then return end
        macroName = CleanMacroText(MacroNameBox.Text, "Untitled Macro", 40)
        macroNotes = ""
        local existing = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
        local slotName = existing and existing.name or macroName
        local slotNotes = existing and existing.notes or macroNotes
        sData[tostring(slotId)] = MakeMacroRecord(mData, slotName, slotNotes, existing and existing.createdAt)
        macroSavedAt = UnixTime(); SaveSlots(); UpdateSlotsUI(); RefreshMacroViews()
        Status.Text = string.format("SAVED SLOT %d", slotId); Status.TextColor3 = THEME.ACTIVE
    end)
    SafeConn(loadB.MouseButton1Down, function()
        local record = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
        if record then
            mData = CopyMacro(record.events); macroName, macroNotes = record.name, record.notes; macroSavedAt = record.updatedAt
            MacroNameBox.Text = macroName; RefreshMacroViews()
            Status.Text = string.format("LOADED SLOT %d", slotId); Status.TextColor3 = THEME.ACTIVE
        end
    end)
    SafeConn(delB.MouseButton1Down, function()
        local existing = NormalizeMacroRecord(sData[tostring(slotId)] or sData[slotId], slotId)
        if existing then
            existing.events = {}
            existing.updatedAt = UnixTime()
            sData[tostring(slotId)] = existing
        else
            sData[tostring(slotId)] = nil
            sData[slotId] = nil
        end
        SaveSlots(); UpdateSlotsUI()
        Status.Text = string.format("CLEARED SLOT %d", slotId); Status.TextColor3 = THEME.ALERT
    end)
    local lastClick = 0
    SafeConn(lbl.MouseButton1Down, function()
        local now = o_clk()
        if now - lastClick < 0.35 then
            BeginSlotRename(row)
        end
        lastClick = now
    end)
end
for key in pairs(sData) do if tonumber(key) and tonumber(key) > DEFAULT_SLOT_COUNT then AppendSlotRow(tonumber(key)) end end
UpdateSlotsUI()
SafeConn(AddSlotBtn.MouseButton1Down, function()
    if #mData == 0 then Status.Text = "RECORD OR LOAD A MACRO FIRST"; return end
    local nextId = 1
    for key in pairs(sData) do local id = tonumber(key); if id and id >= nextId then nextId = id + 1 end end
    sData[tostring(nextId)] = MakeMacroRecord(mData, macroName, macroNotes)
    AppendSlotRow(nextId); SaveSlots(); UpdateSlotsUI()
    Status.Text = string.format("SAVED NEW SLOT %d", nextId); Status.TextColor3 = THEME.ACTIVE
end)
function InUI()
    local m, p, s = UIS:GetMouseLocation(), Main.AbsolutePosition, Main.AbsoluteSize
    return m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y
end
function InUIAt(m)
    local p, s = Main.AbsolutePosition, Main.AbsoluteSize
    return m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y
end
local statNext = 0
function UpdStats(force)
    local now = o_clk()
    if not force and now < statNext then
        return
    end
    statNext = now + 0.12
    StatLabel.Text = string.format("events: %d  |  loop: %s  |  spd: %.1fx",#mData,loopEn and "ON" or "OFF",pSpd)
end
local selectedEventIndex = nil
TimelineEventText = function(index, event)
    local suffix = event.Key and (" "..event.Key) or event.Delta and string.format(" %.1f", event.Delta) or ""
    return string.format("%03d  %7.3f  %-3s%s", index, event.Time or 0, event.Type or "?", suffix)
end
RebuildTimeline = function()
    for _, child in ipairs(TimelineList:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    if selectedEventIndex and (selectedEventIndex < 1 or selectedEventIndex > #mData) then selectedEventIndex = nil end
    TimelineTitle.Text = string.format("Timeline: %d events%s", #mData, selectedEventIndex and ("  |  selected #"..selectedEventIndex) or "")
    for index, event in ipairs(mData) do
        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1,-6,0,18)
        row.Position = UDim2.new(0,2,0,(index-1)*19)
        row.BackgroundColor3 = index == selectedEventIndex and THEME.ACTIVE or THEME.BG
        row.BorderSizePixel = 0
        row.Text = TimelineEventText(index, event)
        row.TextColor3 = index == selectedEventIndex and THEME.BG or THEME.TEXT
        row.TextSize = 9
        row.Font = Enum.Font.Code
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.ZIndex = 4
        row.Parent = TimelineList
        do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,3); c.Parent = row end
        row.MouseButton1Down:Connect(function() selectedEventIndex = index; RebuildTimeline() end)
    end
    TimelineList.CanvasSize = UDim2.new(0,0,0,#mData*19)
end
RefreshMacroViews = function()
    UpdStats(true)
    local duration = mData[#mData] and mData[#mData].Time or 0
    local saved = macroSavedAt and tostring(macroSavedAt) or "unsaved"
    MacroMetaLabel.Text = string.format("%d events | %.2fs | saved %s", #mData, duration, saved)
    RebuildTimeline()
end
RefreshMacroViews()
function ViewSize()
    local cam = workspace.CurrentCamera
    if cam then return cam.ViewportSize end
    local ok, vs = pcall(function() return GS:GetViewportSize() end)
    if ok and vs then return vs end
    return Vector2.new(1920, 1080)
end
local recVX, recVY = 0, 0
function CacheRecViewport()
    local vs = ViewSize()
    recVX, recVY = vs.X, vs.Y
end
function MouseBehaviorName()
    local b = UIS.MouseBehavior
    return b and b.Name or "Default"
end
function ResolveMouseBehavior(name)
    if typeof(name) == "EnumItem" then return name end
    if type(name) == "string" then
        local ok, v = pcall(function() return Enum.MouseBehavior[name] end)
        if ok and v then return v end
    end
    return Enum.MouseBehavior.Default
end
function AddPoint(ev, p)
    local vx, vy = recVX, recVY
    if vx <= 0 or vy <= 0 then
        local vs = ViewSize()
        vx, vy = vs.X, vs.Y
    end
    ev.X = p.X
    ev.Y = p.Y
    ev.AbsX = p.X
    ev.AbsY = p.Y
    ev.VX = vx
    ev.VY = vy
    ev.RX = vx > 0 and (p.X / vx) or 0
    ev.RY = vy > 0 and (p.Y / vy) or 0
    return ev
end
function MapPoint(e, vx, vy)
    if not vx or not vy then
        local vs = ViewSize()
        vx, vy = vs.X, vs.Y
    end
    local x = e.X or 0
    local y = e.Y or 0
    if e.RX ~= nil and e.RY ~= nil then
        x = e.RX * vx
        y = e.RY * vy
    elseif e.VX and e.VY and e.VX > 0 and e.VY > 0 then
        x = (e.X or 0) * (vx / e.VX)
        y = (e.Y or 0) * (vy / e.VY)
    elseif e.AbsX ~= nil and e.AbsY ~= nil then
        x = e.AbsX
        y = e.AbsY
    end
    return m_floor(x + 0.5), m_floor(y + 0.5)
end
local lastPlayX, lastPlayY = 0, 0
local heldKeys, heldButtons, heldTouches = {}, {}, {}
local sentKeys, sentButtons, sentTouches = {}, {}, {}
function SendTouch(x, y, id, state)
    local ok = pcall(function() VIM:SendTouchEvent(id, state, x, y) end)
    if not ok then ok = pcall(function() VIM:SendTouchEvent(x, y, state, id) end) end
    if not ok then
        if state == Enum.UserInputState.Begin then
            pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
        elseif state == Enum.UserInputState.End then
            pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
        else
            pcall(function() VIM:SendMouseMoveEvent(x, y, game) end)
        end
    end
end
function RelInputs(clearHeld)
    for ec, _ in pairs(sentKeys) do
        pcall(function() VIM:SendKeyEvent(false, ec, false, game) end)
    end
    for b, point in pairs(sentButtons) do
        pcall(function() VIM:SendMouseButtonEvent(point.x, point.y, b, false, game, 0) end)
    end
    for id, point in pairs(sentTouches) do
        SendTouch(point.x, point.y, id, Enum.UserInputState.End)
    end
    sentKeys, sentButtons, sentTouches = {}, {}, {}
    if clearHeld then heldKeys, heldButtons, heldTouches = {}, {}, {} end
end
function ForceReleasePlaybackInputs()
    RelInputs(true)
    local releasedKeys, releasedTouches = {}, {}
    for _, event in ipairs(mData) do
        local kind = event.Type
        if kind == "KB" or kind == "KE" or kind == "KC" or kind == "SC" then
            local key = ResolveKey(event.Key)
            if key and not releasedKeys[key] then
                releasedKeys[key] = true
                pcall(function() VIM:SendKeyEvent(false, key, false, game) end)
            end
        elseif kind == "TB" or kind == "TM" or kind == "TE" then
            local id = event.Touch or 0
            if not releasedTouches[id] then
                releasedTouches[id] = true
                SendTouch(lastPlayX, lastPlayY, id, Enum.UserInputState.End)
            end
        end
    end
    for button = 0, 2 do
        pcall(function() VIM:SendMouseButtonEvent(lastPlayX, lastPlayY, button, false, game, 0) end)
    end
end
function RestoreHeldInputs()
    if isPaused then return end
    for ec, _ in pairs(heldKeys) do
        pcall(function() VIM:SendKeyEvent(true, ec, false, game) end)
        sentKeys[ec] = true
    end
    for b, point in pairs(heldButtons) do
        pcall(function() VIM:SendMouseMoveEvent(point.x, point.y, game) end)
        pcall(function() VIM:SendMouseButtonEvent(point.x, point.y, b, true, game, 0) end)
        sentButtons[b] = {x = point.x, y = point.y}
    end
    for id, point in pairs(heldTouches) do
        SendTouch(point.x, point.y, id, Enum.UserInputState.Begin)
        sentTouches[id] = {x = point.x, y = point.y}
    end
end
function FormatTime(sec)
    sec = m_max(0, sec or 0)
    local m = m_floor(sec / 60)
    local s = m_floor(sec % 60)
    return string.format("%d:%02d", m, s)
end
function UpdatePlayTimer(pStart, totalTime)
    totalTime = totalTime or 0
    local cur = m_min(totalTime, m_max(0, (o_clk() - pStart) * pSpd))
    PlayTimer.Text = string.format("%s / %s", FormatTime(cur), FormatTime(totalTime))
end
function SetPlayTimerElapsed(elapsed, totalTime)
    totalTime = totalTime or 0
    local cur = m_min(totalTime, m_max(0, elapsed or 0))
    PlayTimer.Text = string.format("%s / %s", FormatTime(cur), FormatTime(totalTime))
end
function IsPlaybackActive(session)
    return isPlay and session == playbackSession
end
function WaitPlaybackTarget(target, pStart, totalTime, session)
    while IsPlaybackActive(session) do
        if isPaused then
            local pausedAt = o_clk()
            local pausedElapsed = (pausedAt - pStart) * pSpd
            RelInputs(false)
            Status.Text = "PAUSED"
            Status.TextColor3 = THEME.ALERT
            PausePlayBtn.Text = "RESUME"
            PausePlayBtn.TextColor3 = THEME.ACTIVE
            while IsPlaybackActive(session) and isPaused do
                SetPlayTimerElapsed(pausedElapsed, totalTime)
                RS.Heartbeat:Wait()
            end
            if not IsPlaybackActive(session) then return false, pStart end
            local pausedFor = o_clk() - pausedAt
            pStart = pStart + pausedFor
            target = target + pausedFor
            Status.Text = loopEn and "LOOPING" or "PLAYING ONCE..."
            Status.TextColor3 = THEME.ACTIVE
            PausePlayBtn.Text = "PAUSE"
            PausePlayBtn.TextColor3 = THEME.TEXT
        else
            UpdatePlayTimer(pStart, totalTime)
            local dt = target - o_clk()
            if dt <= 0 then return true, pStart end
            if dt > 0.025 then
                t_wait(m_min(dt - 0.012, 0.05))
            else
                RS.Heartbeat:Wait()
            end
        end
    end
    return false, pStart
end
function WaitIfPaused(pStart, totalTime, session)
    if not isPaused then return true, pStart end
    return WaitPlaybackTarget(o_clk(), pStart, totalTime, session)
end
IsKeyAllowed = function(key)
    if KeyFilterText:gsub("%s", "") == "" then return true end
    local wanted = string.upper(key or "")
    for token in KeyFilterText:gmatch("[^,%s]+") do
        if wanted == string.upper(token) then return true end
    end
    return false
end
ShouldRecordEvent = function(ev)
    if ev.Type == "MM" then return RecordFilters.Move end
    if ev.Type == "KB" or ev.Type == "KE" then return RecordFilters.Keys and IsKeyAllowed(ev.Key) end
    if ev.Type == "TB" or ev.Type == "TM" or ev.Type == "TE" then return RecordFilters.Touch end
    if ev.Type == "MW" then return RecordFilters.Wheel end
    return true
end
function Log(ev, mousePos)
    if not isRec or inPb then return end
    if not ShouldRecordEvent(ev) then return end
    if (ev.Type:sub(1,1)=="M" or ev.Type=="MM") and (mousePos and InUIAt(mousePos) or InUI()) then return end
    local recordedAt = o_clk()-sTime
    if recordedAt < recLastEventTime then recordedAt = recLastEventTime end
    recLastEventTime = recordedAt
    ev.Time = recordedAt
    t_ins(mData,ev)
    UpdStats()
end
local REC_MOUSE_MIN_DT = 1 / 120
local REC_MOUSE_MAX_DT = 1 / 60
local REC_MOUSE_MIN_DISTANCE = 1
local lastRecMousePos, lastLogMousePos, lastMouseLogTime = nil, nil, 0
recLastEventTime = 0
function CaptureMouseMove(force, pos, inputDelta)
    if not isRec or inPb then return end
    local p = pos or UIS:GetMouseLocation()
    if lastRecMousePos and lastRecMousePos.X == p.X and lastRecMousePos.Y == p.Y and not force then return end
    local now = o_clk()
    local behavior = MouseBehaviorName()
    local dx = lastLogMousePos and (p.X-lastLogMousePos.X) or 0
    local dy = lastLogMousePos and (p.Y-lastLogMousePos.Y) or 0
    if behavior == "LockCenter" and inputDelta then
        dx, dy = inputDelta.X or 0, inputDelta.Y or 0
    end
    if force and lastLogMousePos and dx == 0 and dy == 0 then
        lastRecMousePos = p
        return
    end
    local distance = m_abs(dx) + m_abs(dy)
    local moved = (not lastLogMousePos) or distance >= 1
    if force or (moved and (distance >= REC_MOUSE_MIN_DISTANCE and now-lastMouseLogTime >= REC_MOUSE_MIN_DT or now-lastMouseLogTime >= REC_MOUSE_MAX_DT)) then
        if InUIAt(p) then
            lastLogMousePos = p
            lastMouseLogTime = now
        else
            Log(AddPoint({Type="MM", dX=dx, dY=dy, Beh=behavior}, p), p)
            lastLogMousePos = p
            lastMouseLogTime = now
        end
    end
    lastRecMousePos = p
end
local touchState = {}
function TouchId(input)
    local ok, id = pcall(function() return input.TouchId end)
    if ok and type(id) == "number" then return id end
    return 0
end
function CaptureTouch(kind, input, force)
    if not isRec or inPb then return end
    local p = input.Position
    local id = TouchId(input)
    local previous = touchState[id]
    local now = o_clk()
    if InUIAt(p) then
        touchState[id] = {x = p.X, y = p.Y, time = now}
        if kind == "TE" then touchState[id] = nil end
        return
    end
    if kind == "TM" and previous then
        local dx, dy = p.X-previous.x, p.Y-previous.y
        if not force and ((m_abs(dx) + m_abs(dy) < 1) or now-previous.time < REC_MOUSE_MIN_DT) then return end
    end
    Log(AddPoint({Type=kind, Touch=id}, p), p)
    touchState[id] = {x = p.X, y = p.Y, time = now}
    if kind == "TE" then touchState[id] = nil end
end
local MouseButtonEvent = {M1B=true,M1E=true,M2B=true,M2E=true,M3B=true,M3E=true,TB=true,TE=true}
function SamePoint(a, b)
    return a and b and a.X and b.X and a.Y and b.Y and m_abs(a.X-b.X) < 0.5 and m_abs(a.Y-b.Y) < 0.5
end
function OptimizeMacro(data)
    return CopyMacro(data)
end
local CB = {
    [Enum.UserInputType.Keyboard]=function(i) Log({Type="KB",Key=i.KeyCode.Name}) end,
    [Enum.UserInputType.MouseButton1]=function(i) local p=UIS:GetMouseLocation(); CaptureMouseMove(true, p); Log(AddPoint({Type="M1B"}, p), p) end,
    [Enum.UserInputType.MouseButton2]=function(i) local p=UIS:GetMouseLocation(); CaptureMouseMove(true, p); Log(AddPoint({Type="M2B"}, p), p) end,
    [Enum.UserInputType.MouseButton3]=function(i) local p=UIS:GetMouseLocation(); CaptureMouseMove(true, p); Log(AddPoint({Type="M3B"}, p), p) end,
    [Enum.UserInputType.Touch]=function(i) CaptureTouch("TB", i, true) end,
}
local CE = {
    [Enum.UserInputType.Keyboard]=function(i) Log({Type="KE",Key=i.KeyCode.Name}) end,
    [Enum.UserInputType.MouseButton1]=function(i) local p=UIS:GetMouseLocation(); CaptureMouseMove(true, p); Log(AddPoint({Type="M1E"}, p), p) end,
    [Enum.UserInputType.MouseButton2]=function(i) local p=UIS:GetMouseLocation(); CaptureMouseMove(true, p); Log(AddPoint({Type="M2E"}, p), p) end,
    [Enum.UserInputType.MouseButton3]=function(i) local p=UIS:GetMouseLocation(); CaptureMouseMove(true, p); Log(AddPoint({Type="M3E"}, p), p) end,
    [Enum.UserInputType.Touch]=function(i) CaptureTouch("TE", i, true) end,
}
function ResolveKey(k)
    if type(k) == "string" then
        local ok, ec = pcall(function() return Enum.KeyCode[k] end)
        if ok and ec then return ec end
        return nil
    end
    return k
end
function PK(d, k)
    local ec = ResolveKey(k)
    if not ec then return end
    if d then heldKeys[ec] = true else heldKeys[ec] = nil end
    if isPaused then return end
    pcall(function() VIM:SendKeyEvent(d, ec, false, game) end)
    if d then sentKeys[ec] = true else sentKeys[ec] = nil end
end
function PM(x, y, b, d)
    lastPlayX, lastPlayY = x, y
    if d then heldButtons[b] = {x = x, y = y} else heldButtons[b] = nil end
    if isPaused then return end
    pcall(function() VIM:SendMouseMoveEvent(x, y, game) end)
    pcall(function() VIM:SendMouseButtonEvent(x, y, b, d, game, 0) end)
    if d then sentButtons[b] = {x = x, y = y} else sentButtons[b] = nil end
end
function PT(e, state)
    local x, y = e.X or 0, e.Y or 0
    local id = e.Touch or 0
    lastPlayX, lastPlayY = x, y
    if state == Enum.UserInputState.Begin or state == Enum.UserInputState.Change then heldTouches[id] = {x = x, y = y} end
    if state == Enum.UserInputState.End then heldTouches[id] = nil end
    if isPaused then return end
    SendTouch(x, y, id, state)
    if state == Enum.UserInputState.End then
        sentTouches[id] = nil
    else
        sentTouches[id] = {x = x, y = y}
    end
end
function CompileSeq()
    local vs = ViewSize()
    local vx, vy = vs.X, vs.Y
    local out = table.create and table.create(#mData) or {}
    for i=1,#mData do
        local e = mData[i]
        local c = {Type=e.Type, Time=e.Time or 0}
        if e.Type=="KB" or e.Type=="KE" or e.Type=="KC" or e.Type=="SC" then
            c.Key = ResolveKey(e.Key)
            c.Hold = e.Hold or 0.05
            c.Delta = e.Delta or 0
        elseif e.Type=="MM" then
            c.Beh = ResolveMouseBehavior(e.Beh)
            c.dX, c.dY = e.dX or 0, e.dY or 0
            if c.Beh ~= Enum.MouseBehavior.LockCenter then c.X, c.Y = MapPoint(e, vx, vy) end
        elseif e.Type=="TB" or e.Type=="TM" or e.Type=="TE" then
            c.Touch = e.Touch or 0
            c.X, c.Y = MapPoint(e, vx, vy)
        elseif e.Type then
            c.X, c.Y = MapPoint(e, vx, vy)
            c.Hold = e.Hold or 0.05
        end
        out[i] = c
    end
    return out
end
local lastSentMouseBehavior = nil
InjectScroll = function(delta)
    delta = m_floor(tonumber(delta) or 0)
    if delta == 0 then return end
    if type(mousescroll) == "function" then
        pcall(mousescroll, delta)
    else
        pcall(function() VIM:SendMouseWheelEvent(0, delta, game) end)
    end
end
local PMp = {
    KB=function(e) PK(true,e.Key) end, KE=function(e) PK(false,e.Key) end,
    M1B=function(e) PM(e.X or 0,e.Y or 0,0,true) end, M1E=function(e) PM(e.X or 0,e.Y or 0,0,false) end,
    M2B=function(e) PM(e.X or 0,e.Y or 0,1,true) end, M2E=function(e) PM(e.X or 0,e.Y or 0,1,false) end,
    M3B=function(e) PM(e.X or 0,e.Y or 0,2,true) end, M3E=function(e) PM(e.X or 0,e.Y or 0,2,false) end,
    M1C=function(e) PM(e.X or 0,e.Y or 0,0,true); t_wait(e.Hold or 0.05); PM(e.X or 0,e.Y or 0,0,false) end,
    M2C=function(e) PM(e.X or 0,e.Y or 0,1,true); t_wait(e.Hold or 0.05); PM(e.X or 0,e.Y or 0,1,false) end,
    M3C=function(e) PM(e.X or 0,e.Y or 0,2,true); t_wait(e.Hold or 0.05); PM(e.X or 0,e.Y or 0,2,false) end,
    KC=function(e) PK(true,e.Key); t_wait(e.Hold or 0.05); PK(false,e.Key) end,
    SC=function(e)
        if e.Key then PK(true,e.Key) end
        InjectScroll(e.Delta)
        if e.Key then PK(false,e.Key) end
    end,
    MW=function(e)
        if not isPaused then InjectScroll(e.Delta) end
    end,
    TB=function(e) PT(e, Enum.UserInputState.Begin) end,
    TM=function(e) PT(e, Enum.UserInputState.Change) end,
    TE=function(e) PT(e, Enum.UserInputState.End) end,
    MM=function(e)
        if isPaused then return end
        if e.Beh ~= lastSentMouseBehavior then
            pcall(function() UIS.MouseBehavior = e.Beh end)
            lastSentMouseBehavior = e.Beh
        end
        if e.Beh==Enum.MouseBehavior.LockCenter then
            if e.dX and e.dY then
                if mousemoverel then
                    pcall(function() mousemoverel(e.dX,e.dY) end)
                else
                    pcall(function() VIM:SendMouseMoveEvent(e.dX,e.dY,game) end)
                end
            end
        else
            lastPlayX, lastPlayY = e.X or 0, e.Y or 0
            pcall(function() VIM:SendMouseMoveEvent(lastPlayX,lastPlayY,game) end)
        end
    end
}
function ExecSeq(seq, session)
    seq = seq or CompileSeq()
    local i, tEv, pStart = 1, #seq, o_clk()
    local totalTime = (seq[tEv] and seq[tEv].Time or 0)
    UpdatePlayTimer(pStart, totalTime)
    while IsPlaybackActive(session) and i<=tEv do
        local e = seq[i]
        local t = pStart+(e.Time/pSpd)
        local ok
        ok, pStart = WaitPlaybackTarget(t, pStart, totalTime, session)
        if not ok then return false end
        ok, pStart = WaitIfPaused(pStart, totalTime, session)
        if not ok then return false end
        inPb=true
        if PMp[e.Type] then pcall(PMp[e.Type], e) end
        inPb=false
        if not IsPlaybackActive(session) then return false end
        i=i+1
    end
    UpdatePlayTimer(pStart, totalTime)
    return true
end
TestWebhook = function()
    local url = type(WebhookUrl) == "string" and WebhookUrl:gsub("%s", "") or ""
    local requester = request or http_request or (syn and syn.request)
    if url == "" or not url:match("^https://discord%.com/api/webhooks/") or type(requester) ~= "function" then
        WebhookVerified = false; WebhookStatusLabel.Text = "Invalid Webhook"; WebhookStatusLabel.TextColor3 = THEME.DANGER; RefreshWebhookControls(); return
    end
    WebhookStatusLabel.Text = "TESTING..."; WebhookStatusLabel.TextColor3 = THEME.ALERT
    t_spwn(function()
        local ok, response = pcall(requester, {Url=url, Method="POST", Headers={["Content-Type"]="application/json"}, Body=HS:JSONEncode({content="Kullan Vibe webhook test"})})
        local code = type(response) == "table" and (response.StatusCode or response.status_code) or nil
        WebhookVerified = ok and (not code or (tonumber(code) and tonumber(code) >= 200 and tonumber(code) < 300))
        WebhookStatusLabel.Text = WebhookVerified and "WEBHOOK OK" or "Invalid Webhook"
        WebhookStatusLabel.TextColor3 = WebhookVerified and THEME.ACTIVE or THEME.DANGER
        RefreshWebhookControls(); SaveKeys()
    end)
end
function NotifyPlaybackComplete(kind)
    if not WebhookVerified then return end
    local url = type(WebhookUrl) == "string" and WebhookUrl:gsub("%s", "") or ""
    if url == "" or not url:match("^https://discord%.com/api/webhooks/") then return end
    local requester = request or http_request or (syn and syn.request)
    if type(requester) ~= "function" then return end
    local mention = WebhookUserId:gsub("%D", "")
    local prefix = mention ~= "" and ("<@"..mention.."> ") or ""
    local payload = {content = string.format("%sMacro **%s** completed (%s).", prefix, macroName, kind)}
    t_spwn(function()
        pcall(requester, {Url=url, Method="POST", Headers={["Content-Type"]="application/json"}, Body=HS:JSONEncode(payload)})
    end)
end
local prePlayMouseBehavior = nil
function Stop(expectedSession)
    if expectedSession and expectedSession ~= playbackSession then return end
    local completedKind = expectedSession and playbackKind or nil
    playbackSession = playbackSession + 1
    isRec = false
    isPlay = false
    loopEn = false
    isPaused = false
    inPb = false
    lastRecMousePos = nil
    lastLogMousePos = nil
    lastMouseLogTime = 0
    recVX, recVY = 0, 0
    touchState = {}
    lastSentMouseBehavior = nil
    pThr = nil
    playbackKind = nil
    ForceReleasePlaybackInputs()
    if prePlayMouseBehavior then
        pcall(function() UIS.MouseBehavior = prePlayMouseBehavior end)
        prePlayMouseBehavior = nil
    end
    Status.Text = "IDLE"
    Status.TextColor3 = THEME.ALERT
    RecBtn.Text = "REC"
    LoopBtn.Text = "LOOP"
    PausePlayBtn.Text = "PAUSE"
    PausePlayBtn.TextColor3 = THEME.TEXT
    SetPlaybackView(false)
    UpdStats(true)
    if completedKind then NotifyPlaybackComplete(completedKind) end
end
function SRec()
    Stop()
    mData = {}
    selectedEventIndex = nil
    macroSavedAt = nil
    CacheRecViewport()
    lastRecMousePos, lastLogMousePos, lastMouseLogTime, recLastEventTime = nil, nil, 0, 0
    sTime = o_clk()
    isRec = true
    Status.Text = "RECORDING"
    Status.TextColor3 = THEME.DANGER
    RecBtn.Text = "STOP REC"
    local startMouse = UIS:GetMouseLocation()
    if RecordFilters.Move and not InUIAt(startMouse) then
        Log(AddPoint({Type="MM", dX=0, dY=0, Beh=MouseBehaviorName()}, startMouse), startMouse)
        lastRecMousePos, lastLogMousePos, lastMouseLogTime = startMouse, startMouse, o_clk()
    end
    RefreshMacroViews()
end
function ERec()
    CaptureMouseMove(true)
    mData = OptimizeMacro(mData)
    selectedEventIndex = nil
    isRec=false
    Status.Text = string.format("CAPTURED %d ev",#mData)
    Status.TextColor3 = THEME.ALERT
    RecBtn.Text = "REC"
    RefreshMacroViews()
    if #mData>0 then PushHist(mData) end
    if #mData > 0 then macroSavedAt = UnixTime(); RefreshMacroViews() end
end
function TRec() if isRec then ERec() else SRec() end end
function TPause()
    if not isPlay then return end
    isPaused = not isPaused
    if isPaused then
        RelInputs(false)
        PausePlayBtn.Text = "RESUME"
        PausePlayBtn.TextColor3 = THEME.ACTIVE
        Status.Text = "PAUSED"
        Status.TextColor3 = THEME.ALERT
    else
        RestoreHeldInputs()
        PausePlayBtn.Text = "PAUSE"
        PausePlayBtn.TextColor3 = THEME.TEXT
        Status.Text = loopEn and "LOOPING" or "PLAYING ONCE..."
        Status.TextColor3 = THEME.ACTIVE
    end
end
function PLoop(seq, session)
    while loopEn and IsPlaybackActive(session) do
        ExecSeq(seq, session)
        if not loopEn or not IsPlaybackActive(session) then break end
        RS.Heartbeat:Wait()
    end
    Stop(session)
end
function TLoop()
    if isRec or #mData==0 then return end
    if isPlay then
        Stop()
    else
        local seq = CompileSeq()
        prePlayMouseBehavior = UIS.MouseBehavior
        isPlay = true
        loopEn = true
        isPaused = false
        playbackKind = "loop"
        playbackSession = playbackSession + 1
        local session = playbackSession
        SetPlaybackView(true)
        Status.Text = "LOOPING"
        Status.TextColor3 = THEME.ACTIVE
        LoopBtn.Text = "STOP"
        pThr = t_spwn(function() PLoop(seq, session) end)
    end
end
function POnce()
    if isRec or #mData==0 or isPlay then return end
    local seq = CompileSeq()
    prePlayMouseBehavior = UIS.MouseBehavior
    isPlay = true
    loopEn = false
    isPaused = false
    playbackKind = "play once"
    playbackSession = playbackSession + 1
    local session = playbackSession
    SetPlaybackView(true)
    Status.Text = "PLAYING ONCE..."
    Status.TextColor3 = THEME.ACTIVE
    pThr = t_spwn(function() ExecSeq(seq, session); Stop(session) end)
end
SafeConn(RecBtn.MouseButton1Down, TRec)
SafeConn(LoopBtn.MouseButton1Down, TLoop)
SafeConn(StopBtn.MouseButton1Down, function() Stop() end)
SafeConn(OnceBtn.MouseButton1Down, POnce)
SafeConn(PausePlayBtn.MouseButton1Down, TPause)
SafeConn(StopPlayBtn.MouseButton1Down, function() Stop() end)
SafeConn(TrimBeforeBtn.MouseButton1Down, function()
    if not selectedEventIndex then return end
    local baseTime, trimmed = mData[selectedEventIndex].Time or 0, {}
    for index = selectedEventIndex, #mData do
        local event = CopyMacro({mData[index]})[1]
        event.Time = m_max(0, (event.Time or 0) - baseTime)
        trimmed[#trimmed+1] = event
    end
    mData, selectedEventIndex = trimmed, 1
    RefreshMacroViews()
end)
SafeConn(DeleteEventBtn.MouseButton1Down, function()
    if not selectedEventIndex then return end
    table.remove(mData, selectedEventIndex)
    if selectedEventIndex > #mData then selectedEventIndex = #mData > 0 and #mData or nil end
    RefreshMacroViews()
end)
SafeConn(TrimAfterBtn.MouseButton1Down, function()
    if not selectedEventIndex then return end
    for index = #mData, selectedEventIndex + 1, -1 do table.remove(mData, index) end
    RefreshMacroViews()
end)
AdjustSelectedEventTime = function(delta)
    if not selectedEventIndex then return end
    local previous = selectedEventIndex > 1 and (mData[selectedEventIndex-1].Time or 0) or 0
    local following = selectedEventIndex < #mData and (mData[selectedEventIndex+1].Time or math.huge) or math.huge
    mData[selectedEventIndex].Time = m_min(following, m_max(previous, (mData[selectedEventIndex].Time or 0) + delta))
    RefreshMacroViews()
end
SafeConn(TimeMinusBtn.MouseButton1Down, function() AdjustSelectedEventTime(-0.1) end)
SafeConn(TimePlusBtn.MouseButton1Down, function() AdjustSelectedEventTime(0.1) end)
SafeConn(ClearBtn.MouseButton1Down, function()
    local keepManage = Pages.Manage.Visible
    Stop(); mData={}; selectedEventIndex=nil; macroSavedAt=nil; Status.Text="CLEARED"
    if keepManage then
        for _, page in pairs(Pages) do page.Visible = false end
        for _, tab in pairs(Tabs) do tab.BackgroundColor3 = THEME.TAB_INAC end
        Pages.Manage.Visible = true; Tabs.Manage.BackgroundColor3 = THEME.PANEL
    end
    t_dly(1,function() if not isRec then Status.Text="IDLE" end end); RefreshMacroViews()
end)
SafeConn(SpdDown.MouseButton1Down, function() pSpd=m_max(0.5,pSpd-0.5); SpdLabel.Text=string.format("%.1fx",pSpd); UpdStats(true) end)
SafeConn(SpdUp.MouseButton1Down, function() pSpd=m_min(10.0,pSpd+0.5); SpdLabel.Text=string.format("%.1fx",pSpd); UpdStats(true) end)
BuilderSetMode = function(mode)
    ActionMode = mode; CaptureArmed = nil
    BuilderClickBtn.BackgroundColor3 = mode == "Click" and THEME.PANEL or THEME.TAB_INAC
    BuilderKeyBtn.BackgroundColor3 = mode == "Key" and THEME.PANEL or THEME.TAB_INAC
    BuilderScrollBtn.BackgroundColor3 = mode == "Scroll" and THEME.PANEL or THEME.TAB_INAC
    BuilderValueBox.Text = mode == "Click" and "LMB" or ""
    if mode == "Scroll" then
        BuilderValueBox.PlaceholderText = "trigger key"
        BuilderDurationBox.PlaceholderText = "amount"
        BuilderCaptureBtn.Text = "DETECT KEY"
        BuilderHoldBtn.Visible = true
        BuilderDurationBox.Visible = true
        BuilderHoldBtn.Text = BuilderScrollDirection > 0 and "DIR:UP" or "DIR:DOWN"
    else
        BuilderValueBox.PlaceholderText = mode == "Key" and "type key" or "LMB / RMB / MMB"
        BuilderDurationBox.PlaceholderText = "hold sec"
        BuilderCaptureBtn.Text = mode == "Key" and "DETECT KEY" or "RIGHT-CLICK TO CAPTURE"
        BuilderHoldBtn.Visible = true
        BuilderDurationBox.Visible = true
        BuilderHoldBtn.Text = BuilderHold and "HOLD:ON" or "HOLD:OFF"
    end
end
BuilderResolveKey = function(value)
    local wanted = tostring(value or ""):gsub("%s", "")
    if wanted == "" then return nil end
    for _, candidate in ipairs(Enum.KeyCode:GetEnumItems()) do
        if string.lower(candidate.Name) == string.lower(wanted) then return candidate end
    end
    return nil
end
BuilderAppendEvent = function(eventType, eventTime, data)
    local event = {Type=eventType, Time=eventTime}
    for key, value in pairs(data or {}) do event[key] = value end
    mData[#mData+1] = event
end
BuilderAdd = function()
    local now = mData[#mData] and (mData[#mData].Time or 0) + 0.01 or 0
    local duration = tonumber(BuilderDurationBox.Text) or 0.1
    duration = m_max(0, m_min(30, duration))
    if ActionMode == "Click" then
        if not BuilderX or not BuilderY then Status.Text = "CAPTURE A POSITION FIRST"; return end
        local button = string.upper(BuilderValueBox.Text ~= "" and BuilderValueBox.Text or "LMB")
        local prefix = (button == "RMB" or button == "RIGHT") and "M2" or (button == "MMB" or button == "MIDDLE") and "M3" or "M1"
        BuilderAppendEvent(prefix.."C", now, {Hold=BuilderHold and duration or 0.05,X=BuilderX,Y=BuilderY,AbsX=BuilderX,AbsY=BuilderY,VX=ViewSize().X,VY=ViewSize().Y,RX=BuilderX/ViewSize().X,RY=BuilderY/ViewSize().Y})
    elseif ActionMode == "Key" then
        local key = BuilderResolveKey(BuilderValueBox.Text)
        if not key then Status.Text = "TYPE OR DETECT A VALID KEY"; return end
        BuilderAppendEvent("KC", now, {Key=key.Name, Hold=BuilderHold and duration or 0.05})
    else
        local key = BuilderResolveKey(BuilderValueBox.Text)
        if not key then Status.Text = "TYPE OR DETECT A TRIGGER KEY"; return end
        local amount = m_max(1, m_min(100, math.abs(tonumber(BuilderDurationBox.Text) or 1)))
        BuilderAppendEvent("SC", now, {Key=key.Name, Delta=BuilderScrollDirection * amount})
    end
    RefreshMacroViews(); ActionBuilder.Visible = true; Status.Text = "ACTION ADDED"; Status.TextColor3 = THEME.ACTIVE
end
if CustomActionBtn then SafeConn(CustomActionBtn.MouseButton1Down, function() ActionBuilder.Visible = true; BuilderSetMode("Click") end) end
SafeConn(BuilderClickBtn.MouseButton1Down, function() BuilderSetMode("Click") end)
SafeConn(BuilderKeyBtn.MouseButton1Down, function() BuilderSetMode("Key") end)
SafeConn(BuilderScrollBtn.MouseButton1Down, function() BuilderSetMode("Scroll") end)
SafeConn(BuilderCaptureBtn.MouseButton1Down, function()
    CaptureArmed = (ActionMode == "Key" or ActionMode == "Scroll") and "key" or "point"
    BuilderCaptureBtn.Text = CaptureArmed == "key" and "PRESS A KEY..." or "MOVE OUTSIDE, RIGHT-CLICK..."
end)
SafeConn(BuilderHoldBtn.MouseButton1Down, function()
    if ActionMode == "Scroll" then
        BuilderScrollDirection = -BuilderScrollDirection
        BuilderHoldBtn.Text = BuilderScrollDirection > 0 and "DIR:UP" or "DIR:DOWN"
    else
        BuilderHold = not BuilderHold; BuilderHoldBtn.Text = BuilderHold and "HOLD:ON" or "HOLD:OFF"
    end
end)
SafeConn(BuilderAddBtn.MouseButton1Down, BuilderAdd)
SafeConn(BuilderCloseBtn.MouseButton1Down, function() CaptureArmed = nil end)
BuilderSetMode("Click")
function TUI() Main.Visible = not Main.Visible end
SafeConn(UIS.InputBegan, function(i, gameProcessed)
    if UIS:GetFocusedTextBox() then return end
    if CaptureArmed == "key" and i.UserInputType == Enum.UserInputType.Keyboard then
        BuilderValueBox.Text = i.KeyCode.Name; BuilderCaptureBtn.Text = "DETECTED: "..i.KeyCode.Name; CaptureArmed = nil; return
    end
    if CaptureArmed == "point" and i.UserInputType == Enum.UserInputType.MouseButton2 then
        local p = UIS:GetMouseLocation()
        if not InUIAt(p) then BuilderX, BuilderY = p.X, p.Y; BuilderCaptureBtn.Text = string.format("POS: %d, %d", p.X, p.Y); CaptureArmed = nil end
        return
    end
    if i.UserInputType == Enum.UserInputType.Keyboard and pendingBind then
        if i.KeyCode == Enum.KeyCode.Escape then
            pendingBind = nil
            RefreshKeyBtns()
        elseif i.KeyCode ~= Enum.KeyCode.Unknown then
            Keybinds[pendingBind] = i.KeyCode
            pendingBind = nil
            SaveKeys()
            RefreshKeyBtns()
        end
        return
    end
    if i.UserInputType == Enum.UserInputType.Keyboard then
        if i.KeyCode == Keybinds.Rec then TRec(); return end
        if i.KeyCode == Keybinds.Loop then TLoop(); return end
        if i.KeyCode == Keybinds.Stop then Stop(); return end
        if i.KeyCode == Keybinds.Once then POnce(); return end
        if i.KeyCode == Keybinds.Pause then TPause(); return end
        if i.KeyCode == Keybinds.Toggle or i.KeyCode == Enum.KeyCode.RightControl then TUI(); return end
    end
    if i.UserInputType == Enum.UserInputType.MouseWheel and InUI() then
        if i.Position.Z>0 then pSpd=m_min(10,pSpd+0.5) else pSpd=m_max(0.5,pSpd-0.5) end
        SpdLabel.Text=string.format("%.1fx",pSpd); UpdStats(true); return
    end
    if CB[i.UserInputType] then CB[i.UserInputType](i) end
end)
SafeConn(UIS.InputChanged, function(i, gameProcessed)
    if UIS:GetFocusedTextBox() then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement then
        CaptureMouseMove(false, UIS:GetMouseLocation(), i.Delta)
        return
    end
    if i.UserInputType == Enum.UserInputType.Touch then
        CaptureTouch("TM", i, false)
        return
    end
    if i.UserInputType == Enum.UserInputType.MouseWheel then
        local p = UIS:GetMouseLocation()
        if not InUIAt(p) then Log(AddPoint({Type="MW", Delta=i.Position.Z}, p), p) end
    end
end)
SafeConn(UIS.InputEnded, function(i, gameProcessed)
    if i.UserInputType == Enum.UserInputType.Keyboard and (i.KeyCode == Keybinds.Rec or i.KeyCode == Keybinds.Loop or i.KeyCode == Keybinds.Stop or i.KeyCode == Keybinds.Once or i.KeyCode == Keybinds.Pause or i.KeyCode == Keybinds.Toggle or i.KeyCode == Enum.KeyCode.RightControl) then return end
    if UIS:GetFocusedTextBox() then return end
    if CE[i.UserInputType] then CE[i.UserInputType](i) end
end)
function Engine.Destroy() Stop(); for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end; Connections={}; if SG then SG:Destroy() end; shared.KV=nil end
shared.KV = Engine
print("[Kullan Vibe] TinyTask 2x Precision Engine Loaded.")
end, function(err) return tostring(err) end)
if KullanExecuteOk then
    print("Kullan Works")
else
    warn("Kullan Didnt Execute: "..tostring(KullanExecuteError))
end
