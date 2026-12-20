local _, ns = ...

-- 仅无限服（Camelot）加载，其他客户端直接跳过
if WOW_PROJECT_ID ~= WOW_PROJECT_CAMELOT then return end

-- 无限服专用：个人资源（蓝条）下方的任意数量格子 + 中心倒计时
-- 每个职业一套配置，往 CLASS_CONFIG 加一项即可扩展：
--   maxStacks 格子数量
--   color     {r,g,b} 格子点亮颜色，缺省用本职业颜色
--   dbKey     设置界面的开关字段
--   nameKey/tipKey 设置界面显示名/提示（L 的键）
--   events    需要监听的事件列表
--   hideWhenEmpty true=无层/死亡/到期后隐藏；缺省=常驻显示
--   countdown  true=中间显示 expire 倒计时（缺省）；false=中间文本由职业用 bar:SetText 自行设置
--   onEvent(bar, event, ...) 触发机制（职业自己的逻辑，调 bar:AddStack / bar:SetStacks / bar:SetText）

-- 奥术冲击各等级 ID（无限服自定义）
local ARCANE_BLAST_RANKS = { [400574] = true, [1239696] = true, [1239697] = true, [1239699] = true, [1239700] = true }
local CLASS_CONFIG = {
	MAGE = {
		maxStacks = 4,
		hideWhenEmpty = true, -- 法师：无层/死亡/到期就隐藏
		dbKey = "myHPForeverMage",
		nameKey = "法师奥术充能",
		tipKey = "法师奥术充能鼠标提示",
		events = { "UNIT_SPELLCAST_SUCCEEDED" },
		onEvent = function(bar, event, unit, castGUID, spellID)
			if event ~= "UNIT_SPELLCAST_SUCCEEDED" then return end
			if unit ~= "player" or not ARCANE_BLAST_RANKS[spellID] then return end -- 奥术冲击 1/2/3/4级
			bar:AddStack(18, false) -- 18 秒，叠层不刷新
		end,
	},
}

-- 暴露给设置界面自动生成各职业勾选
ns.PersonalForeverClasses = {}
for token, c in pairs(CLASS_CONFIG) do
	if c.dbKey then
		ns.PersonalForeverClasses[#ns.PersonalForeverClasses + 1] = {
			token = token, dbKey = c.dbKey, nameKey = c.nameKey, tipKey = c.tipKey,
		}
	end
end
table.sort(ns.PersonalForeverClasses, function(a, b) return a.token < b.token end)

-- 职业在文件加载阶段可能取不到，延迟到事件里再解析
-- 注意：无限服（1.60 内核）UnitClass 只有 2 个返回值，没有 classID（5.0.4 才加）
local cfg
local function GetConfig()
	if cfg then return true end
	cfg = CLASS_CONFIG[select(2, UnitClass("player"))]
	return cfg ~= nil
end

local GAP = 2

local frame

local function UpdateBoxes(self)
	for i = 1, self.maxStacks do
		local bar = self.bars[i]
		if i <= self.stacks then
			-- 已获得的层：点亮
			bar:SetValue(1)
			bar:SetStatusBarColor(self.r, self.g, self.b, 1)
		else
			-- 未获得：只留黑底 + 描边
			bar:SetValue(0)
			bar:SetStatusBarColor(0, 0, 0, 0)
		end
	end
end

local function Reset(self, forceHide)
	self.stacks = 0
	self.expire = nil
	self.lastNum = nil
	if self.Text then self.Text:SetText("") end
	if forceHide or (cfg and cfg.hideWhenEmpty) then
		self:Hide()
	else
		-- 常驻显示：清空格子但保持显示
		UpdateBoxes(self)
	end
end

-- 设置里开关变化时刷新显示
function ns.RefreshPersonalForever()
	if not (frame and cfg) then return end
	if PlateColorDB and PlateColorDB[cfg.dbKey] == false then
		Reset(frame, true)
	elseif not cfg.hideWhenEmpty then
		-- 常驻职业重新开启：恢复显示
		UpdateBoxes(frame)
		frame:Show()
	end
end

