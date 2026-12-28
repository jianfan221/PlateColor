local _, ns = ...

local function stripBarBorder(bar)
	if not bar then return end
	for _, r in ipairs{bar:GetRegions()} do
		if r.GetAtlas and r:GetAtlas() == "UI-HUD-CoolDownManager-Bar-BG" then
			r:Hide()
		end
	end
	if not bar.bg then
		bar.bg = bar:CreateTexture(nil, "BACKGROUND")
		bar.bg:SetAllPoints(bar)
		bar.bg:SetColorTexture(0, 0, 0, 0.4)
	end
	if not bar.borders then
		bar.borders = CreateFrame("Frame", nil, bar, "BackdropTemplate")
		bar.borders:SetFrameLevel(0)
		bar.borders:SetFrameStrata(bar:GetFrameStrata())
		bar.borders:SetPoint("TOPLEFT", -1, 1)
		bar.borders:SetPoint("BOTTOMRIGHT", 1, -1)
		bar.borders:SetBackdrop({edgeFile = 'Interface\\Buttons\\WHITE8x8',edgeSize = 1})
		bar.borders:SetBackdropBorderColor(0, 0, 0, 1)
	end
end

function ns.StripPersonalResourceBorders()
	if not PersonalResourceDisplayFrame then return end
	stripBarBorder(PersonalResourceDisplayFrame.HealthBarsContainer.healthBar)
	stripBarBorder(PersonalResourceDisplayFrame.PowerBar)
	stripBarBorder(PersonalResourceDisplayFrame.AlternatePowerBar)
end

-- 无限服（Camelot）血条/法力条直接显示数值，其他客户端显示百分比
local isForever = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT

function ns.SetPersonalTexture()
	if not PlateColorDB.myHPSetup then return end
	if GetCVar("nameplateShowSelf") == "0" then  return end
	if not PersonalResourceDisplayFrame then return end

	PersonalResourceDisplayFrame:SetWidth(PlateColorDB.myHPwidth)
	PersonalResourceDisplayFrame.HealthBarsContainer:SetWidth(PlateColorDB.myHPwidth)
	PersonalResourceDisplayFrame.PowerBar:SetWidth(PlateColorDB.myHPwidth)
	PersonalResourceDisplayFrame.AlternatePowerBar:SetWidth(PlateColorDB.myHPwidth)
	PersonalResourceDisplayFrame.HealthBarsContainer:SetHeight(PlateColorDB.myHPheight)
	PersonalResourceDisplayFrame.PowerBar:SetHeight(PlateColorDB.myHPheight)
	PersonalResourceDisplayFrame.AlternatePowerBar:SetHeight(PlateColorDB.myHPheight)

	PersonalResourceDisplayFrame.HealthBarsContainer:SetFrameStrata("LOW")--不然会挡住资源的文本

	-- 去掉 12.07 暴雪默认的圆角遮罩和边框背景
	ns.StripPersonalResourceBorders()

	if ns.HpTextures[PlateColorDB.myHPTexture] then
		PersonalResourceDisplayFrame.HealthBarsContainer.healthBar:SetStatusBarTexture(ns.HpTextures[PlateColorDB.myHPTexture])
		PersonalResourceDisplayFrame.PowerBar:SetStatusBarTexture(ns.HpTextures[PlateColorDB.myHPTexture])
		PersonalResourceDisplayFrame.AlternatePowerBar:SetStatusBarTexture(ns.HpTextures[PlateColorDB.myHPTexture])
	end

	if not PlateColorDB.myHPValue then
		if PersonalResourceDisplayFrame.HealthBarsContainer.healthBar.Text then
			PersonalResourceDisplayFrame.HealthBarsContainer.healthBar.Text:Hide()
		end
		if PersonalResourceDisplayFrame.PowerBar.Text then
			PersonalResourceDisplayFrame.PowerBar.Text:Hide()
		end
		if PersonalResourceDisplayFrame.AlternatePowerBar.Text then
			PersonalResourceDisplayFrame.AlternatePowerBar.Text:Hide()
		end
		return
	end

	local HB = PersonalResourceDisplayFrame.HealthBarsContainer.healthBar
	if not HB.Text then
		HB.Text = HB:CreateFontString(nil, "OVERLAY")
		HB.Text:SetPoint("CENTER", HB, "CENTER", 0, 0)
		HB.Text:SetFontObject("PC_FontOutline")
		HB.Text:SetFontHeight(PlateColorDB.myHPheight*1.2)
		HB.Text:SetSmoothScaling(false)
		HB:HookScript("OnValueChanged", function(self)
			if not self:IsShown() then return end
			if isForever then
				self.Text:SetText(ns.value(UnitHealth("player")))
			else
				local HPPer = UnitHealthPercent("player", true, CurveConstants.ScaleTo100)
				self.Text:SetText(string.format("%d", HPPer))
			end
		end)
	end
	HB.Text:SetShown(true)
	HB.Text:SetFontObject("PC_FontOutline")
	HB.Text:SetFontHeight(PlateColorDB.myHPheight*1.2)
	if isForever then
		HB.Text:SetText(ns.value(UnitHealth("player")))
	else
		local HPPer = UnitHealthPercent("player", true, CurveConstants.ScaleTo100)
		HB.Text:SetText(string.format("%d", HPPer))
	end

	local PB = PersonalResourceDisplayFrame.PowerBar
	if not PB.Text then
		PB.Text = PB:CreateFontString(nil, "OVERLAY")
		PB.Text:SetPoint("CENTER", PB, "CENTER", 0, 0)
		PB.Text:SetFontObject("PC_FontOutline")
		PB.Text:SetFontHeight(PlateColorDB.myHPheight*1.2)
		PB.Text:SetSmoothScaling(false)
		PB:HookScript("OnValueChanged", function(self)
			if not self:IsShown() then return end
			if isForever or UnitPowerType("player") ~= 0 then
				self.Text:SetText(ns.value(self:GetValue()))
			else
				local powerPer = UnitPowerPercent("player", 0, true, CurveConstants.ScaleTo100)
				self.Text:SetText(string.format("%d", powerPer))
			end
		end)
	end
	PB.Text:SetShown(true)
	PB.Text:SetFontObject("PC_FontOutline")
	PB.Text:SetFontHeight(PlateColorDB.myHPheight*1.2)
	if isForever or UnitPowerType("player") ~= 0 then
		PB.Text:SetText(ns.value(PB:GetValue()))
	else
		local powerPer = UnitPowerPercent("player", 0, true, CurveConstants.ScaleTo100)
		PB.Text:SetText(string.format("%d", powerPer))
	end
	local AB = PersonalResourceDisplayFrame.AlternatePowerBar
	if not AB.Text then
		AB.Text = AB:CreateFontString(nil, "OVERLAY")
		AB.Text:SetPoint("CENTER", AB, "CENTER", 0, 0)
		AB.Text:SetFontObject("PC_FontOutline")
		AB.Text:SetFontHeight(PlateColorDB.myHPheight*1.2)
		AB.Text:SetSmoothScaling(false)
		AB:HookScript("OnValueChanged", function(self)
			if not self:IsShown() then return end
			if self.powerName and self.powerName == "STAGGER" then
				local stagger = (UnitStagger and UnitStagger("player")) or 0
				if PlateColorDB.myHPStaggerUseValue then
					self.Text:SetText(ns.value(stagger))
				else
					local maxHealth = UnitHealthMax("player") or 1
					self.Text:SetText(string.format("%d", maxHealth > 0 and (stagger / maxHealth * 100) or 0))
				end
			elseif self.powerName == "MANA" then
				if isForever then
					self.Text:SetText(ns.value(self:GetValue()))
				else
					local powerPer = UnitPowerPercent("player", 0, true, CurveConstants.ScaleTo100)
					self.Text:SetText(string.format("%d", powerPer))
				end
			elseif self.powerName then
				self.Text:SetText(string.format("%d",self:GetValue()))
			end
		end)
	end
	AB.Text:SetShown(true)
	AB.Text:SetFontObject("PC_FontOutline")
	AB.Text:SetFontHeight(PlateColorDB.myHPheight*1.2)
	if AB.powerName and AB.powerName == "STAGGER" then
		local stagger = (UnitStagger and UnitStagger("player")) or 0
		local maxHealth = UnitHealthMax("player") or 1
		if PlateColorDB.myHPStaggerUseValue then
			AB.Text:SetText(ns.value(stagger))
		else
			AB.Text:SetText(string.format("%d", maxHealth > 0 and (stagger / maxHealth * 100) or 0))
		end
	elseif AB.powerName == "MANA" and isForever then
		AB.Text:SetText(ns.value(AB:GetValue()))
	elseif AB.powerName then
		AB.Text:SetText(string.format("%d",AB:GetValue()))
	end
	
end

-- 额外资源
local classr, classg, classb = RAID_CLASS_COLORS[select(2, UnitClass("player"))]:GetRGBA()
local NewPowerBar

