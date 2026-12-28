local _, ns = ...

-- 施法目标名字:自建 FontString 挂在血条上(不改动暴雪的 CastTargetNameText,用它的 CVar 关掉暴雪自带的显示)
-- 不走事件:每 0.2 秒扫一次当前姓名板,刷新文本与显隐

-- 禁用暴雪自带的施法目标名字:关掉它自己的 CVar 位(nameplateCastBarDisplay 的 SpellTarget 位)
-- 不能改写 NamePlateCastingBarMixin 的方法:改暴雪共享 mixin 表会把整张表标成本插件污染,
-- 之后施法条实例方法都带污染,执行时连带 CompactUnitFrame 里的秘密值比较报错
local function DisableBlizzardCastTargetName()
	if not C_CVar.GetCVar("nameplateCastBarDisplay") then return end
	if ns.GetCVar("nameplateCastBarDisplay", Enum.NamePlateCastBarDisplay.SpellTarget) then
		ns.SetCVar("nameplateCastBarDisplay", Enum.NamePlateCastBarDisplay.SpellTarget, false)
	end
end

-- 该 CVar 被改动(或被插件的 CVar 备份恢复)时再关回去
ns.hookcvar("nameplateCastBarDisplay", DisableBlizzardCastTargetName)
ns.event("PLAYER_ENTERING_WORLD", function()
	C_Timer.After(0, DisableBlizzardCastTargetName)
end)

local scanTicker

-- 秘密值注意:UnitName / UnitClassBase / UnitSpellTargetClass 都可能返回秘密值,
-- 只能做 == nil / ~= nil 判断,不能用于 and/or 真假判断;非 nil 直接喂接收秘密值的 API
local function GetClassColorRGB(classFilename)
	if classFilename == nil then return 1, 1, 1 end
	local color = C_ClassColor.GetClassColor(classFilename)
	if color == nil then return 1, 1, 1 end
	return color.r, color.g, color.b
end


-- 刷新单个姓名板的施法目标文本
local function UpdateCastTargetText(unitFrame)
	if not unitFrame or not unitFrame.unit then return end
	local text = unitFrame.PCCastTargetText
	if not text then return end
	if not PlateColorDB.castTargetName then
		if text:IsShown() then text:Hide() end
		return
	end
	-- 文本挂在血条上,血条被藏(友方玩家仅名字/友方NPC名字/简介模式)时反正看不到,直接跳过不算名字
	local healthBar = unitFrame.HealthBarsContainer.healthBar
	if not healthBar:IsShown() then
		if text:IsShown() then text:Hide() end
		return
	end
	local castBar = ns.GetCastBar(unitFrame)
	-- 常驻模式:勾选"始终显示姓名版目标"或"始终显示玩家目标"时的玩家单位,不跟施法条显隐
	local alwaysShow = PlateColorDB.castTargetAlways
		or (PlateColorDB.castTargetPlayerAlways and unitFrame:IsPlayer())
	if not (alwaysShow or (castBar and castBar:IsShown())) then
		if text:IsShown() then text:Hide() end
		return
	end
	local unit = unitFrame.unit
	local name
	local r, g, b = 1, 1, 1
	-- 只有"施法时才显示"用施法目标:施法目标是施法开始那一刻锁定的,目标中途切换不会变
	-- 常驻模式显示的是单位当前目标,目标一变下一轮扫描就跟上
	if not alwaysShow and UnitShouldDisplaySpellTargetName(unit) then
		-- 施法中且法术有目标:用引擎锁定的施法目标(与暴雪 CastTargetNameText 同一来源),职业色同暴雪
		name = UnitSpellTargetName(unit)
		r, g, b = GetClassColorRGB(UnitSpellTargetClass(unit))
	else
		-- 常驻模式 / 非施法 / 法术无目标:单位当前目标(玩家职业色,其它按阵营色)
		local target = unit .. "target"
		name = UnitName(target)
		if UnitIsPlayer(target) then
			r, g, b = GetClassColorRGB(UnitClassBase(target))
		else
			local reaction = UnitReaction(target, "player")
			if reaction ~= nil then
				local color = FACTION_BAR_COLORS[reaction]
				if color ~= nil then
					r, g, b = color.r, color.g, color.b
				end
			end
		end
	end
	if name ~= nil then
		text:SetText(name)
	else
		text:SetText("")
	end
	text:SetVertexColor(r, g, b)
	text:Show()
end

local function SweepCastTargets()
	if not PlateColorDB.castTargetName then return end
	for _, namePlate in ipairs(C_NamePlate.GetNamePlates()) do
		local unitFrame = namePlate.UnitFrame
		if unitFrame then
			UpdateCastTargetText(unitFrame)
		end
	end
end

local function SetScanningEnabled(enabled)
	if enabled then
		if not scanTicker then
			scanTicker = C_Timer.NewTicker(0.2, SweepCastTargets)
		end
	elseif scanTicker then
		scanTicker:Cancel()
		scanTicker = nil
	end
end

-- 按 castTargetPoint 位置摆到血条/施法条旁(沿用原来的四处位置),由 ns.SetPoints 调用
function ns.UpdateCastTargetName(unitFrame, castTargetScales)
	local castBar = ns.GetCastBar(unitFrame)
	if not castBar then return end
	local healthBar = unitFrame.HealthBarsContainer.healthBar
	local holder = unitFrame.PCCastTargetHolder
	if not holder then
		-- 独立容器抬高 frameLevel:压过血条上其它元素和施法条(暴雪 castBar 是 100 层)
		holder = CreateFrame("Frame", nil, healthBar)
		holder:SetAllPoints(healthBar)
		unitFrame.PCCastTargetHolder = holder
		unitFrame.PCCastTargetText = holder:CreateFontString(nil, "OVERLAY")
	end
	holder:SetFrameLevel(math.max((healthBar:GetFrameLevel() or 0) + 5, (castBar:GetFrameLevel() or 0) + 1))

	local text = unitFrame.PCCastTargetText
	text:SetFontObject("PC_FontOutline")
	text:SetFontHeight(castTargetScales)
	text:SetSmoothScaling(false)
	text:SetJustifyH("RIGHT")
	text:ClearAllPoints()
	if PlateColorDB.castTargetPoint == 1 then--右侧内部
		PixelUtil.SetPoint(text, "RIGHT", castBar, "RIGHT", 1, -1)
	elseif PlateColorDB.castTargetPoint == 2 then--右侧外部
		PixelUtil.SetPoint(text, "BOTTOMLEFT", castBar, "BOTTOMRIGHT", 1, -1)
	elseif PlateColorDB.castTargetPoint == 3 then--右侧中
		PixelUtil.SetPoint(text, "LEFT", healthBar, "RIGHT", 1, -1)
	elseif PlateColorDB.castTargetPoint == 4 then--右上
		PixelUtil.SetPoint(text, "BOTTOMLEFT", healthBar, "TOPRIGHT", -8, -1)
	end

	SetScanningEnabled(PlateColorDB.castTargetName and true or false)
	UpdateCastTargetText(unitFrame)
end
