--[[
	MELOW LIBRARY  |  UI Library Roblox (Modern Dark + Purple)
	Satu file. Pakai:
		local Melow = loadstring(game:HttpGet("URL_RAW_FILE_INI"))()
		Melow:CreateKeySystem({ OnSuccess = function() local Win = Melow:CreateWindow({...}) end })
	Elemen: Toggle, Slider, Button, Dropdown, MultiDropdown, Input, Keybind, ColorPicker,
	        Filter, Stats, Label, Paragraph, Divider.  Tahan judul elemen 3 detik = Quick Bar.
	Hotkey: RightShift (bisa diganti dengan ToggleKey)
]]

local env = (getgenv and getgenv()) or _G
if type(env.__MelowLibCleanup) == "function" then pcall(env.__MelowLibCleanup) end

local function svc(n)
	local s = game:GetService(n)
	if cloneref then local ok, c = pcall(cloneref, s); if ok and c then return c end end
	return s
end
local Players = svc("Players")
local TweenService = svc("TweenService")
local UIS = svc("UserInputService")
local RunService = svc("RunService")
local Lighting = svc("Lighting")
local HttpService = svc("HttpService")
local LP = Players.LocalPlayer

local V2, UD, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local ICON_DEFAULT = "rbxassetid://71806996756637"
local DISCORD = "https://discord.gg/qEksRD44Sg"
local DISCORD_CODE = "qEksRD44Sg"
local TIKTOK = "melow.hub"

local T = {
	BG = C3(24, 24, 36), SIDE = C3(29, 29, 43), CARD = C3(37, 37, 54), ELEM = C3(50, 50, 72), HOVER = C3(66, 66, 94),
	STROKE = C3(70, 70, 98), TEXT = C3(246, 246, 255), SUB = C3(176, 176, 204), ACC = C3(139, 92, 246), ACC2 = C3(196, 130, 255),
	OFF = C3(58, 58, 80), GOOD = C3(86, 222, 142), BAD = C3(255, 92, 112), WARN = C3(255, 200, 90), WHITE = C3(255, 255, 255),
	AURA1 = C3(140, 212, 255), AURA2 = C3(196, 160, 255), AURA3 = C3(255, 166, 218),
}

local Melow = { Version = "1.0.1", Flags = {}, Windows = {}, User = nil }
local Conns = {}
local Root, Overlay, NotifyHolder, BlurFx
local blurCount = 0

-- ============================================================ UTIL
local function new(class, props, parent)
	local o = Instance.new(class)
	if props then for k, v in pairs(props) do o[k] = v end end
	if parent then o.Parent = parent end
	return o
end
local function tw(o, t, props, style, dir)
	local x = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	x:Play()
	return x
end
local function corner(o, r) return new("UICorner", { CornerRadius = (r == "full") and UDim.new(1, 0) or UDim.new(0, r) }, o) end
local function stroke(o, col, th, tr)
	return new("UIStroke", { Color = col or T.STROKE, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function pad(o, l, t, r, b) return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }, o) end
local function list(o, gap, dir, ha, va)
	return new("UIListLayout", {
		Padding = UDim.new(0, gap or 0), FillDirection = dir or Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = ha or Enum.HorizontalAlignment.Left, VerticalAlignment = va or Enum.VerticalAlignment.Top,
	}, o)
end
local function text(parent, p)
	local d = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.TEXT, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }
	for k, v in pairs(p) do d[k] = v end
	return new("TextLabel", d, parent)