local function Build()
	if frame then return frame end
	local PRD = PersonalResourceDisplayFrame
	if not PRD or not PRD.PowerBar then return nil end

	local W = PRD.PowerBar:GetWidth()
	if not W or W <= 1 then W = PlateColorDB and PlateColorDB.myHPwidth or 100 end
	local H = (PlateColorDB and PlateColorDB.myHPheight) or 12
	local r, g, b
	if cfg.color then
		r, g, b = cfg.color.r, cfg.color.g, cfg.color.b
	else
		local classColor = RAID_CLASS_COLORS[select(2, UnitClass("player"))]
		r, g, b = classColor:GetRGBA()
	end

	frame = CreateFrame("Frame", nil, PRD)
	frame:SetPoint("TOPLEFT", PRD.PowerBar, "BOTTOMLEFT", 0, -2)
	frame:SetPoint("TOPRIGHT", PRD.PowerBar, "BOTTOMRIGHT", 0, -2)
	frame:SetHeight(H)
	frame:SetFrameStrata(PRD.PowerBar:GetFrameStrata())
	frame:SetFrameLevel(PRD.PowerBar:GetFrameLevel() + 5)
	frame.maxStacks = cfg.maxStacks
	frame.stacks = 0
	frame.expire = nil
	frame.r, frame.g, frame.b = r, g, b
	frame.bars = {}

	-- 格子并排
	local maxStacks = cfg.maxStacks
	local bw = (W - GAP * (maxStacks - 1)) / maxStacks
	local texture = (ns.HpTextures and PlateColorDB and ns.HpTextures[PlateColorDB.myHPTexture]) or "Interface\\TargetingFrame\\UI-StatusBar"
	for i = 1, maxStacks do
		local bar = CreateFrame("StatusBar", nil, frame)
		bar:SetSize(bw, H)
		if i == 1 then
			bar:SetPoint("LEFT", frame, "LEFT", 0, 0)
		else
			bar:SetPoint("LEFT", frame.bars[i - 1], "RIGHT", GAP, 0)
		end
		bar:SetStatusBarTexture(texture)
		bar:SetMinMaxValues(0, 1)
		bar:SetValue(0)

		local bg = bar:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints(bar)
		bg:SetColorTexture(0, 0, 0, 0.4)

		local border = CreateFrame("Frame", nil, bar, "BackdropTemplate")
		border:SetFrameLevel(0)
		border:SetPoint("TOPLEFT", -1, 1)
		border:SetPoint("BOTTOMRIGHT", 1, -1)
		border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
		border:SetBackdropBorderColor(0, 0, 0, 0.8)

		frame.bars[i] = bar
	end

	-- 中心倒计时文本（盖在格子上方，原来层数的位置）
	frame.TextFrame = CreateFrame("Frame", nil, frame)
	frame.TextFrame:SetAllPoints(frame)
	frame.TextFrame:SetFrameLevel(frame:GetFrameLevel() + 5)
	frame.Text = frame.TextFrame:CreateFontString(nil, "OVERLAY")
	frame.Text:SetPoint("CENTER", frame.TextFrame, "CENTER", 0, 0)
	frame.Text:SetFontObject("PC_FontOutline")
	frame.Text:SetFontHeight(H * 1.3)
	frame.Text:SetSmoothScaling(false)

	-- 每秒刷新倒计时
	frame:SetScript("OnUpdate", function(self)
		if self.stacks <= 0 or not self.expire then return end
		local remain = self.expire - GetTime()
		if remain <= 0 then
			Reset(self)
			return
		end
		-- 非倒计时型：文本由职业用 bar:SetText 自己维护
		if cfg.countdown == false then return end
		if remain < 5 then
			-- 最后 5 秒：0.1 秒精度，先用数字比较，变了才生成字符串
			local t = math.floor(remain * 10) / 10
			if self.lastNum ~= t then
				self.lastNum = t
				self.Text:SetText(string.format("%.1f", t))
			end
		else
			-- 其余：整秒
			local t = math.ceil(remain)
			if self.lastNum ~= t then
				self.lastNum = t
				self.Text:SetText(tostring(t))
			end
		end
	end)

	-- 通用：加一层（duration 秒，refresh=true 时刷新到期时间）
	function frame:AddStack(duration, refresh)
		local now = GetTime()
		if self.stacks <= 0 or not self.expire or self.expire <= now then
			self.stacks = 1
			self.expire = now + duration
		else
			self.stacks = math.min(self.stacks + 1, self.maxStacks)
			if refresh then self.expire = now + duration end
		end
		self.lastNum = nil
		UpdateBoxes(self)
		self:Show()
	end

	-- 通用：直接设层数（用于非"加层"型机制；expire 由职业自行维护）
	function frame:SetStacks(n)
		self.stacks = math.max(0, math.min(n, self.maxStacks))
		UpdateBoxes(self)
		if cfg.hideWhenEmpty then self:SetShown(self.stacks > 0) end
	end

	-- 通用：设置中间文本（非倒计时型职业用这个自己写）
	function frame:SetText(s)
		if not self.Text then return end
		self.lastNum = nil
		self.Text:SetText(s or "")
	end

	UpdateBoxes(frame)
	-- 常驻职业直接显示；隐藏型职业等触发后再显示
	frame:SetShown(not cfg.hideWhenEmpty)
	return frame
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_DEAD")
events:RegisterEvent("PLAYER_ENTERING_WORLD")

-- 首次用到时按当前职业注册事件 + 建框（职业在加载阶段可能取不到）
local registered = false
local function Setup()
	if registered then return true end
	if not GetConfig() then return false end
	for _, e in ipairs(cfg.events) do
		events:RegisterEvent(e)
	end
	registered = true
	return true
end

events:SetScript("OnEvent", function(self, event, ...)
	if event == "PLAYER_DEAD" then
		-- 死亡：清空（常驻职业保持显示，父框死亡时本就不显示）
		if frame then Reset(frame) end
		return
	end
	if event == "PLAYER_ENTERING_WORLD" then
		if frame then Reset(frame) end
		-- 常驻职业：进入世界/重载后立刻建框并显示（开关关闭时不显示）
		if Setup() and not cfg.hideWhenEmpty and not (PlateColorDB and PlateColorDB[cfg.dbKey] == false) then
			local f = Build()
			if f then f:Show() end
		end
		return
	end
	if not Setup() then return end
	-- 设置里关掉该职业的开关就不响应
	if PlateColorDB and PlateColorDB[cfg.dbKey] == false then return end
	if not Build() then return end
	cfg.onEvent(frame, event, ...)
end)