function ns.AddNewPowerBar()
	if not PlateColorDB.myHPSetup then return end
	if GetCVar("nameplateShowSelf") == "0" then 
		if NewPowerBar then NewPowerBar:Hide() end
		return
	end
	-- 正式服德鲁伊不显示备用资源条（正式服猫/熊形态不显示蓝条）；无限服保留蓝条随形态显示
	local _,classname = UnitClass("player")
	local AB = PersonalResourceDisplayFrame.AlternatePowerBar
	if classname == "DRUID" then
		if isForever then
			-- 无限服：猫/熊形态（主资源不是法力）显示蓝条；精简2行模式隐藏蓝条以保持两行布局
			if PlateColorDB.myHPShowMode ~= 2 and UnitPowerType("player") ~= 0 then
				AB:Show()
			else
				AB:Hide()
			end
		else
			AB:Hide()
		end
	end

	-- 创建父框架
	if not NewPowerBar then
		PersonalResourceDisplayFrame.NewPowerBar = CreateFrame("Frame", nil, PersonalResourceDisplayFrame)
		NewPowerBar = PersonalResourceDisplayFrame.NewPowerBar
	end
	NewPowerBar:SetSize(PlateColorDB.myHPwidth, PlateColorDB.myHPheight)

	-- 中间显示当前资源数量的文本（放在高层级容器里，避免被资源条挡住）
	if not NewPowerBar.TextFrame then
		NewPowerBar.TextFrame = CreateFrame("Frame", nil, NewPowerBar)
		NewPowerBar.TextFrame:SetAllPoints(NewPowerBar)
		-- 资源条是 NewPowerBar 的子框架（level = 父级 + 1），这里要更高
		NewPowerBar.TextFrame:SetFrameLevel(NewPowerBar:GetFrameLevel() + 5)
		NewPowerBar.Text = NewPowerBar.TextFrame:CreateFontString(nil, "OVERLAY")
		NewPowerBar.Text:SetPoint("CENTER", NewPowerBar.TextFrame, "CENTER", 0, 0)
		NewPowerBar.Text:SetFontObject("PC_FontOutline")
		NewPowerBar.Text:SetSmoothScaling(false)
	end
	NewPowerBar.Text:SetFontHeight(PlateColorDB.myHPheight*1.3)
	NewPowerBar.Text:SetText("")
	NewPowerBar.lastText = nil
	-- 跟随“额外资源数值”开关
	NewPowerBar.Text:SetShown(PlateColorDB.myHPExtraValue and true or false)

	-- 统一设置个人资源每个条位置
	local AA = PersonalResourceDisplayFrame
	local HB = PersonalResourceDisplayFrame.HealthBarsContainer
	local PB = PersonalResourceDisplayFrame.PowerBar
	local classFrame = PersonalResourceDisplayFrame.classFrame
	local NB = (classFrame and classFrame:IsShown()) and classFrame or nil
	HB:ClearAllPoints()
	HB:SetPoint("TOP", AA, "TOP", 0, -4)
	PB:ClearAllPoints()
	PB:SetPoint("TOP", HB, "BOTTOM", 0, 0)
	NewPowerBar:ClearAllPoints()
	if PlateColorDB.myHPShowMode == 2 then
		if AB:IsShown() and (NB and NB:IsShown()) then
			HB:Hide()
			PB:Hide()
			AB:ClearAllPoints()
			AB:SetPoint("TOP",PB,"TOP",0,0)
			NewPowerBar:SetPoint("BOTTOMLEFT", PB, "TOPLEFT", -1, 1)
		elseif AB:IsShown() or (NB and NB:IsShown()) then
			HB:Hide()
			PB:Show()
			NewPowerBar:SetPoint("BOTTOMLEFT", PB, "TOPLEFT", -1, 1)
			AB:ClearAllPoints()
			AB:SetPoint("BOTTOM",PB,"TOP",0,0)
		else
			HB:Show()
			PB:Show()
			AB:ClearAllPoints()
			AB:SetPoint("TOP",PB,"BOTTOM",0,0)
		end
	elseif PlateColorDB.myHPShowMode == 1 then
		HB:Show()
		PB:Show()
		AB:ClearAllPoints()
		AB:SetPoint("TOP",PB,"BOTTOM",0,0)
		NewPowerBar:SetPoint("TOPLEFT", AB:IsShown() and AB or PB, "BOTTOMLEFT", -1, -1)
	elseif PlateColorDB.myHPShowMode == 0 then
		-- 原版模式：恢复默认布局，隐藏新版资源条
		if NewPowerBar then NewPowerBar:Hide() end
		HB:Show()
		PB:Show()
		--AB不用显示,因为从始至终没有隐藏过,会导致德鲁伊的能量条显示异常
		AB:ClearAllPoints()
		AB:SetPoint("TOP", PB, "BOTTOM", 0, 0)
		if classFrame then
			classFrame:ClearAllPoints()
			classFrame:SetPoint("CENTER", PersonalResourceDisplayFrame.ClassFrameContainer, "CENTER")
		end
		return
	end
	NewPowerBar:SetShown(classFrame and classFrame:IsShown())
	if not classFrame then return end
	classFrame:SetPoint("TOP",0,-800000)

	-- 获取最大能量值
	local color = PlateColorDB.newClassBarSetColor and PlateColorDB.newClassBarColor or {r = classr, g = classg, b = classb}
	local r, g, b = color.r, color.g, color.b
	local classID = select(3, UnitClass("player"))
	local maxPower = (classID == 6) and UnitPowerMax("player", 5) or (classFrame.powerType and UnitPowerMax("player", classFrame.powerType) or 0)
	if not maxPower or maxPower == 0 then return end

	-- 创建或更新资源点框架
	local chargeWidth = (PlateColorDB.myHPwidth - 2 * (maxPower - 1)) / maxPower
	for i = 1, maxPower do
		if not NewPowerBar[i] then
			NewPowerBar[i] = CreateFrame("StatusBar", nil, NewPowerBar)
			NewPowerBar[i].bgTexture = NewPowerBar[i]:CreateTexture(nil, "BACKGROUND")
			NewPowerBar[i].bgTexture:SetAllPoints()
			--NewPowerBar[i].bgTexture:SetTexture(130937)
			NewPowerBar[i].bgTexture:SetColorTexture(0, 0, 0, 0.4)
			NewPowerBar[i].shadow = CreateFrame("Frame", nil, NewPowerBar[i], "BackdropTemplate")
			NewPowerBar[i].shadow:SetFrameLevel(0)
			NewPowerBar[i].shadow:SetPoint("TOPLEFT", -1, 1)
			NewPowerBar[i].shadow:SetPoint("BOTTOMRIGHT", 1, -1)
			NewPowerBar[i].shadow:SetBackdrop({edgeFile = 'Interface\\Buttons\\WHITE8x8',edgeSize = 1})
			NewPowerBar[i].shadow:SetBackdropBorderColor(0, 0, 0, 0.8)
		end
		NewPowerBar[i]:SetStatusBarTexture(ns.HpTextures[PlateColorDB.myHPTexture] or "Interface/TargetingFrame/UI-StatusBar")
		NewPowerBar[i]:SetStatusBarColor(r, g, b, 1)
		NewPowerBar[i]:Show()
		NewPowerBar[i]:SetSize(chargeWidth, PlateColorDB.myHPheight)
	end
	
	-- 根据职业设置更新逻辑（先清掉上一次 setup 留下的脚本/事件，避免分支切换后互相覆盖）
	NewPowerBar:SetScript("OnUpdate", nil)
	NewPowerBar:SetScript("OnEvent", nil)
	NewPowerBar:UnregisterAllEvents()
	if classID == 6 then
		-- 死亡骑士：符文冷却处理
		for i = 1, maxPower do
			if not NewPowerBar[i].UpdateRun then
				NewPowerBar[i].UpdateRun = true
				NewPowerBar[i]:SetScript("OnUpdate", function(self)
					if not NewPowerBar:IsShown() then return end
					local start, duration, runeReady = GetRuneCooldown(i)
					if runeReady then
						self:SetMinMaxValues(0, 1)
						self:SetValue(1)
						self:SetStatusBarColor(r, g, b, 1)
					elseif start and duration and duration > 0 then
						self:SetMinMaxValues(start, start + duration)
						self:SetValue(GetTime())
						self:SetStatusBarColor(1, 0.7, 0, 1)
					end
				end)
			end
		end
		-- 符文排序函数
		local function UpdateRuneOrder()
			if not NewPowerBar or not NewPowerBar:IsShown() then return end
			local indices = {}
			for i = 1, maxPower do
				if NewPowerBar[i] then
					NewPowerBar[i]:ClearAllPoints()
					indices[#indices + 1] = i
				end
			end
			table.sort(indices, function(a, b)
				local aReady = select(3, GetRuneCooldown(a))
				local bReady = select(3, GetRuneCooldown(b))
				if aReady ~= bReady then return aReady end
				return (select(1, GetRuneCooldown(a)) or 0) < (select(1, GetRuneCooldown(b)) or 0)
			end)
			for idx, i in ipairs(indices) do
				if idx == 1 then
					NewPowerBar[i]:SetPoint("LEFT", NewPowerBar, "LEFT", 1, 0)
				else
					NewPowerBar[i]:SetPoint("LEFT", NewPowerBar[indices[idx-1]], "RIGHT", 2, 0)
				end
			end
		end
		
		-- 中间显示已就绪的符文数量
		local function UpdateRuneText()
			if not NewPowerBar:IsShown() then return end
			local ready = 0
			for i = 1, maxPower do
				if select(3, GetRuneCooldown(i)) then ready = ready + 1 end
			end
			NewPowerBar.Text:SetText(tostring(ready))
		end

		UpdateRuneOrder()
		UpdateRuneText()
		NewPowerBar:RegisterEvent("RUNE_POWER_UPDATE")
		NewPowerBar:SetScript("OnEvent", function()
			if not NewPowerBar:IsShown() then return end
			UpdateRuneOrder()
			UpdateRuneText()
		end)
		
	elseif C_SpellBook.IsSpellKnown(470347) then
		-- 潜行者「超荷充能」：没有连击点 = 青蓝色 50%，有连击点 = 蓝色 100%
		for i = 1, maxPower do
			NewPowerBar[i]:SetMinMaxValues(0, 1)
			NewPowerBar[i]:SetPoint("LEFT", i == 1 and NewPowerBar or NewPowerBar[i-1], i == 1 and "LEFT" or "RIGHT", i == 1 and 1 or 2, 0)
		end
		local function UpdateChargedPoints()
			if not NewPowerBar:IsShown() then return end
			local cf = PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.classFrame
			if not cf or not cf:IsShown() or not cf.powerType then return end
			local power = UnitPower("player", cf.powerType, true)
			local maxPoints = UnitPowerMax("player", cf.powerType)
			if not power or ns.MM(power) or not maxPoints or ns.MM(maxPoints) then return end
			local charged = GetUnitChargedPowerPoints("player")
			if charged and ns.MM(charged) then charged = nil end
			for i = 1, maxPoints do
				local point = NewPowerBar[i]
				if point then
					-- 判断第 i 个连击点是否被充能
					local isCharged = false
					if charged then
						for _, v in ipairs(charged) do
							if not issecretvalue(v) and v == i then
								isCharged = true
								break
							end
						end
					end
					if isCharged then
						-- 充能点：没有连击点 = 青蓝色 50%，有连击点 = 蓝色 100%
						point:SetValue(1)
						if power >= i then
							point:SetStatusBarColor(0, 0.5, 1, 1)
						else
							point:SetStatusBarColor(0, 1, 1, 0.5)
						end
					else
						local fill = power - (i - 1)
						if fill >= 1 then
							point:SetValue(1)
							point:SetStatusBarColor(r, g, b, 1)
						elseif fill > 0 then
							point:SetValue(fill)
							point:SetStatusBarColor(1, 0.7, 0, 1)
						else
							point:SetValue(0)
							point:SetStatusBarColor(0, 0, 0, 0)
						end
					end
				end
			end
			-- 中间显示当前连击点数量（全舍）
			local text = tostring(math.floor(power))
			if NewPowerBar.lastText ~= text then
				NewPowerBar.lastText = text
				NewPowerBar.Text:SetText(text)
			end
		end
		NewPowerBar:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
		NewPowerBar:RegisterUnitEvent("UNIT_POWER_POINT_CHARGE", "player")
		NewPowerBar:RegisterUnitEvent("UNIT_MAXPOWER", "player")
		NewPowerBar:SetScript("OnEvent", function()
			UpdateChargedPoints()
		end)
		UpdateChargedPoints()
		
	elseif classFrame.powerType then
		-- 其他职业：统一设置位置
		for i = 1, maxPower do
			NewPowerBar[i]:SetMinMaxValues(0, 1)
			NewPowerBar[i]:SetPoint("LEFT", i == 1 and NewPowerBar or NewPowerBar[i-1], i == 1 and "LEFT" or "RIGHT", i == 1 and 1 or 2, 0)
		end
		-- 统一用 OnUpdate 更新
		NewPowerBar:SetScript("OnUpdate", function()
			if not NewPowerBar:IsShown() then return end
			local cf = PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.classFrame
			if not cf or not cf:IsShown() or not cf.powerType then return end
			local power = UnitPower("player", cf.powerType, true)
			local maxPower = UnitPowerMax("player", cf.powerType)
			local displayMod = (UnitPowerDisplayMod and UnitPowerDisplayMod(cf.powerType)) or 1
			if not power or ns.MM(power) or not maxPower or ns.MM(maxPower) or not displayMod or ns.MM(displayMod) then return end
			if displayMod == 0 then displayMod = 1 end
			if cf.powerType == 19 then
				local partial = (UnitPartialPower("player", 19) or 0) / 1000.0
				power = power + partial
			end
			power = power / displayMod
			-- 统一更新所有资源点（每段 0-1 填充）
			for i = 1, maxPower do
				if NewPowerBar[i] then
					local shardStart, shardEnd = i - 1, i
					if power >= shardEnd then
						NewPowerBar[i]:SetValue(1)
						NewPowerBar[i]:SetStatusBarColor(r, g, b, 1)
					elseif power > shardStart then
						NewPowerBar[i]:SetValue(power - shardStart)
						NewPowerBar[i]:SetStatusBarColor(1, 0.7, 0, 1)
					else
						NewPowerBar[i]:SetValue(0)
						NewPowerBar[i]:SetStatusBarColor(0, 0, 0, 0)
					end
				end
			end
			-- 中间显示当前资源数量（全舍，直接丢弃小数）
			local text = tostring(math.floor(power))
			if NewPowerBar.lastText ~= text then
				NewPowerBar.lastText = text
				NewPowerBar.Text:SetText(text)
			end
		end)
	end
	
	-- 隐藏超出范围的框架
	for i = maxPower + 1, 10 do
		if NewPowerBar[i] then NewPowerBar[i]:Hide() end
	end
end

function ns.AllmyPowerBar()
	ns.SetPersonalTexture()
	ns.AddNewPowerBar()
end
ns.event("PLAYER_ENTERING_WORLD", function()
	--龙人测试初次登录不加延迟显示少一个?
	C_Timer.After(1, function()
		ns.AllmyPowerBar()
	end)
	if not PersonalResourceDisplayFrame then return end
	if PersonalResourceDisplayFrame.classFrame and PersonalResourceDisplayFrame.classFrame.Setup then
		ns.hook(PersonalResourceDisplayFrame.classFrame, "Setup", function()
			ns.AddNewPowerBar()
		end)
	end
	ns.hook(PersonalResourceDisplayFrame, "UpdateAdditionalBarAnchors", function()
		ns.AddNewPowerBar()
	end)
	ns.hook(PersonalResourceDisplayFrame, "SetupPowerBar", function()
		ns.AddNewPowerBar()
	end)
end)

ns.hookcvar("nameplateShowSelf", ns.AllmyPowerBar)

ns.event("TRAIT_CONFIG_UPDATED", ns.AddNewPowerBar)

if isForever then
	-- 无限服：德鲁伊变形后蓝条显隐变化，按新形态重新排布
	ns.event("UPDATE_SHAPESHIFT_FORM", function()
		if select(2, UnitClass("player")) == "DRUID" then
			ns.AddNewPowerBar()
		end
	end)
end

ns.hook(EditModeManagerFrame, "OnSystemPositionChange", function(edit,self)
	if not PlateColorDB.myHPEdit then return end
	if not self then return end
	if self ~= PersonalResourceDisplayFrame then return end
	if InCombatLockdown() then return end

	local bottom = self:GetBottom()
	local height = self:GetHeight() or 0
	-- 用框体 CENTER 锚到 UIParent 底部水平中心，保证水平居中（不依赖框体宽度）
	local Y = bottom + height / 2
	self:ClearAllPoints()
	self:SetPoint("CENTER", UIParent, "BOTTOM", 0, Y)
	if EditModeManagerFrame and EditModeManagerFrame.UpdateSystemAnchorInfo then
		-- UpdateSystemAnchorInfo 会读取当前 SetPoint 的值并更新到 layoutInfo 缓存中
		local hasChanged = EditModeManagerFrame:UpdateSystemAnchorInfo(self)
		if hasChanged then
			-- 标记当前框体有变动，使编辑模式界面的“保存”按钮亮起
			if self.SetHasActiveChanges then
				self:SetHasActiveChanges(true)
			end
			-- 通知管理器检查整体状态
			EditModeManagerFrame:CheckForSystemActiveChanges()
		end
	end
end)