end
local function bind(sig, fn)
	local c = sig:Connect(fn)
	Conns[#Conns + 1] = c
	return c
end
local function rndName(n) local s = {}; for i = 1, n do s[i] = string.char(math.random(97, 122)) end; return table.concat(s) end
local function asset(v)
	if v == nil or v == "" then return ICON_DEFAULT end
	if type(v) == "number" or tostring(v):match("^%d+$") then return "rbxassetid://" .. tostring(v) end
	return tostring(v)
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function hover(btn, target, a, b)
	btn.MouseEnter:Connect(function() tw(target, 0.15, { BackgroundColor3 = b }) end)
	btn.MouseLeave:Connect(function() tw(target, 0.2, { BackgroundColor3 = a }) end)
end
local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or V2(1280, 720)
end
local function guiParent()
	local ok, p = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
	if ok and p then return p end
	return LP:WaitForChild("PlayerGui")
end
local function fmt(v, inc)
	if inc >= 1 then return tostring(math.floor(v + 0.5)) end
	local d = math.max(0, -math.floor(math.log(inc, 10) + 1e-9))
	return string.format("%." .. d .. "f", v)
end
local function copy(s)
	if setclipboard then pcall(setclipboard, s) elseif toclipboard then pcall(toclipboard, s) end
end
local function httpReq(t)
	local f = (syn and syn.request) or (http and http.request) or http_request or request
	if f then return f(t) end
end

local function makeDrag(handle, target, onTap)
	local dragging, moved, sm, sp = false, false, nil, nil
	handle.InputBegan:Connect(function(i)
		if isPress(i) then dragging, moved, sm, sp = true, false, i.Position, target.Position end
	end)
	bind(UIS.InputChanged, function(i)
		if dragging and isMove(i) then
			local d = i.Position - sm
			if d.Magnitude > 5 then moved = true end
			if moved then target.Position = UD(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y) end
		end
	end)
	bind(UIS.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			if not moved and onTap then onTap() end
		end
	end)
end

-- ============================================================ ROOT / BLUR / POPUP / NOTIFY
local function getRoot()
	if Root and Root.Parent then return Root end
	Root = new("ScreenGui", { Name = rndName(12), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(Root) end end)
	Root.Parent = guiParent()
	Overlay = new("Frame", { Name = "o", Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 50 }, Root)
	NotifyHolder = new("Frame", { Name = "n", AnchorPoint = V2(1, 1), Position = UD(1, -14, 1, -14), Size = UD(0, 250, 1, -28), BackgroundTransparency = 1, ZIndex = 60 }, Root)
	list(NotifyHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	return Root
end
local function setBlur(on)
	getRoot()
	if not BlurFx or not BlurFx.Parent then BlurFx = new("BlurEffect", { Name = rndName(10), Size = 0 }, Lighting) end
	blurCount = math.max(0, blurCount + (on and 1 or -1))
	tw(BlurFx, 0.45, { Size = blurCount > 0 and 18 or 0 })
end

local Popup
local function closePopup()
	if not Popup then return end
	local p = Popup
	Popup = nil
	if p.onClose then pcall(p.onClose) end
	pcall(function() p.blocker:Destroy() end)
	pcall(function() p.menu:Destroy() end)
end
local function showPopup(menu, onClose)
	closePopup()
	getRoot()
	local blocker = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Overlay)
	menu.Parent = Overlay
	Popup = { blocker = blocker, menu = menu, onClose = onClose }
	blocker.MouseButton1Down:Connect(closePopup)
	return Popup
end
local function placeMenu(menu, anchor, w, h)
	local vp = viewport()
	local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
	local x = math.clamp(ap.X + as.X - w, 6, math.max(6, vp.X - w - 6))
	local y = ap.Y + as.Y + 4
	if y + h > vp.Y - 6 then y = math.max(6, ap.Y - h - 4) end
	menu.Position = UD(0, x, 0, y)
end

local NList = {}
local function notify(o)
	getRoot()
	o = o or {}
	local sig = tostring(o.Title) .. "|" .. tostring(o.Description)
	for i = #NList, 1, -1 do
		local n = NList[i]
		if n.sig == sig or #NList >= 4 then pcall(function() n.wrap:Destroy() end); table.remove(NList, i) end
	end
	local dur = o.Duration or 4
	local col = o.Type == "Error" and T.BAD or (o.Type == "Warn" and T.WARN or (o.Type == "Success" and T.GOOD or T.ACC))
	local wrap = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, NotifyHolder)
	local card = new("CanvasGroup", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UD(0, 270, 0, 0), BackgroundColor3 = T.CARD, BorderSizePixel = 0, GroupTransparency = 1 }, wrap)
	corner(card, 10)
	stroke(card, T.STROKE, 1)
	new("Frame", { Size = UD(0, 3, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0 }, card)
	local body = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, card)
	pad(body, 14, 9, 12, 12)
	list(body, 3)
	text(body, { Size = UD(1, 0, 0, 16), Text = tostring(o.Title or "Melow"), Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = 1, TextTruncate = Enum.TextTruncate.AtEnd })
	if o.Description and o.Description ~= "" then
		text(body, { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(o.Description), TextColor3 = T.SUB, TextSize = 11, TextWrapped = true, LayoutOrder = 2 })
	end
	local bar = new("Frame", { AnchorPoint = V2(0, 1), Position = UD(0, 0, 1, 0), Size = UD(1, 0, 0, 2), BackgroundColor3 = col, BorderSizePixel = 0, BackgroundTransparency = 0.2 }, card)
	NList[#NList + 1] = { sig = sig, wrap = wrap }
	tw(card, 0.4, { Position = UD(0, 0, 0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Back)
	tw(bar, dur, { Size = UD(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
	task.delay(dur, function()
		if not card.Parent then return end
		tw(card, 0.3, { Position = UD(0, 270, 0, 0), GroupTransparency = 1 })
		task.wait(0.32)
		pcall(function() wrap:Destroy() end)
		for i, n in ipairs(NList) do if n.wrap == wrap then table.remove(NList, i) break end end
	end)
end
Melow.Notify = function(_, o) notify(o) end

-- ============================================================ ELEMENTS
local Elem = {}
Elem.__index = Elem
function Elem:_changed(silent)
	if self.Value ~= nil then self.win.Flags[self.Flag] = self.Value end
	for _, f in ipairs(self._sync) do pcall(f, self.Value) end
	if not silent then pcall(self.Callback, self.Value) end
end
function Elem:Get() return self.Value end
function Elem:SetVisible(v) self._hideU = not v; self.Row.Visible = not (self._hideU or self._hideG or self._hideS) end
function Elem:Destroy() pcall(function() self.win:_qbRemove(self) end); pcall(function() self.Row:Destroy() end) end
local function addSync(el, fn)
	el._sync[#el._sync + 1] = fn
	return function()
		for i, f in ipairs(el._sync) do if f == fn then table.remove(el._sync, i) break end end
	end
end
local function applyVis(el) el.Row.Visible = not (el._hideU or el._hideG or el._hideS) end

local function attachHold(el, hit)
	local tok = 0
	hit.InputBegan:Connect(function(i)
		if not isPress(i) then return end
		if not el.QBBuild then return end
		tok = tok + 1
		local my = tok
		el.holdBar.Size = UD(0, 0, 0, 2)
		el.holdBar.Visible = true
		tw(el.holdBar, 3, { Size = UD(1, 0, 0, 2) }, Enum.EasingStyle.Linear)
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End and my == tok then
				tok = tok + 1
				el.holdBar.Visible = false
			end
		end)
		task.delay(3, function()
			if my == tok then
				tok = tok + 1
				el.holdBar.Visible = false
				el._held = true
				el.win:_quickMenu(el)
			end
		end)
	end)
end
local function guardHeld(el, fn)
	return function(...)
		if el._held then el._held = false; return end
		return fn(...)
	end
end

local function makeSwitch(parent, pos)
	local sw = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = pos or UD(1, 0, 0.5, 0), Size = UD(0, 34, 0, 18), Text = "", AutoButtonColor = false, BackgroundColor3 = T.OFF, BorderSizePixel = 0 }, parent)
	corner(sw, "full")
	local knob = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, 2, 0.5, 0), Size = UD(0, 14, 0, 14), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, sw)
	corner(knob, "full")
	local function paint(on, instant)
		local p1 = { Position = on and UD(0, 18, 0.5, 0) or UD(0, 2, 0.5, 0) }
		local p2 = { BackgroundColor3 = on and T.ACC or T.OFF }
		if instant then knob.Position = p1.Position; sw.BackgroundColor3 = p2.BackgroundColor3
		else tw(knob, 0.2, p1, Enum.EasingStyle.Back); tw(sw, 0.2, p2) end
	end
	return sw, paint
end

local function sliderCore(parent, el, pos, size)
	local bar = new("Frame", { Position = pos, Size = size, BackgroundColor3 = T.OFF, BorderSizePixel = 0 }, parent)
	corner(bar, 3)
	local fill = new("Frame", { Size = UD(0, 0, 1, 0), BackgroundColor3 = T.ACC, BorderSizePixel = 0 }, bar)
	corner(fill, 3)
	new("UIGradient", { Color = ColorSequence.new(T.ACC, T.ACC2) }, fill)
	local knob = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0, 0, 0.5, 0), Size = UD(0, 11, 0, 11), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, bar)
	corner(knob, "full")
	local hit = new("TextButton", { Position = UD(0, 0, 0.5, -10), Size = UD(1, 0, 0, 20), BackgroundTransparency = 1, Text = "" }, bar)
	local dragging = false
	local function upd(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
		el:Set(el.Min + (el.Max - el.Min) * a)
	end
	hit.InputBegan:Connect(function(i) if isPress(i) then dragging = true; upd(i.Position.X) end end)
	local c1 = UIS.InputChanged:Connect(function(i) if dragging and isMove(i) then upd(i.Position.X) end end)
	local c2 = UIS.InputEnded:Connect(function(i) if isPress(i) then dragging = false end end)
	local function paint(v)
		local a = (el.Max > el.Min) and (v - el.Min) / (el.Max - el.Min) or 0
		fill.Size = UD(a, 0, 1, 0)
		knob.Position = UD(a, 0, 0.5, 0)
	end
	paint(el.Value or el.Min)
	local rm = addSync(el, paint)
	return function() rm(); c1:Disconnect(); c2:Disconnect() end, bar
end

local Group = {}
Group.__index = Group
function Group:_el(kind, o, h, noLabel)
	o = o or {}
	local win = self.win
	local el = setmetatable({ Type = kind, Title = tostring(o.Title or o.Name or kind), Flag = o.Flag, Callback = o.Callback or function() end, _sync = {}, win = win, group = self }, Elem)
	local row = new("Frame", { Size = UD(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = self._n }, self.body)
	self._n = self._n + 1
	el.Row = row
	el.holdBar = new("Frame", { AnchorPoint = V2(0, 1), Position = UD(0, 0, 1, 0), Size = UD(0, 0, 0, 2), BackgroundColor3 = T.ACC2, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, row)
	corner(el.holdBar, 1)
	if not noLabel then
		el.Label = text(row, { Text = el.Title, Size = UD(0.5, -4, 0, (h > 34) and 20 or h), TextTruncate = Enum.TextTruncate.AtEnd })
	end
	win:_register(el, self)
	self.items[#self.items + 1] = el
	return el
end

function Group:CreateToggle(o)
	local el = self:_el("Toggle", o, 30)
	local hit = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, el.Row)
	local sw, paint = makeSwitch(el.Row)
	sw.ZIndex = 3
	sw.Active = false
	function el:Set(v, silent) self.Value = v and true or false; paint(self.Value); self:_changed(silent) end
	hit.Activated:Connect(guardHeld(el, function() el:Set(not el.Value) end))
	attachHold(el, hit)
	el.QBBuild = function(parent)
		local r = new("Frame", { Size = UD(1, 0, 0, 26), BackgroundTransparency = 1 }, parent)
		text(r, { Size = UD(1, -44, 1, 0), Text = el.Title, TextTruncate = Enum.TextTruncate.AtEnd })
		local s2, p2 = makeSwitch(r)
		p2(el.Value, true)
		local rm = addSync(el, function(v) p2(v) end)
		s2.Activated:Connect(function() el:Set(not el.Value) end)
		return r, rm
	end
	el.Value = o and o.Default and true or false
	paint(el.Value, true)
	el:_changed(true)
	return el
end

function Group:CreateSlider(o)
	o = o or {}
	local el = self:_el("Slider", o, 40)
	el.Min, el.Max, el.Inc = o.Min or 0, o.Max or 100, o.Increment or o.Step or 1
	local suffix = o.Suffix or ""
	local function show(v)
		if o.Off and v <= el.Min then return "Off" end
		return fmt(v, el.Inc) .. suffix
	end
	local valLbl = text(el.Row, { AnchorPoint = V2(1, 0), Position = UD(1, 0, 0, 0), Size = UD(0.45, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.SUB, Text = "" })
	local hold = new("TextButton", { Size = UD(0.5, 0, 0, 20), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, el.Row)
	attachHold(el, hold)
	function el:Set(v, silent)
		v = tonumber(v) or self.Min
		v = math.clamp(math.floor((v - self.Min) / self.Inc + 0.5) * self.Inc + self.Min, self.Min, self.Max)
		if self.Inc < 1 then v = tonumber(fmt(v, self.Inc)) end
		self.Value = v
		valLbl.Text = show(v)
		self:_changed(silent)
	end
	el.Value = math.clamp(o.Default or el.Min, el.Min, el.Max)
	sliderCore(el.Row, el, UD(0, 0, 0, 28), UD(1, 0, 0, 5))
	el.QBBuild = function(parent)
		local r = new("Frame", { Size = UD(1, 0, 0, 38), BackgroundTransparency = 1 }, parent)
		text(r, { Size = UD(0.6, 0, 0, 18), Text = el.Title, TextTruncate = Enum.TextTruncate.AtEnd })
		local v2 = text(r, { AnchorPoint = V2(1, 0), Position = UD(1, 0, 0, 0), Size = UD(0.4, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.SUB, Text = show(el.Value) })
		local rm1 = addSync(el, function(v) v2.Text = show(v) end)
		local rm2 = sliderCore(r, el, UD(0, 0, 0, 27), UD(1, 0, 0, 5))
		return r, function() rm1(); rm2() end
	end
	el:Set(el.Value, true)
	el:_changed(true)
	return el
end

function Group:CreateButton(o)
	o = o or {}
	local el = self:_el("Button", o, 30, true)
	local b = new("TextButton", { Size = UD(1, 0, 0, 28), Position = UD(0, 0, 0, 1), BackgroundColor3 = T.ELEM, Text = el.Title, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.TEXT, AutoButtonColor = false, BorderSizePixel = 0 }, el.Row)
	corner(b, 7)
	stroke(b, T.STROKE, 1)
	hover(b, b, T.ELEM, T.HOVER)
	local sc = new("UIScale", {}, b)
	b.Activated:Connect(guardHeld(el, function()
		tw(sc, 0.07, { Scale = 0.96 })
		task.delay(0.08, function() tw(sc, 0.2, { Scale = 1 }, Enum.EasingStyle.Back) end)
		pcall(el.Callback)
	end))
	attachHold(el, b)
	function el:SetText(t) b.Text = tostring(t) end
	el.QBBuild = function(parent)
		local r = new("TextButton", { Size = UD(1, 0, 0, 26), BackgroundColor3 = T.ELEM, Text = el.Title, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.TEXT, AutoButtonColor = false, BorderSizePixel = 0 }, parent)
		corner(r, 6)
		hover(r, r, T.ELEM, T.HOVER)
		r.Activated:Connect(function() pcall(el.Callback) end)
		return r, function() end
	end
	return el
end

function Group:_dropdown(o, multi)
	o = o or {}
	multi = multi or o.Multi or o.Multiple
	local el = self:_el(multi and "MultiDropdown" or "Dropdown", o, 30)
	el.Options = o.Options or o.Values or {}
	local btn = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0.5, 0, 0, 24), BackgroundColor3 = T.ELEM, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, el.Row)
	corner(btn, 7)
	stroke(btn, T.STROKE, 1)
	hover(btn, btn, T.ELEM, T.HOVER)
	local lbl = text(btn, { Size = UD(1, -22, 1, 0), Position = UD(0, 8, 0, 0), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd })
	local arr = text(btn, { AnchorPoint = V2(1, 0.5), Position = UD(1, -6, 0.5, 0), Size = UD(0, 10, 0, 10), Text = "▾", TextColor3 = T.SUB, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center })
	local function display()
		if multi then
			local n = #el.Value
			lbl.Text = n == 0 and "No selection" or (n == 1 and tostring(el.Value[1]) or (n .. " dipilih"))
		else
			lbl.Text = el.Value ~= nil and tostring(el.Value) or "None"
		end
		lbl.TextColor3 = ((multi and #el.Value == 0) or el.Value == nil) and T.SUB or T.TEXT
	end
	local function has(name) if multi then for _, v in ipairs(el.Value) do if v == name then return true end end return false end return el.Value == name end
	function el:Set(v, silent)
		if multi then
			local set, out = {}, {}
			if type(v) == "table" then for _, x in ipairs(v) do set[x] = true end elseif v ~= nil then set[v] = true end
			for _, name in ipairs(self.Options) do if set[name] then out[#out + 1] = name end end
			self.Value = out
		else
			self.Value = v
		end
		display()
		self:_changed(silent)
	end
	function el:SetOptions(list2, keep)
		self.Options = list2 or {}
		if not keep then self:Set(multi and {} or nil, true) end
	end
	local function open()
		local opts = el.Options
		local n = #opts
		local w = math.max(btn.AbsoluteSize.X, 140)
		local h = math.min(math.max(n, 1), 6) * 24 + 8
		local menu = new("Frame", { Size = UD(0, w, 0, 0), BackgroundColor3 = T.CARD, ClipsDescendants = true, BorderSizePixel = 0 })
		corner(menu, 8)
		stroke(menu, T.STROKE, 1)
		placeMenu(menu, btn, w, h)
		local sc = new("ScrollingFrame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.ACC, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, menu)
		pad(sc, 4, 4, 4, 4)
		list(sc, 0)
		local marks = {}
		local function refresh()
			for name, m in pairs(marks) do
				local on = has(name)
				m.chk.Visible = on
				m.btn.TextColor3 = on and T.ACC2 or T.TEXT
			end
		end
		if n == 0 then text(sc, { Size = UD(1, 0, 0, 24), Text = "Kosong", TextColor3 = T.SUB, TextXAlignment = Enum.TextXAlignment.Center }) end
		for i, name in ipairs(opts) do
			local it = new("TextButton", { Size = UD(1, 0, 0, 24), BackgroundColor3 = T.HOVER, BackgroundTransparency = 1, Text = "  " .. tostring(name), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.TEXT, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = i, BorderSizePixel = 0 }, sc)
			corner(it, 5)
			local chk = text(it, { AnchorPoint = V2(1, 0.5), Position = UD(1, -6, 0.5, 0), Size = UD(0, 12, 0, 12), Text = "✓", TextColor3 = T.ACC2, TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, Visible = false })
			marks[name] = { btn = it, chk = chk }
			it.MouseEnter:Connect(function() tw(it, 0.1, { BackgroundTransparency = 0.5 }) end)
			it.MouseLeave:Connect(function() tw(it, 0.15, { BackgroundTransparency = 1 }) end)
			it.Activated:Connect(function()
				if multi then
					local cur = {}
					local found = false
					for _, v in ipairs(el.Value) do if v == name then found = true else cur[#cur + 1] = v end end
					if not found then cur[#cur + 1] = name end
					el:Set(cur)
					refresh()
				else
					el:Set(name)
					closePopup()
				end
			end)
		end
		refresh()
		showPopup(menu)
		tw(menu, 0.22, { Size = UD(0, w, 0, h) }, Enum.EasingStyle.Quint)
		tw(arr, 0.2, { Rotation = 180 })
		Popup.onClose = function() tw(arr, 0.2, { Rotation = 0 }) end
	end
	btn.Activated:Connect(open)
	attachHold(el, new("TextButton", { Size = UD(0.5, -4, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, el.Row))
	if not multi then
		el.QBBuild = function(parent)
			local r = new("Frame", { Size = UD(1, 0, 0, 28), BackgroundTransparency = 1 }, parent)
			text(r, { Size = UD(0.5, -4, 1, 0), Text = el.Title, TextTruncate = Enum.TextTruncate.AtEnd })
			local b2 = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0.5, 0, 0, 22), BackgroundColor3 = T.ELEM, Text = tostring(el.Value or "None"), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = T.TEXT, AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0 }, r)
			corner(b2, 6)
			local rm = addSync(el, function(v) b2.Text = tostring(v or "None") end)
			b2.Activated:Connect(function()
				local idx = 0
				for i, name in ipairs(el.Options) do if name == el.Value then idx = i end end
				if #el.Options > 0 then el:Set(el.Options[(idx % #el.Options) + 1]) end
			end)
			return r, rm
		end
	end
	if multi then
		el.Value = {}
		el:Set(o.Default or {}, true)
	else
		el.Value = o.Default
		if o.Default ~= nil then el:Set(o.Default, true) else display() end
	end
	el:_changed(true)
	return el
end
function Group:CreateDropdown(o) return self:_dropdown(o, false) end
function Group:CreateMultiDropdown(o) return self:_dropdown(o, true) end

function Group:CreateInput(o)
	o = o or {}
	local el = self:_el("Input", o, 30)
	local boxF = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0.5, 0, 0, 24), BackgroundColor3 = T.ELEM, BorderSizePixel = 0 }, el.Row)
	corner(boxF, 7)
	local st = stroke(boxF, T.STROKE, 1)
	local box = new("TextBox", { Size = UD(1, -14, 1, 0), Position = UD(0, 7, 0, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = o.Placeholder or "Ketik...", PlaceholderColor3 = T.SUB, TextColor3 = T.TEXT, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, boxF)
	box.Focused:Connect(function() tw(st, 0.15, { Color = T.ACC }) end)
	function el:Set(v, silent)
		v = tostring(v or "")
		if o.Numeric then v = v:gsub("[^%d%.%-]", "") end
		self.Value = v
		box.Text = v
		self:_changed(silent)
	end
	box.FocusLost:Connect(function() tw(st, 0.2, { Color = T.STROKE }); el:Set(box.Text) end)
	attachHold(el, new("TextButton", { Size = UD(0.5, -4, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, el.Row))
	el.Value = tostring(o.Default or "")
	box.Text = el.Value
	el:_changed(true)
	return el
end

function Group:CreateKeybind(o)
	o = o or {}
	local el = self:_el("Keybind", o, 30)
	local b = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, 70, 0, 24), BackgroundColor3 = T.ELEM, Text = "", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.TEXT, AutoButtonColor = false, BorderSizePixel = 0 }, el.Row)
	corner(b, 7)
	stroke(b, T.STROKE, 1)
	hover(b, b, T.ELEM, T.HOVER)
	el.Listening = false
	function el:Set(k, silent)
		if type(k) == "string" then k = Enum.KeyCode[k] end
		self.Value = k
		b.Text = k and k.Name or "None"
		self:_changed(true)
		if not silent and self.OnChanged then pcall(self.OnChanged, k) end
	end
	b.Activated:Connect(function() el.Listening = true; b.Text = "..." end)
	attachHold(el, new("TextButton", { Size = UD(0.5, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, el.Row))
	el.Value = o.Default
	b.Text = o.Default and o.Default.Name or "None"
	self.win.keybinds[#self.win.keybinds + 1] = el
	return el
end

function Group:CreateColorPicker(o)
	o = o or {}
	local el = self:_el("ColorPicker", o, 30)
	local sw = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, 38, 0, 20), BackgroundColor3 = o.Default or T.WHITE, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, el.Row)
	corner(sw, 6)
	stroke(sw, T.WHITE, 1, 0.7)
	function el:Set(c, silent)
		if type(c) == "table" then c = C3(c[1] or 255, c[2] or 255, c[3] or 255) end
		self.Value = c
		sw.BackgroundColor3 = c
		self:_changed(silent)
	end
	sw.Activated:Connect(function()
		local w, h = 178, 148
		local menu = new("Frame", { Size = UD(0, w, 0, h), BackgroundColor3 = T.CARD, BorderSizePixel = 0 })
		corner(menu, 8)
		stroke(menu, T.STROKE, 1)
		placeMenu(menu, sw, w, h)
		local hh, ss, vv = el.Value:ToHSV()
		local sv = new("Frame", { Position = UD(0, 9, 0, 9), Size = UD(0, 160, 0, 90), BackgroundColor3 = Color3.fromHSV(hh, 1, 1), BorderSizePixel = 0, ClipsDescendants = true }, menu)
		corner(sv, 6)
		local wf = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, sv)
		new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, wf)
		local bf = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = C3(0, 0, 0), BorderSizePixel = 0 }, sv)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, bf)
		local cur = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UD(0, 10, 0, 10), BackgroundTransparency = 1, BorderSizePixel = 0 }, sv)
		corner(cur, "full")
		stroke(cur, T.WHITE, 2)
		local hue = new("Frame", { Position = UD(0, 9, 0, 107), Size = UD(0, 160, 0, 10), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, menu)
		corner(hue, 5)
		local keys = {}
		for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
		new("UIGradient", { Color = ColorSequence.new(keys) }, hue)
		local hk = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UD(0, 6, 0, 14), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, hue)
		corner(hk, 3)
		local hex = text(menu, { Position = UD(0, 9, 0, 124), Size = UD(1, -18, 0, 16), TextSize = 10, TextColor3 = T.SUB, Text = "" })
		local function paintAll()
			local c = Color3.fromHSV(hh, ss, vv)
			sv.BackgroundColor3 = Color3.fromHSV(hh, 1, 1)
			cur.Position = UD(ss, 0, 1 - vv, 0)
			hk.Position = UD(hh, 0, 0.5, 0)
			hex.Text = string.format("#%02X%02X%02X   RGB %d, %d, %d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5), math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
			el:Set(c)
		end
		local mode
		local function upd(pos)
			if mode == "sv" then
				ss = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
				vv = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
				paintAll()
			elseif mode == "h" then
				hh = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
				paintAll()
			end
		end
		local b1 = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, sv)
		local b2 = new("TextButton", { Size = UD(1, 0, 1, 8), Position = UD(0, 0, 0, -4), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, hue)
		b1.InputBegan:Connect(function(i) if isPress(i) then mode = "sv"; upd(i.Position) end end)
		b2.InputBegan:Connect(function(i) if isPress(i) then mode = "h"; upd(i.Position) end end)
		local c1 = UIS.InputChanged:Connect(function(i) if mode and isMove(i) then upd(i.Position) end end)
		local c2 = UIS.InputEnded:Connect(function(i) if isPress(i) then mode = nil end end)
		showPopup(menu, function() c1:Disconnect(); c2:Disconnect() end)
		cur.Position = UD(ss, 0, 1 - vv, 0)
		hk.Position = UD(hh, 0, 0.5, 0)
		hex.Text = "Geser untuk memilih warna"
	end)
	attachHold(el, new("TextButton", { Size = UD(0.5, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, el.Row))
	el.Value = o.Default or T.WHITE
	sw.BackgroundColor3 = el.Value
	el:_changed(true)
	return el
end

function Group:CreateLabel(t)
	local txt = type(t) == "table" and (t.Title or t.Text) or t
	local el = self:_el("Label", { Title = txt }, 20, true)
	local l = text(el.Row, { Size = UD(1, 0, 1, 0), Text = tostring(txt), TextColor3 = T.SUB, TextWrapped = true })
	function el:Set(v) l.Text = tostring(v) end
	return el
end
function Group:CreateParagraph(o)
	o = o or {}
	local el = self:_el("Paragraph", o, 0, true)
	el.Row.AutomaticSize = Enum.AutomaticSize.Y
	local box = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.ELEM, BorderSizePixel = 0 }, el.Row)
	corner(box, 7)
	pad(box, 9, 7, 9, 8)
	list(box, 3)
	local a = text(box, { Size = UD(1, 0, 0, 14), Text = tostring(o.Title or ""), Font = Enum.Font.GothamBold, TextSize = 12, LayoutOrder = 1 })
	local b = text(box, { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(o.Description or o.Content or ""), TextColor3 = T.SUB, TextSize = 11, TextWrapped = true, LayoutOrder = 2 })
	function el:Set(t1, d) if t1 then a.Text = tostring(t1) end if d then b.Text = tostring(d) end end
	return el
end
function Group:CreateDivider()
	local el = self:_el("Divider", { Title = "-" }, 8, true)
	new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, 0, 0.5, 0), Size = UD(1, 0, 0, 1), BackgroundColor3 = T.STROKE, BorderSizePixel = 0 }, el.Row)
	return el
