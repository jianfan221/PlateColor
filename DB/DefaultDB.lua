local addonName,ns = ...

ns.Defaults = {
	myVersion = 0,
	BlizzCvar = {},				--暴雪姓名板 CVar 备份（记录/恢复这些 CVar 的取值）
	HitTestShow = false,		--显示点击范围
	HitWidth = 5,				--点击范围宽度
	HitHeight = 12,				--点击范围顶部
	HitBottom = 0,				--点击范围底部
	
	whiteName = false,			--白色名字
	nameOUTLINE = true,			--名字描边
	namePoint = 1,				--名字位置
	nameVoffset = 0,			--名字垂直偏移
	nameScale = 14,				--名字大小
	
	hpbarTexture = "PC-White",	--血条材质选择
	hpbgAlpha = 0.55,			--血条背景透明度
	hpBorderTexture = "1px",	--血条边框材质选择
	borderColor = {r=0, g=0, b=0, a=1},--边框颜色
	hpWidht = 25,				--血条宽度
	hpHeight = 14,				--血条高度
	
	castTexture = "PC-White",	--施法条材质选择
	castIconBig = false,		--施法图标大型
	castIconEdge = true,		--施法图标裁剪描边
	castBarHeight = 18,			--施法条高度
	castPoint = 2,				--施法名称位置
	castTime = true,			--施法剩余时间
	castTextScale = 11,			--施法条文本大小
	castTargetName = true,		--显示施法目标名字(施法时显示,玩家单位始终显示)
	castTargetPoint = 4,		--施法目标名字位置
	castTargetScale = 22,		--施法目标名字大小
	castTargetPlayerAlways = true,	--始终显示玩家目标(玩家姓名板常驻显示当前目标)
	castTargetAlways = false,	--始终显示姓名版目标(常驻显示单位当前目标)
	nointerrupcolor = {r=0.6, g=0.6, b=0.6},    --不可打断颜色
	castcolor = {r=0.9, g=0.9, b=0},         --读条颜色
	channelcolor = {r=0, g=1, b=0},            --引导颜色
	
	onlyNameNpc = true,                     --友方NPC名字模式

	helpNameScale = 15,                     --友方名字大小
	showGuildName = false,		--显示公会名称
	
	hpValue = false,			--生命值数值
	hpPercent = true,			--生命值百分比
	Abbconfig = 3,				--数值单位
	delimiter = "( )",			--数值百分比分隔符
	HpTextPoint = 3,			--生命值文本位置
	HpTextVoffset = 0,			--生命值文本垂直偏移
	HpTextHoffset = 0,			--生命值文本水平偏移
	HpTextScale1 = 13,			--生命值文本尺寸

	auraText1 = 1,				--光环冷却时间文本尺寸
	auraIconEdge = true,		--光环图标裁剪描边（裁掉图标自带的白边圆角铺满 + 1px 黑描边，改后需重载）
	hideAuraTooltip = true,		--隐藏光环鼠标提示
	auraTopScale = 1,			--上方减益光环尺寸
	auraTopEnable = true,		--姓名板上方自定义减益容器
	auraTopSingle = true,		--血之疫病仅显示一个（关闭后按普通减益显示多个）
	topDotList = {},			--姓名板上方 topMine 组监控的 dot 列表（{ [法术ID] = { name=..., show=true } }）
	auraLEnable = true,			--左侧增益光环
	auraLDispelOnly = false,	--仅显示队伍可驱散（仅显示队伍/团队可驱散的光环）
	auraLScale = 1.5,			--左侧增益光环尺寸
	auraREnable = true,			--右侧控制光环
	auraRTaunt = true,			--右侧控制光环显示嘲讽（玩家嘲讽怪物后目标身上的 Taunt 光环）
	auraRScale = 1.5,			--右侧控制光环尺寸
	rightDotList = {},			--右侧额外监控/隐藏的减益列表（{ [法术ID] = { name=..., show=true, hide=false } }）

	mydotlist = {},				--光环染色监控的 debuff 列表（在场即血条变色）
	mydotcolor1 = {r=1, g=0.35, b=0.75, a=1},	--血条染色颜色（mydotlist 里 bar=true 的法术在场时血条染此色）
	mydotcolor2 = {r=0, g=0, b=1, a=1},	--MM 染色颜色（mydotlist 里 mm=true 的法术在场时 MM 染此色）
	doubledotlist = {},				--双dot染色列表（两个 dot 同时存在才变色），键 = 专精..dot1..dot2
	doubledotcolor1 = {r=1, g=1, b=1, a=1},	--双dot血条染色颜色（doubledotlist 记录命中时血条染此色，默认白色）

	markScale = 1.2,				--标记尺寸
	markHoffset = 0,			--标记水平偏移
	markVoffset = 0,			--标记垂直偏移
	
	myHPSetup = true,			--启用个人资源设置
	myHPShowMode = 2,			--额外资源显示模式(0=暴雪原版,1=新版资源条,2=精简模式)
	myHPValue = true,			--个人资源数值显示
	myHPExtraValue = true,		--额外资源数值显示
	myHPStaggerUseValue = false,    --武僧酒池显示数值（默认百分比）
	myHPEdit = true,			--编辑模式自动居中
	myHPwidth = 200,			--个人资源宽度
	myHPheight = 15,			--个人资源高度
	myHPTexture = "PC-White",	--个人资源血条材质
	myHPForeverMage = true,		--无限服：法师奥术充能格子
	newClassBarSetColor = false,	--新版资源条自定义颜色开关
	newClassBarColor = {r=1, g=1, b=1},	--新版资源条自定义颜色
	
	allColor = {r=1, g=0, b=0}, 		--全局颜色
	threatUse = 2,				--颜色作用于
	noThreatColor = {r=1, g=0, b=0},	--无仇恨
	highThreatColor = {r=1, g=0.5, b=0},--高仇恨
	myThreatColor = {r=0.3, g=0, b=0.6},--仇恨是你
	lowThreatColor = {r=0.2, g=0.3, b=0.6},--仇恨降低
	TankthreatUse = 2,			--颜色作用于
	TANKnoThreatColor = {r=1, g=0, b=0},--T无仇恨
	TANKhighThreatColor = {r=1, g=0.5, b=0},--T高仇恨
	TANKmyhreatColor = {r=0.3, g=0, b=0.6},--T仇恨是你
	TANKlowThreatColor = {r=0.2, g=0.3, b=0.6},--T仇恨降低
	
	arrowPoint = 3,				--箭头显示方式
	arrowTexture = "EthricArrow2",--箭头材质
	arrowColor = {r=1, g=1, b=1},--箭头颜色
	arrowScale = 20,			--箭头尺寸
	arrowHoffset = 0,			--箭头水平偏移
	
	
	Slayline = true,			--斩杀线
	SlaylineColor = {r=1,g=1,b=1},--斩杀线颜色
	SlayHp = true,				--斩杀血条变色
	SlayHpColor = {r= 1,g=0,b=1},--斩杀血条颜色
	myTarget = true,					--当前目标变色
	myTargetColor = {r=0, g=1, b=1},	--当前目标颜色
	myFocus = false,					--焦点变色
	myFocusColor = {r=1, g=0.7, b=0.8},	--焦点颜色
	mGlow = true,				--鼠标指向边框变色
	mGlowColor = {r=0, g=1, b=1},--鼠标指向边框颜色
	focusTexture = true,		--焦点斜线材质
	
	allNpAlpha = 1,				--姓名版透明度
	
	questMark = true,			--显示任务标志
	levelText = true,			--等级文本
	absorbText = true,			--吸收盾文本
	
	
	UseNpc = 1,					--NPC颜色作用于
	NpcLv1 = true,				--等级>1
	NpcLv1Color = {r=1, g=0, b=1},--等级>1斩杀颜色
	NpcLv2 = true,				--等级>2
	NpcLv2Color = {r=1, g=0, b=1},--等级>2斩杀颜色
	Npckick = true,				--可打断NPC
	NpckickColor = {r=0,g=0, b=1},--可打断NPC颜色
	NpcSukick = true,			--可能是可打断NPC
	NpcSukickColor = {r=0,g=1, b=1},-- 可能是可打断NPC颜色
	NpcNokick = true,			--不可打断NPC
	NpcNokickColor = {r=0,g=1, b=1},--不可打断NPC颜色

	setFocusMod = 1,			--设置焦点快捷键
	setFocusIcon = 0,			--设置焦点时自动标记
	sendFocusIcon = true,		--就位确认时通报焦点标记至小队

}

----------配置加载---------
local loadFrame = CreateFrame("FRAME"); 
loadFrame:RegisterEvent("ADDON_LOADED"); 
loadFrame:RegisterEvent("PLAYER_LOGOUT"); 
loadFrame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 ~= "PlateColor" then return end
	if type(PlateColorDB) ~= "table" then PlateColorDB = {} end
	for i, j in pairs(ns.Defaults) do
		if type(j) == "table" then
			if PlateColorDB[i] == nil then PlateColorDB[i] = {} end
			for k, v in pairs(j) do
				if type(k) ~= "number" and PlateColorDB[i][k] == nil then --不是颜色表
					PlateColorDB[i][k] = v
				end
			end
		else
			if PlateColorDB[i] == nil then PlateColorDB[i] = j end
		end
	end	

	for key, value in pairs(PlateColorDB) do
		if ns.Defaults[key] == nil then--如果没有这个键，说明是多余的，删除它
			PlateColorDB[key] = nil
		end
	end

	-- ADDON_LOADED 后保存变量已就绪，把实时 DB 引用挂到 ns（同 AddUI/AddUIDB.lua 的 ns.DB = AddUIDB）
	ns.DB = PlateColorDB
end)