end
function Group:CreateStats(o)
	o = o or {}
	local items = o.Items or {}
	local rows = math.ceil(#items / 2)
	local el = self:_el("Stats", { Title = o.Title or "Stats" }, rows * 38 + math.max(0, rows - 1) * 4, true)
	local grid = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1 }, el.Row)
	new("UIGridLayout", { CellSize = UD(0.5, -2, 0, 38), CellPadding = UD(0, 4, 0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local vals = {}
	for i, it in ipairs(items) do
		local cell = new("Frame", { BackgroundColor3 = T.ELEM, BorderSizePixel = 0, LayoutOrder = i }, grid)
		corner(cell, 7)
		local v = text(cell, { Position = UD(0, 8, 0, 4), Size = UD(1, -12, 0, 16), Text = tostring(it[2] or it.Value or "0"), Font = Enum.Font.GothamBold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd })
		text(cell, { Position = UD(0, 8, 0, 21), Size = UD(1, -12, 0, 12), Text = tostring(it[1] or it.Title or ""), TextColor3 = T.SUB, TextSize = 10 })
		vals[tostring(it[1] or it.Title)] = v
	end
	function el:Set(name, value) if vals[name] then vals[name].Text = tostring(value) end end
	return el
end
function Group:CreateFilter(o)
	o = o or {}
	local el = self:_el("Filter", { Title = "Filter" }, 30, true)
	local f = new("Frame", { Size = UD(1, 0, 0, 26), Position = UD(0, 0, 0, 2), BackgroundColor3 = T.ELEM, BorderSizePixel = 0 }, el.Row)
	corner(f, 7)
	local st = stroke(f, T.STROKE, 1)
	text(f, { Position = UD(0, 8, 0, 0), Size = UD(0, 14, 1, 0), Text = "⌕", TextColor3 = T.SUB, TextSize = 14 })
	local box = new("TextBox", { Position = UD(0, 24, 0, 0), Size = UD(1, -30, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = o.Placeholder or "Filter...", PlaceholderColor3 = T.SUB, TextColor3 = T.TEXT, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, f)
	box.Focused:Connect(function() tw(st, 0.15, { Color = T.ACC }) end)
	box.FocusLost:Connect(function() tw(st, 0.2, { Color = T.STROKE }) end)
	local grp = self
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local q = box.Text:lower()
		for _, it in ipairs(grp.items) do
			if it ~= el then
				it._hideG = (q ~= "") and not it.Title:lower():find(q, 1, true) and it.Type ~= "Divider"
				applyVis(it)
			end
		end
	end)
	return el
end

-- ============================================================ SUB / TAB / GROUP
local Sub, Tab, Window = {}, {}, {}
Sub.__index, Tab.__index, Window.__index = Sub, Tab, Window

function Sub:CreateGroup(o)
	o = o or {}
	local col = (tostring(o.Side or "Left"):lower() == "right") and self.right or self.left
	self.n = (self.n or 0) + 1
	local card = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.CARD, BorderSizePixel = 0, LayoutOrder = self.n }, col)
	corner(card, 10)
	stroke(card, T.STROKE, 1)
	list(card, 0)
	local head = new("TextButton", { Size = UD(1, 0, 0, 30), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = 1 }, card)
	local dot = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, 10, 0.5, 0), Size = UD(0, 3, 0, 12), BackgroundColor3 = T.ACC, BorderSizePixel = 0 }, head)
	corner(dot, 2)
	text(head, { Position = UD(0, 20, 0, 0), Size = UD(1, -44, 1, 0), Text = string.upper(tostring(o.Title or "Group")), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.SUB })
	local chev = text(head, { AnchorPoint = V2(1, 0.5), Position = UD(1, -10, 0.5, 0), Size = UD(0, 12, 0, 12), Text = "▾", TextColor3 = T.SUB, TextXAlignment = Enum.TextXAlignment.Center })
	local body = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, card)
	pad(body, 10, 0, 10, 10)
	list(body, 6)
	local g = setmetatable({ win = self.win, tab = self.tab, sub = self, card = card, body = body, items = {}, _n = 0 }, Group)
	local open = true
	head.Activated:Connect(function()
		open = not open
		body.Visible = open
		tw(chev, 0.2, { Rotation = open and 0 or -90 })
	end)
	self.groups[#self.groups + 1] = g
	return g
end

function Tab:_layout()
	local named = false
	for _, s in ipairs(self.subs) do if s.name then named = true end end
	self.subBar.Visible = named
	self.body.Position = UD(0, 0, 0, named and 66 or 40)
	self.body.Size = UD(1, 0, 1, named and -66 or -40)
end
function Tab:_selectSub(sub)
	self.curSub = sub
	for _, s in ipairs(self.subs) do
		s.page.Visible = (s == sub)
		if s.pill then
			tw(s.pill, 0.2, { BackgroundColor3 = (s == sub) and T.ACC or T.ELEM, TextColor3 = (s == sub) and T.WHITE or T.SUB })
		end
	end
end
function Tab:_newSub(name)
	local sub = setmetatable({ tab = self, win = self.win, name = name, groups = {}, n = 0 }, Sub)
	local page = new("ScrollingFrame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.ACC, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, self.body)
	pad(page, 14, 2, 14, 12)
	list(page, 8)
	sub.page = page
	if name then
		local sec = new("Frame", { Size = UD(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 1 }, page)
		text(sec, { Size = UD(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Text = string.upper(name), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.SUB })
		new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(1, -90, 0, 1), BackgroundColor3 = T.STROKE, BorderSizePixel = 0 }, sec).Name = "line"
		local pill = new("TextButton", { Size = UD(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.ELEM, Text = name, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.SUB, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = #self.subs + 1 }, self.subBar)
		corner(pill, 11)
		pad(pill, 12, 0, 12, 0)
		pill.Activated:Connect(function() self:_selectSub(sub) end)
		sub.pill = pill
	end
	local cols = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, page)
	sub.left = new("Frame", { Size = UD(0.5, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, cols)
	sub.right = new("Frame", { Position = UD(0.5, 4, 0, 0), Size = UD(0.5, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, cols)
	list(sub.left, 8)
	list(sub.right, 8)
	self.subs[#self.subs + 1] = sub
	self:_layout()
	if #self.subs == 1 then self:_selectSub(sub) end
	return sub
end
function Tab:CreateSubTab(name)
	return self:_newSub(tostring(name))
end
function Tab:CreateGroup(o)
	local sub = self.subs[1] or self:_newSub(nil)
	return sub:CreateGroup(o)
end

-- ============================================================ WINDOW
function Window:_register(el, group)
	local base = el.Flag
	if not base then base = (group.tab and group.tab.name or "Tab") .. "." .. el.Title end
	local flag, i = base, 1
	while self.Elements[flag] do i = i + 1; flag = base .. "#" .. i end
	el.Flag = flag
	self.Elements[flag] = el
end

function Window:Notify(o) notify(o) end
function Window:SetStatus(t, col)
	self.statusLbl.Text = tostring(t)
	tw(self.statusDot, 0.2, { BackgroundColor3 = col or T.GOOD })
end
function Window:GetFlag(f) return self.Flags[f] end
function Window:CreateSeparator(o)
	local t = type(o) == "table" and (o.Text or o.Title) or o
	self._ord = self._ord + 1
	local f = new("Frame", { Size = UD(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = self._ord }, self.tabList)
	text(f, { Position = UD(0, 8, 0, 4), Size = UD(1, -8, 0, 14), Text = string.upper(tostring(t or "")), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = T.SUB })
	return f
end

function Window:_select(tab)
	if self.curTab == tab then return end
	self.curTab = tab
	for _, t in ipairs(self.tabs) do
		local on = (t == tab)
		tw(t.btn, 0.2, { BackgroundTransparency = on and 0 or 1 })
		tw(t.lbl, 0.2, { TextColor3 = on and T.WHITE or T.SUB })
		if t.ico then tw(t.ico, 0.2, { ImageColor3 = on and T.WHITE or T.SUB }) end
		if on then
			t.page.Visible = true
			t.page.Position = UD(0, 0, 0, 8)
			tw(t.page, 0.3, { Position = UD(0, 0, 0, 0) })
		else
			t.page.Visible = false
		end
	end
	self.pageTitle.Text = tab.name
	self:_search(self.searchBox.Text)
end
function Window:_search(q)
	q = tostring(q or ""):lower()
	local tab = self.curTab
	if not tab then return end
	for _, s in ipairs(tab.subs) do
		for _, g in ipairs(s.groups) do
			for _, it in ipairs(g.items) do
				it._hideS = (q ~= "") and not it.Title:lower():find(q, 1, true) and it.Type ~= "Divider"
				applyVis(it)
			end
		end
	end
end

function Window:CreateTab(o)
	if type(o) == "string" then o = { Title = o } end
	o = o or {}
	local title = tostring(o.Title or o.Name or "Tab")
	local tab = setmetatable({ win = self, name = title, subs = {} }, Tab)
	self._ord = self._ord + 1
	local b = new("TextButton", { Size = UD(1, 0, 0, 28), BackgroundColor3 = T.ACC, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = self._ord, BorderSizePixel = 0 }, self.tabList)
	corner(b, 8)
	local x = 10
	if o.Icon then
		tab.ico = new("ImageLabel", { Position = UD(0, 9, 0.5, -7), Size = UD(0, 14, 0, 14), BackgroundTransparency = 1, Image = asset(o.Icon), ImageColor3 = T.SUB }, b)
		x = 30
	else
		new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, 11, 0.5, 0), Size = UD(0, 5, 0, 5), BackgroundColor3 = T.SUB, BorderSizePixel = 0 }, b).Name = "dot"
		x = 24
	end
	tab.lbl = text(b, { Position = UD(0, x, 0, 0), Size = UD(1, -x - 4, 1, 0), Text = title, TextColor3 = T.SUB, Font = Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
	tab.btn = b
	b.MouseEnter:Connect(function() if self.curTab ~= tab then tw(b, 0.15, { BackgroundTransparency = 0.88 }) end end)
	b.MouseLeave:Connect(function() if self.curTab ~= tab then tw(b, 0.2, { BackgroundTransparency = 1 }) end end)
	b.Activated:Connect(function() self:_select(tab) end)

	local page = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, self.content)
	tab.page = page
	tab.subBar = new("Frame", { Position = UD(0, 14, 0, 34), Size = UD(1, -28, 0, 24), BackgroundTransparency = 1, Visible = false }, page)
	list(tab.subBar, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	tab.body = new("Frame", { Position = UD(0, 0, 0, 40), Size = UD(1, 0, 1, -40), BackgroundTransparency = 1, ClipsDescendants = true }, page)
	self.tabs[#self.tabs + 1] = tab
	if #self.tabs == 1 then self:_select(tab) end
	return tab
end

-- ---- quick bar
function Window:_qbCount()
	local n = 0
	for _ in pairs(self.qbSet) do n = n + 1 end
	self.qbBadge.Text = tostring(n)
	self.qb.Visible = n > 0
	return n
end
function Window:_qbAdd(el)
	if self.qbSet[el] or not el.QBBuild then return end
	local ok, frame, cleanup = pcall(el.QBBuild, self.qbBody)
	if not ok then return end
	self._qbN = self._qbN + 1
	frame.LayoutOrder = self._qbN
	self.qbSet[el] = { frame = frame, cleanup = cleanup }
	self:_qbCount()
end
function Window:_qbRemove(el)
	local e = self.qbSet[el]
	if not e then return end
	self.qbSet[el] = nil
	pcall(e.cleanup)
	pcall(function() e.frame:Destroy() end)
	self:_qbCount()
end
function Window:_quickMenu(el)
	if not el.QBBuild then
		notify({ Title = "Quick Bar", Description = "Elemen ini belum mendukung Quick Bar.", Type = "Warn", Duration = 3 })
		return
	end
	local has = self.qbSet[el] ~= nil
	local w, h = 190, 84
	local menu = new("Frame", { Size = UD(0, w, 0, h), BackgroundColor3 = T.CARD, BorderSizePixel = 0 })
	corner(menu, 10)
	stroke(menu, T.ACC, 1, 0.3)
	placeMenu(menu, el.Row, w, h)
	text(menu, { Position = UD(0, 12, 0, 8), Size = UD(1, -24, 0, 14), Text = "QUICK BAR  •  " .. el.Title, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.SUB, TextTruncate = Enum.TextTruncate.AtEnd })
	local function mk(txt, y, col, fn)
		local bt = new("TextButton", { Position = UD(0, 10, 0, y), Size = UD(1, -20, 0, 24), BackgroundColor3 = col, Text = txt, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.WHITE, AutoButtonColor = false, BorderSizePixel = 0 }, menu)
		corner(bt, 7)
		bt.Activated:Connect(function() fn(); closePopup() end)
	end
	mk(has and "Hapus dari Quick Bar" or "Masukkan ke Quick Bar", 28, has and T.BAD or T.ACC, function()
		if has then self:_qbRemove(el) else self:_qbAdd(el) end
	end)
	mk("Tidak", 54, T.ELEM, function() end)
	showPopup(menu)
end

-- ---- config
function Window:SaveConfig(name)
	if not writefile then notify({ Title = "Config", Description = "Executor tidak mendukung writefile.", Type = "Error" }); return false end
	local data = {}
	for flag, el in pairs(self.Elements) do
		local v = el.Value
		if v ~= nil and el.Type ~= "Button" then
			if el.Type == "ColorPicker" then v = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) }
			elseif el.Type == "Keybind" then v = v.Name end
			data[flag] = v
		end
	end
	local qb = {}
	for el in pairs(self.qbSet) do qb[#qb + 1] = el.Flag end
	data.__qb = qb
	pcall(function() if makefolder and not (isfolder and isfolder("MelowHub")) then makefolder("MelowHub") end end)
	local ok = pcall(function() writefile("MelowHub/" .. (name or self.cfgName) .. ".json", HttpService:JSONEncode(data)) end)
	return ok
end
function Window:LoadConfig(name)
	local path = "MelowHub/" .. (name or self.cfgName) .. ".json"
	if not (readfile and isfile and isfile(path)) then return false end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if not ok or type(data) ~= "table" then return false end
	for flag, v in pairs(data) do
		local el = self.Elements[flag]
		if el and flag ~= "__qb" then pcall(el.Set, el, v) end
	end
	for el in pairs(self.qbSet) do self:_qbRemove(el) end
	for _, flag in ipairs(data.__qb or {}) do
		local el = self.Elements[flag]
		if el then self:_qbAdd(el) end
	end
	return true
end

-- ---- show / hide
function Window:Toggle(state)
	if state == nil then state = not self.open end
	if state == self.open then return end
	self.open = state
	self.tok = self.tok + 1
	local my = self.tok
	closePopup()
	if state then
		self.holder.Visible = true
		self.body.GroupTransparency = 1
		self.scale.Scale = 0.9
		tw(self.body, 0.35, { GroupTransparency = 0 })
		tw(self.scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		setBlur(true)
	else
		tw(self.body, 0.22, { GroupTransparency = 1 })
		tw(self.scale, 0.24, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		setBlur(false)
		task.delay(0.26, function() if self.tok == my then self.holder.Visible = false end end)
	end
end
function Window:Destroy()
	if self.destroyed then return end
	self.destroyed = true
	if self.open then setBlur(false) end
	self.open = false
	for i, w in ipairs(Melow.Windows) do if w == self then table.remove(Melow.Windows, i) break end end
	for _, f in ipairs(self.cleanups) do pcall(f) end
	for _, o in ipairs({ self.holder, self.qb, self.float }) do pcall(function() o:Destroy() end) end
end

function Window:_info()
	if self.infoPanel then
		self.infoPanel.Visible = not self.infoPanel.Visible
		return
	end
	local o = self.opts
	local p = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = C3(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 30, BorderSizePixel = 0 }, self.body)
	self.infoPanel = p
	local sink = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 30 }, p)
	sink.Activated:Connect(function() p.Visible = false end)
	local w, h = math.min(300, self.W - 30), math.min(250, self.H - 30)
	local card = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(0, w, 0, h), BackgroundColor3 = T.CARD, ZIndex = 31, BorderSizePixel = 0 }, p)
	corner(card, 12)
	stroke(card, T.ACC, 1, 0.4)
	text(card, { Position = UD(0, 14, 0, 10), Size = UD(1, -50, 0, 18), Text = "Details", Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 32 })
	local x = new("TextButton", { AnchorPoint = V2(1, 0), Position = UD(1, -10, 0, 8), Size = UD(0, 22, 0, 22), BackgroundColor3 = T.ELEM, Text = "×", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.TEXT, ZIndex = 32, AutoButtonColor = false, BorderSizePixel = 0 }, card)
	corner(x, 11)
	x.Activated:Connect(function() p.Visible = false end)
	local sc = new("ScrollingFrame", { Position = UD(0, 0, 0, 36), Size = UD(1, 0, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.ACC, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 32 }, card)
	pad(sc, 14, 0, 14, 8)
	list(sc, 4)
	local n = 0
	local function row(k, v, copyable)
		n = n + 1
		local r = new("Frame", { Size = UD(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = n, ZIndex = 32 }, sc)
		text(r, { Size = UD(0, 70, 1, 0), Text = k, TextColor3 = T.SUB, TextSize = 11, ZIndex = 32 })
		text(r, { Position = UD(0, 74, 0, 0), Size = UD(1, copyable and -128 or -74, 1, 0), Text = tostring(v), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 32 })
		if copyable then
			local cb = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, 46, 0, 18), BackgroundColor3 = T.ACC, Text = "Salin", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.WHITE, ZIndex = 32, AutoButtonColor = false, BorderSizePixel = 0 }, r)
			corner(cb, 6)
			cb.Activated:Connect(function() copy(copyable); notify({ Title = "Disalin", Description = tostring(v), Type = "Success", Duration = 2 }) end)
		end
	end
	row("Developer", o.Developer or "Melow", nil)
	row("UI", o.UI or "Melow Library", nil)
	row("Game", o.Game or "-", nil)
	row("Version", o.Version or "v1.0.0", nil)
	row("Discord", DISCORD, DISCORD)
	row("TikTok", TIKTOK, TIKTOK)
	n = n + 1
	text(sc, { Size = UD(1, 0, 0, 20), Text = "NEWS", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.SUB, LayoutOrder = n, ZIndex = 32 })
	for _, nw in ipairs(o.News or { { "+", "Melow Library rilis" } }) do
		n = n + 1
		local sym = tostring(nw[1] or "+")
		local col = sym == "+" and T.GOOD or (sym == "-" and T.BAD or T.WARN)
		local r = new("Frame", { Size = UD(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = n, ZIndex = 32 }, sc)
		text(r, { Size = UD(0, 16, 1, 0), Text = sym, Font = Enum.Font.GothamBold, TextColor3 = col, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 32 })
		text(r, { Position = UD(0, 22, 0, 0), Size = UD(1, -22, 1, 0), Text = tostring(nw[2] or ""), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 32 })
	end
end

-- ============================================================ FLOATING ICON (AURA)
local function buildFloating(win, iconId)
	local root = getRoot()
	local c = new("Frame", { Name = "f", Size = UD(0, 56, 0, 56), Position = UD(0, 22, 0.5, -28), BackgroundTransparency = 1, ZIndex = 10 }, root)
	local aura = ColorSequence.new({
		ColorSequenceKeypoint.new(0, T.AURA1), ColorSequenceKeypoint.new(0.33, T.AURA2),
		ColorSequenceKeypoint.new(0.66, T.AURA3), ColorSequenceKeypoint.new(1, T.AURA1),
	})
	local function ring(sz, th, tr)
		local f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(0, sz, 0, sz), BackgroundTransparency = 1, ZIndex = 2 }, c)
		corner(f, "full")
		local s = new("UIStroke", { Thickness = th, Transparency = tr, Color = T.WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
		local g = new("UIGradient", { Color = aura }, s)
		return f, s, g
	end
	local r1, s1, g1 = ring(66, 12, 0.82)
	local r2, s2, g2 = ring(60, 4, 0.1)
	local r3, s3, g3 = ring(74, 3, 0.55)
	local fx = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 1 }, c)
	local btn = new("ImageButton", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(0, 50, 0, 50), BackgroundColor3 = T.BG, Image = asset(iconId), AutoButtonColor = false, ZIndex = 4, BorderSizePixel = 0 }, c)
	corner(btn, "full")
	local bs = new("UIScale", {}, btn)
	btn.MouseEnter:Connect(function() tw(bs, 0.2, { Scale = 1.08 }, Enum.EasingStyle.Back) end)
	btn.MouseLeave:Connect(function() tw(bs, 0.25, { Scale = 1 }) end)
	makeDrag(btn, c, function()
		tw(bs, 0.08, { Scale = 0.9 })
		task.delay(0.09, function() tw(bs, 0.25, { Scale = 1 }, Enum.EasingStyle.Back) end)
		win:Toggle()
	end)
	local pal = { T.AURA1, T.AURA2, T.AURA3, C3(255, 214, 240) }
	local P = {}
	for i = 1, 18 do
		local f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UD(0, 6, 0, 6), BackgroundColor3 = pal[(i % 4) + 1], BackgroundTransparency = 1, BorderSizePixel = 0 }, fx)
		corner(f, "full")
		P[i] = { f = f, age = math.random() * 1.0, life = 1, x = 0, y = 0, vx = 0, vy = 0, s0 = 8, ph = 0 }
	end
	local rot, tm = 0, 0
	bind(RunService.RenderStepped, function(dt)
		if not c.Parent then return end
		dt = math.min(dt, 0.1)
		rot = (rot + dt * 90) % 360
		tm = tm + dt
		g1.Rotation = rot
		g2.Rotation = -rot * 1.3
		g3.Rotation = rot * 0.6
		local pulse = math.sin(tm * 2.2)
		local sz1, sz3 = 66 + pulse * 4, 74 + math.sin(tm * 1.6 + 1) * 5
		r1.Size = UD(0, sz1, 0, sz1)
		r3.Size = UD(0, sz3, 0, sz3)
		s1.Transparency = 0.8 + pulse * 0.05
		for _, p in ipairs(P) do
			p.age = p.age + dt
			if p.age >= p.life then
				local a = math.random() * 6.2832
				p.age = 0
				p.life = 0.7 + math.random() * 0.7
				p.x, p.y = math.cos(a) * 24, math.sin(a) * 24
				p.vx = math.cos(a) * 8 + (math.random() - 0.5) * 10
				p.vy = -(30 + math.random() * 45)
				p.s0 = 6 + math.random() * 6
				p.ph = math.random() * 6.28
				p.f.BackgroundColor3 = pal[math.random(1, 4)]
			end
			local k = p.age / p.life
			local sz = p.s0 * (1 - k) + 2
			p.f.Size = UD(0, sz, 0, sz)
			p.f.Position = UD(0.5, p.x + p.vx * p.age + math.sin(p.age * 7 + p.ph) * 3, 0.5, p.y + p.vy * p.age)
			p.f.BackgroundTransparency = 0.1 + 0.9 * k * k
		end
	end)
	c.Visible = true
	return c
end

-- ============================================================ CREATE WINDOW
local keyHandlerBound = false
local function bindKeys()
	if keyHandlerBound then return end
	keyHandlerBound = true
	bind(UIS.InputBegan, function(i, gp)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		for _, win in ipairs(Melow.Windows) do
			local consumed = false
			for _, el in ipairs(win.keybinds) do
				if el.Listening then
					el.Listening = false
					consumed = true
					if i.KeyCode == Enum.KeyCode.Escape then el:Set(el.Value, true) else el:Set(i.KeyCode, true); if el.OnChanged then pcall(el.OnChanged, i.KeyCode) end end
				end
			end
			if not consumed and not gp and not UIS:GetFocusedTextBox() then
				if i.KeyCode == win.toggleKey then win:Toggle()
				else
					for _, el in ipairs(win.keybinds) do
						if el.Value and i.KeyCode == el.Value then pcall(el.Callback, el.Value) end
					end
				end
			end
		end
	end)
end

function Melow:CreateWindow(o)
	o = o or {}
	local root = getRoot()
	local vp = viewport()
	local size = o.Size or V2(560, 360)
	local W, H = math.min(size.X, vp.X - 24), math.min(size.Y, vp.Y - 24)
	local SW, HH, FH = (W < 480) and 100 or 126, 38, 18
	local title = tostring(o.Title or "Melow Hub")
	local win = setmetatable({
		opts = o, W = W, H = H, Flags = Melow.Flags, Elements = {}, keybinds = {}, tabs = {}, qbSet = {}, _qbN = 0, _ord = 0,
		open = false, tok = 0, cleanups = {}, cfgName = o.ConfigName or title:gsub("%s+", "_"),
		toggleKey = o.ToggleKey or Enum.KeyCode.RightShift,
	}, Window)
	Melow.Windows[#Melow.Windows + 1] = win
	bindKeys()

	local holder = new("Frame", { Name = "w", AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(0, W, 0, H), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, root)
	win.holder = holder
	local body = new("CanvasGroup", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(1, 0, 1, 0), BackgroundColor3 = T.BG, BorderSizePixel = 0, GroupTransparency = 1 }, holder)
	corner(body, 14)
	win.body = body
	win.scale = new("UIScale", { Scale = 0.9 }, body)
	local bgf = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, body)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(C3(52, 40, 88), C3(26, 26, 38)) }, bgf)
	local st = stroke(body, T.ACC, 1.2, 0.55)
	new("UIGradient", { Rotation = 45, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 0.2) }) }, st)

	-- header
	local header = new("Frame", { Size = UD(1, 0, 0, HH), BackgroundTransparency = 1, Active = true, ZIndex = 3 }, body)
	new("Frame", { AnchorPoint = V2(0, 1), Position = UD(0, 0, 1, 0), Size = UD(1, 0, 0, 1), BackgroundColor3 = T.STROKE, BorderSizePixel = 0 }, header)
	local left = new("Frame", { Position = UD(0, 12, 0, 0), Size = UD(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, header)
	list(left, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local ic = new("ImageLabel", { Size = UD(0, 22, 0, 22), BackgroundTransparency = 1, Image = asset(o.Icon), LayoutOrder = 1 }, left)
	corner(ic, 6)
	text(left, { Size = UD(0, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.X, Text = title, Font = Enum.Font.GothamBold, TextSize = 14, LayoutOrder = 2 })
	if W >= 540 then
		text(left, { Size = UD(0, 6, 0, 18), Text = "/", TextColor3 = T.SUB, LayoutOrder = 3 })
		text(left, { Size = UD(0, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.X, Text = tostring(o.Game or "Game"), TextColor3 = T.SUB, LayoutOrder = 4 })
	end
	local function pill(t2, order, dotCol)
		local f = new("Frame", { Size = UD(0, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.ELEM, BorderSizePixel = 0, LayoutOrder = order }, left)
		corner(f, 9)
		pad(f, dotCol and 16 or 8, 0, 8, 0)
		local dot
		if dotCol then
			dot = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, -9, 0.5, 0), Size = UD(0, 6, 0, 6), BackgroundColor3 = dotCol, BorderSizePixel = 0 }, f)
			corner(dot, "full")
		end
		local l = text(f, { Size = UD(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Text = t2, TextSize = 10, TextColor3 = T.SUB })
		return f, l, dot
	end
	if W >= 480 then pill(tostring(o.Version or "v1.0.0"), 5) end
	local _, sl, sd = pill("Idle", 6, T.GOOD)
	win.statusLbl, win.statusDot = sl, sd
	local right = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, -10, 0.5, 0), Size = UD(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, header)
	list(right, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local sbox
	if W >= 500 then
		local sf = new("Frame", { Size = UD(0, 110, 0, 22), BackgroundColor3 = T.ELEM, BorderSizePixel = 0, LayoutOrder = 1 }, right)
		corner(sf, 7)
		text(sf, { Position = UD(0, 7, 0, 0), Size = UD(0, 12, 1, 0), Text = "⌕", TextColor3 = T.SUB, TextSize = 13 })
		sbox = new("TextBox", { Position = UD(0, 22, 0, 0), Size = UD(1, -26, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search", PlaceholderColor3 = T.SUB, TextColor3 = T.TEXT, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, sf)
	else
		sbox = new("TextBox", { Visible = false, Text = "" }, header)
	end
	win.searchBox = sbox
	sbox:GetPropertyChangedSignal("Text"):Connect(function() win:_search(sbox.Text) end)
	local function hbtn(txt, order, col, fn)
		local b = new("TextButton", { Size = UD(0, 22, 0, 22), BackgroundColor3 = T.ELEM, Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.TEXT, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = order }, right)
		corner(b, 7)
		hover(b, b, T.ELEM, col)
		b.Activated:Connect(fn)
		return b
	end
	hbtn("i", 2, T.ACC, function() win:_info() end)
	hbtn("×", 3, T.BAD, function() win:Toggle(false) end)
	makeDrag(header, holder)

	-- sidebar
	local side = new("Frame", { Position = UD(0, 0, 0, HH), Size = UD(0, SW, 1, -HH - FH), BackgroundColor3 = T.SIDE, BorderSizePixel = 0 }, body)
	new("Frame", { AnchorPoint = V2(1, 0), Position = UD(1, 0, 0, 0), Size = UD(0, 1, 1, 0), BackgroundColor3 = T.STROKE, BorderSizePixel = 0 }, side)
	local tsf = new("Frame", { Position = UD(0, 8, 0, 8), Size = UD(1, -16, 0, 24), BackgroundColor3 = T.ELEM, BorderSizePixel = 0 }, side)
	corner(tsf, 7)
	text(tsf, { Position = UD(0, 7, 0, 0), Size = UD(0, 12, 1, 0), Text = "⌕", TextColor3 = T.SUB, TextSize = 13 })
	local tsb = new("TextBox", { Position = UD(0, 22, 0, 0), Size = UD(1, -26, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search", PlaceholderColor3 = T.SUB, TextColor3 = T.TEXT, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, tsf)
	local tabList = new("ScrollingFrame", { Position = UD(0, 6, 0, 40), Size = UD(1, -12, 1, -40 - 46), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, side)
	list(tabList, 3)
	win.tabList = tabList
	tsb:GetPropertyChangedSignal("Text"):Connect(function()
		local q = tsb.Text:lower()
		for _, t in ipairs(win.tabs) do t.btn.Visible = (q == "") or t.name:lower():find(q, 1, true) ~= nil end
	end)
	local prof = new("Frame", { AnchorPoint = V2(0, 1), Position = UD(0, 8, 1, -8), Size = UD(1, -16, 0, 34), BackgroundColor3 = T.ELEM, BorderSizePixel = 0 }, side)
	corner(prof, 9)
	local av = new("ImageLabel", { Position = UD(0, 5, 0.5, -12), Size = UD(0, 24, 0, 24), BackgroundColor3 = T.OFF, BorderSizePixel = 0, Image = "" }, prof)
	corner(av, "full")
	local uname = (Melow.User and Melow.User.Name) or (LP and LP.DisplayName) or "Player"
	text(prof, { Position = UD(0, 34, 0, 4), Size = UD(1, -38, 0, 14), Text = uname, Font = Enum.Font.GothamBold, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd })
	text(prof, { Position = UD(0, 34, 0, 18), Size = UD(1, -38, 0, 12), Text = "Melow Member", TextColor3 = T.SUB, TextSize = 9 })
	task.spawn(function()
		pcall(function()
			av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
	end)

	-- content
	local content = new("Frame", { Position = UD(0, SW, 0, HH), Size = UD(1, -SW, 1, -HH - FH), BackgroundTransparency = 1, ClipsDescendants = true }, body)
	win.content = content
	win.pageTitle = text(content, { Position = UD(0, 14, 0, 8), Size = UD(1, -28, 0, 22), Text = "", Font = Enum.Font.GothamBold, TextSize = 17, ZIndex = 2 })

	-- footer
	local foot = new("Frame", { AnchorPoint = V2(0, 1), Position = UD(0, 0, 1, 0), Size = UD(1, 0, 0, FH), BackgroundColor3 = T.SIDE, BorderSizePixel = 0 }, body)
	new("Frame", { Size = UD(1, 0, 0, 1), BackgroundColor3 = T.STROKE, BorderSizePixel = 0 }, foot)
	text(foot, { Position = UD(0, 10, 0, 0), Size = UD(0.5, 0, 1, 0), Text = "Toggle: " .. win.toggleKey.Name, TextSize = 9, TextColor3 = T.SUB })
	text(foot, { AnchorPoint = V2(1, 0), Position = UD(1, -10, 0, 0), Size = UD(0.5, 0, 1, 0), Text = title .. "  •  " .. tostring(o.Developer or "Melow"), TextSize = 9, TextColor3 = T.SUB, TextXAlignment = Enum.TextXAlignment.Right })

	-- quick bar
	local qb = new("Frame", { Name = "q", Position = UD(1, -222, 0, 16), Size = UD(0, 206, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.CARD, BorderSizePixel = 0, Visible = false, ZIndex = 8 }, root)
	corner(qb, 12)
	stroke(qb, T.ACC, 1, 0.35)
	list(qb, 0)
	local qh = new("TextButton", { Size = UD(1, 0, 0, 32), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = 1 }, qb)
	text(qh, { Position = UD(0, 12, 0, 0), Size = UD(1, -50, 1, 0), Text = "QUICK BAR", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.SUB })
	local badge = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, -10, 0.5, 0), Size = UD(0, 20, 0, 20), BackgroundColor3 = T.ACC, BorderSizePixel = 0 }, qh)
	corner(badge, "full")
	win.qbBadge = text(badge, { Size = UD(1, 0, 1, 0), Text = "0", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.WHITE, TextXAlignment = Enum.TextXAlignment.Center })
	local qbody = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, qb)
	pad(qbody, 12, 0, 12, 10)
	list(qbody, 6)
	win.qb, win.qbBody = qb, qbody
	makeDrag(qh, qb, function() qbody.Visible = not qbody.Visible end)

	if o.FloatingIcon ~= false then win.float = buildFloating(win, o.Icon) end
	win:Toggle(true)
	return win
end

-- ============================================================ KEY SYSTEM
function Melow:CreateKeySystem(o)
	o = o or {}
	local root = getRoot()
	local vp = viewport()
	local KW, KH = math.min(590, vp.X - 20), 318
	local ks = { Alive = true }
	local holder = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(0, KW, 0, KH), BackgroundTransparency = 1, ZIndex = 20 }, root)
	local card = new("CanvasGroup", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 14), Size = UD(1, 0, 1, 0), BackgroundColor3 = T.BG, BorderSizePixel = 0, GroupTransparency = 1 }, holder)
	corner(card, 16)
	local bgk = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, card)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(C3(52, 40, 88), C3(26, 26, 38)) }, bgk)
	local cs = stroke(card, T.ACC, 1.2, 0.5)
	new("UIGradient", { Rotation = 45, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 0.2) }) }, cs)
	local sc = new("UIScale", { Scale = math.min(1, (vp.X - 16) / KW) * 0.94 }, card)
	local baseScale = math.min(1, (vp.X - 16) / KW)
	setBlur(true)
	tw(card, 0.45, { GroupTransparency = 0, Position = UD(0.5, 0, 0.5, 0) })
	tw(sc, 0.5, { Scale = baseScale }, Enum.EasingStyle.Back)

	local lw = math.floor(KW * 0.52)
	local function lbl(parent, t2, x, y, w, col, size, font)
		return text(parent, { Position = UD(0, x, 0, y), Size = UD(0, w, 0, 14), Text = t2, TextColor3 = col or T.SUB, TextSize = size or 11, Font = font or Enum.Font.GothamMedium })
	end
	-- kiri: login
	local logo = new("ImageLabel", { Position = UD(0, 20, 0, 18), Size = UD(0, 40, 0, 40), BackgroundTransparency = 1, Image = asset(o.Icon) }, card)
	corner(logo, 10)
	lbl(card, tostring(o.Title or "Melow Hub"), 70, 20, lw - 80, T.TEXT, 17, Enum.Font.GothamBold).Size = UD(0, lw - 80, 0, 20)
	lbl(card, "Authentication", 70, 41, lw - 80, T.SUB, 11)
	lbl(card, "Username", 20, 74, 120)
	local function box(y, ph, def)
		local f = new("Frame", { Position = UD(0, 20, 0, y), Size = UD(0, lw - 40, 0, 32), BackgroundColor3 = T.ELEM, BorderSizePixel = 0 }, card)
		corner(f, 9)
		local s = stroke(f, T.STROKE, 1)
		local b = new("TextBox", { Position = UD(0, 10, 0, 0), Size = UD(1, -20, 1, 0), BackgroundTransparency = 1, Text = def or "", PlaceholderText = ph, PlaceholderColor3 = T.SUB, TextColor3 = T.TEXT, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd }, f)
		b.Focused:Connect(function() tw(s, 0.15, { Color = T.ACC }) end)
		b.FocusLost:Connect(function() tw(s, 0.2, { Color = T.STROKE }) end)
		return b, f
	end
	local ub = box(90, "Nama akun kamu", LP and LP.Name or "")
	lbl(card, "Key", 20, 132, 80)
	local cnt = lbl(card, "0/10 kata", 20, 132, lw - 40, T.SUB, 10)
	cnt.TextXAlignment = Enum.TextXAlignment.Right
	local kb = box(148, "Masukkan key (10 kata)", "")
	local status = lbl(card, "Isi key dengan minimal 10 kata bebas.", 20, 190, lw - 40, T.SUB, 10)
	local minWords = o.MinWords or 10
	local function words(s) local n = 0; for _ in tostring(s):gmatch("%S+") do n = n + 1 end return n end
	kb:GetPropertyChangedSignal("Text"):Connect(function()
		local n = words(kb.Text)
		cnt.Text = n .. "/" .. minWords .. " kata"
		tw(cnt, 0.2, { TextColor3 = n >= minWords and T.GOOD or T.SUB })
	end)
	local function mkBtn(txt, x, w, col, fn)
		local b = new("TextButton", { Position = UD(0, x, 0, 214), Size = UD(0, w, 0, 34), BackgroundColor3 = col, Text = txt, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.WHITE, AutoButtonColor = false, BorderSizePixel = 0 }, card)
		corner(b, 10)
		hover(b, b, col, col == T.ACC and T.ACC2 or T.HOVER)
		local s = new("UIScale", {}, b)
		b.Activated:Connect(function()
			tw(s, 0.07, { Scale = 0.95 })
			task.delay(0.08, function() tw(s, 0.2, { Scale = 1 }, Enum.EasingStyle.Back) end)
			fn()
		end)
		return b
	end
	local function setStatus2(t2, col) status.Text = t2; status.TextColor3 = col or T.SUB end
	local closed = false
	local function close()
		if closed then return end
		closed = true
		ks.Alive = false
		tw(card, 0.3, { GroupTransparency = 1, Position = UD(0.5, 0, 0.5, 10) })
		tw(sc, 0.3, { Scale = baseScale * 0.94 })
		setBlur(false)
		task.delay(0.35, function() pcall(function() holder:Destroy() end) end)
	end
	local function shake()
		for _, dx in ipairs({ 8, -8, 5, -5, 0 }) do
			tw(card, 0.05, { Position = UD(0.5, dx, 0.5, 0) })
			task.wait(0.05)
		end
	end
	local busy = false
	local function confirm()
		if busy or closed then return end
		local user, key = ub.Text, kb.Text
		local ok = false
		if o.Validate then local s, r = pcall(o.Validate, user, key); ok = s and r and true or false
		else ok = (user:gsub("%s", "") ~= "") and words(key) >= minWords end
		if ok then
			busy = true
			Melow.User = { Name = user, Key = key }
			setStatus2("Key valid. Selamat datang, " .. user .. "!", T.GOOD)
			notify({ Title = "Login berhasil", Description = "Selamat datang, " .. user, Type = "Success", Duration = 3 })
			task.wait(0.6)
			close()
			if o.OnSuccess then task.spawn(o.OnSuccess, Melow.User) end
		else
			if user:gsub("%s", "") == "" then setStatus2("Username tidak boleh kosong.", T.BAD)
			else setStatus2("Key harus " .. minWords .. " kata atau lebih (" .. words(key) .. "/" .. minWords .. ").", T.BAD) end
			notify({ Title = "Key tidak valid", Description = "Baru " .. words(key) .. " kata, butuh minimal " .. minWords .. ".", Type = "Error", Duration = 3 })
			task.spawn(shake)
		end
	end
	mkBtn("Confirm Key", 20, math.floor((lw - 50) * 0.58), T.ACC, confirm)
	mkBtn("Get Key", 20 + math.floor((lw - 50) * 0.58) + 10, math.floor((lw - 50) * 0.42), T.ELEM, function()
		copy(DISCORD)
		pcall(function()
			httpReq({ Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST", Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
				Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", args = { code = DISCORD_CODE }, nonce = HttpService:GenerateGUID(false) }) })
		end)
		setStatus2("Link Discord disalin: " .. DISCORD, T.ACC2)
		notify({ Title = "Get Key", Description = "Link Discord disalin. Ambil key di server.", Type = "Success", Duration = 4 })
	end)
	kb.FocusLost:Connect(function(enter) if enter then confirm() end end)
	lbl(card, "Dev: " .. tostring(o.Developer or "Melow") .. "  •  TikTok: " .. TIKTOK, 20, 262, lw - 40, T.SUB, 10)
	lbl(card, "Key bebas, asal minimal " .. minWords .. " kata.", 20, 280, lw - 40, T.OFF, 10)

	-- kanan: Discord
	local rx = lw + 4
	local rw = KW - rx - 14
	new("Frame", { Position = UD(0, lw, 0, 16), Size = UD(0, 1, 1, -32), BackgroundColor3 = T.STROKE, BorderSizePixel = 0 }, card)
	local dc = new("Frame", { Position = UD(0, rx + 8, 0, 18), Size = UD(0, rw - 8, 0, KH - 36), BackgroundColor3 = T.CARD, BorderSizePixel = 0, ClipsDescendants = true }, card)
	corner(dc, 12)
	stroke(dc, T.STROKE, 1)
	local banner = new("Frame", { Size = UD(1, 0, 0, 84), BackgroundColor3 = T.WHITE, BorderSizePixel = 0 }, dc)
	new("UIGradient", { Rotation = 25, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(88, 101, 242)), ColorSequenceKeypoint.new(0.55, C3(139, 92, 246)), ColorSequenceKeypoint.new(1, C3(236, 130, 210)) }) }, banner)
	local bimg = new("ImageLabel", { AnchorPoint = V2(1, 0.5), Position = UD(1, 14, 0.5, 0), Size = UD(0, 110, 0, 110), BackgroundTransparency = 1, Image = asset(o.Icon), ImageTransparency = 0.75, Rotation = -12 }, banner)
	local av = new("ImageLabel", { Position = UD(0, 14, 0, 60), Size = UD(0, 46, 0, 46), BackgroundColor3 = T.CARD, Image = asset(o.Icon), BorderSizePixel = 0, ZIndex = 3 }, dc)
	corner(av, 12)
	stroke(av, T.CARD, 3)
	local dname = text(dc, { Position = UD(0, 14, 0, 112), Size = UD(1, -28, 0, 18), Text = "Melow Hub", Font = Enum.Font.GothamBold, TextSize = 14 })
	text(dc, { Position = UD(0, 14, 0, 131), Size = UD(1, -28, 0, 12), Text = "discord.gg/" .. DISCORD_CODE, TextColor3 = T.SUB, TextSize = 10 })
	local function stat(y, col, label)
		local d = new("Frame", { Position = UD(0, 15, 0, y + 4), Size = UD(0, 8, 0, 8), BackgroundColor3 = col, BorderSizePixel = 0 }, dc)
		corner(d, "full")
		local t1 = text(dc, { Position = UD(0, 30, 0, y), Size = UD(1, -44, 0, 16), Text = label .. ": ...", TextSize = 11 })
		return t1
	end
	local onl = stat(152, T.GOOD, "Online")
	local ofl = stat(172, T.SUB, "Offline")
	local join = new("TextButton", { AnchorPoint = V2(0, 1), Position = UD(0, 12, 1, -40), Size = UD(1, -24, 0, 28), BackgroundColor3 = C3(88, 101, 242), Text = "Join Discord", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.WHITE, AutoButtonColor = false, BorderSizePixel = 0 }, dc)
	corner(join, 9)
	hover(join, join, C3(88, 101, 242), C3(110, 122, 255))
	join.Activated:Connect(function()
		copy(DISCORD)
		notify({ Title = "Discord", Description = "Link disalin: " .. DISCORD, Type = "Success", Duration = 3 })
	end)
	local tk = new("TextButton", { AnchorPoint = V2(0, 1), Position = UD(0, 12, 1, -8), Size = UD(1, -24, 0, 26), BackgroundColor3 = T.ELEM, Text = "TikTok: " .. TIKTOK, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.TEXT, AutoButtonColor = false, BorderSizePixel = 0 }, dc)
	corner(tk, 9)
	hover(tk, tk, T.ELEM, T.HOVER)
	tk.Activated:Connect(function() copy("https://www.tiktok.com/@" .. TIKTOK); notify({ Title = "TikTok", Description = "Link disalin: @" .. TIKTOK, Type = "Success", Duration = 3 }) end)

	local x = new("TextButton", { AnchorPoint = V2(1, 0), Position = UD(1, -10, 0, 10), Size = UD(0, 22, 0, 22), BackgroundColor3 = T.ELEM, Text = "×", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.TEXT, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5 }, card)
	corner(x, 11)
	hover(x, x, T.ELEM, T.BAD)
	x.Activated:Connect(close)
	makeDrag(card, holder)

	task.spawn(function()
		local okd, data = pcall(function()
			return HttpService:JSONDecode(game:HttpGet("https://discord.com/api/v9/invites/" .. DISCORD_CODE .. "?with_counts=true"))
		end)
		if okd and type(data) == "table" then
			local total, pres = tonumber(data.approximate_member_count), tonumber(data.approximate_presence_count)
			if data.guild and data.guild.name then dname.Text = data.guild.name end
			if total and pres then
				onl.Text = "Online: " .. pres
				ofl.Text = "Offline: " .. math.max(0, total - pres)
			end
			pcall(function()
				local g = data.guild
				if g and g.icon and writefile and getcustomasset then
					if makefolder and not (isfolder and isfolder("MelowHub")) then makefolder("MelowHub") end
					writefile("MelowHub/dc_icon.png", game:HttpGet("https://cdn.discordapp.com/icons/" .. g.id .. "/" .. g.icon .. ".png?size=128"))
					local a = getcustomasset("MelowHub/dc_icon.png")
					av.Image = a
					bimg.Image = a
				end
			end)
		else
			onl.Text = "Online: -"
			ofl.Text = "Offline: -"
		end
	end)

	function ks:Destroy() close() end
	function ks:Notify(n) notify(n) end
	function ks:GetText() return kb.Text end
	function ks:GetUser() return ub.Text end
	return ks
end

print("[Melow] Library v" .. Melow.Version)
env.__MelowLibCleanup = function()
	for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
	for _, w in ipairs(Melow.Windows) do pcall(function() w:Destroy() end) end
	pcall(function() if Root then Root:Destroy() end end)
	pcall(function() if BlurFx then BlurFx:Destroy() end end)
end
Melow.Destroy = function() env.__MelowLibCleanup() end

return Melow
