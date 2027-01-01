#include "preprocessor.j"
#define GetHeroSKillIndexBySlot(heroIndex, slot) ( ( heroIndex - 1 ) * 4 ) + slot

#define DETarget Event.DamageTarget[Event.INDEX]
#define DESource Event.DamageSource[Event.INDEX]
#define DEDamage Event.EventDamage[Event.INDEX]

#define UEDyingUnit   Event.GetTriggerUnit()
#define UEKillingUnit Event.KillingUnit[Event.INDEX]


globals
	location ScourgeMidMeleeSpawnLocatio   = null
	location ScourgeTopMeleeSpawnLocatio   = null
	location ScourgeBotMeleeSpawnLocatio   = null
	location ScourgeBotRangedSpawnLocatio  = null
	location ScourgeMidRangedSpawnLocatio  = null
	location ScourgeTopRangedSpawnLocatio  = null
	location SentinelMidMeleeSpawnLocatio  = null
	location SentinelBotMeleeSpawnLocatio  = null
	location SentinelTopMeleeSpawnLocatio  = null
	location SentinelMidRangedSpawnLocatio = null
	location SentinelBotRangedSpawnLocatio = null
	location SentinelTopRangedSpawnLocatio = null
endglobals

globals
	constant real MAX_UNIT_COLLISION = 197.
	group			TempGroup = CreateGroup()
	boolean			IsReplayMode	= false
	// Japi常量

	player  LocalPlayer = null
	integer LocalPlayerId

	// 模型路径
	constant integer UNIT_STRING_MODEL_PATH = 13
	// 大头像模型路径
	constant integer UNIT_STRING_MODEL_PORTRAIT_PATH = 14
	// 模型缩放
	constant integer UNIT_REAL_MODEL_SCALE = 0x2c

	// abilitys
	constant integer ABILITY_DATA_TARGS             = 100 // integer
	constant integer ABILITY_DATA_CAST              = 101 // real
	constant integer ABILITY_DATA_DUR               = 102 // real
	constant integer ABILITY_DATA_HERODUR           = 103 // real
	constant integer ABILITY_DATA_COST              = 104 // integer
	constant integer ABILITY_DATA_COOL              = 105 // real
	constant integer ABILITY_DATA_AREA              = 106 // real
	constant integer ABILITY_DATA_RNG               = 107 // real
	constant integer ABILITY_DATA_DATA_A            = 108 // real
	constant integer ABILITY_DATA_DATA_B            = 109 // real
	constant integer ABILITY_DATA_DATA_C            = 110 // real
	constant integer ABILITY_DATA_DATA_D            = 111 // real
	constant integer ABILITY_DATA_DATA_E            = 112 // real
	constant integer ABILITY_DATA_DATA_F            = 113 // real
	constant integer ABILITY_DATA_DATA_G            = 114 // real
	constant integer ABILITY_DATA_DATA_H            = 115 // real
	constant integer ABILITY_DATA_DATA_I            = 116 // real
	constant integer ABILITY_DATA_UNITID            = 117 // integer

	constant integer ABILITY_DATA_HOTKEY = 200 // integer
    constant integer ABILITY_DATA_UNHOTKEY = 201 // integer
    constant integer ABILITY_DATA_RESEARCH_HOTKEY = 202 // integer
    constant integer ABILITY_DATA_RESEARCH_TIP      = 214 // string
    constant integer ABILITY_DATA_TIP = 215 // string

	// 单位常量
	constant unitstate UNIT_STATE_TYPE = ConvertUnitState(0x61)	//作为目标类型
	// 全伤害范围
	constant unitstate UNIT_STATE_ATTACK1_RANGE = ConvertUnitState(0x16)
	// 单位护甲
	constant unitstate UNIT_STATE_ARMOR = ConvertUnitState(0x20)
	// 基础伤害
	constant unitstate UNIT_STATE_ATTACK1_DAMAGE_BASE = ConvertUnitState(0x12)
	// 额外伤害
	constant unitstate UNIT_STATE_ATTACK1_DAMAGE_BONUS = ConvertUnitState(0x13)

 	// movetype EXSetUnitMoveType
	constant integer MOVE_TYPE_UNKNOWN               = 0x20 // 未知
	constant integer MOVE_TYPE_FOOT                  = 0x02 // 步行
	constant integer MOVE_TYPE_FLY                   = 0x04 // 飞行
	constant integer MOVE_TYPE_MINES			     = 0x08 // 地雷 
	constant integer MOVE_TYPE_WINDWALK				 = 0x10	// 疾风步

	//constant integer MOVE_TYPE_HORSE                 = ConvertMoveType(4)
	//constant integer MOVE_TYPE_HOVER                 = ConvertMoveType(8)
	constant integer MOVE_TYPE_FLOAT                 = 0x40	// 漂浮(水)
	constant integer MOVE_TYPE_AMPHIBIOUS            = 0x80 // 两栖
	//constant integer MOVE_TYPE_UNBUILDABLE           = ConvertMoveType(64)

	// collisiontype EXSetUnitCollisionType
	constant integer COLLISION_TYPE_UNIT			 = 1
	constant integer COLLISION_TYPE_STRUCTURE		 = 3
	// =======================================================================
	// YDWE的修正BJ
    region yd_NullTempRegion



	// =======================================================================
	// 用来类型转换的哈希表
	hashtable ConvertType = InitHashtable() 

	// =======================================================================
	//
	// UI
	integer array UIFrame__Button           //按钮
	integer array UIFrame__Text // 文本
	// 更新日志
	integer UIFrame__UpdateLog
	integer UIButton__UpdateLogOK
	// 更新内容
	string UpdateLogStr = null
	boolean UpdateLogIsShow = false

	// 当前月份
	integer CurrentMonth = 0
	// 改键
	// 改键主界面框架
	integer HotKeyEditBoxFrame = 0
	// 改键的输入框
	integer array HotKeyEditBoxs
	boolean UseChangeHotKeySystem = false
	// 改键仅限英雄
	boolean ChangeHotkeyHeroOnly = true
	// 本地命令按钮快捷键
	integer array LocalCommandButtonHotkey
	integer array LocalCommandX
	integer array LocalCommandY
	integer ChangeKeyLoopIndex
    integer LocalPlayerSelectHandle = 0

    integer UpdateCallbackCount = 0

	// 禁止刷新的技能Id
	integer array DisableRefreshCoolDownSkillId

	// 冷却
	integer array Temp__ArrayInt
	real array Temp__ArrayReal
	unit array Temp__ArrayUnit
	location Temp__Location = Location(0, 0) // 
	//Temp
	integer Temp__Int
	player Temp__Player = null
	player array Temp__ArrayPlayer

	string bj_AllString = ".................................!.#$%&'()*+,-./0123456789:;<=>.@ABCDEFGHIJKLMNOPQRSTUVWXYZ[.]^_`abcdefghijklmnopqrstuvwxyz{|}~................................................................................................................................"
	trigger yd_DamageEventTrigger = null
	string tip_string = ""
	boolexpr mu_sync_dummy_messenger = null
	boolean mu_has_init_dummy_player = false
	boolean HasOctarineCore = false
	
	boolean HaveDisableItem = false
	// 有人选了维萨吉
	boolean HaveVisage = false
	// 有人学了回到过去
	boolean HaveBacktrack = false

	integer array a_fx
	boolean array a_fx_b

	// 与lua交互的字符串
	string SlkType = null
	string SlkdataType = null

	// 异步哈希表
	hashtable LocalHashTable = InitHashtable()
	

	// 哈希表的Key值
	constant integer KEY_USE_DOUBLECLICK_SPELL = 1

	// 单位大头像
	integer PortraitFrame
	// 按键是否已按下
	boolean array KeyIsDown
	integer MessageAbilityOrder = 0

	// > 0 代表这个键可以双击施法
	integer array KeyCanDoubleClickSpell
	//

	// 新UI
	boolean bMenuMainPanelIsEnable = false
	boolean bMenuGameplayPanelIsEnable = false
	integer TopMsgTimerC = 1
	trigger array TopMessageTextTrg
	string array TopMessageText //顶部消息栏 用于显示一些重要信息
	boolean DownAlt = false
	integer GlyphFrame = 0
	//integer GlyphFrame_tip = 0
	//integer GlyphFrame_tip_text = 0
	multiboard BJ_Multiboard = null //按Tab键会打开的多面板 哦憋异步handle了吓尿我了啊啊啊啊啊

	integer FirstCommandBarButton
	integer ButtonInterval
	//======================================================================
	// 工具提示
	// 工具提示背景
	integer UIFrame__ToolTip
	integer UIBackDrop__ToolTip
	integer UIText__ToolTip
	// 扩展提示
	integer UIText__ToolUberTip
	
	//======================================================================
	// 任意单位受伤事件 的temp变量
	// 受伤单位的玩家
	integer DamagedEventPlayerId
	// 伤害来源的玩家的Id
	integer DamagedEventSourcePlayerId
	//======================================================================

	//======================================================================
	hashtable V = InitHashtable()
	unit array E
	boolean array IsAttackEffectEnabled
	timer array O
	boolean bDodgeAttack = false
	constant integer I = 10
	constant integer A = 11
	constant integer N = 12
	constant integer B = 13
	constant integer C = 14
	constant integer D = 15
	integer F = 0
	boolean G = false
	unit H = null
	boolean WTF__Status = false
	

	integer UIFrame__DebugLog = 0
	string GourpListStr = null
	integer array GroupsId
	integer GroupsDebugCount = 0
	real array Chat_times
	
	integer fakeJys
	integer array jys_count
	// 哈希表
	hashtable OtherHashTable 		 = InitHashtable()
	hashtable UnitRGBHashTable       = InitHashtable()
	hashtable SightDataHashTable     = InitHashtable()
	hashtable ObjectHashTable        = InitHashtable()
	hashtable HY 					 = InitHashtable()
	hashtable AbilityDataHashTable 	 = InitHashtable()
	hashtable PrdRandomHashTable 	 = InitHashtable()
	hashtable ItemGoldHashTable      = InitHashtable()
	
	hashtable ItemCooldownHashTable  = InitHashtable()
	hashtable OtherHashTable2 	     = InitHashtable()
	// 额外哈希表
	hashtable ExtraHT = InitHashtable()

	// 这里的Key一般为子Key 父Key为单位的HandleId

	// 哈希表KEY 单位原生ID
	constant integer HTKEY_UNIT_ORIGIN_TYPEID = 2
	// 哈希表KEY 切换型技能
	constant integer HTKEY_SWITCHING_SKILLS = 3
	// 哈希表KEY 塔攻击范围特效 Tower attack range 
	constant integer HTKEY_TOWER_ATTACK_RANGE_EFFECT = 4
	// 哈希表KEY 拆分物品
	constant integer HTKEY_UNIT_SPLIT_ITEM0_5 = 5 // 6 7 8 9 10
	// 哈希表KEY 单位当前百分比缩放
	constant integer HTKEY_UNIT_CURRENT_PERCENT_SCALE = 11
	// 哈希表KEY 单位当前增加的缩放
	constant integer HTKEY_UNIT_CURRENT_ADDSCALE = 12
	// 哈希表KEY 嗜血术缩放
	constant integer HTKEY_SCALE_BLOODLUST_TRIGGER = 13
	// 哈希表KEY 狂猛缩放
	constant integer HTKEY_SCALE_RABID_TRIGGER = 14
	// 哈希表KEY 黑皇杖缩放 Black King Bar
	constant integer HTKEY_SCALE_BLACK_KING_BAR = 15

	// 哈希表KEY 过载 Overcharge
	constant integer HTKEY_DAMAGE_OVERCHARGE = 16

	// 哈希表KEY 潮汐使者特效 Tidebringer // handle / boolean
	constant integer HTKEY_SKILL_TIDEBRINGER = 17

	// 哈希表KEY 潮汐使者特效 Tidebringer // effect
	constant integer HTKEY_TIDEBRINGER_EFFECT = 18

	// 哈希表KEY 回光返照特效 BorrowedTime // effect
	constant integer HTKEY_HAS_BORROWEDTIME = 19

	// 哈希表KEY 否决 Locked // effect
	constant integer HTKEY_LOCKED_BUFF_TRIGGER = 120

	// 哈希表KEY UI的提示字符
	constant integer HTKEY_UI_TOOLTIP_STR = 100
	// 哈希表KEY UI的扩展提示字符
	constant integer HTKEY_UI_TOOLTIP_UBERSTR = 101

	
	// 物体数据哈希表
	hashtable ObjectData = InitHashtable()

	// 物体数据的Key一般为父Key 子Key为ObjectId

	// 哈希表KEY 单位的原生缩放
	constant integer OBJ_HTKEY_UNIT_ORIGIN_SCALE = 100
	// 哈希表KEY 单位的原生射程N1
	constant integer OBJ_HTKEY_UNIT_ORIGIN_RANGEN1 = 101

	// 哈希表KEY 技能是否是物品技能
	constant integer OBJ_HTKEY_IS_ITEM_ABILITY = 110

	// 英雄重生 (实际上为物体死亡 但用条件判断了是否为重生)
	trigger HeroReincarnationTrigger = CreateTrigger()

	boolean EV = false
	integer array XV
	group OV = CreateGroup()
	group IV = CreateGroup()
	group AV = CreateGroup()
	boolean NV = true
	boolean BV = false
	boolean CV = false
	boolean FV = true
	boolean GV = false
	trigger KV = null
	integer GroupsAllocationCount = 0
	trigger MV = null
	boolean PV = false
	boolean QV = false
	
	boolean UV = true
	integer WV = 0
	// lod的Debug变量
	constant boolean LOD_DEBUGMODE 		  = false
	constant boolean LOD_DEBUG_ORDER_MODE = false
	rect ZV
	boolean VE = false
	boolean EE = false
	boolean BE = false
	boolean HE = false
	boolean TEST_MODE = false
	real array KE
	timer TE = null
	boolean UE = false
	integer WE = 0

	sound snd_BloodRiteCast
	sound snd_BloodRiteImpact
	sound snd_Reflection
	integer array PlayerExtraNetWorth
	integer array RX
	boolean IX = false
	boolean AX = false
	
	region BX = null
	region CX = null
	integer GX = 0
	region SentinelFountainRegion
	region ScourgeFountainRegion
	group KX = CreateGroup()
	integer LX = 0
	boolean MX = false
	boolean PX = false
	boolean QX = false
	boolean SX = false
	boolean TX = false
	boolean BHYZR = false

	integer EO
	trigger IO
	integer array AO
	unit array NO
	unit array CO
	integer array DO
	boolean array FO
	boolean array GO
	unit HO
	unit KO
	unit LO
	trigger PO
	trigger QO
	timer TO
	boolean UO = true
	integer array YO
	player ZO
	real ER
	constant integer HotKeyStringHash = StringHash("hotkey")
	unit PreloadeHero
	integer NoLimitMoveCount = 0
	unit IR
	integer array BR
	real array DisplayTextDuration
	unit HR
	unit JR
	unit KR
	unit LR
	boolean PR = false
	constant integer TempestHash = StringHash("tempest")
	integer SR =-1
	trigger TreeDestructableDeathTrig
	boolean array ZR
	integer VI
	boolean EI = false
	boolean array XI
	integer array RI
	rect NI
	unit BI
	integer array DI
	rect FI
	integer MaxHeroSkillsNumber = 0
	boolean array JI
	
	integer array SI
	unit WI
	integer YI
	real ZI
	real VA
	boolean array XA
	boolean array FA
	integer SA
	unit TA
	rect SentinelFountainRect
	rect ScourgeFountainRect
	group ZA = CreateGroup()
	group VN = CreateGroup()
	unit EN = null
	real XN
	real ON
	group RN
	boolean array IN
	sound snd_ChatroomTimerTick
	integer GN = 0
	real array HN
	real array JN
	boolean WN = false
	real CUSTOM_MOVE_TIME_OUT = .015
	real Local__TextTagzOffset = .0
	unit XB
	
	boolean IsSinglePlayerMode = false
	boolean IsNotUpgraded = true
	integer array PB
	constant integer EXP_SHARE_RANGE = 1325
	unit SB = null
	integer WB
	boolean YB = false
	integer array CreepsLastCreatedIndex
	integer array VC
	integer array EC
	constant integer ColorHash = StringHash("color")
	constant integer BountyLowestHash = StringHash("bounty_lowest")
	constant integer BountyHighestHash = StringHash("bounty_highest")
	constant integer SightHash = StringHash("sight")
	constant integer NightSightHash = StringHash("nsight")
	constant integer ExperienceHash = StringHash("expirience")
	real MC
	integer TempInt
	timer ZC = CreateTimer()
	boolean array XD
	integer SpellDamageCount = 0


	integer array TF
	boolean array UF
	unit RG
	unit IG
	integer BG
	unit PG
	unit YG
	unit ZG
	trigger VH
	boolean array SPCDB
	trigger UnitEventMainTrig = CreateTrigger()

	constant integer MJ = 12
	constant integer PJ = 10
	constant integer QJ = 10
	constant integer SJ = 12


	integer array XK

	group IK = null
	group AK = CreateGroup()
	group BK = CreateGroup()
	integer array CK
	boolean FK = true
	boolean HK = false
	trigger QK
	// 玩家的英雄类型
	integer array PlayerHeroTypeId
	boolean array RL
	integer MAX_HERO_INDEX = 119
	constant integer MAX_SKILL_SLOTS = 6
	integer JL = 90
	integer KL = 150
	integer LL = 150
	integer ML = 240
	constant integer EssenceShiftHash = StringHash("essenceshift")
	integer TL = 25
	// 显示伤害值
	boolean array EnableMapSetup__ShowDamageTextTag
	integer array ZL
	boolean array RM
	boolean SM = false
	string TM = "		"
	boolean IsPickingHero = true
	// 主要模式名
	string MainModeName = ""
	string EP
	integer array XP
	integer OP = 1000
	integer ExtraSkillsCount = 0
	integer array IP
	integer BP = 0
	boolean array DP
	boolean array FP
	boolean GP = false
	multiboard JP = null
	unit array PickSkillDummyUnit
	integer array PlayerNowPackedHeroIndex
	integer array PP
	integer array QP
	


	integer array PlayerKillHerosCount
	integer array PlayerHeroDeathCount
	integer array PlayerCreepLastHitCount
	integer array PlayerCreepDenyCount
	integer array PlayerNeutralCreepDenyCount
	integer array PlayerAssistCount
	integer array PlayerConsumablesCount
	integer array PlayerWardCount
	integer array PlayerHeroDeathLossGold
	integer array PlayerMaxSuccessionKillCount
	integer array PlayerDoubleKillCount
	integer array PlayerTripleKillCount
	integer array PlayerDeathTime
	integer array PlayerKillHeroBonus
	integer array SQ
	real array TQ
	timer GameTimer = null
	real PickModeElapsed = 0
	boolean array YQ
	boolean array ZQ
	integer array XS
	integer array IS
	integer array FS
	boolean GS = false
	string array PlayerColorHex
	boolean array KS
	timer array MS
	timer array PS
	integer QS = 0
	integer TS = 0

	// 用于死亡竞赛 队伍用的生命值
	integer array TeamHeroUseLivesCount
	integer array TeamHeroKillsCount
	boolean Mode__DeathMatch = false
	// 死亡竞赛 最大生命数
	integer DeathMatch__MaxLives 

	boolean Mode__SwitchOn = false
	boolean Mode__AllRandom = false
	boolean Mode__RandomDraft = false
	integer RandomDraftHeroCount = 14
	boolean OT = false
	boolean Mode__AllPick = false
	boolean Mode__ItemDrop = false
	boolean Mode__AntiHack = false
	multiboard MainMultiboard = null
	unit Roshan = null
	boolean array FT
	integer GT = 150
	boolean Mode__HolyShitLimit = false
	boolean Mode__EasyMode = false
	boolean Mode__NoPowerups = false
	boolean Mode__SuperCreeps = false
	location AttackToScourgeLocation = null
	location AttackToSentinelLocation = null
	location AttackToMidLocation   = null
	location AttackToTopLocation  = null
	location AttackToBotLocation = null
	boolean IsSentinelTopRangedRaxAlive = true
	boolean IsSentinelMidRangedRaxAlive = true
	boolean IsSentinelBotRangedRaxAlive = true
	boolean IsSentinelTopMeleeRaxAlive = true
	boolean IsSentinelMidMeleeRaxAlive = true
	boolean IsSentinelBotMeleeRaxAlive = true
	boolean IsScourgeTopRangedRaxAlive = true
	boolean IsScourgeMidRangedRaxAlive = true
	boolean IsScourgeBotRangedRaxAlive = true
	boolean IsScourgeTopMeleeRaxAlive = true
	boolean IsScourgeMidMeleeRaxAlive = true
	boolean IsScourgeBotMeleeRaxAlive = true
	integer SpawnMeleeCreepNumber  = 3
	integer SpawnRangedCreepNumber = 1
	location LeftTopRuneLocatio     = null
	location RightBottomRuneLocatio = null
	unit array PlayerHeroes
	integer IM1 = 0
	integer N1 = 0
	player array SentinelUsers
	player array ScourgeUsers

	// 死亡竞赛的ItemHolder? LastHero?
	unit array PlayerLastHero
	// 用于死亡竞赛 玩家的复活次数
	integer array PlayerHeroReincarnCount
	force SentinelForce = null
	force ScourgeForce  = null
	// 近卫
	player array SentinelPlayers
	// 天灾
	player array ScourgePlayers
	
	player NeutralCreepPlayer = null
	constant player NEUTRAL_PASSIVE_PLAYER = Player(15)
	boolean Mode__ShufflePlayers = false
	integer VO = 0
	integer array WO

	// 主机
	player HostPlayer = null
	unit GW = null
	real JW = 0
	location array CreepNextWaypoint
	group LW = null
	boolean GameHasObservers = false
	boolean Mode__DuplicateMode = false
	boolean Mode__AllAgility = false
	boolean Mode__AllIntelligence = false
	boolean Mode__AllStrength = false
	string UW = ""
	// 相同英雄
	boolean Mode__SameHero = false
	boolean YW = true
	player ZW = null
	integer array VY
	integer EY = 0
	force AllPlayerForce = null
	boolean IsGameEnd = false
	boolean RY = true
	boolean IY = true
	boolean array AY
	string NY = ""
	boolean array G3
	boolean Z3 = false
	string array PlayerOnlineStateString

	rect gg_rct_SentinelRevivalPoint   = null
	rect gg_rct_ScourgeRevivalPoint    = null
	
	rect gg_rct_RightBottomRune = null
	rect gg_rct_ScourgeBuyArea  = null
	rect gg_rct_SentinelBuyArea = null
	rect gg_rct_LeftTopRune = null
	rect gg_rct_ScourgeAncientCenter  = null
	rect gg_rct_SentinelAncientCenter = null
	rect gg_rct_SentinelNeutralCreepCenter3 = null
	rect gg_rct_ScourgeNeutralCreepCenter5 = null
	rect gg_rct_ScourgeNeutralCreepCenter4 = null
	rect gg_rct_SentinelNeutralCreepCenter4 = null
	rect gg_rct_ScourgeNeutralCreepCenter3 = null
	rect gg_rct_SentinelNeutralCreepCenter5 = null
	rect gg_rct_ScourgeNeutralCreepCenter1 = null
	rect gg_rct_SentinelNeutralCreepCenter2 = null
	rect gg_rct_SentinelTavernCamera = null
	rect gg_rct_ScourgeTavernCamera = null
	rect gg_rct_RoshanSpawn 	 = null // gg_rct_RoshanSpawn
	rect gg_rct_ScourgeAncientRange  = null
	rect gg_rct_SentinelAncientRange = null
	rect gg_rct_SentinelNeutralCreepRange3 = null
	rect gg_rct_ScourgeNeutralCreepRange5 = null
	rect gg_rct_ScourgeNeutralCreepRange4 = null
	rect gg_rct_SentinelNeutralCreepRange4 = null
	rect gg_rct_ScourgeNeutralCreepRange3 = null
	rect gg_rct_ScourgeNeutralCreepRange1 = null
	rect gg_rct_SentinelNeutralCreepRange5 = null
	rect gg_rct_SentinelNeutralCreepRange2 = null
	rect gg_rct_SentinelFountainOfLifeRange = null
	rect gg_rct_ScourgeFountainOfLifeRange = null
	rect gg_rct_ScourgeNeutralCreepRange2 = null
	rect gg_rct_ScourgeNeutralCreepCenter2 = null
	rect gg_rct_SentinelNeutralCreepRange1 = null
	rect gg_rct_SentinelNeutralCreepCenter1 = null
	rect gg_rct_DummyBirthPoint = null

	boolean ShouSiJuHuaB = true
	boolean JUHUABIEPAOB = true
	boolean SHUIZAODEZHUAB = true
	boolean WEIGOUCHILEB = true
	sound WEIGOUCHILE = null
	sound SHUIZAODEZHUA = null
	sound JUHUABIEPAO = null
	sound ShouSiJuHua = null
	sound snd_RealityRift = null
	sound snd_FreezingFieldLoop = null
	sound snd_PitOfMalice = null
	sound snd_CullingBladeKill = null
	sound snd_Dominating = null
	sound snd_DoubleKill = null
	sound snd_FirstBlood = null
	sound snd_RemoteMinesKill = null
	sound snd_GodLike = null
	sound snd_HolyShit = null
	sound snd_IllusoryOrb = null
	sound snd_IonShell = null
	sound snd_KillingSpree = null
	sound snd_ManaVoid = null
	sound snd_MegaKill = null
	sound snd_Meld = null
	sound snd_MonsterKill = null
	string music_Human1 = "Sound\\Music\\mp3Music\\Human1.mp3"
	string music_Human2 = "Sound\\Music\\mp3Music\\Human2.mp3"
	string music_Human3 = "Sound\\Music\\mp3Music\\Human3.mp3"
	string music_NightElf1 = "Sound\\Music\\mp3Music\\NightElf1.mp3"
	string music_NightElf2 = "Sound\\Music\\mp3Music\\NightElf2.mp3"
	string music_NightElf3 = "Sound\\Music\\mp3Music\\NightElf3.mp3"
	string music_Orc1 = "Sound\\Music\\mp3Music\\Orc1.mp3"
	string music_Orc2 = "Sound\\Music\\mp3Music\\Orc2.mp3"
	string music_Orc3 = "Sound\\Music\\mp3Music\\Orc3.mp3"
	string music_BloodElfTheme = "Sound\\Music\\mp3Music\\BloodElfTheme.mp3"
	string music_DarkAgents = "Sound\\Music\\mp3Music\\DarkAgents.mp3"
	string music_TragicConfrontation = "Sound\\Music\\mp3Music\\TragicConfrontation.mp3"
	string music_SadMystery = "Sound\\Music\\mp3Music\\SadMystery.mp3"
	string music_IllidansTheme = "Sound\\Music\\mp3Music\\IllidansTheme.mp3"
	string music_Undead1 = "Sound\\Music\\mp3Music\\Undead1.mp3"
	string music_Undead2 = "Sound\\Music\\mp3Music\\Undead2.mp3"
	string music_Undead3 = "Sound\\Music\\mp3Music\\Undead3.mp3"
	string music_Tension = "Sound\\Music\\mp3Music\\Tension.mp3"
	string music_ArthasTheme = "Sound\\Music\\mp3Music\\ArthasTheme.mp3"
	string music_NightElfDefeat = "Sound\\Music\\mp3Music\\NightElfDefeat.mp3"
	string music_NightElfVictory = "Sound\\Music\\mp3Music\\NightElfVictory.mp3"
	sound snd_Ownage = null
	sound snd_Surge = null
	sound snd_HornOfCenarius = null
	sound snd_TripleKill = null
	sound snd_Unstoppable = null
	sound snd_DivineShieldDeath = null
	sound snd_WallOfReplica = null
	sound snd_WickedSick = null
	sound snd_SuicideSquadAttack = null
	sound snd_VenomousGale = null
	sound snd_ReviveHuman = null
	sound snd_UltraKill = null
	sound snd_Rampage = null
	sound snd_MysticSnakeCast = null
	sound snd_MysticSnakeManaDrain = null
	sound snd_RotSuicideVoice = null
	sound snd_RotSuicideExplode = null
	sound snd_CryptFiendPissed = null
	sound snd_Firefly = null
	sound snd_ScreamOfPain = null
	sound snd_SupernovaLoop = null
	sound snd_SupernovaExplode = null
	sound snd_DisruptionEnd = null
	sound snd_StaticStormLoop = null
	sound snd_Hint = null
	sound snd_WalrusPunch = null
	sound snd_SunRayLoop = null
	sound snd_FireSpiritsExpire = null
	sound snd_SpellStealMissileLaunch = null
	sound snd_SpellStealTarget = null
	sound snd_Tombstone = null
	sound snd_FadeBolt = null
	trigger C1 = null
	trigger D1 = null
	trigger SpawnAttackCreepTrigger = null
	trigger SentinelSuperCreepCheckTrig = null
	trigger ScourgeSuperCreepCheckTrig  = null
	trigger CreepUpgerTrig = null
	trigger PreloadNeutralCreepsTrig = null
	trigger SpawnAllCreepsTrig = null
	trigger SpawnSuperCreepsTrig = null
	trigger UpdateMainMultiboardPlayerKDATrig = null
	trigger UpdateMainMultiboardTrig = null
	trigger Y1 = null
	unit AttackToScourgeDummyUnit = null
	unit AttackToTopDummyUnit = null
	unit AttackToSentinelDummyUnit = null
	unit AttackToBotDummyUnit = null
	unit AttackToMidDummyUnit = null
	unit I2 = null
	unit A2 = null
	unit N2 = null
	unit B2 = null
	unit C2 = null
	unit F2 = null
	string G2 = ""
	destructable array JY
	destructable array KY
	destructable array LY
	integer MY = 0


	boolean array M2
	real array AJ
	integer array BJ
	integer array CJ
	integer DJ = 0
	string HJ
	real ZJ
	integer P2 = 0
	sound TempSound
	integer Q2 = 0
	real TempReal1
	integer T22
	real TempReal2
	real TempReal3
	unit TempUnit
	unit MissileHitTargetUnit
	unit TempSellingUnit
	item TempItem = null
	trigger TempTrigger
	group DK
	group EK
	player TempPlayer
	boolean X3 = false
	image R3 = null
	unit VK = null
	boolean IsNoHeroLimit = true
	trigger FrozenThroneDeathTrig
	trigger WorldTreeDeathTrig
	region ShopBuyAreaRegion
	integer LK = 1
	boolean MK = false
	timer NK
	boolean A3 = false
	integer N3 = 90
	boolean B3 = false
	boolean PK = false
	string GameModeString = "No Mode"
	boolean Mode__NoRepick = false
	boolean Mode__NoSwap = false
	boolean Mode__PoolMode = false
	boolean BL = false
	boolean M3 = false

	integer array SL
	integer array Q3
	boolean array S3
	boolean array T3
	boolean array PlayerShowKDA
	boolean array W3
	unit IM = null
	unit AM = null
	boolean BM = false
	player FM = null
	player GM = null
	boolean array HM
	integer VM
	player WM
	trigger XM = null
	boolean HaveAnyPlayersSwitchedTeams = false
	integer JM
	integer KM
	boolean V4 = false
	trigger hChooseHeroTrigger
	boolean IsChooseHeroEnd = false
	boolean X4 = false
	integer array O4
	constant real ZN = 150
	integer array StunBuffList
	integer StunBuffCount = 0
	integer array N4
	integer array B4
	integer array C4
	integer array H4
	integer J4 = 0
	gamecache DrCache
	gamecache PlayerCache
	gamecache MetaCache
	gamecache MapIdCache
	integer array Q4
	integer array S4
	integer array T4
	trigger PN
	integer array U4
	integer array W4
	integer array BuyBackRequireGoldList
	weathereffect WeatherMoonlight = null
	weathereffect WeatherWind = null
	weathereffect WeatherSnow = null
	weathereffect WeatherRain = null
	//rect CS
	constant real SENTINEL_FOUNTAIN_X =-7232
	constant real SENTINEL_FOUNTAIN_Y =-7136


	
	constant real SCOURGE_FOUNTAIN_X = 6784
	constant real SCOURGE_FOUNTAIN_Y = 6368
	unit array CirclesUnit
	real array CirclesX
	real array CirclesY
	player ObserverPlayer1
	player ObserverPlayer2
	string array PlayersName
	string array ObserverPlayersName
	integer array VPV
	integer array VQV
	integer array VSV
	integer array VTV
	integer array HeroListTypeId
	integer VWV
	integer VYV
	integer HeroTypeMaxCount
	integer array V_V
	integer V0V
	integer array V1V
	integer V2V
	integer array V3V
	integer V4V
	integer array RangeHeroList
	integer RangeHeroMax = 0
	integer array MeleeHeroList
	integer MeleeHeroMax = 0
	unit EVV
	unit EEV
	unit EXV
	unit EOV
	unit ERV
	unit EIV
	unit EAV
	unit ENV
	unit EBV
	unit ECV
	unit EDV
	unit EFV
	integer array EGV
	integer EHV = 0
	boolean array EJV
	integer EKV = 0
	integer ELV
	player EMV
	trigger AddGoldForIntervalTrig
	trigger EQV
	timer array PlayerUltimateAbility1Timer
	timer array PlayerUltimateAbility2Timer
	// 可靠金钱
	integer array PlayersReliableGold
	real array AssistListTime
	integer array AssistListSourcePlayerId
	integer array AssistListTargetPlayerId
	integer AssistListCurrentMaxNumber = 1
	constant real ASSIST_DURATION = 18
	player array E1V
	unit E2V
	unit E3V
	integer E4V
	integer array PlayerExpBonus
	integer array PlayerGoldBonus
	unit E7V = null
	boolean E8V = true
	integer E9V = 1
	trigger XVV
	integer XEV = 0


	trigger RuneRefreshTrigger
	integer CXV = 0

	integer array CDV
	integer array PlayerKelenDaggerCount
	integer array CGV
	integer array CHV
	integer array CJV
	integer array CKV
	integer array CLV
	player CMV
	unit CPV
	group array CPVV
	unit CQV
	boolean array CQVV
	integer CSV
	unit CTV
	integer CTVV
	trigger UnitManipulatItemTrig
	integer CWV = 0
	integer KelenDaggerCount = 0
	integer CZV = 0
	integer HeartOfTarrasqueCount = 0
	integer TranquilBootsCount = 0
	integer array C1V
	integer array C1Z
	boolean C2V = false
	trigger C3V
	unit C4V = null
	real array C5V
	player C5VV
	real array C6V
	integer array C7V
	integer array C8V
	real array C9V
	real array DVV


	// BKB魔免的魔法书
	integer BKB_SPELL_IMMUNITY_BOOK_ID ='A0FY'
	unit DCV
	unit DDV
	group DFV
	unit DGV
	unit DHV
	player DJV
	boolean DKV = false
	boolean DLV = false
	boolean DMV = false
	boolean array DPV
	player DQV
	boolean DSV = false
	boolean DTV = false
	boolean DUV = false
	boolean DWV = false
	boolean DYV = false
	boolean DZV = false
	boolean D_V = false
	boolean D0V = false
	integer array D1V
	integer array D2V
	integer D3V = 0
	integer SentinelUserCount = 0
	integer ScourgeUserCount = 0
	integer array D7V
	integer array D8V
	player array D9V
	integer FVV = 0
	multiboard ObserverMultiboard
	trigger FXV
	boolean FRV = false
	unit FIV = null
	unit FAV = null
	group FNV
	//integer FBV = 0
	//string array FCV
	integer WinnerIndex
	player FFV
	integer FGV
	integer FHV ='A0HU'
	integer FJV ='A0HX'
	trigger FKV
	region RoshanAllowedAttackRect
	boolean IsDisableSpawn = false
	boolean FPV = false
	boolean FQV = false
	unit array FSV
	group FTV
	unit FUV
	integer FWV
	integer FYV = 0
	integer array FZV
	boolean array IsPlayerAutoSelectSummoned
	boolean array F0V
	boolean F1V = true
	boolean array F2V
	real F3V = -200
	boolean array F4V
	leaderboard array F5V
	boolean array F6V
	boolean F7V = true
	weathereffect WeatherRandom
	boolean array F9V
	boolean array NeedHideHeroNames
	// 配置选项
	boolean array IsPlayersEnableItemInfo
	boolean array IsPlayersEnableSkillInfo
	boolean GOV = true
	boolean array GRV
	string array GIV
	integer GAV = 0
	string music_PH1 = "Sound\\Music\\mp3Music\\PH1.mp3"
	boolean array GBV
	integer GCV
	integer GDV
	integer GFV
	boolean GGV = false
	trigger GHV
	boolean Mode__RandomDraft2 = false
	boolean Mode__SingleDraft = false
	boolean Mode__MeleeOnly = false
	boolean Mode__RangeOnly = false
	boolean Mode__OnlyMid = false
	boolean Mode__NotBot = false
	boolean Mode__NoMid = false
	boolean Mode__NotTop = false
	boolean GUV = false
	boolean Mode__ObserverInfo = false
	boolean Mode__FastRespawn = false
	boolean Mode__ZoomMode = false
	camerasetup G_V = null
	boolean Mode__UnlimitedLevel = false
	boolean Mode__SeeSkills = false
	boolean Mode__AntiBackdoor = false
	boolean Mode__FiveSkills = false
	boolean Mode__SixSkills = false
	// 小模式 - 立即刷野
	boolean Mode__FastNeutrals = false
	boolean Mode__Draft20 = false
	boolean Mode__Draft30 = false
	boolean Mode__Draft40 = false
	boolean Mode__Draft50 = false
	boolean Mode__OneSkill = false
	// 小模式 - 关闭平衡
	boolean Mode__BalanceOff = false
	boolean Mode__RearmCombos = false
	boolean Mode__MirrorDraft = false
	boolean Mode__RandomExtraAbilities = false
	boolean Mode__LimitSkills3 = false
	boolean Mode__LimitSkills = false
	// 小模式 - 快速结束
	boolean Mode__FastFinish = false
	// 小模式 - 无野怪
	boolean Mode__NoNeutrals = false
	integer HGV = 0
	integer array HHV
	real JLV
	unit JMV
	integer array JZV
	unit J2V
	real J3V
	real J4V
	real J5V
	real J6V
	group KCV
	unit KDV
	real KFV
	
	boolean K0V = false
	integer array K2V
	integer array K3V
	integer array K4V
	integer array K5V
	
	trigger L3V
	trigger L4V
	integer L5V = 0
	unit MNV
	integer MBV
	real array M2V
	real array M3V
	unit array M4V
	integer array M5V
	integer array M6V
	unit QEV
	force Q1V = null
	boolean array Q3V
	trigger Q4V
	unit Q5V
	group Q7V = CreateGroup()
	boolean IsStoreGameEndChacheData = false
	
endglobals

native UnitAlive takes unit u returns boolean
// 保存值
native DzAPI_Map_SaveServerValue        takes player whichPlayer, string key, string value returns boolean
// 获取值
native DzAPI_Map_GetServerValue         takes player whichPlayer, string key returns string
native DzGetMouseTerrainX takes nothing returns real
native DzGetMouseTerrainY takes nothing returns real
native DzGetMouseTerrainZ takes nothing returns real
native DzIsMouseOverUI takes nothing returns boolean
native DzGetMouseX takes nothing returns integer
native DzGetMouseY takes nothing returns integer
native DzGetMouseXRelative takes nothing returns integer
native DzGetMouseYRelative takes nothing returns integer
native DzSetMousePos takes integer x, integer y returns nothing
native DzTriggerRegisterMouseEvent takes trigger trig, integer btn, integer status, boolean sync, string func returns nothing
native DzTriggerRegisterMouseEventByCode takes trigger trig, integer btn, integer status, boolean sync, code funcHandle returns nothing
native DzTriggerRegisterKeyEvent takes trigger trig, integer key, integer status, boolean sync, string func returns nothing
native DzTriggerRegisterKeyEventByCode takes trigger trig, integer key, integer status, boolean sync, code funcHandle returns nothing
native DzTriggerRegisterMouseWheelEvent takes trigger trig, boolean sync, string func returns nothing
native DzTriggerRegisterMouseWheelEventByCode takes trigger trig, boolean sync, code funcHandle returns nothing
native DzTriggerRegisterMouseMoveEvent takes trigger trig, boolean sync, string func returns nothing
native DzTriggerRegisterMouseMoveEventByCode takes trigger trig, boolean sync, code funcHandle returns nothing
native DzGetTriggerKey takes nothing returns integer
native DzGetWheelDelta takes nothing returns integer
native DzIsKeyDown takes integer iKey returns boolean
native DzGetTriggerKeyPlayer takes nothing returns player
native DzGetWindowWidth takes nothing returns integer
native DzGetWindowHeight takes nothing returns integer
native DzGetWindowX takes nothing returns integer
native DzGetWindowY takes nothing returns integer
native DzTriggerRegisterWindowResizeEvent takes trigger trig, boolean sync, string func returns nothing
native DzTriggerRegisterWindowResizeEventByCode takes trigger trig, boolean sync, code funcHandle returns nothing
native DzIsWindowActive takes nothing returns boolean
native DzDestructablePosition takes destructable d, real x, real y returns nothing
native DzSetUnitPosition takes unit whichUnit, real x, real y returns nothing
native DzExecuteFunc takes string funcName returns nothing
native DzGetUnitUnderMouse takes nothing returns unit
native DzSetUnitTexture takes unit whichUnit, string path, integer texId returns nothing
native DzSetMemory takes integer address, real value returns nothing
native DzSetUnitID takes unit whichUnit, integer id returns nothing
native DzSetUnitModel takes unit whichUnit, string path returns nothing
native DzSetWar3MapMap takes string map returns nothing
native DzGetLocale takes nothing returns string
native DzGetUnitNeededXP takes unit whichUnit, integer level returns integer
native DzTriggerRegisterSyncData takes trigger trig, string prefix, boolean server returns nothing
native DzSyncData takes string prefix, string data returns nothing
native DzGetTriggerSyncData takes nothing returns string
native DzGetTriggerSyncPlayer takes nothing returns player
native DzFrameHideInterface takes nothing returns nothing
native DzFrameEditBlackBorders takes real upperHeight, real bottomHeight returns nothing
native DzFrameGetPortrait takes nothing returns integer
native DzFrameGetMinimap takes nothing returns integer
native DzFrameGetCommandBarButton takes integer row, integer column returns integer
native DzFrameGetHeroBarButton takes integer buttonId returns integer
native DzFrameGetHeroHPBar takes integer buttonId returns integer
native DzFrameGetHeroManaBar takes integer buttonId returns integer
native DzFrameGetItemBarButton takes integer buttonId returns integer
native DzFrameGetMinimapButton takes integer buttonId returns integer
native DzFrameGetUpperButtonBarButton takes integer buttonId returns integer
native DzFrameGetTooltip takes nothing returns integer
native DzFrameGetChatMessage takes nothing returns integer
native DzFrameGetUnitMessage takes nothing returns integer
native DzFrameGetTopMessage takes nothing returns integer
native DzGetColor takes integer r, integer g, integer b, integer a returns integer
native DzFrameSetUpdateCallback takes string func returns nothing
native DzFrameSetUpdateCallbackByCode takes code funcHandle returns nothing
native DzFrameShow takes integer frame, boolean enable returns nothing
native DzCreateFrame takes string frame, integer parent, integer id returns integer
native DzCreateSimpleFrame takes string frame, integer parent, integer id returns integer
native DzDestroyFrame takes integer frame returns nothing
native DzLoadToc takes string fileName returns nothing
native DzFrameSetPoint takes integer frame, integer point, integer relativeFrame, integer relativePoint, real x, real y returns nothing
native DzFrameSetAbsolutePoint takes integer frame, integer point, real x, real y returns nothing
native DzFrameClearAllPoints takes integer frame returns nothing
native DzFrameSetEnable takes integer name, boolean enable returns nothing
native DzFrameSetScript takes integer frame, integer eventId, string func, boolean sync returns nothing
native DzFrameSetScriptByCode takes integer frame, integer eventId, code funcHandle, boolean sync returns nothing
native DzGetTriggerUIEventPlayer takes nothing returns player
native DzGetTriggerUIEventFrame takes nothing returns integer
native DzFrameFindByName takes string name, integer id returns integer
native DzSimpleFrameFindByName takes string name, integer id returns integer
native DzSimpleFontStringFindByName takes string name, integer id returns integer
native DzSimpleTextureFindByName takes string name, integer id returns integer
native DzGetGameUI takes nothing returns integer
native DzClickFrame takes integer frame returns nothing
native DzSetCustomFovFix takes real value returns nothing
native DzEnableWideScreen takes boolean enable returns nothing
native DzFrameSetText takes integer frame, string text returns nothing
native DzFrameGetText takes integer frame returns string
native DzFrameSetTextSizeLimit takes integer frame, integer size returns nothing
native DzFrameGetTextSizeLimit takes integer frame returns integer
native DzFrameSetTextColor takes integer frame, integer color returns nothing
native DzGetMouseFocus takes nothing returns integer
native DzFrameSetAllPoints takes integer frame, integer relativeFrame returns boolean
native DzFrameSetFocus takes integer frame, boolean enable returns boolean
native DzFrameSetModel takes integer frame, string modelFile, integer modelType, integer flag returns nothing
native DzFrameGetEnable takes integer frame returns boolean
native DzFrameSetAlpha takes integer frame, integer alpha returns nothing
native DzFrameGetAlpha takes integer frame returns integer
native DzFrameSetAnimate takes integer frame, integer animId, boolean autocast returns nothing
native DzFrameSetAnimateOffset takes integer frame, real offset returns nothing
native DzFrameSetTexture takes integer frame, string texture, integer flag returns nothing
native DzFrameSetScale takes integer frame, real scale returns nothing
native DzFrameSetTooltip takes integer frame, integer tooltip returns nothing
native DzFrameCageMouse takes integer frame, boolean enable returns nothing
native DzFrameGetValue takes integer frame returns real
native DzFrameSetMinMaxValue takes integer frame, real minValue, real maxValue returns nothing
native DzFrameSetStepValue takes integer frame, real step returns nothing
native DzFrameSetValue takes integer frame, real value returns nothing
native DzFrameSetSize takes integer frame, real w, real h returns nothing
native DzCreateFrameByTagName takes string frameType, string name, integer parent, string template, integer id returns integer
native DzFrameSetVertexColor takes integer frame, integer color returns nothing
native DzOriginalUIAutoResetPoint takes boolean enable returns nothing
native DzFrameSetPriority takes integer frame, integer priority returns nothing
native DzFrameSetParent takes integer frame, integer parent returns nothing
native DzFrameGetHeight takes integer frame returns real
native DzFrameSetFont takes integer frame, string fileName, real height, integer flag returns nothing
native DzFrameGetParent takes integer frame returns integer
native DzFrameSetTextAlignment takes integer frame, integer align returns nothing
native DzFrameGetName takes integer frame returns string

native EXGetUnitReal takes integer unitcode, integer Type returns real
native EXSetUnitReal takes integer unitcode,integer Type,real value returns boolean
native EXGetUnitString takes integer unitcode, integer Type returns string
native EXSetUnitString takes integer unitcode,integer Type,string value returns boolean
native EXGetUnitAbility takes unit u, integer abilcode returns ability
native EXGetUnitAbilityByIndex takes unit u, integer index returns ability
native EXGetAbilityId takes ability abil returns integer
native EXGetAbilityState takes ability abil, integer state_type returns real
native EXSetAbilityState takes ability abil, integer state_type, real value returns boolean
native EXGetAbilityDataReal takes ability abil, integer level, integer data_type returns real
native EXSetAbilityDataReal takes ability abil, integer level, integer data_type, real value returns boolean
native EXGetAbilityDataInteger takes ability abil, integer level, integer data_type returns integer
native EXSetAbilityDataInteger takes ability abil, integer level, integer data_type, integer value returns boolean
native EXGetAbilityDataString takes ability abil, integer level, integer data_type returns string
native EXSetAbilityDataString takes ability abil, integer level, integer data_type, string value returns boolean
native EXSetAbilityAEmeDataA takes ability abil, integer unitid returns boolean
native EXDisplayChat takes player p, integer chat_recipient, string message returns nothing
native EXGetEventDamageData takes integer edd_type returns integer
native EXSetEventDamage takes real amount returns boolean
native EXSetUnitFacing takes unit u, real angle returns nothing
native EXPauseUnit takes unit u, boolean flag returns nothing
native EXSetUnitCollisionType takes boolean enable, unit u, integer t returns nothing
native EXSetUnitMoveType takes unit u, integer t returns nothing
native EXGetItemDataString takes integer itemcode, integer data_type returns string
native EXSetItemDataString takes integer itemcode, integer data_type, string value returns boolean
native EXGetEffectX takes effect e returns real
native EXGetEffectY takes effect e returns real
native EXGetEffectZ takes effect e returns real
native EXSetEffectXY takes effect e, real x, real y returns nothing
native EXSetEffectZ takes effect e, real z returns nothing
native EXGetEffectSize takes effect e returns real
native EXSetEffectSize takes effect e, real size returns nothing
native EXEffectMatRotateX takes effect e, real angle returns nothing
native EXEffectMatRotateY takes effect e, real angle returns nothing
native EXEffectMatRotateZ takes effect e, real angle returns nothing
native EXEffectMatScale takes effect e, real x, real y, real z returns nothing
native EXEffectMatReset takes effect e returns nothing
native EXSetEffectSpeed takes effect e, real speed returns nothing
native EXExecuteScript takes string script returns string
native DzAPI_Map_HasMallItem takes player whichPlayer, string key returns boolean

native DzAPI_Map_GetMapLevel takes player whichPlayer returns integer
// native DzAPI_Map_GetGuildName takes player whichPlayer returns string
native RequestExtraIntegerData          takes integer dataType, player whichPlayer, string param1, string param2, boolean param3, integer param4, integer param5, integer param6 returns integer
native RequestExtraBooleanData          takes integer dataType, player whichPlayer, string param1, string param2, boolean param3, integer param4, integer param5, integer param6 returns boolean
native RequestExtraStringData           takes integer dataType, player whichPlayer, string param1, string param2, boolean param3, integer param4, integer param5, integer param6 returns string
native RequestExtraRealData             takes integer dataType, player whichPlayer, string param1, string param2, boolean param3, integer param4, integer param5, integer param6 returns real

function DzAPI_Map_GetMatchType takes nothing returns integer
	return RequestExtraIntegerData(13, null, null, null, false, 0, 0, 0)
endfunction
// yd japi ==================================================================
// 技能----------------------------------------------------

#define MEMHACK_DISABLE_WENHAO 1
#define MEMHACK_DISABLE_MAIN_HOOK 1
#include "memory_hack\\API\\japi_dev.j"
#include "memory_hack\\memory_hack_init.j"

#include "Libraries\\_include"

///<summary>技能属性 [JAPI]</summary>
function YDWEGetUnitAbilityState takes unit u, integer abilcode, integer state_type returns real
	return EXGetAbilityState(EXGetUnitAbility(u, abilcode), state_type)
endfunction
///<summary>技能数据 (整数) [JAPI]</summary>
function YDWEGetUnitAbilityDataInteger takes unit u, integer abilcode, integer level, integer data_type returns integer
	return EXGetAbilityDataInteger(EXGetUnitAbility(u, abilcode), level, data_type)
endfunction
///<summary>技能数据 (实数) [JAPI]</summary>
function YDWEGetUnitAbilityDataReal takes unit u, integer abilcode, integer level, integer data_type returns real
	return EXGetAbilityDataReal(EXGetUnitAbility(u, abilcode), level, data_type)
endfunction
///<summary>技能数据 (字符串) [JAPI]</summary>
function YDWEGetUnitAbilityDataString takes unit u, integer abilcode, integer level, integer data_type returns string
	return EXGetAbilityDataString(EXGetUnitAbility(u, abilcode), level, data_type)
endfunction
///<summary>设置技能属性 [JAPI]</summary>
function YDWESetUnitAbilityState takes unit u, integer abilcode, integer state_type, real value returns boolean
	return EXSetAbilityState(EXGetUnitAbility(u, abilcode), state_type, value)
endfunction
///<summary>设置技能数据 (整数) [JAPI]</summary>
function YDWESetUnitAbilityDataInteger takes unit u, integer abilcode, integer level, integer data_type, integer value returns boolean
	return EXSetAbilityDataInteger(EXGetUnitAbility(u, abilcode), level, data_type, value)
endfunction
///<summary>设置技能数据 (实数) [JAPI]</summary>
function YDWESetUnitAbilityDataReal takes unit u, integer abilcode, integer level, integer data_type, real value returns boolean
	return EXSetAbilityDataReal(EXGetUnitAbility(u, abilcode), level, data_type, value)
endfunction
///<summary>设置技能数据 (字符串) [JAPI]</summary>
function YDWESetUnitAbilityDataString takes unit u, integer abilcode, integer level, integer data_type, string value returns boolean
	return EXSetAbilityDataString(EXGetUnitAbility(u, abilcode), level, data_type, value)
endfunction

//单位添加眩晕
function YDWEUnitAddStun takes unit u returns nothing
	call EXPauseUnit(u , true)
endfunction

//单位删除眩晕
function YDWEUnitRemoveStun takes unit u returns nothing
	call EXPauseUnit(u , false)
endfunction

//判断是否是物理伤害
function YDWEIsEventPhysicalDamage takes nothing returns boolean
	return 0 != EXGetEventDamageData(1)
endfunction
//判断是否是攻击伤害
function YDWEIsEventAttackDamage takes nothing returns boolean
	return 0 != EXGetEventDamageData(2)
endfunction

//判断是否是范围伤害
function YDWEIsEventRangedDamage takes nothing returns boolean
	return 0 != EXGetEventDamageData(3)
endfunction

//判断伤害类型
function YDWEIsEventDamageType takes damagetype damageType returns boolean
	return damageType == ConvertDamageType(EXGetEventDamageData(4))
endfunction

//判断武器类型
function YDWEIsEventWeaponType takes weapontype weaponType returns boolean
	return weaponType == ConvertWeaponType(EXGetEventDamageData(5))
endfunction

//判断攻击类型
function YDWEIsEventAttackType takes attacktype attackType returns boolean
	return attackType == ConvertAttackType(EXGetEventDamageData(6))
endfunction
//设置伤害
function YDWESetEventDamage takes real amount returns boolean
	return EXSetEventDamage(amount)
endfunction

// 物品----------------------------------------------------

///<summary>设置物品数据 (字符串) [JAPI]</summary>
function YDWESetItemDataString takes integer itemcode, integer data_type, string value returns boolean
	return EXSetItemDataString(itemcode, data_type, value)
endfunction
///<summary>获取物品数据 (字符串) [JAPI]</summary>
function YDWEGetItemDataString takes integer itemcode, integer data_type returns string
	return EXGetItemDataString(itemcode, data_type)
endfunction

function GetPlayerSelectedUnit takes nothing returns unit
	return MHPlayer_GetSelectUnit()
endfunction

// 获取玩家技能栏里的技能
function GetLocalAbilityId takes integer x, integer y returns integer
    return GetStartLocPrioSlot(x, y) // lua hook了此函数 返回的是message.button(x, y)
endfunction

// 修正单位的技能 变身会导致单位非法拥有被动技能
function FixUnitSkillsBug takes unit u returns nothing
	//local integer i = 1
	//local integer lv
	//loop
	//	set lv = GetUnitAbilityLevel(u, PassiveSkill_Learned[i])
	//	if lv == 0 and(GetUnitAbilityLevel(u, PassiveSkill_Real[i])> 0 or GetUnitAbilityLevel(u, PassiveSkill_SpellBook[i])> 0 or GetUnitAbilityLevel(u, PassiveSkill_Buff[i])> 0) then
	//		call UnitRemoveAbility(u, PassiveSkill_Real[i])
	//		call UnitRemoveAbility(u, PassiveSkill_SpellBook[i])
	//		call UnitRemoveAbility(u, PassiveSkill_Buff[i])
	//		call UnitRemoveAbility(u, PassiveSkill_Show[i])
	//	endif
	//	set i = i + 1
	//exitwhen i > PassiveAbilityMaxCount
	//endloop
endfunction

// 修正过后的BJ
function YDWETriggerRegisterEnterRectSimpleNull takes trigger trig, rect r returns event
    local region rectRegion = CreateRegion()
    call RegionAddRect(rectRegion, r)
    set yd_NullTempRegion = rectRegion
    set rectRegion = null
    return TriggerRegisterEnterRegion(trig, yd_NullTempRegion, null)
endfunction

function GetRealSpellUnit takes unit u returns unit
	if IsUnitDummy(u) and HaveSavedHandle(ObjectHashTable, GetHandleId(u), 0) then
		return LoadUnitHandle(ObjectHashTable, GetHandleId(u), 0)
	endif
	return u
endfunction

function GetEnableText takes boolean enable returns string
	if enable then
		return " |cFF00FF00已开启|r"
	else
		return " |cFFF00000已关闭|r"
	endif
	return null
endfunction

function GetSetupText takes string msg, boolean enable returns nothing
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, DisplayTextDuration[LocalPlayerId], "|CFFFF8000[设置]|R |c006699CC" + msg + GetEnableText(enable)) 
endfunction

function STV takes nothing returns nothing
	local integer id = LoadInteger(HY, GetHandleId(GetExpiredTimer()), 0)
	set IsAttackEffectEnabled[id] = false
endfunction

function EnableAttackEffectByTime takes integer i, real time returns nothing
	set IsAttackEffectEnabled[i] = true
	if time == 0 then
		return
	endif
	if O[i]== null then
		set O[i] = CreateTimer()
		call SaveInteger(HY, GetHandleId(O[i]), 0, i)
	endif
	if TimerGetRemaining(O[i])< time then
		call TimerStart(O[i], time, false, function STV)
	endif
endfunction

function SingleDebug takes string s returns nothing
	if TEST_MODE then
		call BJDebugMsg(s)
	endif
endfunction


function StringPos takes string str, string sub returns integer
	local integer subLen = StringLength(sub)

	local integer start = 0
	local integer end = subLen
	local string tempStr = null
	local integer length = StringLength(str)
	loop
		exitwhen start > length
		set tempStr = SubString(str, start ,subLen)
		if tempStr == sub then
			return start
		endif
		set start = start + 1
		set subLen = subLen + 1
	endloop

	return 0
endfunction




function S2V takes unit u, boolean b returns nothing
	call SaveBoolean(HY, GetHandleId(u),'CHNL', b)
endfunction
function S3V takes unit u returns boolean
	return LoadBoolean(HY, GetHandleId(u),'CHNL')
endfunction
function DelayImmediateOrderByIdOnExpired takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call IssueImmediateOrderById(LoadUnitHandle(HY, h, 0), LoadInteger(HY, h, 0))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
// 延迟调用IssueImmediateOrderById
function DelayImmediateOrderById takes unit u, integer orderId, real timeout returns nothing
	local timer t = CreateTimer()
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	call SaveInteger(HY, GetHandleId(t), 0, orderId)
	call TimerStart(t, timeout, false, function DelayImmediateOrderByIdOnExpired)
	set t = null
endfunction
function S8V takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call RemoveUnit(LoadUnitHandle(HY, h, 0))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function S9V takes unit u, real timeout returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, u)
	call TimerStart(t, timeout, false, function S8V)
	set t = null
endfunction
function TVV takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call UnitRemoveAbility(LoadUnitHandle(HY, h, 0), LoadInteger(HY, h, 0))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function TEV takes unit u, integer i, real timeout returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, u)
	call SaveInteger(HY, h, 0, i)
	call TimerStart(t, timeout, false, function TVV)
	set t = null
endfunction
function TXV takes string S, real TOV, real TRV, real TIV, real TAV, real TNV, boolean Show returns nothing
	set R3 = CreateImage(S, TOV, TRV, 0, TIV -(TOV / 2), TAV -(TRV / 2), TNV, 0, 0, 0, 2)
	call SetImageRenderAlways(R3, true)
	call ShowImage(R3, true)
endfunction
function TDV takes unit u returns nothing
	local unit d = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
	call UnitAddAbility(d,'A0R9')
	call IssueTargetOrderById(d, 852095, u)
	set d = null
endfunction
function TFV takes nothing returns nothing
	set UE = false
endfunction
function TGV takes real r returns nothing
	if TE == null then
		set TE = CreateTimer()
	endif
	if r > TimerGetRemaining(TE) then
		call TimerStart(TE, r, false, function TFV)
	endif
	set UE = true
endfunction
function THV takes unit d, string orderId, unit t returns boolean
	local boolean b = IssueTargetOrder(d, orderId, t)
	if b == false then
		call UnitShareVision(t, GetOwningPlayer(d), true)
		set b = IssueTargetOrder(d, orderId, t)
		call UnitShareVision(t, GetOwningPlayer(d), false)
	endif
	return b
endfunction
//function GetUnitPseudoRandom takes unit u, integer id, real i returns boolean
//	local integer h = GetHandleId(u)
//	local real TPV = R2I(i / 5.)* 5.
//	local real TQV = LoadReal(PrdRandomHashTable,-1, R2I(TPV / 5.)-1)
//	local real TSV = LoadReal(PrdRandomHashTable, h, id)
//	if not IsUnitType(u, UNIT_TYPE_HERO) then
//		return GetRandomInt(1, 100)< i	//如果不是英雄 则直接返回随机数
//	endif
//	if GetRandomReal(.0, 1.) < TSV + TQV then
//		call SaveReal(PrdRandomHashTable, h, id, .0)
//		return true
//	else
//		call SaveReal(PrdRandomHashTable, h, id, TSV + TQV)
//		return false
//	endif
//endfunction


function TUV takes trigger t, string s, boolean TWV returns nothing
	call TriggerRegisterPlayerChatEvent(t, SentinelPlayers[1], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, SentinelPlayers[2], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, SentinelPlayers[3], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, SentinelPlayers[4], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, SentinelPlayers[5], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, ScourgePlayers[1], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, ScourgePlayers[2], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, ScourgePlayers[3], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, ScourgePlayers[4], s, TWV)
	call TriggerRegisterPlayerChatEvent(t, ScourgePlayers[5], s, TWV)
endfunction



function GetHeroWeaponAttachPointName takes unit u returns string
	local integer i = GetUnitTypeId(u)
	if i =='EC57' or i =='Hamg' or i =='E01Y' or i =='H00K' or i =='N0HP' or i =='Ucrl' then
		return "hand"
	endif
	return "weapon"
endfunction
function GetHeroFootAttachPointName takes unit u returns string
	local integer i = GetUnitTypeId(u)
	if i =='UC76' or i =='N0HP' or i =='Ulic' or i =='O016' or i =='O017' then
		return "origin"
	endif
	return "foot"
endfunction

function GetPlayerChacheKey takes integer i returns string
	if i == 10 then
		return ":"
	elseif i == 11 then
		return ";"
	endif
	return I2S(i)
endfunction

function StorePlayerCacheData takes string missionKey, string key, integer value returns nothing
	call StoreInteger(PlayerCache, missionKey, key, value)
	call SyncStoredInteger(PlayerCache, missionKey, key)
endfunction
function StoreMetaCacheData takes string missionKey, string key, integer value returns nothing
	call StoreInteger(MetaCache, missionKey, key, value)
	call SyncStoredInteger(MetaCache, missionKey, key)
endfunction
function StoreMapIdCacheData takes string missionKey, string key, integer value returns nothing
	call StoreInteger(MapIdCache, missionKey, key, value)
	call SyncStoredInteger(MapIdCache, missionKey, key)
endfunction

function UXV takes nothing returns boolean
	local integer n = 0
	local integer i = 1
	local player p
	local boolean b = false
	loop
		set p = Player(i)
		if GetPlayerController(p) == MAP_CONTROL_USER and GetPlayerSlotState(p) == PLAYER_SLOT_STATE_PLAYING then
			set n = n + 1
		endif
		set i = i + 1
		if i == 6 then
			if (n == 0) then
				set b = true
			endif
			set i = 7
			set n = 0
		elseif i == 12 then
			if (n == 0) then
				set b = true
			endif
		endif
	exitwhen i > 11 or b
	endloop
	return b
endfunction
function GameEndStoreChacheData takes nothing returns nothing
	local integer i = 0
	local integer n = 1
	if IsStoreGameEndChacheData then
		return
	endif
	set IsStoreGameEndChacheData = true
	loop
		call StorePlayerCacheData("a", GetPlayerChacheKey(i), PlayerKillHerosCount[n])
		call StorePlayerCacheData("b", GetPlayerChacheKey(i), PlayerHeroDeathCount[n])
		call StorePlayerCacheData("c", GetPlayerChacheKey(i), PlayerAssistCount[n])
		call StorePlayerCacheData("d", GetPlayerChacheKey(i), PlayerCreepLastHitCount[n])
		call StorePlayerCacheData("e", GetPlayerChacheKey(i), PlayerCreepDenyCount[n])
		call StorePlayerCacheData("f", GetPlayerChacheKey(i), LoadInteger(HY,(400 + n), 79))
		set n = n + 1
		set i = i + 1
		if n == 6 then
			set n = 7
		endif
	exitwhen i == 10
	endloop
endfunction
function URV takes nothing returns nothing
	set FA[GetPlayerId(GetTriggerPlayer())] = true
	if UXV() then
		call GameEndStoreChacheData()
	endif
endfunction
function UIV takes nothing returns nothing
	local integer i = 1
	local trigger t = CreateTrigger()
	local player p
	loop
		set p = Player(i)
		if GetPlayerController(p) == MAP_CONTROL_USER and GetPlayerSlotState(p) == PLAYER_SLOT_STATE_PLAYING then
			call TriggerRegisterPlayerEventLeave(t, p)
		endif
		set i = i + 1
		if i == 6 then
			set i = 7
		endif
	exitwhen i == 12
	endloop
	call TriggerAddAction(t, function URV)
	set t = null
endfunction
function UAV takes nothing returns nothing
	call DisplayTextToPlayer(GetTriggerPlayer(), 0, 0, "UAV")
endfunction
function UBV takes string c returns integer
	local integer i = 0
	local string UCV = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
	local string t
	loop
		set t = SubString(UCV, i, i + 1)
	exitwhen t == null or t == c
		set i = i + 1
	endloop
	if i < 10 then
		return i + 48
	elseif i < 36 then
		return i + 65  -10
	endif
	return i + 97 -36
endfunction
function UDV takes string s returns integer
	return((UBV(SubString(s, 0, 1))* 256 + UBV(SubString(s, 1, 2)))* 256 + UBV(SubString(s, 2, 3)))* 256 + UBV(SubString(s, 3, 4))
endfunction
function UFV takes integer i returns string
	local string UCV = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
	if i >= 97 then
		return SubString(UCV, i -97 + 36, i -96 + 36)
	elseif i >= 65 then
		return SubString(UCV, i -65 + 10, i -64 + 10)
	endif
	return SubString(UCV, i -48, i -47)
endfunction
function UGV takes integer id returns string
	local integer t = id / 256
	local string r = UFV(id -256 * t)
	set id = t / 256
	set r = UFV(t -256 * id) + r
	set t = id / 256
	return UFV(t) + UFV(id -256 * t) + r
endfunction

function ThrowLog takes nothing returns nothing
	local string s = ""
	local integer i = 1
	local integer k = 1
	loop
		set k = 1
		set s = s +"
		"+I2S(i) +" :"
		loop
			if HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + k]]!= 0 then
				set s = s + UGV(HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + k]]) + " "
			endif
			set k = k + 1
		exitwhen k > MAX_SKILL_SLOTS
		endloop
		set i = i + 1
		if i == 6 then
			set i = 7
		endif
	exitwhen i > 11
	endloop
	call PreloadEndEx()
	call PreloadGenClear()
	call PreloadGenStart()
	call Preload(s)
	if GetObjectName('TEST') == "L1ch" then
		call PreloadGenEnd("exec" + R2S(GetRandomReal(0, 5000000)) + ".txt")
	endif
	call PreloadGenClear()
endfunction
function DestroyTimerAndFlushHT_P takes timer t returns nothing
	call PauseTimer(t)
	call FlushChildHashtable(ObjectHashTable, GetHandleId(t))
	call DestroyTimer(t)
endfunction
function UPV takes unit u, string s returns nothing
	call SaveStr(OtherHashTable, GetHandleId(u),'ORDR', s)
endfunction
function UQV takes unit u returns boolean
	return LoadBoolean(OtherHashTable, GetHandleId(u),'ORDR')
endfunction
function USV takes unit u, integer UTV, real x, real y returns boolean
	local boolean b
	call SaveBoolean(OtherHashTable, GetHandleId(u),'ORDR', true)
	set b = IssuePointOrderById(u, UTV, x, y)
	call SaveBoolean(OtherHashTable, GetHandleId(u),'ORDR', false)
	return b
endfunction
function UZV takes unit u, integer id returns boolean
	local item it
	local boolean U_V = false
	local boolean U0V = true
	set it = CreateItem(id, GetUnitX(u), GetUnitY(u))
	if GetUnitAbilityLevel(u,'AInv') == 0 then
		set U_V = true
		call UnitAddPermanentAbility(u,'AInv')
	endif
	if UnitAddItem(u, it) == false then
		set U0V = false
	elseif GetWidgetLife(it)> 0 then
		set U0V = false
	endif
	call RemoveItem(it)
	if U_V then
		call UnitRemoveAbility(u,'AInv')
	endif
	set it = null
	return U0V
endfunction
function U1V takes unit d, integer orderId, unit u returns boolean
	local boolean b = UnitRemoveAbility(u,'B0BI')
	local boolean U2V = IssueTargetOrderById(d, orderId, u)
	if b and U2V then
		call UZV(u,'I0HM')
	endif
	return U2V
endfunction

function GetHeroMoveSpeed takes unit u returns real
	return GetUnitMoveSpeed(u)
endfunction

function WDV takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer buffId = LoadInteger(HY, h, 1)
	local unit u = LoadUnitHandle(HY, h, 0)
	call RemoveSavedHandle(HY, GetHandleId(u), buffId)
	call UnitRemoveAbility(u, LoadInteger(HY, h, 0))
	call UnitRemoveAbility(u, buffId)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set u = null
endfunction
function WHV takes unit u, integer buffId returns nothing
	if GetUnitAbilityLevel(u, buffId) == 0 and(IsUnitType(u, UNIT_TYPE_STRUCTURE) and GetUnitAbilityLevel(u, LoadInteger(HY, GetHandleId(LoadTimerHandle(HY, GetHandleId(u), buffId)), 0)) == 0) then
		return
	endif
	call TimerStart(LoadTimerHandle(HY, GetHandleId(u), buffId), .0, false, function WDV)
	call UnitRemoveAbility(u, buffId)
endfunction
function UnitAddAbilityLevel1ToTimed takes unit u, integer abilId, integer buffId, real dur returns nothing
	local timer   t = null
	local integer h
	set FK = false
	if GetUnitAbilityLevel(u, buffId) == 0 then
		set t = CreateTimer()
	else
		set t = LoadTimerHandle(HY, GetHandleId(u), buffId)
	endif
	set h = GetHandleId(t)
	if HaveSavedInteger(HY, h, 0) and LoadInteger(HY, h, 0) != abilId then
		call UnitRemoveAbility(u, LoadInteger(HY, h, 0))
	endif
	call SaveTimerHandle(HY, GetHandleId(u), buffId, t)
	call UnitAddPermanentAbility(u, abilId)
	set FK = true
	call SaveUnitHandle(HY, h, 0, u)
	call SaveInteger(HY, h, 0, abilId)
	call SaveInteger(HY, h, 1, buffId)
	if dur > 0 then
		call TimerStart(t, dur, false, function WDV)
	endif
	set t = null
endfunction

function IsSpellingMorph takes nothing returns boolean //变身技能
	local integer id = GetSpellAbilityId()
	if id =='QM00' or id =='QM01' or id =='QB0K' or id =='QM02' or id =='QM03' or id =='QM04' or id =='A1RI' or id =='A332' then
		return true
	endif
	return false
endfunction
function WSV takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer abilId = LoadInteger(ObjectHashTable, h, 0)
	local unit u = LoadUnitHandle(ObjectHashTable, h, 0)
	local integer abilLevel = GetUnitAbilityLevel(u, LoadInteger(ObjectHashTable, h, 2))
	local boolean b = UnitRemoveAbility(u, LoadInteger(ObjectHashTable, h, 1)) == false
	local integer playerIndex = GetPlayerId(GetOwningPlayer(u))
	if abilId =='A065' and HeroSkill_BaseId[PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 6]]=='A065' then
		set abilLevel = IP[GetPlayerId(GetOwningPlayer(u))* 2 + 2]
	endif
	set FK = false
	call UnitAddAbility(u, abilId)
	if GetUnitAbilityLevel(u, abilId) == 0 or b then
		if b then
			call UnitRemoveAbility(u, abilId)
			set abilId = LoadInteger(ObjectHashTable, h, 3)
			call UnitAddAbility(u, abilId)
		else
			set abilId = LoadInteger(ObjectHashTable, h, 3)
		endif
		call UnitRemoveAbility(u, LoadInteger(ObjectHashTable, h, 4))
		set abilLevel = GetUnitAbilityLevel(u, LoadInteger(ObjectHashTable, h, 5))
	endif
	call UnitMakeAbilityPermanent(u, true, abilId)
	call UnitSetAbilityLevelWhenAlive(u, abilId, abilLevel)
	set FK = true
	if LoadBoolean(ObjectHashTable, h, 0) then
		call SaveBoolean(ObjectHashTable, GetHandleId(u), abilId, LoadBoolean(ObjectHashTable, abilId, 1))
	endif
	call DestroyTimerAndFlushHT_P(t)
	set t = null
	set u = null
endfunction
function WYV takes unit u, integer abilId, integer abilLevel returns nothing
	local unit d = CreateUnit(Player( 14),'e00E', 0, 0, 0)
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local integer WZV = LoadInteger(ObjectHashTable, abilId, 0)
	local integer dummyUnit = LoadInteger(ObjectHashTable, abilId, 1)
	local integer W0V = GetHandleId(u)
	call SaveUnitHandle(ObjectHashTable, h, 0, u)
	call SaveInteger(ObjectHashTable, h, 0, abilId)
	call SaveInteger(ObjectHashTable, h, 1, WZV)
	call SaveInteger(ObjectHashTable, h, 2, dummyUnit)
	call SaveInteger(ObjectHashTable, h, 3, LoadInteger(ObjectHashTable, dummyUnit, 2))
	call SaveInteger(ObjectHashTable, h, 4, LoadInteger(ObjectHashTable, abilId, 2))
	call SaveInteger(ObjectHashTable, h, 5, LoadInteger(ObjectHashTable, abilId, 3))
	set FK = false
	call UnitRemoveAbility(u, abilId)
	call UnitAddAbility(u, WZV)
	call UnitSetAbilityLevelWhenAlive(u, WZV, abilLevel)
	call UnitMakeAbilityPermanent(u, true, WZV)
	call SaveTimerHandle(ObjectHashTable, W0V, abilId, t)
	if LoadBoolean(ObjectHashTable, abilId, 0) then
		call SaveBoolean(ObjectHashTable, h, 0, true)
		call SaveBoolean(ObjectHashTable, W0V, abilId, LoadBoolean(ObjectHashTable, abilId, 1) == false)
	endif
	call UnitAddAbility(u,'A04R')
	call UnitAddAbility(d,'A502')
	call IssueTargetOrderById(d, 852248, u)
	call UnitRemoveAbility(u,'A04R')
	set FK = true
	call TimerStart(t, LoadReal(ObjectHashTable, abilId, abilLevel), false, function WSV)
	set d = null
	set t = null
endfunction
function W1V takes unit u, integer abilId, integer abilLevel returns nothing
	local integer W2V = LoadInteger(ObjectHashTable, abilId, 0)
	if abilLevel == 1 then
		call UnitAddAbility(u, W2V)
		call UnitMakeAbilityPermanent(u, true, W2V)
		return
	endif
	call UnitSetAbilityLevelWhenAlive(u, W2V, abilLevel)
	call UnitSetAbilityLevelWhenAlive(u, LoadInteger(ObjectHashTable, abilId, 1), abilLevel)
	call UnitSetAbilityLevelWhenAlive(u, LoadInteger(ObjectHashTable, abilId, 2), abilLevel)
endfunction
function W3V takes nothing returns nothing
	call SaveBoolean(ObjectHashTable,'A065', 0, false)
	call SaveInteger(ObjectHashTable,'A065', 0,'A528')
	call SaveInteger(ObjectHashTable,'A065', 1,'A527')
	call SaveInteger(ObjectHashTable,'A527', 0,'A065')
	call SaveInteger(ObjectHashTable,'A527', 1,'A528')
	call SaveReal(ObjectHashTable,'A065', 1, 9)
	call SaveReal(ObjectHashTable,'A065', 2, 6)
	call SaveReal(ObjectHashTable,'A065', 3, 3)

endfunction


#include "Map\\Definitions\\AbilityEventBindings.j"

function S5E takes nothing returns nothing
	call SaveBoolean(ObjectHashTable, 1,'A1FP', true)
	call SaveInteger(ObjectHashTable, 2,'A1FP','I0AB')
	call SaveInteger(ObjectHashTable, 1,'I0AB','J000')
	call SaveReal(ObjectHashTable, 0,'I0AB', 35)
	call SaveInteger(ObjectHashTable, 0,'J000','I0AB')
	call SaveBoolean(ObjectHashTable, 1,'A0B8', true)
	call SaveInteger(ObjectHashTable, 2,'A0B8','I09F')
	call SaveInteger(ObjectHashTable, 1,'I09F','J001')
	call SaveReal(ObjectHashTable, 0,'I09F', 35)
	call SaveReal(ObjectHashTable, 0,'J001', 35)
	call SaveInteger(ObjectHashTable, 0,'J001','I09F')
	call SaveBoolean(ObjectHashTable, 1,'A1WE', true)
	call SaveInteger(ObjectHashTable, 2,'A1WE','I0MU')
	call SaveInteger(ObjectHashTable, 1,'I0MU','J002')
	call SaveReal(ObjectHashTable, 0,'I09F', 50)
	call SaveReal(ObjectHashTable, 0,'J002', 50)
	call SaveInteger(ObjectHashTable, 0,'J002','I0MU')
	call SaveInteger(ObjectHashTable, 0,'I09F','A0B8')
	call SaveInteger(ObjectHashTable, 0,'I0MU','A1WE')
	call SaveInteger(ObjectHashTable, 0,'I00Z','A0T9')
	call SaveInteger(ObjectHashTable, 0,'I0AL','AChx')
	call SaveInteger(ObjectHashTable, 0,'I012','A0FD')
	call SaveInteger(ObjectHashTable, 0,'I08O','A15W')
	call SaveInteger(ObjectHashTable, 0,'I08Z','A1T7')
	call SaveInteger(ObjectHashTable, 0,'I0HI','A19M')
	call SaveInteger(ObjectHashTable, 0,'I09M','A02O')
	call SaveInteger(ObjectHashTable, 0,'I09P','A08Y')
	call SaveInteger(ObjectHashTable, 0,'I09N','A08Z')
	call SaveInteger(ObjectHashTable, 0,'I09O','A090')
	call SaveInteger(ObjectHashTable, 0,'I09L','A092')
	call SaveInteger(ObjectHashTable, 0,'I0O3','A28D')
	call SaveInteger(ObjectHashTable, 0,'I0OL','A2EA')
	call SaveInteger(ObjectHashTable, 0,'I093','A0CK')
	call SaveInteger(ObjectHashTable, 0,'I066','AIda')
	call SaveInteger(ObjectHashTable, 0,'I0K6','A1EW')
	call SaveInteger(ObjectHashTable, 0,'I0KY','A1MO')
	call SaveInteger(ObjectHashTable, 0,'I0N0','A1ZI')
	call SaveInteger(ObjectHashTable, 0,'I0NE','A1ZW')
	call SaveInteger(ObjectHashTable, 0,'I0OX','A2K7')
	call SaveInteger(ObjectHashTable, 0,'I09H','A017')
	call SaveInteger(ObjectHashTable, 0,'I0JI','A1AC')
	call SaveInteger(ObjectHashTable, 0,'I0LT','A1QD')
	call SaveInteger(ObjectHashTable, 0,'I0BE','A0JL')
	call SaveInteger(ObjectHashTable, 0,'I08Y','AIxk')
	call SaveInteger(ObjectHashTable, 0,'I08R','AIpg')
	call SaveInteger(ObjectHashTable, 0,'I0J9','AIpg')
	call SaveInteger(ObjectHashTable, 0,'I0OV','A2K4')
	call SaveInteger(ObjectHashTable, 0,'I06B','A231')
	call SaveInteger(ObjectHashTable, 0,'I0GJ','A12W')
	call SaveInteger(ObjectHashTable, 0,'I0LL','A1Q8')
	call SaveInteger(ObjectHashTable, 0,'I0GC','A0JY')
	call SaveInteger(ObjectHashTable, 0,'I0HB','A0JY')
endfunction
function S6E takes nothing returns nothing
	local player p
	local integer count = 0
	set CK[0] = 2
	set CK[1] = 2
	call UIV() // 玩家退出

	call InitAbilityCastMethodTable() // 初始化大部分技能

	call S5E()
	call W3V() // 再装填和潮汐使者
	call SetAllPlayerAbilityUnavailable('A509')
	call SetAllPlayerAbilityUnavailable('A515')
	call SetAllPlayerAbilityUnavailable('A521')
	call SetAllPlayerAbilityUnavailable('A147')
	call SetAllPlayerAbilityUnavailable('A228')
	call SetAllPlayerAbilityUnavailable('A0B8')
	call SetAllPlayerAbilityUnavailable('A1WE')
	loop
		set p = Player(count)
		call TriggerRegisterPlayerUnitEvent(UnitEventMainTrig, p, EVENT_PLAYER_UNIT_ATTACKED, null)
		call TriggerRegisterPlayerUnitEvent(UnitEventMainTrig, p, EVENT_PLAYER_UNIT_DEATH   , null)
		set count = count + 1
	exitwhen count == 15
	endloop
	set p = null
endfunction
function SetPlayerAbilityAvailableEx takes player p, integer abilId, boolean b returns nothing
	call SaveBoolean(ObjectHashTable, GetHandleId(p), abilId, b == false)
	call SetPlayerAbilityAvailable(p, abilId, b)
endfunction
function TVE takes integer id returns integer
	local integer i = 0
	loop
		if HeroListTypeId[i]== id then
			return i
		endif
		set i = i + 1
	endloop
	return - 1
endfunction

function TDE takes unit u, integer id, player p, boolean b, integer i returns nothing
	local item it = UnitAddItemById(u, id)
	call SetItemPlayer(it, p, b)
	call SetItemUserData(it, i)
	set it = null
endfunction

// 使得该技能不会受到重置单位所有冷却的影响
function SetSkillDisableRefreshCoolDown takes integer skillId returns nothing
	set DisableRefreshCoolDownSkillId[0] = DisableRefreshCoolDownSkillId[0] + 1
	set DisableRefreshCoolDownSkillId[DisableRefreshCoolDownSkillId[0]] = skillId
endfunction

// 重置单位技能 但有一些技能是不会被重置的
function UnitResetCooldownEx takes unit whichUnit returns nothing
	//local integer i = 0
	//loop
	//exitwhen i > DisableRefreshCoolDownSkillId[0]
	//	if GetUnitAbilityLevel(whichUnit, DisableRefreshCoolDownSkillId[i]) > 0 then
	//		set Temp__ArrayReal[i] = YDWEGetUnitAbilityState(whichUnit, DisableRefreshCoolDownSkillId[i], 1)
	//	endif
	//	set i = i + 1
	//endloop
	call UnitResetCooldown(whichUnit)
	//set i = 0
	//loop
	//exitwhen i > DisableRefreshCoolDownSkillId[0]
	//	if Temp__ArrayReal[i] > 0 then
	//		call YDWESetUnitAbilityState(whichUnit, DisableRefreshCoolDownSkillId[i], 1, Temp__ArrayReal[i])
	//	endif
	//	set i = i + 1
	//endloop
endfunction

function TFE takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	local integer i = 0
	local integer k = 5
	local integer array TGE
	local player array THE
	local integer id
	local item it
	set TGE[0] = 0
	set TGE[1] = 0
	set TGE[2] = 0
	set TGE[3] = 0
	set TGE[4] = 0
	set TGE[5] = 0
	call DisableTrigger(UnitManipulatItemTrig)
	loop
		set it = UnitItemInSlot(u, i)
		set id = GetItemIndex(it)
		if id == Item_BlackKingBar10 or id == Item_BlackKingBar9 or id == Item_BlackKingBar8 or id == Item_BlackKingBar7 or id == Item_BlackKingBar6 or id == Item_BlackKingBar5 or id == Item_HelmOfTheDominator or id == Item_NecronomiconLevel1 or id == Item_NecronomiconLevel2 or id == Item_NecronomiconLevel3 or id == Item_HandOfMidas or id == Item_RefresherOrb or id == Item_ArcaneRing or id == Item_ArcaneBoots then
			set TGE[i] = GetItemTypeId(it)
			set THE[i] = GetItemPlayer(it)
			call RemoveItem(it)
		endif
		set i = i + 1
	exitwhen i > k
	endloop
	call UnitResetCooldownEx(u)
	//call TimerStart(PlayerUltimateAbility1Timer[GetPlayerId(p)], 0, false, null)
	//call TimerStart(PlayerUltimateAbility2Timer[GetPlayerId(p)], 0, false, null)
	
	set i = 0
	set k = 5
	loop
		if TGE[i]> 0 then
			set it = CreateItem(TGE[i], 0, 0)
			call SetItemPlayer(it, THE[i], false)
			call SetItemUserData(it, 1)
			call UnitAddItem(u, it)
		endif
		set i = i + 1
	exitwhen i > k
	endloop
	call EnableTrigger(UnitManipulatItemTrig)
	set it = null
	set p = null
endfunction
function T2E takes nothing returns nothing
	call DisplayTimedTextToPlayer(Player(1), .0, .0, 20., "Selected unit id: " + UGV(GetUnitTypeId(GetTriggerUnit())) + " (" + I2S(GetUnitTypeId(GetTriggerUnit())) + ")")
endfunction
function T3E takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetOwningPlayer(GetTriggerUnit()), .0, .0, 20., "You used skill # " + UGV(GetSpellAbilityId()) + " (" + I2S(GetSpellAbilityId()) + ")")
endfunction
function T4E takes nothing returns nothing
	if IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) then
		if OrderId2StringBJ(GetIssuedOrderId()) != "smart" then
			call DisplayTimedTextToPlayer(GetOwningPlayer(GetTriggerUnit()), .0, .0, 20., "Skill order: " + OrderId2StringBJ(GetIssuedOrderId()) + " (" + I2S(GetIssuedOrderId()) + ") " + GetObjectName(GetIssuedOrderId()))
		endif
	endif
endfunction

function T6E takes integer playerIndex returns boolean
	if LOD_DEBUGMODE then
		return true
	endif
	return((GetPlayerController(Player(playerIndex)) == MAP_CONTROL_USER) and(GetPlayerSlotState(Player(playerIndex)) == PLAYER_SLOT_STATE_PLAYING))
endfunction
function UIE takes integer UDE returns integer
	return UDE
endfunction
function UFE takes nothing returns integer
	local integer TTV
	local integer i
	loop
		set TTV = UIE(GetRandomInt(1, MAX_HERO_INDEX))
		set i = 0
		if ZQ[TTV]== false then
			return HeroListTypeId[TTV]
		endif
	exitwhen false
	endloop
	return HeroListTypeId[1]
endfunction
function GetUnitMissProbability takes unit whichUnit returns integer
	local real probability = 1
	local integer inventorySize
	local integer i = 0
	local item it
	local integer level
	// 模糊
	if IsAttackEffectEnabled[4] then
		set level = GetUnitAbilityLevel(whichUnit,'A03P')*(1 -GetUnitAbilityLevel(whichUnit,'A36D'))
		if level > 0 then
			set probability = probability *(.9 -0.1 * level)
		endif
	endif
	// 醉拳
	if IsAttackEffectEnabled[1] then
		set level = GetUnitAbilityLevel(whichUnit,'A0MX')*(1 -GetUnitAbilityLevel(whichUnit,'A36D'))
		if level > 0 then
			set probability = probability *(.95 -0.05 * level)
		endif
	endif
	if IsAttackEffectEnabled[2]or IsAttackEffectEnabled[3]or IsAttackEffectEnabled[6] then
		//set UQE = LoadInteger(HY, GetHandleId(u),'BFLY')	//蝴蝶buff 需要修改
		set inventorySize = UnitInventorySize(whichUnit)
		loop
		exitwhen i > inventorySize
			set it = UnitItemInSlot(whichUnit, i)
			if it != null then
				if GetItemIndex(it) == Item_TheButterfly then
					// 蝴蝶 35%
					if GetUnitAbilityLevel(whichUnit,'AIev') > 0 then
						set probability = probability * .65
					endif
				elseif GetItemIndex(it) == Item_TalismanOfEvasion or GetItemIndex(it) == Item_HeavenHalberd then
					// 闪避护符和天堂之戟 25%
					set probability = probability * .75
				endif
			endif
			set i = i + 1
		endloop
		set it = null
	endif
	if IsAttackEffectEnabled[5] then
		if GetUnitAbilityLevel(whichUnit,'A39G') == 1 then
			set probability = probability * .75
		endif
		if GetUnitAbilityLevel(whichUnit,'A39M') == 1 then
			set probability = probability * .75
		endif
	endif
	// debug call SingleDebug(" 闪避几率 "+I2S( 100-R2I(probability *100) ) )
	return  100 -R2I(probability * 100 )
endfunction
function UUE takes integer c, integer c2 returns integer
	if c == 0 then
		return c2
	endif
	return  100 -( 100 -c)*( 100 -c2)/ 100 
endfunction
// 获取单位致盲几率
function GetUnitBlind takes unit u returns integer
	local integer c = 0
	local integer ch
	if IsAttackEffectEnabled[14] then
		if GetUnitAbilityLevel(u,'B02P') == 1 then
			set c = 100 
		endif
	endif
	if c != 100  then
		if IsAttackEffectEnabled[8] then
			if GetUnitAbilityLevel(u,'BNdh') == 1 then
				if GetUnitAbilityLevel(u,'A3PU') == 1 then
					set c = 75
				elseif GetUnitAbilityLevel(u,'A3PR') == 1 then
					set c = 45
				elseif GetUnitAbilityLevel(u,'A3PS') == 1 then
					set c = 55
				elseif GetUnitAbilityLevel(u,'A3PT') == 1 then
					set c = 65
				endif
			endif
		endif
		if IsAttackEffectEnabled[9] then
			if GetUnitAbilityLevel(u,'B01D') == 1 then
				if GetUnitAbilityLevel(u,'A3PY') == 1 then
					set c = UUE(c, 60)
				elseif GetUnitAbilityLevel(u,'A3PV') == 1 then
					set c = UUE(c, 30)
				elseif GetUnitAbilityLevel(u,'A3PW') == 1 then
					set c = UUE(c, 40)
				elseif GetUnitAbilityLevel(u,'A3PX') == 1 then
					set c = UUE(c, 50)
				endif
			endif
		endif
		if IsAttackEffectEnabled[B] then
			// 烟雾
			if GetUnitAbilityLevel(u,'Bhea') == 1 then
				set c = UUE(c, 30 + 10 * F)
			endif
		endif
		if IsAttackEffectEnabled[I] then
			// 致盲之光
			if GetUnitAbilityLevel(u,'B09K') == 1 then
				set c = UUE(c, 80)
			endif
		endif
		if IsAttackEffectEnabled[A] then
			// 伤残恐惧
			if GetUnitAbilityLevel(u,'B02M') == 1 then
				set c = UUE(c, 50)
			endif
		endif
		if IsAttackEffectEnabled[N] then
			// 辉耀
			if GetUnitAbilityLevel(u,'B3DJ') == 1 then
				set c = UUE(c, 17)
			endif
		endif
		if IsAttackEffectEnabled[D] then
			// 日耀
			if GetUnitAbilityLevel(u,'B39I') == 1 then
				set c = UUE(c, 25)
			endif
		endif
		if IsAttackEffectEnabled[16] then
			// 旋风飞斧
			if GetUnitAbilityLevel(u,'B00C') == 1 then
				set c = UUE(c, 60)
			endif
		endif
	endif
	//call BJDebugMsg("致盲"+I2S(c))
	return c
endfunction
function UYE takes integer id returns boolean
	return id =='I0OV' or id =='I0J6' or id =='I0AI'
endfunction
function U_E takes integer id returns boolean
	return id =='A0MX' or id =='QP0H' or id =='A03P' or id =='QP0R'
endfunction

function U7E takes unit u, integer U8E returns nothing
	local integer i = 0
	local integer U9E
	local integer abilLevel
	local integer WXV
	set U8E = U8E -28
	loop
		call UnitRemoveAbility(u, VC[i])
		set i = i + 1
	exitwhen i > 8
	endloop
	if U8E <= 0 then
		return
	endif
	set WXV = R2I(U8E / 2) + 1
	set U9E = R2I(WXV / 4)
	set abilLevel = WXV -(U9E * 4) + 1
	call UnitAddPermanentAbility(u, VC[U9E])
	call UnitMakeAbilityPermanent(u, true,'EVA0'+ U9E)
endfunction
function WVE takes player p, boolean WXE returns nothing
	set WXE = not WXE
	call SetPlayerAbilityAvailable(p,'EVA1', WXE)
	call SetPlayerAbilityAvailable(p,'EVA2', WXE)
	call SetPlayerAbilityAvailable(p,'EVA3', WXE)
	call SetPlayerAbilityAvailable(p,'EVA4', WXE)
	call SetPlayerAbilityAvailable(p,'EVA5', WXE)
	call SetPlayerAbilityAvailable(p,'EVA6', WXE)
	call SetPlayerAbilityAvailable(p,'EVA7', WXE)
	call SetPlayerAbilityAvailable(p,'EVA8', WXE)
	call SetPlayerAbilityAvailable(p,'P119', WXE)
	call SetPlayerAbilityAvailable(p,'P239', WXE)
	call SetPlayerAbilityAvailable(p,'P239', WXE)
	call SetPlayerAbilityAvailable(p,'A1BZ', WXE)
	call SetPlayerAbilityAvailable(p,'A2K6', WXE)
	call SetPlayerAbilityAvailable(p,'AIev', WXE)
	call SetPlayerAbilityAvailable(p,'ACes', WXE)
endfunction

function GetGameTime takes nothing returns real
	return TimerGetElapsed(GameTimer)
endfunction

function WRE takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local real time = GetGameTime()
	if LoadReal(HY, h, 0)< time then
		call RemoveSavedHandle(HY, GetHandleId(LoadUnitHandle(HY, h, 0)),'EVAS')
		call WVE(GetOwningPlayer(LoadUnitHandle(HY, h, 0)), false)
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
	endif
	set t = null
endfunction
// 更新闪避
function WAE takes unit u returns nothing
	local real ev = 1
	local integer i
	if not IsUnitBroken(u) then
		if (GetUnitAbilityLevel(u,'A0MX'))> 0 then
			set ev = ev *(1 -(((GetUnitAbilityLevel(u,'A0MX'))* 5 + 5)* .01))
		endif
		if (GetUnitAbilityLevel(u,'A03P'))> 0 then
			set ev = ev *(1 -0.1 -(GetUnitAbilityLevel(u,'A03P'))* .1)
		endif
	endif
	if (GetUnitAbilityLevel(u,'A39M')) == 1 then
		set ev = ev * .75
	endif
	if GetUnitAbilityLevel(u,'A2K6')> 0 then
		set i = GetUnitItemCountById(u,'I0OV')
		loop
			set ev = ev *(1 -0.25)
			set i = i -1
		exitwhen i == 0
		endloop
	endif
	if GetUnitAbilityLevel(u,'A1BZ')> 0 then
		set i = GetUnitItemCountById(u,'I0J6')
		loop
			set ev = ev *(1 -0.25)
			set i = i -1
		exitwhen i == 0
		endloop
	endif
	if GetUnitAbilityLevel(u,'AIev')> 0 then
		set i = GetUnitItemCountById(u,'I0AI')
		loop
			set i = i -1
			set ev = ev *(1 -0.35)
		exitwhen i <= 0
		endloop
	endif
	call U7E(u, R2I((1 -ev)* 100 ))
	set u = null
endfunction
function EvasionStacking takes nothing returns nothing
	local eventid WNE = GetTriggerEventId()
	if WNE == EVENT_PLAYER_UNIT_PICKUP_ITEM or WNE == EVENT_PLAYER_UNIT_DROP_ITEM or WNE == EVENT_PLAYER_UNIT_PAWN_ITEM then
		if (UYE(GetItemTypeId(GetManipulatedItem()))) then
			call WAE(GetTriggerUnit())
		endif
	elseif WNE == EVENT_PLAYER_HERO_SKILL then
		if U_E(GetLearnedSkill()) then
			call WAE(GetTriggerUnit())
		endif
	else
		if U_E(TempInt) then
			call WAE(GetTriggerUnit())
		endif
	endif
endfunction
function MessengerIsDead takes unit u returns boolean
	return IsUnitType(u, UNIT_TYPE_DEAD) or 0.405 > GetWidgetLife(u)
endfunction
function WHE takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 0)
	local unit targetUnit = LoadUnitHandle(HY, h, 1)
	if IsUnitDeath(whichUnit) == false and UnitAlive(targetUnit) then
		call IssueTargetOrderById(whichUnit, 851983, targetUnit)
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set whichUnit = null
	set targetUnit = null
	set t = null
endfunction
function WPE takes unit whichUnit, unit targetUnit returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, 0, false, function WHE)
	call SaveUnitHandle(HY, h, 0, whichUnit)
	call SaveUnitHandle(HY, h, 1, targetUnit)
	set t = null
endfunction
function WQE takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local unit u = LoadUnitHandle(HY, GetHandleId(t), 0)
	if UnitAlive(u) then
		if IsUnitHidden(u) == false then
			call SelectUnitAddForPlayer(u, GetOwningPlayer(u))
			call RemoveSavedHandle(HY, GetHandleId(t), 0)
			call DestroyTimer(t)
		endif
	else
		call RemoveSavedHandle(HY, GetHandleId(t), 0)
		call DestroyTimer(t)
	endif
	set t = null
	set u = null
endfunction
function WSE takes unit u returns nothing
	local timer t = CreateTimer()
	call TimerStart(t, .05, true, function WQE)
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	set t = null
endfunction
function GetUnitDistanceEx takes unit whichUnit, unit targetUnit returns real
	local real sx = GetUnitX(whichUnit)
	local real sy = GetUnitY(whichUnit)
	local real tx = GetUnitX(targetUnit)
	local real ty = GetUnitY(targetUnit)
	if whichUnit == null or targetUnit == null then
		return I2R( 1410065407)
	else
		return SquareRoot((sx -tx)*(sx -tx) +(sy -ty)*(sy -ty))
	endif
	return 1.
endfunction
function W1E takes unit u returns nothing	//召唤单位是否选择
	if IsPlayerAutoSelectSummoned[GetPlayerId(GetOwningPlayer(u))]and GetUnitAbilityLevel(u,'B06L') == 0 and GetUnitAbilityLevel(u,'B098') == 0 and GetUnitDistanceEx(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))], u)< 1000 then
		if IsUnitHidden(u) == false then
			call SelectUnitAddForPlayer(u, GetOwningPlayer(u))
		else
			call WSE(u)
		endif
	endif
endfunction
function W2E takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer k = LoadInteger(HY, h, 0)
	local integer level = LoadInteger(HY, h, 1)
	if UnitAlive(u) then
		if GetUnitAbilityLevel(u, PassiveSkill_Real[k])< level then
			call SetUnitAbilityLevel(u, PassiveSkill_Real[k], level)
			call SetUnitAbilityLevel(u, PassiveSkill_Show[k], level)
		endif
		call FlushChildHashtable(HY, h)
		call PauseTimer(t)
		call DestroyTimer(t)
	endif
	set u = null
	set t = null
endfunction
function W3E takes unit u, integer k, integer level returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, u)
	call SaveInteger(HY, h, 0, k)
	call SaveInteger(HY, h, 1, level)
	call TimerStart(t, 1, true, function W2E)
	set t = null
endfunction
function W4E takes integer id returns nothing
	local unit u = GetTriggerUnit()
	local player p = GetOwningPlayer(u)
	local integer k = GetPassiveSkillIndexByLearnedId(id)
	local integer level
	if k > 0 then
		set level = GetUnitAbilityLevel(u, PassiveSkill_Learned[k])
		if level == 1 then
			call UnitAddPermanentAbility(u, PassiveSkill_SpellBook[k])
			call UnitMakeAbilityPermanent(u, true, PassiveSkill_Real[k])
			call UnitAddPermanentAbility(u, PassiveSkill_Show[k])
		else//如果单位死了 那不直接升级技能 而不是开个计时器循环检查单位是否存活
			if UnitAlive(u) then
				call SetUnitAbilityLevel(u, PassiveSkill_Real[k], level)
				call SetUnitAbilityLevel(u, PassiveSkill_Show[k], level)
				if PassiveSkill_Learned[k]=='Q0BK'then
					call SetUnitAbilityLevel(u,'A0BM', level)
				endif
			elseif not Mode__DeathMatch  then
				call W3E(u, k, level)
			endif
		endif
	endif
	set u = null
	set p = null
endfunction
// 黑夜猎手 和 麻痹之咬
function W5E takes nothing returns nothing
	local integer id = GetLearnedSkill()
	local unit u = GetTriggerUnit()
	local player p = GetOwningPlayer(u)
	local integer k = GetPassiveSkillIndexByLearnedId(id)
	local integer level
	if k > 0 then
		set level = GetUnitAbilityLevel(u, PassiveSkill_Learned[k])
		if level == 1 then
			if id !='A086' then
				call UnitAddPermanentAbility(u, PassiveSkill_SpellBook[k])
				call UnitMakeAbilityPermanent(u, true, PassiveSkill_Real[k])
				call UnitAddPermanentAbility(u, PassiveSkill_Show[k])
			endif
		elseif level > 0 then
			if id !='A086' then
				call UnitSetAbilityLevelWhenAlive(u, PassiveSkill_Real[k], level)
				call UnitSetAbilityLevelWhenAlive(u, PassiveSkill_Show[k], level)
				if PassiveSkill_Learned[k]=='Q0BK'then
					call UnitSetAbilityLevelWhenAlive(u,'A0BM', level)
				endif
			endif
		endif
	endif
	set u = null
endfunction
function W6E takes unit u, integer id returns nothing
	if id =='A1IQ' then
		if GetHeroLevel(u)> 4 and GetUnitAbilityLevel(u,'A524') == 0 then
			call UnitAddPermanentAbility(u,'A524')
		endif
		if GetHeroLevel(u)> 13 then
			call SetUnitAbilityLevel(u,'A524', 4)
		elseif GetHeroLevel(u)> 10 then
			call SetUnitAbilityLevel(u,'A524', 3)
		elseif GetHeroLevel(u)> 7 then
			call SetUnitAbilityLevel(u,'A524', 2)
		endif
	elseif id =='QB0G' or id =='A0AR' then
		if GetHeroLevel(u)> 13 then
			call SetUnitAbilityLevel(u,'A2AI', 4)
		elseif GetHeroLevel(u)> 10 then
			call SetUnitAbilityLevel(u,'A2AI', 3)
		elseif GetHeroLevel(u)> 7 then
			call SetUnitAbilityLevel(u,'A2AI', 2)
		elseif GetHeroLevel(u)> 4 then
			call UnitAddPermanentAbility(u,'A2AI')
		endif
	endif
endfunction
function W7E takes integer id returns integer
	call W6E(GetTriggerUnit(), id)
	//if id =='A2JR' then
	//	return 'A2JK'
	//else
	//if id =='Z318' then
	//	return 'A0BR'
	//else
		
	if id =='QF87' then
		return ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID
	elseif id =='P247' then
		return 'A086'
	endif
	return id
endfunction
function W8E takes integer W9E returns integer
	local integer i = 1
	local integer k = 0
	loop
		if W9E == PassiveSkill_Learned[i]or W9E == PassiveSkill_Show[i]or W9E == PassiveSkill_Real[i]or W9E == PassiveSkill_SpellBook[i] then
			set k = i
		endif
		set i = i + 1
	exitwhen k > 0 or i > PassiveAbilityMaxCount
	endloop
	return k
endfunction
function W8EP takes integer W9E returns integer
	local integer i = 1
	local integer k = 0
	loop
		if W9E == PassiveSkill_Learned[i]or W9E == PassiveSkill_Show[i]or W9E == PassiveSkill_Illusion[i] or W9E == PassiveSkill_Real[i]or W9E == PassiveSkill_SpellBook[i] then
			set k = i
		endif
		set i = i + 1
	exitwhen k > 0 or i > PassiveAbilityMaxCount
	endloop
	return k
endfunction

function YDWEId2S takes integer value returns string
	local string charMap = bj_AllString
	local string result = ""
	local integer remainingValue = value
	local integer charValue
	local integer byteno
	set byteno = 0
	loop
		set charValue = ModuloInteger(remainingValue, 256)
		set remainingValue = remainingValue / 256
		set result = SubString(charMap, charValue, charValue + 1) + result
		set byteno = byteno + 1
	exitwhen byteno == 4
	endloop
	return result
endfunction

function YDWES2Id takes string targetstr returns integer
	local string originstr = bj_AllString
	local integer strlength = StringLength(targetstr)
	local integer a = 0
	local integer b = 0
	local integer numx = 1
	local integer result = 0
	loop
	exitwhen b > strlength - 1
		set numx = R2I(Pow(256, strlength - 1 - b))
		set a = 1
		loop
		exitwhen a > 255
			if SubString(targetstr, b, b + 1) == SubString(originstr, a, a + 1) then
				set result = result + a * numx
				set a = 256
			endif
			set a = a + 1
		endloop
		set b = b + 1
	endloop
	return result
endfunction

#include "Map\\GamePlay\\HeroLifecycle\\LevelUp.j"


// 立即停止一次单位的动作
function EXStopUnit takes unit u returns nothing
	call EXPauseUnit(u, true)
	call IssueImmediateOrderById(u, 851972)
	call EXPauseUnit(u, false)
endfunction


function YAE takes nothing returns nothing
	local integer id = GetIssuedOrderId()
	if (GetUnitTypeId(GetTriggerUnit())=='hfoo') then
		if (id == 851996 or id == 851995 or id == 851997 or id == 852467 or id == 851973 or id == 851972) == false then
			call DisableTrigger(GetTriggeringTrigger())
			call EXStopUnit(GetTriggerUnit())
			call EnableTrigger(GetTriggeringTrigger())
		endif
	endif
	if not IsPickingHero then
		call DestroyTrigger(GetTriggeringTrigger())
	endif
endfunction
function YBE takes nothing returns nothing
	local unit u = GetEnumUnit()
	call CreateUnit(GetOwningPlayer(u),'n00C', GetUnitX(u), GetUnitY(u), .0)
	call PanCameraToTimed(GetUnitX(u), GetUnitY(u), .0)
	call KillUnit(u)
	set u = null
endfunction
function YCE takes player p returns nothing
	call CreateUnit(p,'n00C',-7252, 6993, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-7252, 6666, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-7252, 6340, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-6775, 6993, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-6775, 6340, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-6775, 6666, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-6412, 6993, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-6412, 6666, bj_UNIT_FACING)
	call CreateUnit(p,'n00C',-6412, 6340, bj_UNIT_FACING)
endfunction
function YHE takes nothing returns boolean
	return GetUnitTypeId(GetFilterUnit())=='etol'
endfunction
function YJE takes nothing returns boolean
	return GetUnitTypeId(GetFilterUnit())=='unpl'
endfunction
function YQE takes integer YTE returns nothing
	local group g = CreateGroup()
	set SM = true
	if YTE == 1 then
		call GroupEnumUnitsInRect(g, bj_mapInitialPlayableArea, Condition(function YHE))
	else
		call GroupEnumUnitsInRect(g, bj_mapInitialPlayableArea, Condition(function YJE))
	endif
	call ForGroup(g, function YBE)
	call DestroyGroup(g)
	set g = null
endfunction
function YUE takes integer playerIndex returns integer
	local integer xx = 0
	loop
		if ZL[xx]== playerIndex then
			return xx
		endif
		set xx = xx + 1
	exitwhen xx > 12
	endloop
	return 0
endfunction
function YWE takes nothing returns nothing
	local integer i = 0
	local boolean b = true
	local boolean bb = false
	loop
		if (GetPlayerController(Player(ZL[i])) == MAP_CONTROL_USER) and(GetPlayerSlotState(Player(ZL[i])) == PLAYER_SLOT_STATE_PLAYING) then
			set bb = true
			if not RM[ZL[i]] then
				set b = false
				exitwhen true
			endif
		endif
		set i = i + 1
	exitwhen i > 5
	endloop
	if b and bb then
		call YQE(1)
	endif
	set i = 6
	set b = true
	set bb = false
	loop
		if (GetPlayerController(Player(ZL[i])) == MAP_CONTROL_USER) and(GetPlayerSlotState(Player(ZL[i])) == PLAYER_SLOT_STATE_PLAYING) then
			set bb = true
			if not RM[ZL[i]] then
				set b = false
				exitwhen true
			endif
		endif
		set i = i + 1
	exitwhen i > 11
	endloop
	if b and bb then
		call YQE(2)
	endif
endfunction
// b为false时 为-ff指令 
function YYE takes integer playerIndex, boolean b returns nothing
	local player p = Player(playerIndex)
	if not(SM) and Mode__FastFinish then
		if b then
			set RM[playerIndex] = true
			call YWE()
			return
		endif
		if GetPlayerState(p, PLAYER_STATE_RESOURCE_LUMBER)>= 10 then
			if not(RM[playerIndex]) then
				call DisplayTimedTextToPlayer(LocalPlayer, .0, .0, 10., "|c00FF0000[FF] |r" + "|c006699CC" + "玩家 " + PlayerColorHex[playerIndex] + PlayersName[playerIndex] + "|r" + "|c006699CC" + " 投票决定快速结束." + "|r")
				set RM[playerIndex] = true
				call YWE()
			else
				call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c00FF0000[FF] |r" + "|c006699CC" + "您已投票." + "|r")
			endif
		else
			call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c00FF0000[FF] |r" + "|c006699CC" + "你只能在开局10分钟以后输入快速结束命令." + "|r")
		endif
	endif
	set p = null
endfunction
function AddPlayerResourceGold takes player p, integer goldBonus returns integer
	if LoadReal(OtherHashTable, GetHandleId(p), 25)> GetGameTime() then
		set goldBonus = R2I(goldBonus * .4)
	endif
	call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, goldBonus + GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD))
	return goldBonus
endfunction
function Y0E takes player p returns nothing
	local integer Y1E = 0
	if not(SM) then
		call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c00FF0000[FF] |r" + "|c006699CC" + "以下是玩家是否同意快速结束情况." + "|r")
		loop
			if ((GetPlayerController(Player(ZL[Y1E])) == MAP_CONTROL_USER) and(GetPlayerSlotState(Player(ZL[Y1E])) == PLAYER_SLOT_STATE_PLAYING)) then
				if RM[ZL[Y1E]] then
					call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c006699CC[|r" + "|c0066FF66Y|r" + "|c006699CC]|r" + " " + TM + PlayerColorHex[ZL[Y1E]] + PlayersName[ZL[Y1E]] + "|r")
				else
					call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c006699CC[|r" + "|c00C83264N|r" + "|c006699CC]|r" + " " + TM + PlayerColorHex[ZL[Y1E]] + PlayersName[ZL[Y1E]] + "|r")
				endif
			elseif Y1E == 0 then
				call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c00ff0303近卫军团|r")
			elseif Y1E == 6 then
				call DisplayTimedTextToPlayer(p, .0, .0, 10., "|c0020c000天灾军团|r")
			endif
			set Y1E = Y1E + 1
		exitwhen Y1E > 12
		endloop
	endif
endfunction
function Y3E takes nothing returns nothing
	local integer xx = 0
	loop
		set ZL[xx] = xx
		set xx = xx + 1
	exitwhen xx > 12
	endloop
endfunction

function Y8E takes nothing returns boolean
	call SuspendHeroXP(LoadUnitHandle(HY,(GetHandleId(GetTriggeringTrigger())), 2), true)
	return false
endfunction
// 设置等级上限
function Y9E takes nothing returns nothing
	local trigger t
	local integer h
	local unit whichUnit = GetTriggerUnit()
	local integer SkillPoints = GetHeroSkillPoints(whichUnit)
	if GetHeroLevel(whichUnit)>= TL then
		call SuspendHeroXP(whichUnit, true)
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call SaveUnitHandle(HY, h, 2,(GetTriggerUnit()))
		call TriggerRegisterTimerEvent(t, .1, true)
		call TriggerAddCondition(t, Condition(function Y8E))
		set t = null
	endif
	set whichUnit = null
endfunction
function GetDistanceBetween takes real x1, real y1, real x2, real y2 returns real
	return SquareRoot((x1 -x2) * (x1 -x2) + (y1 -y2) * (y1 -y2))
endfunction

// 有再装填
function IsUnitHaveRearmAbility takes unit u returns boolean
	return GetUnitAbilityLevel(u,'Y076') == 1 or GetUnitAbilityLevel(u,'A065')> 0 or GetUnitAbilityLevel(u,'A527')> 0 or GetUnitAbilityLevel(u,'A528')> 0 or IsPlayerSkillPickedByIndex(GetOwningPlayer(u), 76)
endfunction
function ZME takes integer playerIndex, integer ZSE returns integer
	local integer xx = 1
	loop
		set ZSE = W7E(ZSE)
		if (HeroSkill_BaseId[PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]]== ZSE) then
			return PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]
		endif
		set xx = xx + 1
	exitwhen xx > 4 + ExtraSkillsCount
	endloop
	return 0
endfunction
function ZTE takes unit trigUnit, integer id returns integer
	local integer i = GetPlayerId(GetOwningPlayer(trigUnit))
	local integer Z_E = HeroSkill_SpecialId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + id]]
	local integer Z0E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + id]]
	if Z_E != null then
		if GetUnitAbilityLevel(trigUnit, Z_E)> 0 then
			return GetUnitAbilityLevel(trigUnit, Z_E)
		endif
	endif
	return GetUnitAbilityLevel(trigUnit, Z0E)
endfunction

function VIX takes location l, real d, real a returns location
	return Location(GetLocationX(l) + d * Cos(a * bj_DEGTORAD), GetLocationY(l) + d * Sin(a * bj_DEGTORAD))
endfunction
function EnumDestructablesInCircleFilter takes nothing returns boolean
	local real dx = GetDestructableX(GetFilterDestructable())-0.0
	local real dy = GetDestructableY(GetFilterDestructable())-0.0
	return(dx * dx + dy * dy <= bj_enumDestructableRadius)
endfunction
function VNX takes player whichPlayer returns force
	set Q1V = CreateForce()
	call ForceEnumEnemies(Q1V, whichPlayer, null)
	return Q1V
endfunction
function VCX takes itemtype VDX, integer VFX returns nothing
	local group g
	set bj_stockPickedItemType = VDX
	set bj_stockPickedItemLevel = VFX
	set g = CreateGroup()
	call GroupEnumUnitsOfType(g, "marketplace", null)
	call ForGroup(g, function UpdateEachStockBuildingEnum)
	call DestroyGroup(g)
	set g = null
endfunction
function VGX takes nothing returns nothing
	local integer pickedItemId
	local itemtype VHX
	local integer VJX = 0
	local integer VKX = 0
	local integer VFX
	set VFX = 1
	loop
		if (bj_stockAllowedPermanent[VFX]) then
			set VKX = VKX + 1
			if (GetRandomInt(1, VKX) == 1) then
				set VHX = ITEM_TYPE_PERMANENT
				set VJX = VFX
			endif
		endif
		if (bj_stockAllowedCharged[VFX]) then
			set VKX = VKX + 1
			if (GetRandomInt(1, VKX) == 1) then
				set VHX = ITEM_TYPE_CHARGED
				set VJX = VFX
			endif
		endif
		if (bj_stockAllowedArtifact[VFX]) then
			set VKX = VKX + 1
			if (GetRandomInt(1, VKX) == 1) then
				set VHX = ITEM_TYPE_ARTIFACT
				set VJX = VFX
			endif
		endif
		set VFX = VFX + 1
	exitwhen VFX > 10
	endloop
	if (VKX == 0) then
		set VHX = null
		return
	endif
	call VCX(VHX, VJX)
	set VHX = null
endfunction
function VLX takes nothing returns nothing
	call VGX()
	call TimerStart(bj_stockUpdateTimer, bj_STOCK_RESTOCK_INTERVAL, true, function VGX)
endfunction
function VMX takes nothing returns nothing
	local integer i
	local integer j
	local integer h
	local integer v
	local string VPX = "abcdefghijklmnopqrstuvwxyz0123456789 -=,."
	local integer array VQX
	local boolean array VSX
	set VSX[0] = true
	set VSX[50] = true
	set VSX[60] = true
	set VSX[70] = true
	set VSX[80] = true
	set VSX[90] = true
	set VSX[ 100 ] = true
	set i = 0
	set j = 0
	loop
		if VSX[j] then
			set j = j + 1
		endif
	exitwhen j >= 256
		set VQX[j] = i
		set i = i + 1
		set j = j + 1
	endloop
	set i = 0
	loop
	exitwhen i >= 12
		set h = R2I( 100 * GetPlayerHandicap(Player(i)))
		if not VSX[h] then
			set h = VQX[h]
			set v = h / 6
			set h = h -v * 6
			call SetPlayerHandicap(Player(i), 1)
			set G2 = G2 + SubString(VPX, v, v + 1)
		endif
		set i = i + 1
	endloop
endfunction

// 多面板项目操作
function SetMultiboardItemText takes multiboard mb, integer c, integer r, string s returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemValue(mbt, s)
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
// c = 列; r = 行
function SetMultiboardItemIcon takes multiboard mb, integer c, integer r, string s returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemIcon(mbt, s)
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
function SetMultiboardItemStyle takes multiboard mb, integer c, integer r, boolean showValue, boolean showIcon returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemStyle(mbt, showValue, showIcon)
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
function SetMultiboardItemValueColor takes multiboard mb, integer c, integer r, real V1X, real g, real b, real a returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemValueColor(mbt, PercentTo255(V1X), PercentTo255(g), PercentTo255(b), PercentTo255(100. -a))
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
function SetMultiboardItemWidth takes multiboard mb, integer c, integer r, real w returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemWidth(mbt, w /  100 )
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction

function V3X takes integer i returns destructable
	if i > 16000 then
		return LY[i  -16000]
	elseif i > 8000 then
		return KY[i -8000]
	else
		return JY[i]
	endif
	return JY[i]
endfunction
function V4X takes integer i returns nothing
	if i > 16000 then
		set LY[i  -16000] = null
	elseif i > 8000 then
		set KY[i -8000] = null
	else
		set JY[i] = null
	endif
endfunction
function V5X takes destructable d returns integer
	set MY = MY + 1
	if MY > 24000 then
		set LY[MY  -16000] = d
	elseif MY > 8000 then
		set KY[MY -8000] = d
	else
		set JY[MY] = d
	endif
	return MY
endfunction

// 法术护盾
function UnitHasSpellShield takes unit u returns boolean
	return GetUnitAbilityLevel(u,'B0BI')> 0 or GetUnitAbilityLevel(u,'BNss')> 0 or GetUnitAbilityLevel(u,'B0EV')> 0
endfunction

// 意义不明
/*
function V9X takes nothing returns boolean
	local integer count = 0
	local integer i = 0
	loop
	exitwhen i == 240
		if GroupsIsAllocated[i] then
			set count = count + 1
		endif
		set i = i + 1
	endloop
	return false
endfunction
*/
// 获取单位组中的最近单位(安全，不会破坏单位组)
function GetClosestUnitInGroup takes group whichGroup, real x, real y returns unit
	local group temporaryGroup = AllocationGroup(1)
	local real  minDistance = 99999
	local unit  first
	local unit  closestUnit = null
	local real  distance = .0
	call GroupAddGroup(whichGroup, temporaryGroup)
	loop
		set first = FirstOfGroup(temporaryGroup)
	exitwhen first == null
		set distance = GetDistanceBetween(GetUnitX(first), GetUnitY(first), x, y)
		if distance < minDistance then
			set closestUnit = first
			set minDistance = distance
		endif
		call GroupRemoveUnit(temporaryGroup, first)
	endloop
	set TempUnit = closestUnit
	call DeallocateGroup(temporaryGroup)
	set closestUnit = null
	set temporaryGroup = null
	return TempUnit
endfunction
function EIX takes string s returns nothing
	if IsGameEnd == false and FQV == false then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 120, "|c00ff0303内部检验失败|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 120, "|c00ff0303这可能不是一个严重的故障，但对我来说这个信息十分重要|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 120, "|c00ff0303Error code: " + s + "|r")
		set FQV = true
	endif
endfunction


#include "Map\\_CoreSystems\\UtilitiesSystem\\TimedFlags.j"

function GetHeroName takes unit u returns string
	if u == null then
		return GetObjectName('n09T')
	endif
	return GetObjectName(HeroListTypeId[GetUnitPointValue(u)])
endfunction
function GetHeroNameByIndex takes integer i returns string
	if i == 0 then
		return GetObjectName('n09T')
	endif
	return GetObjectName(HeroListTypeId[i])
endfunction

function GetHeroIconFilePath takes unit u returns string
	if u == null then
		return "UI\\Widgets\\Console\\Undead\\undead-inventory-slotfiller.blp"
	endif
	return HerosIconFilePath[LoadInteger(HY, GetPlayerId(GetOwningPlayer(u)),'hHid')]
endfunction

function ESX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer hu = LoadInteger(HY, h, 1)
	local integer ETX = LoadInteger(HY, h, 0)
	call RemoveSavedHandle(HY, hu, ETX)
	call RemoveSavedInteger(HY, hu, ETX)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function EUX takes unit u, integer ETX, integer i, real durtaion returns nothing
	local timer t
	local integer h
	local integer hu = GetHandleId(u)
	if HaveSavedHandle(HY, hu, ETX) then
		set t = LoadTimerHandle(HY, hu, ETX)
		set h = GetHandleId(t)
	else
		set t = CreateTimer()
		set h = GetHandleId(t)
		call SaveInteger(HY, h, 0, ETX)
		call SaveInteger(HY, h, 1, hu)
		call SaveInteger(HY, hu, ETX, i)
		call SaveTimerHandle(HY, hu, ETX, t)
	endif
	call TimerStart(t, durtaion, false, function ESX)
	set t = null
endfunction
function E0X takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call DestroyEffect(LoadEffectHandle(HY, h, 1))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function E1X takes string EZX, real x, real y, real durtaion returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local effect e = AddSpecialEffect(EZX, x, y)
	call TimerStart(t, durtaion, false, function E0X)
	call SaveEffectHandle(HY, h, 1, e)
	set e = null
	set t = null
endfunction
function GetHeroMainAttributesType takes unit whichUnit returns integer
	return MHHero_GetPrimaryAttr(whichUnit)
endfunction
function GetHeroMaxAttributeValue takes unit u returns integer
	local integer int = GetHeroInt(u, true)
	local integer agi = GetHeroAgi(u, true)
	local integer str = GetHeroStr(u, true)
	return IMaxBJ(IMaxBJ(str, int), agi)
endfunction
function GerHeroMainAttributesValue takes unit u returns integer
	local integer i = GetHeroMainAttributesType(u)
	if i == HERO_ATTRIBUTE_INT then
		return GetHeroInt(u, true)
	endif
	if i == HERO_ATTRIBUTE_AGI then
		return GetHeroAgi(u, true)
	endif
	if i == HERO_ATTRIBUTE_STR then
		return GetHeroStr(u, true)
	endif
	return 0
endfunction

function E8X takes unit whichUnit returns boolean
	return GetWidgetLife(whichUnit)< 1 or M2[GetPlayerId(GetOwningPlayer(whichUnit))]
endfunction

globals
	integer 	  VictoryAnimationListNumber = 0
	string  array VictoryAnimationString
	integer array VictoryAnimationListTypeId
endglobals
function SaveUnitVictoryAnimation takes integer unitTypeId, string whichAnimation returns nothing
	set VictoryAnimationListNumber = VictoryAnimationListNumber + 1
	set VictoryAnimationString[VictoryAnimationListNumber] = whichAnimation
	set VictoryAnimationListTypeId[VictoryAnimationListNumber] = unitTypeId
endfunction

function XJX takes nothing returns nothing
	if (IsPlayerPlaying(GetEnumPlayer())) then
		set bj_forceCountPlayers = bj_forceCountPlayers + 1
	endif
endfunction
function XKX takes force f returns integer
	set bj_forceCountPlayers = 0
	call ForForce(f, function XJX)
	return bj_forceCountPlayers
endfunction
function XLX takes nothing returns nothing
	if GetPlayerSlotState(GetEnumPlayer()) == PLAYER_SLOT_STATE_PLAYING then
		if GetEnumPlayer() != Player( 13) and GetEnumPlayer() != Player( 14) then
			set bj_forceCountPlayers = bj_forceCountPlayers + 1
		endif
	endif
endfunction
function XMX takes force f returns integer
	set bj_forceCountPlayers = 0
	call ForForce(f, function XLX)
	return bj_forceCountPlayers
endfunction
function XPX takes integer XQX, player p returns nothing
	if IsNoHeroLimit then
		call SetPlayerTechMaxAllowed(p, XQX, 0)
		set YQ[GetUnitPointValueByType(XQX)] = true
	endif
endfunction
function XSX takes integer XQX returns nothing
	call XPX(XQX, SentinelPlayers[1])
	call XPX(XQX, SentinelPlayers[2])
	call XPX(XQX, SentinelPlayers[3])
	call XPX(XQX, SentinelPlayers[4])
	call XPX(XQX, SentinelPlayers[5])
	call XPX(XQX, ScourgePlayers[1])
	call XPX(XQX, ScourgePlayers[2])
	call XPX(XQX, ScourgePlayers[3])
	call XPX(XQX, ScourgePlayers[4])
	call XPX(XQX, ScourgePlayers[5])
endfunction
function XTX takes integer XQX returns nothing
	if IsNoHeroLimit then
		call SetPlayerTechMaxAllowed(SentinelPlayers[1], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[2], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[3], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[4], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[5], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[1], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[2], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[3], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[4], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[5], XQX, 0)
	endif
endfunction
function XUX takes player p returns nothing
	local integer i = 1
	local integer k = VWV
	if IsNoHeroLimit then
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 0)
			set i = i + 1
		endloop
		set i = VYV
		set k = HeroTypeMaxCount
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 0)
			set i = i + 1
		endloop
	endif
endfunction
function XWX takes nothing returns nothing
	call XUX(SentinelPlayers[1])
	call XUX(SentinelPlayers[2])
	call XUX(SentinelPlayers[3])
	call XUX(SentinelPlayers[4])
	call XUX(SentinelPlayers[5])
	call XUX(ScourgePlayers[1])
	call XUX(ScourgePlayers[2])
	call XUX(ScourgePlayers[3])
	call XUX(ScourgePlayers[4])
	call XUX(ScourgePlayers[5])
endfunction
function XYX takes player p returns nothing
	local integer i = 1
	local integer k = VWV
	if IsNoHeroLimit then
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 999)
			set i = i + 1
		endloop
		set i = VYV
		set k = HeroTypeMaxCount
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 999)
			set i = i + 1
		endloop
	endif
endfunction
function XZX takes nothing returns nothing
	call XYX(SentinelPlayers[1])
	call XYX(SentinelPlayers[2])
	call XYX(SentinelPlayers[3])
	call XYX(SentinelPlayers[4])
	call XYX(SentinelPlayers[5])
	call XYX(ScourgePlayers[1])
	call XYX(ScourgePlayers[2])
	call XYX(ScourgePlayers[3])
	call XYX(ScourgePlayers[4])
	call XYX(ScourgePlayers[5])
endfunction
function X_X takes nothing returns nothing
	local integer i
	local integer k
	local integer a = 0
	set i = 1
	set k = VWV
	loop
	exitwhen i > k
		set a = a + 1
		set WO[a] = i
		set i = i + 1
	endloop
	set i = VYV
	set k = HeroTypeMaxCount
	loop
	exitwhen i > k
		set a = a + 1
		set WO[a] = i
		set i = i + 1
	endloop
	set VO = a
endfunction
function X0X takes nothing returns integer
	local integer X1X = GetRandomInt(1, VO)
	local integer X2X = WO[X1X]
	set X2X = WO[X1X]
	if (1 == VO) then
		set WO[X1X] = 0
		return X2X
	endif
	if (X1X == VO) then
		set VO = VO -1
		return X2X
	endif
	set WO[X1X] = WO[VO]
	set VO = VO -1
	return X2X
endfunction

function X4X takes unit u returns boolean
	return IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) == false and(GetUnitAbilityLevel(u,'A1N3')> 0 or GetUnitAbilityLevel(u,'A12Q') == 1 or UnitGetStateBonus(u, UNIT_BONUS_ATTACK_SPEED)> 200)
endfunction
function X5X takes string s returns integer
	if s == "a"then
		return  10
	elseif s == "b"then
		return  11
	elseif s == "c"then
		return  12
	elseif s == "d"then
		return  13
	elseif s == "e"then
		return  14
	elseif s == "f"then
		return  15
	else
		return S2I(s)
	endif
endfunction
function X6X takes string s returns integer
	return X5X(SubString(s, 0, 1))* 16 + X5X(SubString(s, 1, 2))
endfunction

function GetTowerLevel takes unit whichUnit returns integer
	local integer unitTypeId = GetUnitTypeId(whichUnit)
	if unitTypeId =='e00R' or unitTypeId =='u00M' then
		return 1
	elseif unitTypeId =='e011' or unitTypeId =='u00D' then
		return 2
	elseif unitTypeId =='e00S' or unitTypeId =='u00N' then
		return 3
	elseif unitTypeId =='e019' or unitTypeId =='u00T' then
		return 4
	endif
	return 0
endfunction
// 技能Id是攻击特效
function IsAutocastOrb takes integer id returns boolean
	return id =='A0DY' or id =='A1WB' or id =='A026' or id =='A09V' or id =='AHfa' or id =='A0LZ' or id =='A0OI'
endfunction
function IsDodgeableAbilityId takes integer id returns boolean
	return id =='A0ME' or id =='AEbl' or id =='AIbk' or id =='QB08' or id =='A3FJ' or id =='A01O' or id =='A0FN' or id =='A14O'
endfunction
function GivePlayerGoldBonus takes player whichPlayer, integer goldBonus returns nothing
	local texttag t
	if goldBonus > 0 then
		set goldBonus = AddPlayerResourceGold(whichPlayer, goldBonus)
		set t = CreateTextTag()
		call SetTextTagText(t, "+" + I2S(goldBonus), .025)
		call SetTextTagPosUnit(t, PlayerHeroes[GetPlayerId(whichPlayer)], 0)
		call SetTextTagColor(t, 255, 220, 0, 255)
		call SetTextTagVelocity(t, 0, .03)
		call SetTextTagVisibility(t, LocalPlayer == whichPlayer)
		call SetTextTagFadepoint(t, 2)
		call SetTextTagLifespan(t, 3)
		call SetTextTagPermanent(t, false)
		set t = null
	endif
endfunction
function AddPlayerReliableGold takes player p, integer goldBonus returns nothing
	call GivePlayerGoldBonus(p, goldBonus)
	set PlayersReliableGold[GetPlayerId(p)] = PlayersReliableGold[GetPlayerId(p)] + goldBonus // EUV = 可靠金钱？
endfunction
function AddReliableGoldToTeam takes integer team, integer goldBonus returns nothing
	if team == 0 then
		call AddPlayerReliableGold(SentinelPlayers[1], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[2], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[3], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[4], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[5], goldBonus)
	else
		call AddPlayerReliableGold(ScourgePlayers[1], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[2], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[3], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[4], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[5], goldBonus)
	endif
endfunction
function RaxDeathGoldBouns takes unit u, boolean ranged returns nothing
	local integer goldBonus
	if ranged then
		set goldBonus = 225
	else
		set goldBonus = 275
	endif
	if IsUnitAlly(GetDyingUnit(), GetOwningPlayer(u)) then
		set goldBonus = goldBonus / 2
	endif
	if GetOwningPlayer(GetDyingUnit()) == ScourgePlayers[0] then
		call AddReliableGoldToTeam(0, goldBonus)
	else
		call AddReliableGoldToTeam(1, goldBonus)
	endif
endfunction
function OFX takes player p, integer at returns nothing
	local integer i
	local integer k
	local location OGX
	local integer TTV
	local integer pid = GetPlayerId(p)
	local boolean int = at == 1
	local boolean agi = at == 2
	local boolean str = at == 3
	set FT[pid] = true
	if IsPlayerSentinel(p) then
		set OGX = GetRectCenter(gg_rct_SentinelRevivalPoint)
	else
		set OGX = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	endif
	loop
		if int then
			set TTV = TVE(V3V[GetRandomInt(1, V4V)])
		elseif agi then
			set TTV = TVE(V_V[GetRandomInt(1, V0V)])
		elseif str then
			set TTV = TVE(V1V[GetRandomInt(1, V2V)])
		endif
	exitwhen ZQ[TTV]== false and(PP[pid]== 0 or(IsUnitIdType(HeroListTypeId[TTV], UNIT_TYPE_RANGED_ATTACKER) and PP[pid]== 2) or(IsUnitIdType(HeroListTypeId[TTV], UNIT_TYPE_MELEE_ATTACKER) and PP[pid]== 1))
	endloop
	if Mode__DuplicateMode == false then
		call XTX(HeroListTypeId[TTV])
		set YQ[TTV] = true
		set ZQ[TTV] = true
	endif
	call CreateUnitAtLoc(p, HeroListTypeId[TTV], OGX, 0)
	call RemoveLocation(OGX)
	set OGX = null
endfunction
function OHX takes player p, integer OJX returns nothing
	local integer i
	local integer k
	local location OGX
	local integer TTV = 0
	local integer j = 0
	set FT[GetPlayerId(p)] = true
	if IsPlayerSentinel(p) then
		set OGX = GetRectCenter(gg_rct_SentinelRevivalPoint)
	else
		set OGX = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	endif
	loop
		if OJX == 1 then
			set TTV = TVE(MeleeHeroList[GetRandomInt(1, MeleeHeroMax)])
		elseif OJX == 2 then
			set TTV = TVE(RangeHeroList[GetRandomInt(1, RangeHeroMax)])
		endif
	exitwhen ZQ[TTV]== false or j > 400
		set j = j + 1
	endloop
	if j > 400 and ZQ[TTV] then
		if OJX == 1 then
			call DisplayTimedTextToPlayer(p, 0, 0, 10, "没有剩余的近战英雄.")
		elseif OJX == 2 then
			call DisplayTimedTextToPlayer(p, 0, 0, 10, "没有剩余的远程英雄.")
		endif
		call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) + 150)
		set FT[GetPlayerId(p)] = false
	else
		if Mode__DuplicateMode == false then
			call XTX(HeroListTypeId[TTV])
			set YQ[TTV] = true
			set ZQ[TTV] = true
		endif
		call CreateUnitAtLoc(p, HeroListTypeId[TTV], OGX, 0)
	endif
	call RemoveLocation(OGX)
	set OGX = null
endfunction
function OKX takes player p returns nothing
	local integer i
	local integer k
	local location OGX
	local integer TTV
	local integer pid = GetPlayerId(p)
	set FT[GetPlayerId(p)] = true
	if IsPlayerSentinel(p) then
		set OGX = GetRectCenter(gg_rct_SentinelRevivalPoint)
	else
		set OGX = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	endif
	loop
		set TTV = GetRandomInt(1, HeroTypeMaxCount)
	exitwhen ZQ[TTV]== false and(PP[pid]== 0 or(IsUnitIdType(HeroListTypeId[TTV], UNIT_TYPE_RANGED_ATTACKER) and PP[pid]== 2) or(IsUnitIdType(HeroListTypeId[TTV], UNIT_TYPE_MELEE_ATTACKER) and PP[pid]== 1))
	endloop
	if Mode__DuplicateMode == false then
		call XTX(HeroListTypeId[TTV])
		set YQ[TTV] = true
		set ZQ[TTV] = true
	endif
	call CreateUnitAtLoc(p, HeroListTypeId[TTV], OGX, 0)
	call RemoveLocation(OGX)
	set OGX = null
endfunction
function OLX takes player p returns boolean
	return LoadBoolean(V, 0, VPV[GetPlayerId(p)])
endfunction

function IsTreeDestructable takes destructable d returns boolean
	return GetDestructableTypeId(d)=='CTtr' or GetDestructableTypeId(d)=='NTtc' or GetDestructableTypeId(d)=='NTtw' or GetDestructableTypeId(d)=='ATtr' or GetDestructableTypeId(d)=='B002' or GetDestructableTypeId(d)=='B003' or GetDestructableTypeId(d)=='B005' or GetDestructableTypeId(d)=='ITtw' or GetDestructableTypeId(d)=='CTtr'
endfunction

function OYX takes unit u returns boolean
	return HaveSavedHandle(HY, GetHandleId(u),'FRZH')
endfunction
function OZX takes unit O_X returns boolean
	return IsUnitWard(O_X) and IsPlayerValid(GetOwningPlayer(O_X))
endfunction
function IsDamageValidForProcessing takes real d returns boolean
	return 2 < d and d < 3000
endfunction
function GetHostPlayer takes nothing returns nothing
	local integer i = 1
	set HostPlayer = SentinelPlayers[1]
	loop
	exitwhen IsPlayerPlaying(HostPlayer) or i > 5
		set i = i + 1
		set HostPlayer = SentinelPlayers[i]
	endloop
	if IsPlayerPlaying(HostPlayer) == false then
		set HostPlayer = ScourgePlayers[1]
		set i = 1
		loop
		exitwhen IsPlayerPlaying(HostPlayer) or i > 5
			set i = i + 1
			set HostPlayer = ScourgePlayers[i]
		endloop
	endif
endfunction
function O4X takes unit u returns boolean
	return IsUnitType(u, UNIT_TYPE_HERO) and IsUnitIllusion(u) == false and GetUnitTypeId(u)!='H00M' and GetUnitTypeId(u)!='H00Y' and GetUnitTypeId(u)!='H07G' and GetUnitTypeId(u)!='H0B8' and GetUnitTypeId(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))]) != GetUnitTypeId(u)
endfunction
function O5X takes integer XVX returns integer
	local integer i = 1
	loop
	exitwhen i > HeroTypeMaxCount
		if XVX == HeroListTypeId[i] then
			return i
		endif
		set i = i + 1
	endloop
	return 0
endfunction

function O6X takes nothing returns boolean
	return GetTimeOfDay()> 6. and GetTimeOfDay()< 18.
endfunction

// 判断技能Id是否为变身技能
function IsMetamorphosisSkill takes integer id returns boolean
	return id =='A0AG' or id =='QM01' or id =='A0BE' or id =='QM00' or id =='QB0K' or id =='ANcr' or id =='QB0L' or id =='A2H0' or id =='QM02' or id =='QM03' or id =='QM04' or id =='A1RI' or id =='A332' or id =='A2M0' or id =='A2H1'
endfunction


function REX takes integer RXX returns integer
	local integer id = O5X(RXX)
	local string ROX = I2S(2 * id -2)
	local integer l = StringLength(ROX)
	if RXX =='N01H' or RXX =='H600' then
		return 'M500'
	elseif RXX =='N01T' or RXX =='H601' then
		return 'M502'
	elseif RXX =='N01J' or RXX =='H602' then
		return 'M504'
	elseif RXX =='H00F' then
		return 'M506'
	elseif RXX =='H00E' then
		return 'M508'
	elseif RXX =='H00G' then
		return 'M510'
	elseif RXX =='O017' then
		return 'M512'
	elseif RXX =='H06X' then
		return 'M514'
	elseif RXX =='H06Y' then
		return 'M516'
	elseif RXX =='H06W' then
		return 'M518'
	elseif RXX =='N013' then
		return 'M520'
	elseif RXX =='N014' then
		return 'M522'
	elseif RXX =='N015' then
		return 'M524'
	elseif RXX =='E015' then
		return 'M526'
	elseif RXX =='H07I' then
		return 'M528'
	elseif RXX =='Eevm' then
		return 'M530'
	elseif RXX =='E02V' then
		return 'M532'
	elseif RXX =='E02W' then
		return 'M534'
	elseif RXX =='E02U' then
		return 'M536'
	elseif RXX =='H08D' then
		return 'M538'
	elseif RXX =='H08C' then
		return 'M540'
	elseif RXX =='H084' then
		return 'M542'
	elseif RXX =='H08B' then
		return 'M544'
	elseif RXX =='N017' then
		return 'M546'
	elseif RXX =='N02B' then
		return 'M548'
	elseif RXX =='N0MB' then
		return 'M550'
	elseif RXX =='N0MC' then
		return 'M552'
	elseif RXX =='N0MO' then
		return 'M554'
	elseif RXX =='N0MA' then
		return 'M556'
	elseif RXX =='U01X' then
		return 'M558'
	elseif RXX =='QTW2' then
		return 'M562'
	elseif RXX =='QTW3' then
		return 'M564'
	elseif RXX =='KODO' then
		return 'M566'
	elseif RXX =='H00U' then
		return 'M186'
	elseif RXX =='H500' then
		return 'M568'
	elseif RXX =='H501' then
		return 'M570'
	elseif RXX =='H502' then
		return 'M572'
	elseif RXX =='H503' then
		return 'M574'
	elseif RXX =='H504' then
		return 'M576'
	elseif RXX =='H505' then
		return 'M578'
	elseif RXX =='H506' then
		return 'M57A'
	elseif RXX =='H507' then
		return 'M57C'
	endif
	if id == 0 then
		return 0
	endif
	if l == 1 then
		set ROX = "M00" + ROX
	elseif l == 2 then
		set ROX = "M0" + ROX
	elseif l == 3 then
		set ROX = "M" + ROX
	else
		return 0
	endif
	return UDV(ROX)
endfunction
function RRX takes unit u returns integer
	local integer RIX = REX(GetUnitTypeId(u))
	if RIX !='M106'then
		call UnitAddAbility(u,'A04R')
		call UnitAddAbility(u, RIX)
		call UnitRemoveAbility(u, RIX)
		call UnitRemoveAbility(u,'A04R')
	endif
	call FixUnitSkillsBug(u)
	return RIX
endfunction
function RAX takes unit u, integer RIX returns nothing
	if RIX !='M107'then
		call UnitAddAbility(u,'A04R')
		call UnitAddAbility(u, RIX)
		call UnitRemoveAbility(u, RIX)
		call UnitRemoveAbility(u,'A04R')
	endif
	call FixUnitSkillsBug(u)
endfunction
function RNX takes unit trigUnit returns integer
	local integer level = GetHeroLevel(trigUnit)
	if level == 1 then
		return  100 
	elseif level == 2 then
		return  120
	elseif level == 3 then
		return  140
	elseif level == 4 then
		return  160
	elseif level == 5 then
		return  180
	else
		return  100 * level -320
	endif
	return 0
endfunction


function RGX takes unit u, integer level returns nothing
	call SetUnitAbilityLevel(u,'A1NB', level)
	call SetUnitAbilityLevel(u,'A1NC', level)
	call SetUnitAbilityLevel(u,'A1ND', level)
	call SetUnitAbilityLevel(u,'A1NL', level)
	call SetUnitAbilityLevel(u,'A1NN', level)
	call SetUnitAbilityLevel(u,'A1NM', level)
	call SetUnitAbilityLevel(u,'A2IZ', level)
	call SetUnitAbilityLevel(u,'A2J0', level)
	call SetUnitAbilityLevel(u,'A2J1', level)
endfunction


function AlarmDamage takes unit s, unit t returns nothing
	call UnitDamageTarget(s, t, 0., false, false, null, null, null)
endfunction

// 1 一般法术伤害(魔法伤害)
// 2 英雄攻击伤害(物理伤害)
// 3 英雄攻击魔法伤害(纯粹伤害)
function UnitDamageTargetEx takes unit u, unit t, integer damageType, real d returns nothing
	local real amp
	if damageType == 0 or d < 0 then
		return
	endif
	set amp = 1. + GetUnitSpellDamageAmplificationBonus(u)
	set d = d * amp

	set SpellDamageCount = SpellDamageCount + 1
	set GX = damageType
	if damageType == 1 then
		// 普通攻击 法术伤害
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_FIRE, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 2 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 3 then
		if IsUnitDefenseTypeFort(t) then
			set d = d * 2
		endif
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_MAGIC, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 4 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_PIERCE, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 5 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 6 or damageType == 11 then
		// 生命移除
		// 类型6会致死
		call SetWidgetLife(t, RMaxBJ(GetWidgetLife(t)-d, 1))
		if IsUnitType(t, UNIT_TYPE_HERO) then
			call UnitDamageTarget(u, t, 0, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_FIRE, WEAPON_TYPE_WHOKNOWS)
		endif
		if damageType == 6 or GetUnitAbilityLevel(t,'B07D') == 0 and GetWidgetLife(t)< 2 and RFX(t) == false then
			if IsUnitType(t, UNIT_TYPE_SUMMONED) == false then
				call UnitRemoveBuffs(t, true, true)
			endif
			call UnitRemoveAbility(t,'Aetl')
			call UnitDamageTarget(CreateUnit(GetOwningPlayer(u),'e00E', 0, 0, 0), t, 100000000., true, false, ATTACK_TYPE_MELEE, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
		endif
	elseif damageType == 7 then
		// 神圣伤害
		if GetUnitAbilityLevel(t,'Aetl')> 0 or GetUnitAbilityLevel(t,'B01N')> 0 then
			// 英雄攻击 魔法伤害
			call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_MAGIC, WEAPON_TYPE_WHOKNOWS)
		else
			// 英雄攻击 通用伤害
			call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_UNIVERSAL, WEAPON_TYPE_WHOKNOWS)
		endif
	elseif damageType == 8 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_ENHANCED, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 9 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_UNIVERSAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 10 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_ENHANCED, WEAPON_TYPE_WHOKNOWS)
	endif
	set GX = 0
	set SpellDamageCount = SpellDamageCount -1
endfunction

function IsNotItemAbility takes integer abilityId returns boolean
	//local integer i = 1
	//loop
	//exitwhen i > EY
		//if T0V == VY[i] then
		return not LoadBoolean(ObjectData, OBJ_HTKEY_IS_ITEM_ABILITY, abilityId)	
		//	return false
		//endif
	//	set i = i + 1
	//endloop
	//return true
endfunction

// 是终极技能
function IsUltimateSkill takes integer id returns boolean
	if not IsNotItemAbility(id) then
		return false
	endif
	return GetAbilityReqLevelById(id) == 6
endfunction

//设置技能冷却
function Japi_SetUnitAbilityCoolDown1 takes unit u, integer id, real cd returns nothing
	if GetUnitAbilityLevel(u, id) == 0 or cd == 0.00 then
		return
	endif
	call YDWESetUnitAbilityState(u, id, 1, cd)
endfunction

function TWE takes unit u, boolean TYE returns nothing
	local integer abilId
	local integer level
	local integer TZE
	local integer pid
	local integer xx
	local integer i
	set pid = GetPlayerId(GetOwningPlayer(u))
	set xx = 1
	if TYE then
		call TFE(u)
		return
	endif
	loop
		set TZE = PlayerSkillIndices[pid * MAX_SKILL_SLOTS + xx]
		set abilId = HeroSkill_BaseId[TZE]
		set i = GetScepterUpgradeIndexByBaseId(abilId)
		if i > 0 and GetUnitAbilityLevel(u, ScepterUpgrade_ModifyId[i])> 0 then
			set abilId = ScepterUpgrade_UpgradedId[i]
		endif
		if HeroSkill_IsPassive[TZE]== false and LoadBoolean(ObjectHashTable, 0, abilId) == false and abilId !='A1RK' and abilId !='A43H' and abilId !='A065' then
			call EndUnitAbilityCooldown(u, abilId)
		endif
		if abilId =='A0OO' then
			call EndUnitAbilityCooldown(u, CALL_OF_THE_WILD_HAWK_ABILITY_ID)
			call EndUnitAbilityCooldown(u, CALL_OF_THE_WILD_BOAR_ABILITY_ID)
		elseif abilId == SHADOWRAZE_Z_ABILITY_ID then
			call EndUnitAbilityCooldown(u, SHADOWRAZE_C_ABILITY_ID)
			call EndUnitAbilityCooldown(u, SHADOWRAZE_X_ABILITY_ID)
		elseif abilId == WHIRLING_AXES_RANGED_ABILITY_ID then
			call EndUnitAbilityCooldown(u, WHIRLING_AXES_MELEE_ABILITY_ID)
		elseif abilId =='A088'then
			call EndUnitAbilityCooldown(u,'A2KQ')
		endif
		set xx = xx + 1
	exitwhen xx > MAX_SKILL_SLOTS
	endloop
	if LoadInteger(OtherHashTable, GetHandleId(u),'DEVR') != 0 then
		set TempUnit = u
		call ExecuteFunc("DoomDevourOnRefreshAbilities")
	endif
	set u = null
endfunction

function IVX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 2)
	local unit targetUnit = LoadUnitHandle(HY, h, 30)
	local integer IEX = LoadInteger(HY, h, 36)
	local real damage = LoadReal(HY, h, 20)
	call UnitDamageTargetEx(whichUnit, targetUnit, IEX, damage)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function IOX takes unit whichUnit, unit targetUnit, integer DT, real damage, real timeout returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 2, whichUnit)
	call SaveUnitHandle(HY, h, 30,(targetUnit))
	call SaveInteger(HY, h, 36, DT)
	call SaveReal(HY, h, 20, damage * 1.)
	call TriggerRegisterTimerEvent(t, timeout, false)
	call TriggerAddCondition(t, Condition(function IVX))
	set t = null
endfunction
function IRX takes player whichPlayer, string EZX returns nothing
	local sound s = CreateSound(EZX, false, false, false, 10, 10, "DefaultEAXON")
	if (LocalPlayer== whichPlayer) then
		call StartSound(s)
	endif
	call KillSoundWhenDone(s)
	set s = null
endfunction

function HideErrorTipText takes nothing returns nothing



endfunction

function InterfaceErrorForPlayer takes player p, string str returns nothing
	if (str != "") and (str != null) then
		if (LocalPlayer== p) then
			call MHUI_SendErrorMessage(str, 10., 0xFFFFCC00)
			//call ClearTextMessages()
			//call DisplayTimedTextToPlayer(p, .5,-1., 2., "|cffffcc00" + str + "|r")
		endif
	endif
	// debug call SingleDebug("ErrorTip" + "|cffffcc00" + str + "|r")
	if (LocalPlayer== p) then
		call MHUI_PlayErrorSound()
	endif
endfunction
//========================================坐标修正
function CoordinateX50 takes real x returns real
	local real dx = GetRectMinX(bj_mapInitialPlayableArea) + 50
	if (x < dx) then
		return dx
	endif
	set dx = GetRectMaxX(bj_mapInitialPlayableArea)-50
	if (x > dx) then
		return dx
	endif
	return x
endfunction
function CoordinateX75 takes real x returns real
	local real dx = GetRectMinX(bj_mapInitialPlayableArea) + 75
	if (x < dx) then
		return dx
	endif
	set dx = GetRectMaxX(bj_mapInitialPlayableArea)-75
	if (x > dx) then
		return dx
	endif
	return x
endfunction
function CoordinateY50 takes real y returns real
	local real dy = GetRectMinY(bj_mapInitialPlayableArea) + 50
	if (y < dy) then
		return dy
	endif
	set dy = GetRectMaxY(bj_mapInitialPlayableArea)-50
	if (y > dy) then
		return dy
	endif
	return y
endfunction
function CoordinateY75 takes real y returns real
	local real dy = GetRectMinY(bj_mapInitialPlayableArea) + 75
	if (y < dy) then
		return dy
	endif
	set dy = GetRectMaxY(bj_mapInitialPlayableArea)-75
	if (y > dy) then
		return dy
	endif
	return y
endfunction
function EXRemoveHero takes unit whichUnit returns nothing
	call SaveBoolean(HY,(GetHandleId(whichUnit)), 38,(false))
	call FlushChildHashtable(HY,(GetHandleId(whichUnit)))
	call RemoveUnit(whichUnit)
endfunction
function IHX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(GetExpiredTimer())
	local unit u = LoadUnitHandle(HY, h, 26)
	call SetWidgetLife(u, GetWidgetLife(u) + LoadReal(HY, h, 20))
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set u = null
	set t = null
endfunction
// 延迟0.秒再减免伤害
function UnitToDelaySetLife takes unit whichUnit, real damage returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveReal(HY, h, 20, damage * 1.)
	call SaveUnitHandle(HY, h, 26, whichUnit)
	call TimerStart(t, 0, false, function IHX)
	set t = null
endfunction
function ReduceDamageTextTag takes string s, real durtaion, unit u, real ILX, real IMX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, s, ILX)
	call SetTextTagPosUnit(tt, u, IMX)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, durtaion)
	if IsPlayerObserverEx(LocalPlayer) then
		call SetTextTagVisibility(tt, true)
	else
		call SetTextTagVisibility(tt, false)
	endif
	set tt = null
endfunction
// 设置单位减免伤害值
function SetUnitToReduceDamage takes unit whichUnit, real reduceValue returns nothing
	local real maxLife = GetUnitState(whichUnit, UNIT_STATE_MAX_LIFE)
	local real currentLife = GetWidgetLife(whichUnit)
	if reduceValue < 0.1 then
		return
	endif
	if (GetWidgetLife(whichUnit)> .5) then
		if reduceValue > (maxLife - currentLife) then
			if reduceValue >= currentLife then
				call SetWidgetLife(whichUnit, maxLife)
				call UnitToDelaySetLife(whichUnit, reduceValue - (maxLife -currentLife) )
			else
				call UnitToDelaySetLife(whichUnit, reduceValue)
			endif
		else
			call SetWidgetLife(whichUnit, GetWidgetLife(whichUnit) + reduceValue)
		endif
	endif
	// call BJDebugMsg( "原伤害" +R2S(GetEventDamage()) +" "+ GetUnitName(whichUnit) + "减免伤害:" + R2S(reduceValue))
	if GameHasObservers then
		call ReduceDamageTextTag("+" + I2S(R2I(reduceValue)), 4, whichUnit, .028, 128, 0, 216, 0, 216)
	endif
endfunction
function ITX takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer hu = LoadInteger(HY, h, 0)
	call RemoveSavedHandle(HY, hu,'DmgD')
	call RemoveSavedInteger(HY, h, 0)
	call DestroyTrigger(t)
	set t = null
endfunction
function IUX takes unit u returns unit
	local trigger t = null
	local integer h
	local unit d = null
	set TempUnit = null
	if not IsUnitType(u, UNIT_TYPE_HERO) then
		if PlayerHeroes[GetPlayerId(GetOwningPlayer(u))] != null then
			set u = PlayerHeroes[GetPlayerId(GetOwningPlayer(u))]
		else
			return CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
		endif
	endif
	if HaveSavedHandle(HY, GetHandleId(u),'DmgD') then
		call SetUnitX(LoadUnitHandle(HY, GetHandleId(u),'DmgD'), GetUnitX(u))
		call SetUnitY(LoadUnitHandle(HY, GetHandleId(u),'DmgD'), GetUnitY(u))
		return LoadUnitHandle(HY, GetHandleId(u),'DmgD')
	else
		set d = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
		call UnitPauseTimedLife(d, true)
		call SaveUnitHandle(HY, GetHandleId(u),'DmgD', d)
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterUnitEvent(t, d, EVENT_UNIT_DEATH)
		call TriggerAddCondition(t, Condition(function ITX))
		call SaveInteger(HY, h, 0, GetHandleId(u))
		set TempUnit = d
		set d = null
		set t = null
	endif
	return TempUnit
endfunction
function IWX takes integer i returns unit
	call DisableTrigger(Y1)
	set E[i] = CreateUnit(Player(i),'e00E', 0, 0, 0)
	call EnableTrigger(Y1)
	return E[i]
endfunction
function IYX takes unit damageSource returns unit
	local integer pid = GetPlayerId(GetOwningPlayer(damageSource))
	if GetWidgetLife(E[pid])> 1 then
		return E[pid]
	endif
	return IWX(pid)
endfunction
function I_X takes unit u returns unit
	return IUX(u)
endfunction
function I0X takes unit whichUnit, location targetUnit returns real
	local real sx = GetUnitX(whichUnit)
	local real sy = GetUnitY(whichUnit)
	local real tx = GetLocationX(targetUnit)
	local real ty = GetLocationY(targetUnit)
	if whichUnit == null then
		return I2R( 1410065407)
	else
		return SquareRoot((sx -tx)*(sx -tx) +(sy -ty)*(sy -ty))
	endif
	return 1.
endfunction



function I8X takes unit u returns nothing
	call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MAX_MANA))
endfunction
function I9X takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetEnumPlayer(), 0, 0, ZJ, HJ)
endfunction
function DisplayTimedTextToAllPlayer takes force AEX, real EHX, string AXX returns nothing
	if AEX == AllPlayerForce or AEX == bj_FORCE_ALL_PLAYERS then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, EHX, AXX)
		return
	endif
	set HJ = AXX
	set ZJ = EHX
	call ForForce(AEX, function I9X)
endfunction
function Y68 takes nothing returns nothing
	if S3[GetPlayerId(GetEnumPlayer())] then
		call DisplayTimedTextToPlayer(GetEnumPlayer(), 0, 0, ZJ, HJ)
	endif
endfunction

#include "Map\\_CoreSystems\\UtilitiesSystem\\TimedEffects.j"

function ACX takes unit whichUnit, integer itemId returns item
	local integer index = 0
	local item AFX
	loop
	exitwhen index == 6
		set AFX = UnitItemInSlot(whichUnit, index)
		if AFX != null and GetItemTypeId(AFX) == itemId then
			set TempItem = AFX
			set AFX = null
			return TempItem
		endif
		set index = index + 1
	endloop
	set AFX = null
	return null
endfunction
function DestroyTimerAndFlushHT_HY takes timer t returns nothing
	call PauseTimer(t)
	call FlushChildHashtable(HY,(GetHandleId(t)))
	call DestroyTimer(t)
endfunction
function AngleBetweenUnit takes unit a, unit b returns real
	return bj_RADTODEG * Atan2(GetUnitY(b)-GetUnitY(a), GetUnitX(b)-GetUnitX(a))
endfunction
function AngleBetweenXY takes real x1, real y1, real x2, real y2 returns real
	return bj_RADTODEG * Atan2(y2 -y1, x2 -x1)
endfunction
// 弧度
function RadianBetweenXY takes real x1, real y1, real x2, real y2 returns real
	return Atan2(y2 -y1, x2 -x1)
endfunction
function AKX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	call DestroyLightning((LoadLightningHandle(HY, GetHandleId(t), 41)))
	call DestroyTimerAndFlushHT_HY(t)
	set t = null
endfunction
function ALX takes string AMX, real x1, real y1, real x2, real y2, real r, real g, real b, real a, real EHX returns nothing
	local timer t = CreateTimer()
	local lightning APX = AddLightning(AMX, true, x1, y1, x2, y2)
	call SetLightningColor(APX, r, g, b, a)
	call SaveLightningHandle(HY,(GetHandleId(t)), 41,(APX))
	call TimerStart(t, EHX, false, function AKX)
	set t = null
	set APX = null
endfunction
function AQX takes string s, real durtaion, unit u, real ILX, real IMX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, s, ILX)
	call SetTextTagPosUnit(tt, u, IMX)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, durtaion)
	if IsPlayerObserverEx(LocalPlayer) then
		call SetTextTagVisibility(tt, true)
	else
		call SetTextTagVisibility(tt, false)
	endif
	set tt = null
endfunction
function CommonTextTag takes string ATX, real EHX, unit AUX, real AWX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, ATX, AWX)
	call SetTextTagPosUnit(tt, AUX, 64)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, EHX)
	call SetTextTagVisibility(tt, IsUnitVisibleToPlayer(AUX, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))
	set tt = null
endfunction
function AYX takes player p, string ATX, real EHX, unit AUX, real AWX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, ATX, AWX)
	call SetTextTagPosUnit(tt, AUX, 64)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, EHX)
	call SetTextTagVisibility(tt, IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer))
	set tt = null
endfunction
function A2X takes nothing returns nothing
	if IsTreeDestructable(GetEnumDestructable()) and IsDestructableAliveBJ(GetEnumDestructable()) then
		set P2 = P2 + 1
		call KillDestructable(GetEnumDestructable())
	endif
endfunction
function KillTreeByCircle takes real x, real y, real d returns integer
	local rect r = Rect(x -d, y -d, x + d, y + d)
	set P2 = 0
	call EnumDestructablesInRect(r, null, function A2X)
	call RemoveRect(r)
	set r = null
	return P2
endfunction
function A4X takes real x, real y returns boolean
	return(not(IsTerrainPathable(x, y, PATHING_TYPE_WALKABILITY)))
endfunction
function PlaySoundAtPosition takes sound whichSound, real x, real y returns nothing
	call SetSoundPosition(whichSound, x, y, 0)
	call SetSoundVolume(whichSound, 127)
	set bj_lastPlayedSound = whichSound
	if (whichSound != null) then
		call StartSound(whichSound)
	endif
endfunction
function FogModifierTimedForPlayerOnExpired takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local fogmodifier f =(LoadFogModifierHandle(HY, h, 42))
	call FogModifierStop(f)
	call DestroyFogModifier(f)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set f = null
	return false
endfunction
function CreateFogModifierTimedForPlayer takes player p, real timeout, real x, real y, real radius returns nothing
	local trigger t = CreateTrigger()
	local fogmodifier fm = CreateFogModifierRadius(p, FOG_OF_WAR_VISIBLE, x, y, radius, true, true)
	call FogModifierStart(fm)
	call SaveFogModifierHandle(HY,(GetHandleId(t)), 42,(fm))
	call TriggerRegisterTimerEvent(t, timeout, false)
	call TriggerAddCondition(t, Condition(function FogModifierTimedForPlayerOnExpired))
	set fm = null
	set t = null
endfunction
function A9X takes nothing returns nothing
	call PauseUnit(GetEnumUnit(), true)
endfunction
function NVX takes nothing returns boolean
	local group g = AllocationGroup(2)
	call GroupEnumUnitsInRange(g, 0, 0, 16000, null)
	call ForGroup(g, function A9X)
	call DeallocateGroup(g)
	set g = null
	return false
endfunction
function GameEndPauseAllUnit takes nothing returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerAddCondition(t, Condition(function NVX))
	call TriggerEvaluate(t)
	set t = null
endfunction



function LaunchMissileByUnitDummyOnUpdate takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit 	  targetUnit
	local unit 	  whichUnit
	local real 	  speed
	local unit 	  missileDummy
	local real 	  x
	local real 	  y
	local real 	  tx
	local real 	  ty
	local real 	  vel
	local real 	  angle
	local real 	  targetX
	local real 	  targetY
	if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
		if IsDodgeableAbilityId(GetSpellAbilityId()) then
			call SaveBoolean(HY, h,-1, true)
			call SaveReal(HY, h,-1, GetUnitX(GetTriggerUnit()))
			call SaveReal(HY, h,-2, GetUnitY(GetTriggerUnit()))
		endif
	else
		set targetUnit = LoadUnitHandle(HY, h, 30)
		set whichUnit = LoadUnitHandle(HY, h, 43)
		set speed =(LoadReal(HY, h, 44))
		set missileDummy =(LoadUnitHandle(HY, h, 45))
		set x = GetUnitX(missileDummy)
		set y = GetUnitY(missileDummy)
		set tx = GetUnitX(targetUnit)
		set ty = GetUnitY(targetUnit)
		set vel = speed * .03
		if (LoadBoolean(HY, h,-1)) then
			set tx = LoadReal(HY, h,-1)
			set ty = LoadReal(HY, h,-2)
		endif
		set angle = AngleBetweenXY(x, y, tx, ty)
		set targetX = x + vel * Cos(angle * bj_DEGTORAD)
		set targetY = y + vel * Sin(angle * bj_DEGTORAD)
		call SetUnitX(missileDummy, targetX)
		call SetUnitY(missileDummy, targetY)
		call EXSetUnitFacing(missileDummy, angle)
		if IsUnitDeath(targetUnit) and LoadBoolean(HY, h, 'a') then
			call KillUnit(missileDummy)
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		elseif GetDistanceBetween(tx, ty, targetX, targetY)<= vel then
			call KillUnit(missileDummy)
			set TempUnit = whichUnit
			set MissileHitTargetUnit = targetUnit
			if LoadBoolean(HY, h,-1) == false then
				if HaveSavedString(HY, h, 46) then
					call ExecuteFunc(LoadStr(HY, h, 46))
				endif
			endif
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		endif
	endif
	set t = null
	set targetUnit = null
	set whichUnit = null
	set missileDummy = null
	return false
endfunction

function LaunchMissileDummyById takes unit whichUnit, unit targetUnit, integer unitTypeId, string callback, real speed, boolean canDodge, boolean checkAlive returns trigger
	local trigger t      = CreateTrigger()
	local integer h      = GetHandleId(t)
	local real    sx     = GetUnitX(whichUnit)
	local real    sy     = GetUnitY(whichUnit)
	local real    facing = GetUnitFacing(whichUnit)
	call TriggerRegisterTimerEvent(t, .03, true)
	call TriggerAddCondition(t, Condition(function LaunchMissileByUnitDummyOnUpdate))
	call SaveReal(HY, h, 44,((speed)* 1.))
	call SaveUnitHandle(HY, h, 30,((targetUnit)))
	call SaveStr(HY, h, 46,(callback))
	call SaveUnitHandle(HY, h, 43,((whichUnit)))
	call SaveBoolean(HY, h,-1, false)
	call SaveBoolean(HY, h, 'a', checkAlive)
	if canDodge then
		call SaveReal(HY, h,-1, 0)
		call SaveReal(HY, h,-2, 0)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_SPELL_EFFECT)
	endif
	if IsUnitOwnedByPlayer(whichUnit, NeutralCreepPlayer) then
		call SaveUnitHandle(HY, h, 45,(CreateUnit(GetOwningPlayer(whichUnit), unitTypeId, sx, sy, facing)))
	else
		call SaveUnitHandle(HY, h, 45,(CreateUnit(GetOwningPlayer(targetUnit), unitTypeId, sx, sy, facing)))
	endif
	set TempTrigger = t
	set t = null
	return TempTrigger
endfunction

function LaunchMissileDummyByUnit takes unit whichUnit, unit targetUnit, unit missileUnit, string callback, real speed, boolean canDodge, boolean checkAlive returns trigger
	local trigger t   = CreateTrigger()
	local integer h   = GetHandleId(t)
	local real    sx  = GetUnitX(whichUnit)
	local real    sy  = GetUnitY(whichUnit)
	local real    facing = GetUnitFacing(whichUnit)
	call TriggerRegisterTimerEvent(t, .03, true)
	call TriggerAddCondition(t, Condition(function LaunchMissileByUnitDummyOnUpdate))
	call SaveReal(HY, h, 44,((speed)* 1.))
	call SaveUnitHandle(HY, h, 30,((targetUnit)))
	call SaveStr(HY, h, 46,(callback))
	call SaveUnitHandle(HY, h, 43,((whichUnit)))
	call SaveBoolean(HY, h,-1, false)
	call SaveBoolean(HY, h, 'a', checkAlive)
	if canDodge then
		call SaveReal(HY, h,-1, 0)
		call SaveReal(HY, h,-2, 0)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_SPELL_EFFECT)
	endif
	call SaveUnitHandle(HY, h, 45,(missileUnit))
	set TempTrigger = t
	set t = null
	return TempTrigger
endfunction

// 暂不考虑抛物线 仅做平面位移
function EffectMissileMoveCallBack takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer h = GetHandleId( trig )
	local unit targetUnit = LoadUnitHandle( HY, h, 1 )
	local effect missileEffect = LoadEffectHandle( HY, h, 10 )
	local real targetX = GetUnitX( targetUnit )
	local real targetY = GetUnitY( targetUnit )
	local real missileX = EXGetEffectX( missileEffect )
	local real missileY = EXGetEffectY( missileEffect )
	local real radian = RadianBetweenXY( missileX, missileY, targetX, targetY )
	local real angle = radian
	local real speed = LoadReal( HY, h , 20 )

	if IsUnitInRangeXY( targetUnit, missileX, missileY, speed ) then
		call MHEffect_ResetMatrix( missileEffect )
		call MHEffect_SetYaw( missileEffect, angle )
		call MHEffect_SetPosition( missileEffect, targetX, targetY, LoadReal( HY, h, 22 ) + MHGame_GetAxisZ(missileX, missileY))
		call DestroyEffect( missileEffect )
		if LoadStr( HY, h, 30 ) != null then
			set Temp__ArrayUnit[0] = LoadUnitHandle( HY, h, 0 )
			set Temp__ArrayUnit[1] = targetUnit
			call ExecuteFunc( LoadStr( HY, h, 30 ) )
		endif
		call FlushChildHashtable( HY, h )
		call DestroyTrigger( trig )
	else
		set missileX = CoordinateX75( missileX + speed * Cos( radian ) )
		set missileY = CoordinateY75( missileY + speed * Sin( radian ) )
		// 移动过远重置特效 特效如果超出镜头中心 则不会渲染  > 1000 (实际不止)
		call MHEffect_ResetMatrix( missileEffect )
		call MHEffect_SetYaw( missileEffect, angle )
		call MHEffect_SetPosition( missileEffect, missileX, missileY, LoadReal( HY, h, 22 ) + MHGame_GetAxisZ(missileX, missileY) ) 

	endif

	set missileEffect = null
	set targetUnit = null
	set trig = null
	return false
endfunction

// 发射一个特效
function UnitLaunchesMissileToTarget takes unit whichUnit, unit targetUnit, string modelName, real speed, real arc, real height, string callback returns nothing
	local integer h = CreateTimerEventTrigger( 0.02, true, function EffectMissileMoveCallBack )
	local real startX = GetUnitX( whichUnit )
	local real startY = GetUnitY( whichUnit )
	local effect missileEffect = AddSpecialEffect( modelName, startX, startY )
	local real angle = AngleBetweenXY( startX, startY, GetUnitX( targetUnit ), GetUnitY( targetUnit ) )
	call SaveUnitHandle( HY, h, 0, whichUnit )
	call SaveUnitHandle( HY, h, 1, targetUnit )
	call SaveEffectHandle( HY, h, 10, missileEffect )

	call SaveReal( HY, h, 20, speed * 0.02 )
	call SaveReal( HY, h, 21, arc )
	call SaveReal( HY, h, 22, height )
	call SaveStr( HY, h, 23, modelName )
	call SaveStr( HY, h, 30, callback )

	call SaveReal( HY, h, 40, startX )
	call SaveReal( HY, h, 41, startY )

	call EXEffectMatRotateZ( missileEffect, angle )
	call EXSetEffectZ( missileEffect, height + EXGetEffectZ( missileEffect ) )
	set missileEffect = null
endfunction

// 模型缩放时间到期 删除Buff
function SetUnitModelScaleByDuration__Remove takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer h = GetHandleId(trig)
	local unit whichUnit = LoadUnitHandle(HY, h, 1)
	local real fixScale
	local trigger addTrig = null
	local trigger reduceTrig = null
	local timer tempTimer = null
	// 缩放触发器
	set addTrig = LoadTriggerHandle( HY, h, 30 )
	set reduceTrig = LoadTriggerHandle( HY, h, 31 )
	if addTrig == null and reduceTrig == null then
		// 常规状态, 清空缩放和计时器
		set fixScale = LoadReal( HY, h, 20 )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) - fixScale )
		set tempTimer = LoadTimerHandle( HY, h, 41 )
		call FlushChildHashtable( HY, GetHandleId( tempTimer ) )
		call DestroyTimer( tempTimer )
	endif
	if addTrig != null then
		// 放大状态
		set fixScale = LoadReal( HY, GetHandleId( addTrig ), 0 )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) - fixScale )
		// 修正缩放 然后删除放大触发
		set tempTimer = LoadTimerHandle( HY, h, 41 )
		call FlushChildHashtable( HY, GetHandleId( tempTimer ) )
		call DestroyTimer( tempTimer )
		set tempTimer = null
		call FlushChildHashtable( HY, GetHandleId( addTrig ) )
		call DestroyTrigger( addTrig )
		set addTrig = null
	endif
	if reduceTrig != null then
		// 缩小状态
		set fixScale = LoadReal( HY, GetHandleId( reduceTrig ), 0 )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) - fixScale )
		// 修正缩放 然后删除缩小触发
		call FlushChildHashtable( HY, GetHandleId( reduceTrig ) )
		call DestroyTrigger( reduceTrig )
		set reduceTrig = null
	endif
	call DestroyTimer( LoadTimerHandle( HY, h, 40 ) ) // 持续时间计时器
	// 清除key
	call RemoveSavedHandle( ExtraHT, GetHandleId( whichUnit ), LoadInteger( HY, h, 10 ) )
	// debug call SingleDebug( "移除Buff 当前缩放" + R2S( GetUnitCurrentScale(whichUnit) ) + " key " + I2S( LoadInteger( HY, h, 10 ) ) + GetUnitName( whichUnit ) )
	call FlushChildHashtable( HY, h )
	call DestroyTrigger( trig )

	set trig = null
	set whichUnit = null

	return false
endfunction

// 减少模型大小
function SetUnitModelScaleReduce__CallBack takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer iEvalCount = GetTriggerEvalCount(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 1)
	local real addScale = LoadReal( HY, h, 20 )
	local real currentScale = LoadReal(HY, h, 0 )
	if iEvalCount > 40 then
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) )
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		set currentScale = currentScale - addScale
		call SaveReal( HY, h, 0, currentScale )
		call SetUnitCurrentScaleEx(whichUnit, GetUnitCurrentScale(whichUnit) - addScale)
	endif
	set t = null
	set whichUnit = null
	return false
endfunction

function SetUnitModelScaleReduce takes nothing returns nothing
	local timer expiredTimer = GetExpiredTimer()
	local integer h = GetHandleId( expiredTimer )
	local trigger reduceTrig = CreateTrigger()
	local real addScale = LoadReal( HY, h, 20 )
	local integer removeTrigId = LoadInteger( HY, h, 10 )
	local unit whichUnit = LoadUnitHandle( HY, h, 1 )

	call RemoveSavedHandle( HY, removeTrigId, 41 )
	call SaveTriggerHandle( HY, removeTrigId, 31, reduceTrig )
	call FlushChildHashtable( HY, h )
	call DestroyTimer( expiredTimer )
	set expiredTimer = null

	set h = GetHandleId( reduceTrig )
	call TriggerRegisterTimerEvent( reduceTrig, .025, true )
	call TriggerAddCondition( reduceTrig, Condition(function SetUnitModelScaleReduce__CallBack) )
	call SaveReal( HY, h, 20, addScale )
	call SaveReal( HY, h, 0, addScale * 40 )
	call SaveUnitHandle( HY, h, 1, whichUnit )

	set whichUnit = null
	set reduceTrig = null

endfunction

// 增加模型大小
function SetUnitModelScaleAdd__CallBack takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer h = GetHandleId( trig )
	local integer iEvalCount = GetTriggerEvalCount( trig )
	local unit whichUnit = LoadUnitHandle( HY, h, 1 ) 
	local real addScale = LoadReal( HY, h, 20 )
	local real currentScale = LoadReal( HY, h, 0 )
	local timer durationTimer = null
	// 0.025 * 40   1秒内完成缩放
	if iEvalCount > 40 then
		// 缩放结束
		set durationTimer = CreateTimer()
		call TimerStart( durationTimer, LoadReal( HY, h, 21 ) - 2, false, function SetUnitModelScaleReduce )
		call SaveTimerHandle( HY, LoadInteger( HY, h, 10 ), 41, durationTimer ) // 将计时器存入移除触发器
		call RemoveSavedHandle( HY, LoadInteger( HY, h, 10 ), 30 )
		call SaveReal( HY, GetHandleId( durationTimer ), 20, LoadReal( HY, h, 20 ) ) // 存入变大缩放值
		call SaveInteger( HY, GetHandleId( durationTimer ), 10, LoadInteger( HY, h, 10 ) ) // 存入移除触发器句柄
		call SaveUnitHandle( HY, GetHandleId( durationTimer ), 1, whichUnit ) // 存入单位

		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) )
		call FlushChildHashtable( HY, h )
		call DestroyTrigger( trig )
		set durationTimer = null
	else
		set currentScale = currentScale + addScale
		call SaveReal( HY, h, 0, currentScale )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) + addScale )
	endif
	set trig = null
	set whichUnit = null
	return false
endfunction

// 缩放单位模型
// 添加Buff - 增大缩放 - 结束前1秒减小缩放 - 移除Buff
// 死亡或驱散 - 触发移除Buff触发器 
function AddUnitModelScalePercentByDuration takes unit whichUnit, real duration, real addScale, integer buffId, integer key returns nothing
	local trigger addTrig = null
	local integer h
	local real realScale = addScale * GetUnitModelScale(whichUnit)
	local real targetTime = duration + GetGameTime()
	local timer durationTimer = null
	local trigger removeTrig = null

	local real addValue = addScale * 0.025 // 计时器每次增加的数值
	// 是以基础模型大小的倍数增加
	if not HaveSavedHandle( ExtraHT, GetHandleId(whichUnit), key ) then
		// 没存触发器 添加效果

		set durationTimer = CreateTimer()
		set removeTrig = CreateTrigger()
		if duration > 3 then
			set addTrig = CreateTrigger()
			// 40 * 0.025 为 1秒缩放时间
			call TriggerRegisterTimerEvent( addTrig, .025, true )
			call TriggerAddCondition(addTrig, Condition(function SetUnitModelScaleAdd__CallBack))
			set h = GetHandleId( addTrig )
			call SaveInteger( HY, h, 10, GetHandleId( removeTrig ) ) // 存入移除触发器
			call SaveInteger( HY, h, 11, buffId )
			call SaveUnitHandle( HY, h, 1, whichUnit )
			call SaveReal( HY, h, 20, addValue * 1. ) // 计时器每次增加的缩放大小
			call SaveReal( HY, h, 21, duration ) // 持续时间
		else // 如果时间太短来不及变大变小, 那就直接瞬间改变
			call SetUnitScale(whichUnit, realScale, realScale, realScale)
		endif

		call TimerStart( durationTimer, duration, false, null )
		call TriggerRegisterTimerExpireEvent( removeTrig, durationTimer )
		call TriggerRegisterDeathEvent( removeTrig, whichUnit )
		call TriggerAddCondition( removeTrig, Condition(function SetUnitModelScaleByDuration__Remove) )

		// 传参
		set h = GetHandleId( removeTrig )
		call SaveUnitHandle( HY, h, 1, whichUnit )
		call SaveInteger( HY, h, 10, key )
		call SaveInteger( HY, h, 11, buffId )
		call SaveReal( HY, h, 20, addScale * 1. )
		//call SaveReal( HY, h, 21, targetTime )

		// ========================================
		call SaveTriggerHandle( HY, h, 30, addTrig )
		call SaveTimerHandle( HY, h, 40, durationTimer )

		// 将触发器绑定在单位身上
		call SaveTriggerHandle( ExtraHT, GetHandleId( whichUnit ), key, removeTrig )

		// debug call SingleDebug( "添加Buff 持续时间" + R2S( duration ) )
	else
		// 这个覆盖或者叠加之类的机制对缩放更改来说很尴尬
		// 想了一堆办法 最后决定还是不管缩放只管持续时间 毕竟暴雪原版嗜血也是这个尿性
		// debug call SingleDebug( "覆盖Buff 持续时间" + R2S( duration ) )
		set removeTrig = LoadTriggerHandle( ExtraHT, GetHandleId(whichUnit), key )
		set h = GetHandleId( removeTrig )
		set durationTimer = LoadTimerHandle( HY, h, 40 )
		if TimerGetRemaining( durationTimer ) < duration then
			// 如果buff的剩余时间 小于此次buff持续时间 就重置持续时间
			call TimerStart( durationTimer, duration, false, null )
			if HaveSavedHandle( HY, h, 41 ) then
				call TimerStart( LoadTimerHandle( HY, h, 41 ), duration - 2, false, function SetUnitModelScaleReduce )
			endif
		endif
	endif
	set removeTrig = null
	set durationTimer = null
endfunction

function N_X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 14))
	local integer id =(LoadInteger(HY, h, 52))
	if u != null then
		call UnitRemoveAbility(u, id)
		call UnitRemoveAbility(u, 'B041')
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set u = null
	return false
endfunction
function N1X takes unit u, integer id, real time returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call UnitAddPermanentAbility(u, id)
	call TriggerRegisterTimerEvent(t, time, false)
	call TriggerAddCondition(t, Condition(function N_X))
	call SaveUnitHandle(HY, h, 14,(u))
	call SaveInteger(HY, h, 52,(id))
	set t = null
endfunction
function N2X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit = LoadUnitHandle(HY, h, 30)
	local unit whichUnit = LoadUnitHandle(HY, h, 43)
	local real N3X = LoadReal(HY, h, 44)
	local unit N4X = LoadUnitHandle(HY, h, 45)
	local real xp = GetUnitX(N4X)
	local real yp = GetUnitY(N4X)
	local real xt = GetUnitX(targetUnit)
	local real yt = GetUnitY(targetUnit)
	local real N5X = N3X * .03
	local real I3X = AngleBetweenXY(xp, yp, xt, yt)
	local real dx = xp + N5X * Cos(I3X * bj_DEGTORAD)
	local real dy = yp + N5X * Sin(I3X * bj_DEGTORAD)
	call SetUnitX(N4X, dx)
	call SetUnitY(N4X, dy)
	call SetUnitFacing(N4X, I3X)
	if IsUnitDeath(targetUnit) then
		call KillUnit(N4X)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetDistanceBetween(xt, yt, dx, dy)<= N5X then
		call KillUnit(N4X)
		set YG = whichUnit
		set ZG = targetUnit
		call ExecuteFunc(LoadStr(HY, h, 46))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set targetUnit = null
	set N4X = null
	set whichUnit = null
	return false
endfunction
function N6X takes unit whichUnit, unit targetUnit, integer N4X, string N7X, real N3X returns trigger
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real x = GetUnitX(whichUnit)
	local real y = GetUnitY(whichUnit)
	local real N8X = GetUnitFacing(whichUnit)
	call TriggerRegisterTimerEvent(t, .03, true)
	call TriggerAddCondition(t, Condition(function N2X))
	call SaveReal(HY, h, 44, N3X)
	call SaveUnitHandle(HY, h, 30, targetUnit)
	call SaveStr(HY, h, 46, N7X)
	call SaveUnitHandle(HY, h, 43, whichUnit)
	call SaveUnitHandle(HY, h, 45, CreateUnit(GetOwningPlayer(whichUnit), N4X, x, y, N8X))
	set VH = t
	set t = null
	return VH
endfunction
function N9X takes nothing returns nothing
	set bj_groupCountUnits = bj_groupCountUnits + 1
endfunction
function BVX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local fogmodifier fm =(LoadFogModifierHandle(HY, h, 42))
	call FogModifierStop(fm)
	call DestroyFogModifier(fm)
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
	set fm = null
endfunction
function BEX takes fogmodifier fm, real EHX returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call FogModifierStart(fm)
	call SaveFogModifierHandle(HY, h, 42, fm)
	call TimerStart(t, EHX, false, function BVX)
	set t = null
endfunction
function BXX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer BOX = LoadInteger(HY, h, 55)
	local destructable d = V3X(BOX)
	if d != null then
		call RemoveDestructable(d)
	endif
	call V4X(BOX)
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set d = null
	set t = null
endfunction
function RemoveDestructableTimed takes destructable d, real timeout returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, timeout, false, function BXX)
	call SaveInteger(HY, h, 55, V5X(d))
	set t = null
endfunction
function BIX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	if IsUnitAlive(LoadUnitHandle(HY, h, 53)) then
		call SetUnitAnimation(LoadUnitHandle(HY, h, 53), "stand")
	endif
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
endfunction
function BAX takes unit u, real EHX returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 53, u)
	call TimerStart(t, EHX, false, function BIX)
	set t = null
endfunction
function BNX takes real EHX, boolean BBX, real x, real y, real BCX, real BDX, real BFX, real BGX, real BHX returns nothing
	local real BJX
	local real BKX
	local real BLX
	if (BDX <= 0 or BHX <= 0 or BGX <= 0) then
		return
	endif
	set BKX = 2. * EHX / BGX
	set BJX = 2. * BDX / BHX
	set BLX = BCX / BDX
	call TerrainDeformRipple(x, y, BDX, BFX, R2I(EHX * 1000), 1, BJX, BKX, BLX, BBX)
endfunction
// 玩家p给单位u提供不可靠金钱
// 钱加给玩家p 特效创给单位u 其实玩家p变量不太需要只用传个单位就完了
function PlayerAddUnitUnreliableGold takes player p, unit u, integer g returns nothing
	local texttag t
	local string s = ""
	local boolean b = LocalPlayer== p
	local boolean bb = IsPlayerObserverEx(LocalPlayer)
	set g = AddPlayerResourceGold(p, g)
	set t = CreateTextTag()
	if GetHandleId(t)> 0 then
		call SetTextTagText(t, "+" + I2S(g), .025)
		call SetTextTagPosUnit(t, u,-0.4)
		if bb then
			call SetTextTagColorBJ(t, VQV[GetPlayerId(p)], VSV[GetPlayerId(p)], VTV[GetPlayerId(p)], 15)
		else
			call SetTextTagColor(t, 255, 220, 0, 255)
		endif
		call SetTextTagVelocity(t, 0, .03)
		call SetTextTagVisibility(t, b)
		call SetTextTagFadepoint(t, 2)
		call SetTextTagLifespan(t, 3)
		call SetTextTagPermanent(t, false)
	else
		call DestroyTextTag(t)
	endif
	if b or bb then
		set s = "UI\\Feedback\\GoldCredit\\GoldCredit.mdl"
	endif
	call DestroyEffect(AddSpecialEffectTarget(s, u, "overhead"))
	set t = null
endfunction
function BPX takes nothing returns boolean
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call FlushChildHashtable(HY,(GetHandleId((LoadUnitHandle(HY, h, 26)))))
	call ShowUnit(LoadUnitHandle(HY, h, 26), false)
	call RemoveUnit(LoadUnitHandle(HY, h, 26))
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
	return false
endfunction
function RemoveUnitToTimed takes unit u, real d returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, d, false, function BPX)
	call SaveUnitHandle(HY, h, 26, u)
	set t = null
endfunction
function BSX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	call RemoveUnit((LoadUnitHandle(HY, h, 26)))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function BTX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	call KillUnit((LoadUnitHandle(HY, h, 26)))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function BUX takes unit u, real d returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, d, false)
	call TriggerAddCondition(t, Condition(function BTX))
	call SaveUnitHandle(HY, h, 26,(u))
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, d + .01, false)
	call TriggerAddCondition(t, Condition(function BSX))
	call SaveUnitHandle(HY, h, 26,(u))
	set t = null
endfunction
function BWX takes sound whichSound returns nothing
	if whichSound != null then
		if T3[LocalPlayerId]== false then
			call StartSound(whichSound)
		endif
	endif
endfunction
function BYX takes sound whichSound, player BZX returns nothing
	if LocalPlayer== BZX and T3[GetPlayerId(BZX)]== false then
		call StartSound(whichSound)
	endif
endfunction
function B3X takes real n1, real n2 returns integer
	if n1 / n2 -R2I(n1 / n2)>= .5 then
		return R2I(n1 / n2) + 1
	endif
	return R2I(n1 / n2)
endfunction
function B4X takes player p returns nothing //esc清屏
	if LocalPlayer== p then
		call ClearTextMessages()
		//call DzFrameShow( UIFrame__Text[1], false )
	endif
endfunction
function B5X takes unit u, real d returns nothing
	call SetWidgetLife(u, RMaxBJ(GetWidgetLife(u)-d, 1))
endfunction 

function B8X takes player p, integer goldBonus, unit u returns nothing
	local texttag t = CreateTextTag()
	local string s = "UI\\Feedback\\GoldCredit\\GoldCredit.mdl"
	set goldBonus = AddPlayerResourceGold(p, goldBonus)
	call SetTextTagText(t, "+" + I2S(goldBonus), .025)
	call SetTextTagPosUnit(t, u, 0)
	call SetTextTagColor(t, 255, 220, 0, 255)
	call SetTextTagVelocity(t, 0, .03)
	if LocalPlayer!= p then
		set s = ""
	endif
	call SetTextTagVisibility(t, LocalPlayer== p)
	if GetWidgetLife(u)> .5 then
		call DestroyEffect(AddSpecialEffectTarget(s, u, "overhead"))
	endif
	call SetTextTagFadepoint(t, 2)
	call SetTextTagLifespan(t, 3)
	call SetTextTagPermanent(t, false)
	set t = null
endfunction
function B9X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer CVX =(LoadInteger(HY, h, 59))
	if UnitRemoveAbility(targetUnit, CVX) or GetUnitAbilityLevel(targetUnit, CVX) == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CEX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer CVX =(LoadInteger(HY, h, 59))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	if UnitRemoveAbility(targetUnit, CVX) == false then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DEATH)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerAddCondition(t, Condition(function B9X))
		call SaveUnitHandle(HY, h, 17,(targetUnit))
		call SaveInteger(HY, h, 59,(CVX))
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CXX takes unit targetUnit, integer CVX, integer level, real EHX returns nothing
	local trigger t
	local integer h
	if not UnitAlive(targetUnit) then
		return
	endif
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call UnitAddPermanentAbility(targetUnit, CVX)
	call SetUnitAbilityLevel(targetUnit, CVX, level)
	call TriggerRegisterDeathEvent(t, targetUnit)
	call TriggerRegisterTimerEvent(t, EHX, false)
	call TriggerAddCondition(t, Condition(function CEX))
	call SaveUnitHandle(HY, h, 17,(targetUnit))
	call SaveInteger(HY, h, 59,(CVX))
	set t = null
endfunction
function COX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer CVX =(LoadInteger(HY, h, 59))
	local integer CRX =(LoadInteger(HY, h, 59))
	call UnitRemoveAbility(targetUnit, CRX)
	if UnitRemoveAbility(targetUnit, CVX) or GetUnitAbilityLevel(targetUnit, CVX) == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CIX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer T0V =(LoadInteger(HY, h, 59))
	local integer CAX =(LoadInteger(HY, h, 60))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	call UnitRemoveAbility(targetUnit, CAX)
	if UnitRemoveAbility(targetUnit, T0V) == false then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DEATH)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerAddCondition(t, Condition(function COX))
		call SaveUnitHandle(HY, h, 17,(targetUnit))
		call SaveInteger(HY, h, 59,(T0V))
		call SaveInteger(HY, h, 60,(CAX))
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CNX takes unit targetUnit, integer T0V, integer level, real durtaion, integer CAX returns nothing
	local trigger t
	local integer h
	if not UnitAlive(targetUnit) then
		return
	endif
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call UnitAddPermanentAbility(targetUnit, T0V)
	call SetUnitAbilityLevel(targetUnit, T0V, level)
	call TriggerRegisterDeathEvent(t, targetUnit)
	call TriggerRegisterTimerEvent(t, durtaion, false)
	call TriggerAddCondition(t, Condition(function CIX))
	call SaveUnitHandle(HY, h, 17,(targetUnit))
	call SaveInteger(HY, h, 59,(T0V))
	call SaveInteger(HY, h, 60,(CAX))
	set t = null
endfunction
function UnitAddAbilityTimedEx_RemoveFix takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 17)
	local integer CAX = LoadInteger(HY, h, 60)
	local integer T0V = LoadInteger(HY, h, 59)
	call UnitRemoveAbility(u, T0V)
	if UnitRemoveAbility(u, CAX) or GetUnitAbilityLevel(u, CAX) == 0 then
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), 0 -T0V)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set u = null
	return false
endfunction
function CBX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 17)
	local integer T0V = LoadInteger(HY, h, 59)
	local integer CAX = LoadInteger(HY, h, 60)
	local timer tt = LoadTimerHandle(HY, h, 10)
	call SaveBoolean(HY, h, 0, true)
	call UnitRemoveAbility(u, CAX)
	call UnitRemoveAbility(u, T0V)
	if GetUnitAbilityLevel(u, T0V) == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		call DestroyTimer(tt)
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), 0 -T0V)
	else
		call TimerStart(tt, 1, true, null)
	endif
	set u = null
	set t = null
	return false
endfunction

// 添加技能 多用于龙卷风减速光环 携带buffId在timeout后一起删除
// 龙卷风减速光环设置等级有滞后，因此不应该多用
function UnitAddAbilityToTimed takes unit u, integer abilityId, integer level, real timeout, integer buffId returns nothing
	local trigger t
	local integer h
	local real lastRemaining
	//local real ndur = GetGameTime() + timeout
	local timer tt
	if not UnitAlive(u) then
		return
	endif
	if HaveSavedHandle(ObjectHashTable, GetHandleId(u), 0 -abilityId) then
		set t = LoadTriggerHandle(ObjectHashTable, GetHandleId(u), 0 -abilityId)
		set h = GetHandleId(t)
		set tt = LoadTimerHandle(HY, h, 10)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		set tt = CreateTimer()
		call FlushChildHashtable(HY, h)
		call SaveUnitHandle(HY, h, 17, u)
		call SaveInteger(HY, h, 59, abilityId)
		call SaveInteger(HY, h, 60, buffId)
		call SaveReal(HY, h, 0, 0)
		call TriggerRegisterDeathEvent(t, u)
		call SaveTimerHandle(HY, h, 10, tt)
		call TriggerRegisterTimerExpireEvent(t, tt)
		call TriggerAddCondition(t, Condition(function CBX))
		call SaveTriggerHandle(ObjectHashTable, GetHandleId(u), 0 -abilityId, t)
	endif
	call RemoveSavedBoolean(HY, h, 0)
	set lastRemaining = TimerGetRemaining(tt)
	if lastRemaining < timeout then
		call TimerStart(tt, timeout, false, null)
	endif
	set t = null
	set tt = null
	call UnitAddPermanentAbilitySetLevel(u, abilityId, level)
endfunction

function CFX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if UnitAlive(u) then
		call SetUnitAnimationByIndex(u, LoadInteger(HY, h, 0))
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set u = null
endfunction
function CGX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u1 = LoadUnitHandle(HY, h, 61)
	local unit u2 = LoadUnitHandle(HY, h, 62)
	local real EHX =(LoadReal(HY, h, 57))
	local lightning APX =(LoadLightningHandle(HY, h, 41))
	if I2R(GetTriggerEvalCount(t))* .025 > EHX then
		call DestroyLightning(APX)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call MoveLightning(APX, true, GetUnitX(u1), GetUnitY(u1), GetUnitX(u2), GetUnitY(u2))
	endif
	set t = null
	set u1 = null
	set u2 = null
	set APX = null
	return false
endfunction
function CHX takes string AMX, unit u1, unit u2, real r, real g, real b, real a, real EHX returns nothing
	local real x1 = GetUnitX(u1)
	local real y1 = GetUnitY(u1)
	local real x2 = GetUnitX(u2)
	local real y2 = GetUnitY(u2)
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local lightning APX = AddLightning(AMX, true, x1, y1, x2, y2)
	call SetLightningColor(APX, r, g, b, a)
	call SaveLightningHandle(HY, h, 41,(APX))
	call SaveUnitHandle(HY, h, 61,((u1)))
	call SaveUnitHandle(HY, h, 62,((u2)))
	call SaveReal(HY, h, 57,((EHX)* 1.))
	call TriggerRegisterTimerEvent(t, .025, true)
	call TriggerAddCondition(t, Condition(function CGX))
	set t = null
	set APX = null
endfunction
function CJX takes string CKX returns nothing
	local sound CLX = CreateSound(CKX, false, false, false, 10, 10, "")
	call SetSoundVolume(CLX, 0)
	call StartSound(CLX)
	call KillSoundWhenDone(CLX)
	set CLX = null
endfunction
function CMX takes integer i returns boolean
	return i =='o01J' or i =='o01K' or i =='o01L' or i =='o01M'
endfunction
function CSX takes unit u returns boolean
	local integer i = GetUnitTypeId(u)
	return i =='n00U' or i =='n0KU' or i =='n00Y' or i =='n0KV' or i =='n00Z' or i =='n0KW'
endfunction



function C_X takes unit u returns boolean
	return IsUnitSpiritBear(u) or CSX(u) or IsUnitBrewmasterElement(u) or u == Roshan
endfunction
function C0X takes player p returns nothing
	local unit trigUnit = PlayerHeroes[GetPlayerId(p)]
	local integer i = 0
	local item whichItem
	loop
	exitwhen i > 5
		set whichItem = UnitItemInSlot(trigUnit, i)
		call SetItemDroppable(whichItem, false)
		set i = i + 1
	endloop
	set trigUnit = null
	set whichItem = null
endfunction
function C2X takes player p returns nothing
	local unit trigUnit = PlayerHeroes[GetPlayerId(p)]
	local integer i = 0
	local item whichItem
	loop
	exitwhen i > 5
		set whichItem = UnitItemInSlot(trigUnit, i)
		call SetItemDroppable(whichItem, true)
		set i = i + 1
	endloop
	set trigUnit = null
	set whichItem = null
endfunction
function C4X takes unit u returns boolean
	return GetUnitAbilityLevel(u,'B0C1')> 0 or GetUnitAbilityLevel(u,'BEer')> 0 or GetUnitAbilityLevel(u,'Beng')> 0 or GetUnitAbilityLevel(u,'Bena')> 0 or GetUnitAbilityLevel(u,'B017')> 0 or GetUnitAbilityLevel(u,'B078')> 0 or GetUnitAbilityLevel(u,'B08F')> 0 or GetUnitAbilityLevel(u,'B08E')> 0 or GetUnitAbilityLevel(u,'B0ER')> 0 or GetUnitAbilityLevel(u,'B0FN')> 0
endfunction
function C5X takes unit u returns boolean
	return GetUnitAbilityLevel(u,'B00H')> 0 or GetUnitAbilityLevel(u,'BOhx')> 0 or GetUnitAbilityLevel(u,'BPSE')> 0 or GetUnitAbilityLevel(u,'B099')> 0 or GetUnitAbilityLevel(u,'BSTN')> 0 or GetUnitAbilityLevel(u,'B0CF')> 0 or GetUnitAbilityLevel(u,'B0BM')> 0 or GetUnitAbilityLevel(u,'B07N')> 0 or GetUnitAbilityLevel(u,'B08S')> 0 or GetUnitAbilityLevel(u,'B00Q')> 0 or GetUnitAbilityLevel(u,'B04V')> 0 or GetUnitAbilityLevel(u,'B072')> 0 or GetUnitAbilityLevel(u,'BUan')> 0 or GetUnitAbilityLevel(u,'B095')> 0 or GetUnitAbilityLevel(u,'B03I')> 0 or GetUnitAbilityLevel(u,'B0AD')> 0 or GetUnitAbilityLevel(u,'B0AE')> 0 or GetUnitAbilityLevel(u,'B0BE')> 0 or GetUnitAbilityLevel(u,'B0BF')> 0 or GetUnitAbilityLevel(u,'B008')> 0 or GetUnitAbilityLevel(u,'B04B')> 0 or GetUnitAbilityLevel(u,'B02F')> 0 or GetUnitAbilityLevel(u,'BUsp')> 0 or GetUnitAbilityLevel(u,'BUst')> 0 or GetUnitAbilityLevel(u,'B0DD')> 0 or GetUnitAbilityLevel(u,'B0C2')> 0 or GetUnitAbilityLevel(u,'B06S')> 0 or GetUnitAbilityLevel(u,'B02S')> 0 or GetUnitAbilityLevel(u,'B00Q')> 0 or LoadInteger(HY, GetHandleId(u), 4293) == 1 or LoadInteger(HY, GetHandleId(u), 4303) == 1
endfunction
function C6X takes unit u returns boolean
	return C5X(u) or C4X(u) or IsUnitPaused(u) or IsUnitCyclone(u)
endfunction
function SetResourceBarTime takes integer minute, integer second, boolean extraColor returns nothing
	local integer x = 0
	loop
	exitwhen x > 15
		call SetPlayerState(Player(x), PLAYER_STATE_RESOURCE_LUMBER, minute)
		call SetPlayerState(Player(x), PLAYER_STATE_RESOURCE_FOOD_USED, second)
		set x = x + 1
	endloop
endfunction
function DVX takes unit u returns boolean
	return false
endfunction
function GetTerrainCliffFixLocation takes real x, real y returns location
	local real targetX
	local real targetY
	local integer i = 0
	loop
	exitwhen i > 40
		set targetX = x + i * 20
		set targetY = y + i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set targetX = x + i * 20
		set targetY = y -i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set targetX = x -i * 20
		set targetY = y + i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set targetX = x -i * 20
		set targetY = y -i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set i = i + 1
	endloop
	return Location(x, y)
endfunction


#include "Map\\_CoreSystems\\UnitSystem\\UnitFilters.j"

function FIX takes unit u returns nothing
	if LoadReal(HY, GetHandleId(u),'AItb') +12 < GetGameTime() then
		call UnitRemoveAbility(u,'Bdet')
	endif
endfunction
function FAX takes unit whichUnit, unit targetUnit returns nothing
	local unit d = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
	call UnitAddAbility(d,'A2VW')
	call IssueImmediateOrderById(d, 852625)
	call KillUnit(d)
	set d = null
endfunction
function FCX takes integer id returns boolean
	return id =='A0XK' or id =='A3G5' or id =='A13V' or id =='A3G2' or id =='A2TN'
endfunction
function FDX takes integer id returns boolean
	return FCX(id) or id =='AIpg' or id =='A1SA' or id =='A594' or id =='A595' or id =='A02V' or id =='ACpu' or id =='A18D' or id == CREEPS_PURGE_ABILITY_ID 
endfunction

function FQX takes unit u, real dur returns real
	local integer h
	local real FSX
	local integer c
	local real ratio
	if Mode__BalanceOff or not IsUnitType(u, UNIT_TYPE_HERO) then
		return dur
	endif
	set h 	  = GetHandleId(u)
	set c 	  = LoadInteger(OtherHashTable, h, 32)
	set ratio = 1
	if GetGameTime() - LoadReal(OtherHashTable, h, 32) < 6 and LoadReal(OtherHashTable, h, 32) != 0 then
		if c == 1 then
			set ratio = .75
		elseif c == 2 then
			set ratio = .5
		else
			set ratio = .25
		endif
		call SaveInteger(OtherHashTable, h, 32, c + 1)
		// debug call SingleDebug(" 晕眩限制 "+ R2S(c) )
	else
		call SaveInteger(OtherHashTable, h, 32, 1)
	endif
	call SaveReal(OtherHashTable, h, 32, GetGameTime())
	set FSX = RMaxBJ(R2I(dur * 1. * ratio * 10)* 1. / 10, .01)
	return FSX
endfunction
// 晕眩单位 单位 持续时间 是否无视魔免
function CommonUnitAddStun takes unit whichUnit, real s, boolean isIgnoresMagicImmunity returns real
	local unit dummyUnit = null
	local real dur = 0
	if not isIgnoresMagicImmunity and IsUnitType(whichUnit, UNIT_TYPE_MAGIC_IMMUNE) then//检查是否魔免
		return 0.
	endif
	set dur = FQX(whichUnit, s)
	if dur > 0 then
		set dummyUnit = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
		call UnitAddAbility(dummyUnit, 'A420')
		call YDWESetUnitAbilityDataReal(dummyUnit,'A420', 1, 102, dur)
		call YDWESetUnitAbilityDataReal(dummyUnit,'A420', 1, 103, dur)
		// call SetUnitAbilityLevel(d, id, lv)
		call IssueTargetOrderById(dummyUnit, 852095, whichUnit)
		set dummyUnit = null
	endif
	// debug call SingleDebug(" 晕眩时间 "+ R2S(dur) )
	return dur
endfunction
// 对魔免单位生效
function FYX takes unit u, real dur returns real	//japi修改锤子持续时间
	local unit d
	if not UnitAlive(u) then
		return .0
	endif
	if dur > 0 then
		set d = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
		call UnitAddAbility(d,'A3L0')
		call YDWESetUnitAbilityDataReal(d,'A3L0', 1, 102, dur)
		call YDWESetUnitAbilityDataReal(d,'A3L0', 1, 103, dur)
		call IssueTargetOrderById(d, 852095, u)
		set d = null
	endif
	return dur
endfunction
function impale_fly takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit target = LoadUnitHandle(HY, h, 73)
	local integer c = GetTriggerEvalCount(t)
	if c < 26 then
		if IsUnitModelFlying(target) == false then
			call SetUnitFlyHeight(target, 375 - (c -13)*(c -13) , 0)
		endif
	else
		call PauseUnit(target, false)
		if IsUnitModelFlying(target) == false then
			call SetUnitFlyHeight(target, GetUnitDefaultFlyHeight(target), 0)
		endif
		call UnitDamageTargetEx((LoadUnitHandle(HY, h, 2)), target, 1,(LoadReal(HY, h, 20)))
		call CommonUnitAddStun(target,(LoadReal(HY, h, 57)), false)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set target = null
	return false
endfunction
function OnImpaleHitUnit takes unit target, unit u, real dur, real d, real r returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call PauseUnit(target, true)
	if IsUnitModelFlying(target) == false then
		call UnitAddAbility(target,'Amrf')
		call UnitRemoveAbility(target,'Amrf')
	endif
	call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Impale\\ImpaleHitTarget.mdl", GetUnitX(target), GetUnitY(target)))
	call SaveUnitHandle(HY, h, 73,((target)))
	call SaveUnitHandle(HY, h, 2,(u))
	call SaveReal(HY, h, 20,((d)* 1.))
	call SaveReal(HY, h, 57,((dur)* 1.))
	call TriggerRegisterTimerEvent(t, .02 / .52 * r, true)
	call TriggerAddCondition(t, Condition(function impale_fly))
	set t = null
endfunction

function OnImpaleUpdate takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local real x1 =(LoadReal(HY, h, 64))
	local real y1 =(LoadReal(HY, h, 65))
	local real x2 =(LoadReal(HY, h, 66))
	local real y2 =(LoadReal(HY, h, 67))
	local real w =(LoadReal(HY, h, 68))
	local real speed =(LoadReal(HY, h, 44))
	local real a = Atan2(y2 -y1, x2 -x1)
	local group g1 = LoadGroupHandle(HY, h, 22)
	local group g2 = AllocationGroup(4)
	local real IMX = speed * .0625
	local real F6X =(LoadReal(HY, h, 71))
	local real F7X =(LoadReal(HY, h, 72))
	local real F8X =(LoadReal(HY, h, 70))
	local unit firstUnit
	if IMX > GetDistanceBetween(x1, y1, x2, y2) then
		set x1 = x2
		set y1 = y2
	else
		set x1 = x1 + IMX * Cos(a)
		set y1 = y1 + IMX * Sin(a)
	endif
	set TempUnit = LoadUnitHandle(HY, h, 2)
	set TempReal1 = LoadReal(HY, h, 20)
	set TempReal2 = LoadReal(HY, h, 57)
	set TempReal3 = LoadReal(HY, h, 63)
	set DK = g1
	call GroupEnumUnitsInArea(g2, x1, y1, w, null)
	loop
		set firstUnit = FirstOfGroup(g2)
		exitwhen firstUnit == null
		call GroupRemoveUnit(g2, firstUnit)
		// 存活 非建筑 非守卫 敌对
		if not IsUnitMagicImmune(firstUnit) and IsUnitEnemy(TempUnit, GetOwningPlayer(firstUnit)) and IsAliveNotStrucNotWard(firstUnit) then
			if not IsUnitInGroup(firstUnit, DK) and LoadInteger(HY, GetHandleId(firstUnit), 4253) != 1 then
				call GroupAddUnit(DK, firstUnit)
				call OnImpaleHitUnit(firstUnit, TempUnit, TempReal2, TempReal1, TempReal3)
			endif
		endif
	endloop
	set firstUnit = null
	call DeallocateGroup(g2)
	if GetDistanceBetween(x1, y1, F6X, F7X)>= F8X then
		call SaveReal(HY, h, 71,((x1)* 1.))
		call SaveReal(HY, h, 72,((y1)* 1.))
		call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Impale\\ImpaleMissTarget.mdl", x1, y1))
	endif
	call SaveReal(HY, h, 64,((x1)* 1.))
	call SaveReal(HY, h, 65,((y1)* 1.))
	if x1 == x2 and y1 == y2 then
		if (LoadBoolean(HY, h, 69)) then
			call DeallocateGroup(g1)
		endif
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set g1 = null
	set g2 = null
	set t = null
	return false
endfunction
//穿刺效果，所有穿刺都会调用此函数。
//u == 技能施法者
//target == 技能施法目标，可能为空值
//d == 技能造成伤害(damage)
//dur == 眩晕持续时间(此函数调用的穿刺效果眩晕均计算魔免)
//gx == 未知参数，会在后面函数进行一个计算(.02 / .52 *gx) = 0.02 所有穿刺效果此值均填0.52，用意未知
//x1,y1 == 技能施法者(u)的坐标
//x2,y2 == 技能施法目标(target)的坐标 Or 技能施法点的坐标(因为target可能是空值)
//w == 穿刺效果的选取范围
//g1 == 事先申请的一个单位组，不过如果填null的话会在此函数内申请单位组，并且b的值需要填true(‘毁灭’此项不为null)
//b == 用于判断是否要清空单位组，如果此项填false，则需要g1不为null，否则将会占用单位组(‘毁灭’此项为false)
//speed == 弹道速率，即穿刺的前进速度
function UnitSpellEffectImpale takes unit u, unit target, real d, real dur, real gx, real x1, real y1, real x2, real y2, real w, group g1, boolean b, real speed returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real distance = GetDistanceBetween(x1, y1, x2, y2)
	local real r = distance / B3X(distance, ZN)
	local group g2 = null
	call SaveUnitHandle(HY, h, 2,(u))
	call SaveReal(HY, h, 20,((d)* 1.))
	call SaveReal(HY, h, 57,((dur) * 1.))
	call SaveReal(HY, h, 63,((gx)* 1.))
	call SaveReal(HY, h, 64,((x1)* 1.))
	call SaveReal(HY, h, 65,((y1)* 1.))
	call SaveReal(HY, h, 66,((x2)* 1.))
	call SaveReal(HY, h, 67,((y2)* 1.))
	call SaveReal(HY, h, 68,((w)* 1.))
	call SaveReal(HY, h, 44,((speed)* 1.))
	if g1 == null then
		set g2 = AllocationGroup(5)
		if target != null and not IsUnitIllusion(target) then
			call GroupAddUnit(g2, target)
		endif
		call SaveGroupHandle(HY, h, 22,(g2))
		call SaveBoolean(HY, h, 69,(b))
		set g2 = null
	else
		call SaveGroupHandle(HY, h, 22,(g1))
		call SaveBoolean(HY, h, 69,(b))
	endif
	call SaveReal(HY, h, 70,((r)* 1.))
	call SaveReal(HY, h, 71,((x1)* 1.))
	call SaveReal(HY, h, 72,((y1)* 1.))
	call TriggerRegisterTimerEvent(t, .0625, true)
	call TriggerAddCondition(t, Condition(function OnImpaleUpdate))
	set t = null
	set g2 = null
endfunction

// 死亡驱散也许 又也许是强驱散
function GBX takes unit u returns nothing
	local integer i = 1
	loop
	exitwhen i > StunBuffCount
		call UnitRemoveAbility(u, StunBuffList[i])
		set i = i + 1
	endloop
	call UnitDispelBuffs(u, false)
endfunction
function GCX takes unit u returns nothing
	call UnitDispelBuffs(u, true)
endfunction
function GDX takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer buffId = LoadInteger(HY, h, 0)
	local player p = LoadPlayerHandle(HY, h, 1)
	local boolean GGX = LoadBoolean(HY, h,'0NEW')
	local player np = LoadPlayerHandle(HY, h,'0NEW')
	local unit dummyUnit = LoadUnitHandle(HY, h,'DUMM')
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call RemoveUnit(dummyUnit)
		call UnitShareVision(u, p, false)
		call FlushChildHashtable(HY, h)
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), buffId)
		call DestroyTrigger(t)
	else
		if GetUnitAbilityLevel(u, buffId)> 0 then
			if GGX then
				call UnitShareVision(u, p, false)
				call SetUnitOwner(dummyUnit, np, false)
				set p = np
				call SavePlayerHandle(HY, h, 0, p)
				call SaveBoolean(HY, h,'0NEW', false)
			endif
			if GetUnitAbilityLevel(u,'A1HX') == 0 then
				call UnitShareVision(u, p, true)
				call SetUnitPosition(dummyUnit, GetUnitX(u), GetUnitY(u))
			else
				call UnitShareVision(u, p, false)
			endif
		else
			call RemoveUnit(dummyUnit)
			call UnitShareVision(u, p, false)
			call FlushChildHashtable(HY, h)
			call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), buffId)
			call DestroyTrigger(t)
		endif
	endif
	set t = null
	set u = null
	set dummyUnit = null
endfunction
function GHX takes unit u, unit GJX, integer GKX returns nothing
	local trigger t = LoadTriggerHandle(ObjectHashTable, GetHandleId(u), GKX)
	local integer hu = GetHandleId(u)
	local integer h
	local unit dummyUnit
	if t == null then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, .02, true)
		call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DEATH)
		call TriggerAddCondition(t, Condition(function GDX))
		call SaveUnitHandle(HY, h, 0, u)
		call SavePlayerHandle(HY, h, 1, GetOwningPlayer(GJX))
		call SaveInteger(HY, h, 0, GKX)
		call SaveTriggerHandle(ObjectHashTable, hu, GKX, t)
		set dummyUnit = CreateUnit(GetOwningPlayer(GJX),'hFFD', GetUnitX(u), GetUnitY(u), 0)
		call SaveUnitHandle(HY, h,'DUMM', dummyUnit)
		call UnitAddAbility(dummyUnit,'A30X')
		set dummyUnit = null
	else
		set h = GetHandleId(t)
		if IsPlayerEnemy(GetOwningPlayer(GJX), LoadPlayerHandle(HY, h, 1)) then
			call SaveBoolean(HY, h,'0NEW', true)
			call SavePlayerHandle(HY, h,'0NEW', GetOwningPlayer(GJX))
		endif
	endif
	set t = null
endfunction
function GLX takes integer id returns boolean
	return id =='A1WE' or id =='A0B8' or id =='A063' or id =='A03O' or id =='A0T2' or id =='QB0Q' or id =='A0MQ' or id =='A1B6' or id =='A11F' or id =='A11E' or id =='A0S3' or id =='A11D' or id =='A11G' or id =='A11H' or id =='A2LI' or id =='A0NS' or id =='A1DA'
endfunction
function GMX takes integer id returns boolean
	return id =='A08V' or id =='QB05' or id =='A2TF' or id =='QB11' or id =='A0MF' or id =='Aprg' or id =='ACpu' or id =='AIpg' or id =='A02E' or id =='A02V' or id =='A0QH' or id =='A0QX' or id =='A18D' or id == CREEPS_PURGE_ABILITY_ID  or id =='A1SA' or id =='A594' or id =='A595' or id =='A2TN' or id =='Acyc' or id =='ACcy' or id =='AIcy' or id =='A0XK' or id =='A12L' or id =='A13V' or id =='A1RL'
endfunction
function GPX takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer id = LoadInteger(HY, h, 0)
	local integer buffId = LoadInteger(HY, h, 1)
	local integer abilId
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call UnitRemoveAbility(u, id)
		call UnitRemoveAbility(u, buffId)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT then
		if GetUnitAbilityLevel(u, id) == 0 then
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		else
			set abilId = GetSpellAbilityId()
			if GetTriggerUnit() == u then
				if GLX(abilId) then
					call UnitRemoveAbility(u, id)
					call UnitRemoveAbility(u, buffId)
					call FlushChildHashtable(HY, h)
					call DestroyTrigger(t)
				endif
			else
				if GetSpellTargetUnit() == u and(IsPlayerAlly(GetOwningPlayer(GetTriggerUnit()), GetOwningPlayer(u)) or UnitHasSpellShield(u) == false) and GMX(abilId) then
					call UnitRemoveAbility(u, id)
					call UnitRemoveAbility(u, buffId)
					call FlushChildHashtable(HY, h)
					call DestroyTrigger(t)
				endif
			endif
		endif
	endif
	set t = null
	set u = null
endfunction
function GQX takes unit u, integer id, integer buffId returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DEATH)
	call TriggerAddCondition(t, Condition(function GPX))
	call SaveUnitHandle(HY, h, 0, u)
	call SaveInteger(HY, h, 0, id)
	call SaveInteger(HY, h, 1, buffId)
	set t = null
endfunction

function G4X takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local player p = LoadPlayerHandle(HY, h, 0)
	local integer goldBonus = LoadInteger(HY, h, 0)
	if GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)-goldBonus >= 2100 then
		call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -2100)
	endif
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
endfunction
function get_a_fx takes integer skill returns integer //移植A杖特效
	if skill == 0 then
		return 0
	elseif skill =='A0NS' then
		return 'A3I4' //死骑
	elseif skill =='A095' then
		return 'A0PA' //莱恩
	elseif skill =='A03R' then
		return 'A0Q8'	//冰女
	elseif skill =='A05T' then
		return 'A0PE' //巫妖
	elseif skill =='A28R' then
		return 'A0P7' //女王
	elseif skill =='A00H' then
		return 'A0P8' //小Y
	elseif skill =='A088' then
		return 'A0P9' //蓝胖
	elseif skill =='A0CC' then
		return 'A0PB' //骨法
	elseif skill =='A01P' then
		return 'A0PC' //火女
	elseif skill =='QM01' then
		return 'A0PD'	//光法
	elseif skill =='A29G' then
		return 'A0PF'	//宙斯
	elseif skill =='A054' then
		return 'A1NQ'	//露娜
	elseif skill =='A0IN' then
		return 'A1V3' //VS
	elseif skill =='A0QR' then
		return 'A1NS' //神灵
	elseif skill =='A21F' then
		return 'A1NW' //老鹿
	elseif skill =='A06R' then
		return 'A1VD' //沙王
	elseif skill =='A0DH' then
		return 'A1VC' //神牛
	elseif skill =='A0M1' then
		return 'A1QL' //剑圣
	elseif skill =='A0J1' then
		return 'A1R3' //虚空
	elseif skill =='A1AO' then
		return 'A1UX' //电棍
	elseif skill =='S008' then
		return 'A1UY' //术士
	elseif skill =='A0NT' then
		return 'A1V5' //巫医
	elseif skill =='A0OK' then
		return 'A1VZ' //黑鸟
	elseif skill =='A0DY' then
		return 'A1X2' //小鹿
	elseif skill =='A0LT' then
		return 'A208' //陈
	elseif skill =='A0QK' then
		return 'A21Z' //兔子
	elseif skill =='A1CV' then
		return 'A220' //发条
	elseif skill =='A1T5' then
		return 'A23E' //飞机
	elseif skill =='A0E2' then
		return 'A1V9' //斧王
	elseif skill =='A0FL' then
		return 'A1VB' //屠夫
	elseif skill =='A0G4' then
		return 'A1VE' //白牛
	elseif skill =='A0O5' then
		return 'A1VF' //双头龙
	elseif skill =='A1W8' then
		return 'A20M' //先知
	elseif skill =='A0O2' then
		return 'A29E' //兽王
	endif
	return 0
endfunction
function get_a_c takes unit u returns integer
	local integer id = GetPlayerId(GetOwningPlayer(u))
	local integer ret = 0
	set ret = get_a_fx(HeroSkill_BaseId[PlayerSkillIndices[id * 6 + 4]])
	if ret == 0 then
		set ret = get_a_fx(HeroSkill_BaseId[PlayerSkillIndices[id * 6 + 6]])
	endif
	return ret
endfunction


function HJX takes player p returns unit
	local unit u
	local group g = AllocationGroup(6)
	local unit HKX = null
	local boolean HLX = false
	call GroupAddGroup(KX, g)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		if IsUnitGroundCourier(u) and UnitAlive(u) then
			if GetOwningPlayer(u) == p then
				set HKX = u
			exitwhen true
			elseif GetPlayerAlliance(GetOwningPlayer(u), p, ALLIANCE_SHARED_CONTROL) then
				if HKX == null or HLX then
					set HKX = u
				endif
			elseif IsUnitAlly(u, p) then
				if HKX == null then
					set HKX = u
					set HLX = true
				endif
			endif
		endif
		call GroupRemoveUnit(g, u)
	endloop
	set u = null
	call DeallocateGroup(g)
	set TempUnit = HKX
	set HKX = null
	return TempUnit
endfunction

#include "Map\\GamePlay\\HeroLifecycle\\RevivalPoint.j"
#include "Map\\_CoreSystems\\ItemSystem\\Inventory\\_include"





// 储存单位的RGB
function JDX takes integer unitTypeId, integer r, integer g, integer b returns nothing
	set J4 = J4 + 1
	set N4[J4] = r
	set B4[J4] = g
	set C4[J4] = b
	set H4[J4] = unitTypeId
endfunction
function SaveColorToUnitType takes integer whichTypeId, integer r, integer g, integer b returns nothing
	if r >-1 and r < 256 then
		call SaveInteger(UnitRGBHashTable, whichTypeId, 0, r)
	endif
	if g >-1 and g < 256 then
		call SaveInteger(UnitRGBHashTable, whichTypeId, 1, g)
	endif
	if b >-1 and b < 256 then
		call SaveInteger(UnitRGBHashTable, whichTypeId, 2, b)
	endif
endfunction
function JKX takes unit u returns nothing
	local integer id = GetUnitTypeId(u)
	local integer i = 1
	local integer a = 255
	local boolean b = false
	if id =='Ewar' then
		set a = R2I(2.55 *( 100 -18 + 20 * GetUnitAbilityLevel(u,'P239')))
	endif
	loop
	exitwhen i > J4 or b
		if H4[i]== id then
			set b = true
			call SetUnitVertexColor(u, N4[i], B4[i], C4[i], a)
		endif
		set i = i + 1
	endloop
	if b == false then
		call SetUnitVertexColor(u, 255, 255, 255, 255)
	endif
endfunction

function StoreDrCacheDataToPlayer takes player p, string key, integer value returns nothing
	local string id = I2S(GetPlayerId(p))
	call StoreInteger(DrCache, id, key, value)
	if IsPlayerPlaying(HostPlayer) == false then
		call GetHostPlayer()
	endif
	if LocalPlayer == HostPlayer then
		call SyncStoredInteger(DrCache, id, key)
	endif
endfunction
function StoreDrCacheData takes string key, integer value returns nothing
	call StoreInteger(DrCache, "Data", key, value)
	if IsPlayerPlaying(HostPlayer) == false then
		call GetHostPlayer()
	endif
	if LocalPlayer == HostPlayer then
		call SyncStoredInteger(DrCache, "Data", key)
	endif
endfunction
function StringReplace takes string str, string old_str, string new_str returns string
	local string  tempS     = ""
	local integer i         = 0
	local string  sub
	local integer strLength = StringLength(str)
	local integer oldStrLen = StringLength(old_str)
	local boolean b 		= false
	loop
	exitwhen i + 1 > strLength
		set sub = SubString(str, i, i + oldStrLen)
		if sub != old_str or b then
			set tempS = tempS + SubString(str, i, i + 1)
			set i = i + 1
		else
			set tempS = tempS + new_str
			set i = i + oldStrLen
			set b = true
		endif
	endloop
	return tempS
endfunction
function GetKillHeroDisplayText takes player deadPlayer, player killerPlayer returns string
	local string s = GetObjectName('n0C8')
	set s = StringReplace(s, "$dead", PlayerColorHex[GetPlayerId(deadPlayer)] +(PlayersName[GetPlayerId((deadPlayer))]) + "|r")
	set s = StringReplace(s, "$killer", PlayerColorHex[GetPlayerId(killerPlayer)] +(PlayersName[GetPlayerId((killerPlayer))]) + "|r")
	return s
endfunction
function J5X takes unit u, integer d returns nothing
	local integer array b
	local integer a = d
	local integer c = 1
	local integer i = 0
	local integer k
	if d < 1 then
		call UnitRemoveAbility(u, EC[0])
		call UnitRemoveAbility(u, EC[1])
		call UnitRemoveAbility(u, EC[2])
		call UnitRemoveAbility(u, EC[3])
		call UnitRemoveAbility(u, EC[4])
		call UnitRemoveAbility(u, EC[5])
		call UnitRemoveAbility(u, EC[6])
		call UnitRemoveAbility(u, EC[7])
		call UnitRemoveAbility(u, EC[8])
		call UnitRemoveAbility(u, EC[9])
		return
	endif
	loop
	exitwhen c == 0
		set c = a / 2
		set b[i] = a -c * 2
		set a = c
		set i = i + 1
	endloop
	set k = 9
	set i = 0
	loop
	exitwhen i > k
		if b[i]== 1 then
			call UnitAddPermanentAbility(u, EC[i])
		else
			call UnitRemoveAbility(u, EC[i])
		endif
		set i = i + 1
	endloop
endfunction
function J6X takes unit u, integer d returns nothing
	local integer h = GetHandleId(u)
	local integer J7X = LoadInteger(ObjectHashTable, h,'MSPC')
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call J5X(u, d + J7X)
		call SaveInteger(ObjectHashTable, h,'MSPC', d + J7X)
	endif
endfunction
function J8X takes unit u, integer d returns nothing
	local integer h = GetHandleId(u)
	local integer J7X = LoadInteger(ObjectHashTable, h,'MSPC')
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call J5X(u, J7X -d)
		call SaveInteger(ObjectHashTable, h,'MSPC', J7X -d)
	endif
endfunction

globals
	key UNIT_COMMON_ATTACK_DAMAGE_BONUS
endglobals
function UnitUpdateCommonAttackDamageBonus takes unit whichUnit returns nothing
	local integer h 	= GetHandleId(whichUnit)
	local integer i     = 0
	local integer bonus = 0
	if whichUnit == null then
		return
	endif
	set bonus = Table[GetHandleId(whichUnit)].integer[UNIT_COMMON_ATTACK_DAMAGE_BONUS]
	call UnitSubStateBonus(whichUnit, bonus, UNIT_BONUS_ATTACK_DAMAGE)

	set i = i + LoadInteger(HY, h,'a068')
	set i = i + LoadInteger(HY, h,'a272')
	set i = i + LoadInteger(HY, h,'a430')
	set i = i + LoadInteger(HY, h,'axxx')
	set i = i + LoadInteger(OtherHashTable, GetHandleId(GetOwningPlayer(whichUnit)),'DDUE')

	set bonus = i
	call UnitAddStateBonus(whichUnit, bonus, UNIT_BONUS_ATTACK_DAMAGE)
	set Table[GetHandleId(whichUnit)].integer[UNIT_COMMON_ATTACK_DAMAGE_BONUS] = bonus
endfunction

// 二进制属性系统增加生命值
// 优化为 设置单位最大生命值 会按当前比例改变
function UnitAddMaxLife takes unit whichUnit, real value returns nothing
    local real currenMaxlife = GetUnitState( whichUnit, UNIT_STATE_MAX_LIFE )
	local real currentLife   = GetWidgetLife( whichUnit )
	local real addMaxLife
	set addMaxLife = currenMaxlife + value
	call SetUnitState(whichUnit, UNIT_STATE_MAX_LIFE, addMaxLife)
	// debug call SingleDebug( GetUnitName(whichUnit) + " 增加生命值 " + R2S(value) + " 当前生命值" + R2S( GetWidgetLife(whichUnit) ) )
	// 存活 才会改变生命值 并且如果 减少生命值时 如果满血不会再减
	if UnitAlive(whichUnit) and ( currentLife != addMaxLife ) then
		// debug call SingleDebug( GetUnitName(whichUnit) + " 设置生命值 " + R2S(currentLife * (addMaxLife / currenMaxlife) ) )
		call SetWidgetLife(whichUnit, currentLife * (addMaxLife / currenMaxlife) )
	endif
	call UnitAddAbility(whichUnit, 'AIml')
	call UnitRemoveAbility(whichUnit, 'AIml')
endfunction

function KRX takes unit u, integer d returns nothing
	local integer array b
	local integer a = d
	local integer c = 1
	local integer i = 0
	local integer H0X
	if d < 1 then
		call UnitRemoveAbility(u, T4[0])
		call UnitRemoveAbility(u, T4[1])
		call UnitRemoveAbility(u, T4[2])
		call UnitRemoveAbility(u, T4[3])
		call UnitRemoveAbility(u, T4[4])
		call UnitRemoveAbility(u, T4[5])
		return
	endif
	loop
	exitwhen c == 0
		set c = a / 2
		set b[i] = a -c * 2
		set a = c
		set i = i + 1
	endloop
	set H0X = i
	set i = 0
	loop
	exitwhen i > H0X
		if b[i]== 1 then
			call UnitAddPermanentAbility(u, T4[i])
		else
			call UnitRemoveAbility(u, T4[i])
		endif
		set i = i + 1
	endloop
endfunction

#include "Map\\GamePlay\\HeroLifecycle\\_include"


function KZX takes nothing returns nothing
	set VQV[GetPlayerId(SentinelPlayers[1])] = 0
	set VSV[GetPlayerId(SentinelPlayers[1])] = 66
	set VTV[GetPlayerId(SentinelPlayers[1])] = 255
	set VQV[GetPlayerId(SentinelPlayers[2])] = 48
	set VSV[GetPlayerId(SentinelPlayers[2])] = 230
	set VTV[GetPlayerId(SentinelPlayers[2])] = 185
	set VQV[GetPlayerId(SentinelPlayers[3])] = 50
	set VSV[GetPlayerId(SentinelPlayers[3])] = 0
	set VTV[GetPlayerId(SentinelPlayers[3])] = 129
	set VQV[GetPlayerId(SentinelPlayers[4])] = 255
	set VSV[GetPlayerId(SentinelPlayers[4])] = 252
	set VTV[GetPlayerId(SentinelPlayers[4])] = 1
	set VQV[GetPlayerId(SentinelPlayers[5])] = 255
	set VSV[GetPlayerId(SentinelPlayers[5])] = 50
	set VTV[GetPlayerId(SentinelPlayers[5])] = 0
	set VQV[GetPlayerId(ScourgePlayers[1])] = 220
	set VSV[GetPlayerId(ScourgePlayers[1])] = 50
	set VTV[GetPlayerId(ScourgePlayers[1])] = 50
	set VQV[GetPlayerId(ScourgePlayers[2])] = 50
	set VSV[GetPlayerId(ScourgePlayers[2])] = 50
	set VTV[GetPlayerId(ScourgePlayers[2])] = 50
	set VQV[GetPlayerId(ScourgePlayers[3])] = 75
	set VSV[GetPlayerId(ScourgePlayers[3])] = 150
	set VTV[GetPlayerId(ScourgePlayers[3])] = 190
	set VQV[GetPlayerId(ScourgePlayers[4])] = 16
	set VSV[GetPlayerId(ScourgePlayers[4])] = 60
	set VTV[GetPlayerId(ScourgePlayers[4])] = 18
	set VQV[GetPlayerId(ScourgePlayers[5])] = 68
	set VSV[GetPlayerId(ScourgePlayers[5])] = 42
	set VTV[GetPlayerId(ScourgePlayers[5])] = 4
endfunction
function K_X takes nothing returns nothing
	local integer loop_i
	local integer loop_max
	local integer i
	set PlayerColorHex[GetPlayerId(SentinelPlayers[0])] = "|c00ff0303"
	set PlayerColorHex[GetPlayerId(SentinelPlayers[1])] = "|c000042ff"
	set PlayerColorHex[GetPlayerId(SentinelPlayers[2])] = "|c001ce6b9"
	set PlayerColorHex[GetPlayerId(SentinelPlayers[3])] = "|c00540081"
	set PlayerColorHex[GetPlayerId(SentinelPlayers[4])] = "|c00fffc01"
	set PlayerColorHex[GetPlayerId(SentinelPlayers[5])] = "|c00ff8000"
	set PlayerColorHex[GetPlayerId(ScourgePlayers[0])] = "|c0020c000"
	set PlayerColorHex[GetPlayerId(ScourgePlayers[1])] = "|c00e55bb0"
	set PlayerColorHex[GetPlayerId(ScourgePlayers[2])] = "|c00959697"
	set PlayerColorHex[GetPlayerId(ScourgePlayers[3])] = "|c007ebff1"
	set PlayerColorHex[GetPlayerId(ScourgePlayers[4])] = "|c00106246"
	set PlayerColorHex[GetPlayerId(ScourgePlayers[5])] = "|c004e2a04"
	call SetPlayerColor(SentinelPlayers[0], PLAYER_COLOR_RED)
	call SetPlayerColor(SentinelPlayers[1], PLAYER_COLOR_BLUE)
	call SetPlayerColor(SentinelPlayers[2], PLAYER_COLOR_CYAN)
	call SetPlayerColor(SentinelPlayers[3], PLAYER_COLOR_PURPLE)
	call SetPlayerColor(SentinelPlayers[4], PLAYER_COLOR_YELLOW)
	call SetPlayerColor(SentinelPlayers[5], PLAYER_COLOR_ORANGE)
	call SetPlayerColor(ScourgePlayers[0], PLAYER_COLOR_GREEN)
	call SetPlayerColor(ScourgePlayers[1], PLAYER_COLOR_PINK)
	call SetPlayerColor(ScourgePlayers[2], PLAYER_COLOR_LIGHT_GRAY)
	call SetPlayerColor(ScourgePlayers[3], PLAYER_COLOR_LIGHT_BLUE)
	call SetPlayerColor(ScourgePlayers[4], PLAYER_COLOR_AQUA)
	call SetPlayerColor(ScourgePlayers[5], PLAYER_COLOR_BROWN)
	set loop_i = 1
	set loop_max = 5
	loop
		if GetPlayerSlotState(SentinelPlayers[loop_i]) == PLAYER_SLOT_STATE_EMPTY then
			call SetPlayerName(SentinelPlayers[loop_i], GetObjectName('n0DH') + " " + I2S(loop_i))
		endif
		if GetPlayerSlotState(ScourgePlayers[loop_i]) == PLAYER_SLOT_STATE_EMPTY then
			call SetPlayerName(ScourgePlayers[loop_i], GetObjectName('n0DH') + " " + I2S(5 + loop_i))
		endif
		set loop_i = loop_i + 1
	exitwhen loop_i > loop_max
	endloop
endfunction
function K1X takes nothing returns nothing
	local integer i
	local integer k
	local integer K2X = 125
	call SetUnitOwner(SentinelCircle1, SentinelPlayers[1], false)
	call SetUnitOwner(SentinelCircle2, SentinelPlayers[2], false)
	call SetUnitOwner(SentinelCircle3, SentinelPlayers[3], false)
	call SetUnitOwner(SentinelCircle4, SentinelPlayers[4], false)
	call SetUnitOwner(SentinelCircle5, SentinelPlayers[5], false)
	call SetUnitOwner(ScourgeCircle1, ScourgePlayers[1], false)
	call SetUnitOwner(ScourgeCircle2, ScourgePlayers[2], false)
	call SetUnitOwner(ScourgeCircle3, ScourgePlayers[3], false)
	call SetUnitOwner(ScourgeCircle4, ScourgePlayers[4], false)
	call SetUnitOwner(ScourgeCircle5, ScourgePlayers[5], false)
	set CirclesUnit[GetPlayerId(SentinelPlayers[1])] = SentinelCircle1
	set CirclesUnit[GetPlayerId(SentinelPlayers[2])] = SentinelCircle2
	set CirclesUnit[GetPlayerId(SentinelPlayers[3])] = SentinelCircle3
	set CirclesUnit[GetPlayerId(SentinelPlayers[4])] = SentinelCircle4
	set CirclesUnit[GetPlayerId(SentinelPlayers[5])] = SentinelCircle5
	set CirclesUnit[GetPlayerId(ScourgePlayers[1])] = ScourgeCircle1
	set CirclesUnit[GetPlayerId(ScourgePlayers[2])] = ScourgeCircle2
	set CirclesUnit[GetPlayerId(ScourgePlayers[3])] = ScourgeCircle3
	set CirclesUnit[GetPlayerId(ScourgePlayers[4])] = ScourgeCircle4
	set CirclesUnit[GetPlayerId(ScourgePlayers[5])] = ScourgeCircle5
	set i = 1
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 2
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 3
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 4
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 5
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 7
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 8
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 9
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 10
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 11
	if LocalPlayer== Player(i) then
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, 255)
	else
		call SetUnitVertexColor(CirclesUnit[GetPlayerId(Player(i))], 255, 255, 255, K2X)
	endif
	set i = 1
	loop
		set k = GetPlayerId(SentinelPlayers[i])
		set CirclesX[k] = GetUnitX(CirclesUnit[k])
		set CirclesY[k] = GetUnitY(CirclesUnit[k])
		set k = GetPlayerId(ScourgePlayers[i])
		set CirclesX[k] = GetUnitX(CirclesUnit[k])
		set CirclesY[k] = GetUnitY(CirclesUnit[k])
		set i = i + 1
	exitwhen i > 5
	endloop
endfunction
function K3X takes unit K4X returns boolean
	local integer ID = GetUnitTypeId(K4X)
	if ID =='n00V' or ID =='n00W' or ID =='n002' or ID =='n00X' or ID =='nC38' or ID =='n01K' or ID =='n009' then
		return true
	endif
	return false
endfunction
function K5X takes nothing returns nothing
	if (GetOwningPlayer(GetEnumUnit()) == Player(0)) then
		call SetUnitOwner(GetEnumUnit(), SentinelPlayers[0], false)
		if K3X(GetEnumUnit()) == false then
			call SetUnitColor(GetEnumUnit(), ConvertPlayerColor(0))
		endif
	else
		call SetUnitOwner(GetEnumUnit(), ScourgePlayers[0], false)
		if K3X(GetEnumUnit()) == false then
			call SetUnitColor(GetEnumUnit(), ConvertPlayerColor(6))
		endif
	endif
endfunction
function K6X takes nothing returns nothing
	local group g = AllocationGroup(7)
	call GroupEnumUnitsOfPlayer(g, Player(0), null)
	call ForGroup(g, function K5X)
	call GroupClear(g)
	call GroupEnumUnitsOfPlayer(g, Player(6), null)
	call ForGroup(g, function K5X)
	call DeallocateGroup(g)
	set g = null
endfunction
function K7X takes player p returns nothing
	local integer i = 0
	local string K8X = GetPlayerName(p)
	local integer J_X = StringLength(K8X)
	local integer K9X = J_X
	loop
	exitwhen i == J_X
		if SubString(K8X, i, i + 1) == "("and SubString(K8X, i -1, i) == " "then
			set K9X = i -1
			call SetPlayerName(p, SubString(K8X, 0, K9X))
			set i = J_X
		else
			set i = i + 1
		endif
	endloop
endfunction
function LVX takes string s returns string
	local integer i = 0
	local integer LEX = StringLength(s)
	local string ss = ""
	local string p
	loop
	exitwhen i == LEX
		set p = SubString(s, i, i + 1)
		if i + 1 == LEX and p == "|" then
			set ss = ss + "||"
		else
			set ss = ss + p
		endif
		set i = i + 1
	endloop
	return ss
endfunction

// 初始化OB
function InitObserverPlayer takes nothing returns nothing	//OB是否存在 MW来判断
	local integer LOX
	local integer LRX
	local integer loop_i
	local integer loop_max
	local integer x = 0
	local integer y = 0
	local integer i
	local trigger t = null
	local location LIX = GetRectCenter(gg_rct_SentinelTavernCamera)
	local location LAX = GetRectCenter(gg_rct_ScourgeTavernCamera)
	if GetPlayerState(SentinelPlayers[0], PLAYER_STATE_OBSERVER) != 0 or GetPlayerState(ScourgePlayers[0], PLAYER_STATE_OBSERVER) != 0 then
		set GameHasObservers = true
		set SentinelPlayers[0] = Player( 13 )
		set ScourgePlayers[0]  = Player( 14 )
		set ObserverPlayer1 = Player( 0 )
		set ObserverPlayer2 = Player( 6 )
		set GV = GetPlayerName(ObserverPlayer1) == "ohsystem.net"
		call SetAllyColorFilterState( 0 )
		loop
		exitwhen x > 5
			call SetPlayerAlliance(Player(0), SentinelPlayers[x], ALLIANCE_PASSIVE, true)
			call SetPlayerAlliance(Player(0), SentinelPlayers[x], ALLIANCE_SHARED_SPELLS, true)
			call SetPlayerAlliance(Player(0), ScourgePlayers[x], ALLIANCE_PASSIVE, false)
			call SetPlayerAlliance(Player(0), ScourgePlayers[x], ALLIANCE_SHARED_SPELLS, false)
			set x = x + 1
		endloop
	endif
	call ForceAddPlayer(SentinelForce, SentinelPlayers[0])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[1])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[2])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[3])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[4])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[5])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[0])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[1])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[2])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[3])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[4])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[5])
	call ForceAddPlayer(AllPlayerForce, SentinelPlayers[1])
	call ForceAddPlayer(AllPlayerForce, SentinelPlayers[2])
	call ForceAddPlayer(AllPlayerForce, SentinelPlayers[3])
	call ForceAddPlayer(AllPlayerForce, SentinelPlayers[4])
	call ForceAddPlayer(AllPlayerForce, SentinelPlayers[5])
	call ForceAddPlayer(AllPlayerForce, ScourgePlayers[1])
	call ForceAddPlayer(AllPlayerForce, ScourgePlayers[2])
	call ForceAddPlayer(AllPlayerForce, ScourgePlayers[3])
	call ForceAddPlayer(AllPlayerForce, ScourgePlayers[4])
	call ForceAddPlayer(AllPlayerForce, ScourgePlayers[5])
	if GameHasObservers then
		call ForceAddPlayer(AllPlayerForce, Player(0))
		call ForceAddPlayer(AllPlayerForce, Player(6))
	endif
	set x = 0
	set y = 0
	loop
	exitwhen x > 5
		loop
		exitwhen y > 5
			if (x != y) then
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_PASSIVE, true)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_HELP_REQUEST, true)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_HELP_RESPONSE, true)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_XP, true)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_SPELLS, true)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_VISION, true)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_CONTROL, false)
				call SetPlayerAlliance(SentinelPlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_ADVANCED_CONTROL, false)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_PASSIVE, true)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_HELP_REQUEST, true)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_HELP_RESPONSE, true)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_XP, true)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_SPELLS, true)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_VISION, true)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_CONTROL, false)
				call SetPlayerAlliance(ScourgePlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_ADVANCED_CONTROL, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_PASSIVE, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_HELP_REQUEST, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_HELP_RESPONSE, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_XP, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_SPELLS, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_VISION, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_CONTROL, false)
				call SetPlayerAlliance(SentinelPlayers[x], ScourgePlayers[y], ALLIANCE_SHARED_ADVANCED_CONTROL, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_PASSIVE, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_HELP_REQUEST, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_HELP_RESPONSE, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_XP, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_SPELLS, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_VISION, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_CONTROL, false)
				call SetPlayerAlliance(ScourgePlayers[x], SentinelPlayers[y], ALLIANCE_SHARED_ADVANCED_CONTROL, false)
			endif
			set y = y + 1
		endloop
		set y = 0
		set x = x + 1
	endloop
	call SetPlayerTeam(SentinelPlayers[0], 0)
	call SetPlayerTeam(SentinelPlayers[1], 0)
	call SetPlayerTeam(SentinelPlayers[2], 0)
	call SetPlayerTeam(SentinelPlayers[3], 0)
	call SetPlayerTeam(SentinelPlayers[4], 0)
	call SetPlayerTeam(SentinelPlayers[5], 0)
	call SetPlayerTeam(ScourgePlayers[0], 1)
	call SetPlayerTeam(ScourgePlayers[1], 1)
	call SetPlayerTeam(ScourgePlayers[2], 1)
	call SetPlayerTeam(ScourgePlayers[3], 1)
	call SetPlayerTeam(ScourgePlayers[4], 1)
	call SetPlayerTeam(ScourgePlayers[5], 1)
	call SetPlayerName(SentinelPlayers[0], GetObjectName('n03N'))
	call SetPlayerName(ScourgePlayers[0], GetObjectName('n03O'))
	call SetPlayerName(NeutralCreepPlayer, GetObjectName('n0E8'))
	call K1X()
	if (SentinelPlayers[0]!= Player(0) or ScourgePlayers[0]!= Player(6)) then
		call K6X()
	endif
	call K_X()
	set LRX = XMX(SentinelForce)
	set LOX = XMX(ScourgeForce)
	set loop_i = 1
	set loop_max = 5
	loop
	exitwhen loop_i > loop_max
		if (IsPlayerPlaying(SentinelPlayers[loop_i])) then
			call SetPlayerState(SentinelPlayers[loop_i], PLAYER_STATE_RESOURCE_GOLD,(4375 / LRX))
			call SetPlayerState(SentinelPlayers[loop_i], PLAYER_STATE_RESOURCE_LUMBER, 0)
		endif
		if (IsPlayerPlaying(ScourgePlayers[loop_i])) then
			call SetPlayerState(ScourgePlayers[loop_i], PLAYER_STATE_RESOURCE_GOLD,(4375 / LOX))
			call SetPlayerState(ScourgePlayers[loop_i], PLAYER_STATE_RESOURCE_LUMBER, 0)
		endif
		set loop_i = loop_i + 1
	endloop
	call SetPlayerHandicapXP(SentinelPlayers[1], 1)
	call SetPlayerHandicapXP(SentinelPlayers[2], 1)
	call SetPlayerHandicapXP(SentinelPlayers[3], 1)
	call SetPlayerHandicapXP(SentinelPlayers[4], 1)
	call SetPlayerHandicapXP(SentinelPlayers[5], 1)
	call SetPlayerHandicapXP(ScourgePlayers[1], 1)
	call SetPlayerHandicapXP(ScourgePlayers[2], 1)
	call SetPlayerHandicapXP(ScourgePlayers[3], 1)
	call SetPlayerHandicapXP(ScourgePlayers[4], 1)
	call SetPlayerHandicapXP(ScourgePlayers[5], 1)
	call SetPlayerState(SentinelPlayers[0], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(SentinelPlayers[1], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(SentinelPlayers[2], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(SentinelPlayers[3], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(SentinelPlayers[4], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(SentinelPlayers[5], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(ScourgePlayers[0], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(ScourgePlayers[1], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(ScourgePlayers[2], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(ScourgePlayers[3], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(ScourgePlayers[4], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(ScourgePlayers[5], PLAYER_STATE_GIVES_BOUNTY, 0)
	call SetPlayerState(NeutralCreepPlayer, PLAYER_STATE_GIVES_BOUNTY, 0)
	call GetHostPlayer()
	call KZX()
	call K7X(SentinelPlayers[1])
	call K7X(SentinelPlayers[2])
	call K7X(SentinelPlayers[3])
	call K7X(SentinelPlayers[4])
	call K7X(SentinelPlayers[5])
	call K7X(ScourgePlayers[1])
	call K7X(ScourgePlayers[2])
	call K7X(ScourgePlayers[3])
	call K7X(ScourgePlayers[4])
	call K7X(ScourgePlayers[5])
	set x = 1
	loop
	exitwhen x > 5
		if IsPlayerPlaying(SentinelPlayers[x]) then
			call YCE(SentinelPlayers[x])
		endif
		if IsPlayerPlaying(ScourgePlayers[x]) then
			call YCE(ScourgePlayers[x])
		endif
		set x = x + 1
	endloop
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	set i = 0
	loop
		set PlayersName[i] = LVX(GetPlayerName(Player(i)))
		set VPV[i] = StringHash(PlayersName[i])
		set i = i + 1
	exitwhen i == 16
	endloop
	set t = null
	set LIX = null
	set LAX = null
endfunction
// 激活的开关类技能
function LNX takes integer id returns boolean
	return id =='A0ES' or id =='A43P' or id =='A0QN' or id =='A2TH' or id =='A21F' or id =='A21G' or id =='A21H' or id =='A1S9' or id ==SPIRITS_IN_ABILITY_ID or id ==SPIRITS_OUT_ABILITY_ID or id =='A1S9' or id =='A06K' or id =='A1VG' or id =='A28Q' or id =='A1WF' or id =='A0T8' or id =='A0T7' or id =='A20N' or id =='A1Z2' or id =='A1Z3' or id =='A205' or id =='A14A' or id =='A269' or id =='A2KG' or id =='A21J' or id =='A27X' or id =='A28Y' or id =='A24E' or id =='A1ZH' or id =='A1WO' or id =='A1FQ' or id =='A0TE' or id =='A2JO' or id =='A2FX' or id =='A0MP' or id =='A2KE' or id =='A2KH' or id =='A2K9' or id =='A2JL' or id =='A2O2' or id =='A2MB' or id =='A21J' or id =='A2MC' or id =='A1NH' or id =='A2LI' or id =='A2TK' or id =='A1MO' or id =='A527' or id =='A528'
endfunction
function LBX takes nothing returns nothing
	call CreateQuestBJ(0, "TRIGSTR_50004", "TRIGSTR_50005", "ReplaceableTextures\\CommandButtons\\BTNSpy.blp")
	call CreateQuestBJ(0, "TRIGSTR_50006", "TRIGSTR_50007", "ReplaceableTextures\\CommandButtons\\BTNTome.blp")
	call CreateQuestBJ(0, "TRIGSTR_50008", "TRIGSTR_50009", "ReplaceableTextures\\CommandButtons\\BTNAmbush.blp")
endfunction

function LLX takes nothing returns boolean
	local string s
	if not IsUnitIllusion(GetTriggerUnit()) and GetUnitTypeId(GetTriggerUnit())!='H00J' then
		set s = GetUnitName(GetTriggerUnit()) + " " + GetObjectName('n0HB') + " " + GetObjectName(GetLearnedSkill()) + " (" + GetObjectName('n0HC') + " " + I2S(GetLearnedSkillLevel()) + ")"
		call DisplayTimedTextToPlayer(ObserverPlayer1, 0, 0, 3, s)
		call DisplayTimedTextToPlayer(ObserverPlayer2, 0, 0, 3, s)
	endif
	return false
endfunction
function LMX takes nothing returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_HERO_SKILL)
	call TriggerAddCondition(t, Condition(function LLX))
	set t = null
endfunction
// 裁判离开游戏
function LUX takes nothing returns nothing
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 25.,(ObserverPlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|c00ff0303 " + GetObjectName('n02D') + "|r")
endfunction
function LWX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local player LYX =(LoadPlayerHandle(HY, h, 78))
	local integer loop_i = 1
	local integer LZX
	local integer L_X = GetPlayerState(LYX, PLAYER_STATE_RESOURCE_GOLD)
	if F0V[GetPlayerId(LYX)]== false and Mode__SwitchOn then
		if GetTriggerEvalCount(t) == 1 then
			if IsPlayerAlly(LocalPlayer, LYX) then
				call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 6, GetObjectName('n0J3'))
				call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 6, GetObjectName('n0JG'))
			endif
		endif
		return false
	endif
	if L_X > 20 then
		call SetPlayerState(LYX, PLAYER_STATE_RESOURCE_GOLD, 0)
		set PlayersReliableGold[GetPlayerId(LYX)] = 0
		if IsPlayerSentinel(LYX) then
			set LZX = XKX(SentinelForce)
		else
			set LZX = XKX(ScourgeForce)
		endif
		if IsPlayerSentinel(LYX) then
			loop
			exitwhen loop_i > 5
				if IsPlayerPlaying(SentinelPlayers[loop_i]) then
					call SetPlayerState(SentinelPlayers[loop_i], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(SentinelPlayers[loop_i], PLAYER_STATE_RESOURCE_GOLD) + L_X / LZX)
				endif
				set loop_i = loop_i + 1
			endloop
		else
			loop
			exitwhen loop_i > 5
				if IsPlayerPlaying(ScourgePlayers[loop_i]) then
					call SetPlayerState(ScourgePlayers[loop_i], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(ScourgePlayers[loop_i], PLAYER_STATE_RESOURCE_GOLD) + L_X / LZX)
				endif
				set loop_i = loop_i + 1
			endloop
		endif
	endif
	set t = null
	return false
endfunction
function L0X takes player LYX returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SavePlayerHandle(HY, h, 78,(LYX))
	call TriggerRegisterTimerEvent(t, 2, true)
	call TriggerAddCondition(t, Condition(function LWX))
	set t = null
endfunction
function L1X takes player p returns nothing
	local multiboarditem mbt = MultiboardGetItem(MainMultiboard, D2V[GetPlayerId(p)], D1V[GetPlayerId(p)])
	call MultiboardSetItemValue(mbt, "|c00333333" +(PlayersName[GetPlayerId((p))]) + "|r")
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction

// 退出游戏
function L2X takes nothing returns nothing
	local integer LRX = XKX(SentinelForce)
	local integer LOX = XKX(ScourgeForce)
	local integer loop_i
	local integer loop_max
	local string KGX
	local string L3X
	local unit hPlayerHeroUnit = PlayerHeroes[GetPlayerId(GetTriggerPlayer())]
	if hPlayerHeroUnit == null then
		set L3X = GetObjectName('n0EW')
	else
		set L3X = GetUnitName(hPlayerHeroUnit)
	endif
	if (TS < 10) then
		set KGX = I2S(QS) + ":0" + I2S(TS)
	else
		set KGX = I2S(QS) + ":" + I2S(TS)
	endif
	if not IsGameEnd then
		set PlayerOnlineStateString[GetPlayerId(GetTriggerPlayer())] = "|c00555555" + KGX + "|r"
		call YYE(GetPlayerId(GetTriggerPlayer()), true)
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 25., PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + " (" + L3X + ")|r|c00ff0303 " + GetObjectName('n02D') + "|r")
		if (IsPlayerSentinel(GetTriggerPlayer())) then
			set loop_i = 1
			set loop_max = 5
			loop
			exitwhen loop_i > loop_max
				if (SentinelPlayers[loop_i]!= GetTriggerPlayer()) then
					if (IsPlayerPlaying(SentinelPlayers[loop_i])) then
						call SetPlayerAllianceStateBJ(GetTriggerPlayer(), SentinelPlayers[loop_i], 4)
					endif
				endif
				set loop_i = loop_i + 1
			endloop
		else
			set loop_i = 1
			set loop_max = 5
			loop
			exitwhen loop_i > loop_max
				if (ScourgePlayers[loop_i]!= GetTriggerPlayer()) then
					if (IsPlayerPlaying(ScourgePlayers[loop_i])) then
						call SetPlayerAllianceStateBJ(GetTriggerPlayer(), ScourgePlayers[loop_i], 4)
					endif
				endif
				set loop_i = loop_i + 1
			endloop
		endif
		if IsPlayerSentinel(GetTriggerPlayer()) or IsPlayerScourge(GetTriggerPlayer()) then
			set EKV = EKV + 1
		endif
		call StoreDrCacheData("C" + "K" + I2S(PlayerCreepLastHitCount[GetPlayerId(GetTriggerPlayer())]) + "D" + I2S(PlayerCreepDenyCount[GetPlayerId(GetTriggerPlayer())]) + "N" + I2S((LoadInteger(HY,(400 + GetPlayerId(GetTriggerPlayer())), 79))), GetPlayerId(GetTriggerPlayer()))
		set FFV = GetTriggerPlayer()
		call ExecuteFunc("L4X")
		if Mode__SwitchOn then
			call C0X(GetTriggerPlayer())
		endif
		set EJV[GetPlayerId(GetTriggerPlayer())] = true
		call L1X(GetTriggerPlayer())
		call L0X(GetTriggerPlayer())
		if EKV == 2 and GameHasObservers == false and BL then
			call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, " ")
			call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, " ")
			call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, "|c006699CC" + GetObjectName('n0FW') + "|r")
		endif
	else
		set PlayerOnlineStateString[GetPlayerId(GetTriggerPlayer())] = "|c00555555End|r"
		call ExecuteFunc("L5X")
	endif
	set hPlayerHeroUnit = null
endfunction


#include "Map\\UI\\GameplayUI\\TopMessages.j"


function P7X takes player whichPlayer, string AXX returns nothing
	if IsPlayerInForce(LocalPlayer, VNX(whichPlayer)) then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 40, PlayerColorHex[GetPlayerId(whichPlayer)] +(PlayersName[GetPlayerId((whichPlayer))]) + "|r " + AXX)
	endif
endfunction
function P8X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	set IsChooseHeroEnd = true
	call DestroyTrigger(t)
	call DestroyFogModifier(CreateFogModifierRadius(SentinelPlayers[0], FOG_OF_WAR_MASKED,-6950, 6750, 700, false, false))
	call DestroyFogModifier(CreateFogModifierRadius(ScourgePlayers[0], FOG_OF_WAR_MASKED,-6950, 6750, 700, false, false))
	set t = null
	return false
endfunction


function QEX takes nothing returns boolean
	if GetUnitTypeId(GetFilterUnit())=='n00C' then
		call KillUnit(GetFilterUnit())
	endif
	return false
endfunction
function KillPlayerAllZoneIndicator takes player p returns nothing
	local group g = AllocationGroup(9)
	call GroupEnumUnitsOfPlayer(g, p, Condition(function QEX))
	call DeallocateGroup(g)
	set g = null
endfunction
function QOX takes nothing returns boolean
	return GetUnitTypeId(GetFilterUnit())=='ncop'
endfunction
function QRX takes nothing returns nothing
	if Mode__SingleDraft then
		call UnitRemoveAbility(CirclesUnit[GetPlayerId(GetOwningPlayer(GetEnumUnit()))],'A14F')
		call UnitRemoveAbility(CirclesUnit[GetPlayerId(GetOwningPlayer(GetEnumUnit()))],'A14E')
		//call UnitRemoveAbility(CirclesUnit[GetPlayerId(GetOwningPlayer(GetEnumUnit()))],'A14H')
	endif
	if GetUnitAbilityLevel(GetEnumUnit(),'A0I4') == 0 then
		call UnitAddAbility(GetEnumUnit(),'A0I4')
	endif
endfunction
function EnableCircle takes player p returns nothing
	local group g = AllocationGroup(10)
	call GroupEnumUnitsOfPlayer(g, p, Condition(function QOX))
	call ForGroup(g, function QRX)
	call DeallocateGroup(g)
	set g = null
endfunction
function QAX takes nothing returns nothing
	local integer i = 0
	local integer d = 0
	local multiboarditem mi
	local integer TQV = 0
	local string s = ""
	local real QNX = .12
	if SentinelUserCount != 0 then
		set i = 4 + ExtraSkillsCount
		set d = 1
		loop
			set mi = MultiboardGetItem(JP, d, i)
			call MultiboardSetItemValue(mi, TM + PlayerColorHex[GetPlayerId(SentinelUsers[d])] + PlayersName[GetPlayerId(SentinelUsers[d])] + "|r")
			call MultiboardReleaseItem(mi)
			set d = d + 1
		exitwhen d == SentinelUserCount + 1
		endloop
	endif
	if ScourgeUserCount != 0 then
		set i = 4 + ExtraSkillsCount
		set d = 2 + SentinelUserCount
		loop
			set mi = MultiboardGetItem(JP, d, i)
			call MultiboardSetItemValue(mi, TM + PlayerColorHex[GetPlayerId(ScourgeUsers[d -1 -SentinelUserCount])] + PlayersName[GetPlayerId(ScourgeUsers[d -1 -SentinelUserCount])] + "|r")
			set d = d + 1
			call MultiboardReleaseItem(mi)
		exitwhen d == SentinelUserCount + ScourgeUserCount + 2
		endloop
	endif
	set mi = null
endfunction
function QBX takes nothing returns nothing
	local integer i = 0
	local integer d = 0
	local multiboarditem mi
	local integer TQV = 0
	local string s = ""
	local real QNX = .12
	set JP = CreateMultiboard()
	set BJ_Multiboard = JP
	if LOD_DEBUGMODE then
		set SentinelUserCount = 5
		set ScourgeUserCount = 5
	endif
	call MultiboardSetRowCount(JP, 2 + SentinelUserCount + ScourgeUserCount)
	call MultiboardSetColumnCount(JP, 5 + ExtraSkillsCount)
	call MultiboardSetItemsWidth(JP, .015)
	call MultiboardSetTitleText(JP, "-" + StringCase(EP, true))
	call MultiboardSetItemsStyle(JP, false, true)
	loop
		set mi = MultiboardGetItem(JP, 0, i)
		call MultiboardSetItemStyle(mi, true, false)
		if i == 0 then
			call MultiboardSetItemWidth(mi, QNX)
			call MultiboardSetItemValue(mi, "|c00ff0303近卫军团|r")
		endif
		call MultiboardReleaseItem(mi)
		set i = i + 1
	exitwhen i == MultiboardGetColumnCount(JP)
	endloop
	set i = 0
	loop
		set mi = MultiboardGetItem(JP, 1 + SentinelUserCount, i)
		call MultiboardSetItemStyle(mi, true, false)
		if i == 0 then
			call MultiboardSetItemWidth(mi, QNX)
			call MultiboardSetItemValue(mi, "|c0020c000天灾军团|r")
		endif
		call MultiboardReleaseItem(mi)
		set i = i + 1
	exitwhen i == MultiboardGetColumnCount(JP)
	endloop
	if SentinelUserCount != 0 then
		set i = 0
		set d = 1
		loop
			set mi = MultiboardGetItem(JP, d, i)
			if i ==(4 + ExtraSkillsCount) then
				call MultiboardSetItemStyle(mi, true, false)
				call MultiboardSetItemWidth(mi, QNX)
				call MultiboardSetItemValue(mi, TM + PlayerColorHex[GetPlayerId((SentinelUsers[d]))] + PlayersName[GetPlayerId((SentinelUsers[d]))] + "|r")
			else
				call MultiboardSetItemStyle(mi, false, true)
				call MultiboardSetItemIcon(mi, HeroSkill_Icon[0])
			endif
			set i = i + 1
			if i >(5 + ExtraSkillsCount) then
				set d = d + 1
				set i = 0
			endif
			call MultiboardReleaseItem(mi)
		exitwhen d == SentinelUserCount + 1
		endloop
	endif
	if ScourgeUserCount != 0 then
		set i = 0
		set d = 2 + SentinelUserCount
		loop
			set mi = MultiboardGetItem(JP, d, i)
			if i == 4 + ExtraSkillsCount then
				call MultiboardSetItemStyle(mi, true, false)
				call MultiboardSetItemWidth(mi, QNX)
				call MultiboardSetItemValue(mi, TM + PlayerColorHex[GetPlayerId((ScourgeUsers[d -1 -SentinelUserCount]))] + PlayersName[GetPlayerId((ScourgeUsers[d -1 -SentinelUserCount]))] + "|r")
			else
				call MultiboardSetItemStyle(mi, false, true)
				call MultiboardSetItemIcon(mi, HeroSkill_Icon[0])
			endif
			set i = i + 1
			if i >(5 + ExtraSkillsCount) then
				set d = d + 1
				set i = 0
			endif
			call MultiboardReleaseItem(mi)
		exitwhen d == SentinelUserCount + ScourgeUserCount + 2
		endloop
	endif
	call MultiboardMinimize(JP, false)
	call MultiboardDisplay(JP, true)
	set mi = null
endfunction
function AddHeroSkills takes unit u, player p returns nothing
	local integer playerIndex = GetPlayerId(p)
	local integer xx = 0
	local integer QDX
	local integer QFX
	local integer id
	set xx = 1
	loop
		if PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]!= 0 then
			set QFX = PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]
			set id = HeroSkill_BaseId[QFX]
			set QDX = HeroSkill_Modify[QFX]
			call UnitAddPermanentAbility(u, QDX)
			call SetPlayerAbilityAvailable(p, QDX, false)
		endif
		set xx = xx + 1
	exitwhen xx > 4
	endloop
endfunction
function QGX takes integer id returns integer
	local integer k
	if id =='A343' then
		call PreloadAbilityById('A0Z6')
	endif
	if id =='A40B' then
		return 'A083'
	endif
	if id =='A0FU' then
		return 'QF00'
	endif
	if id ==ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID then
		return 'QF87'
	endif
	if id =='A0OO' then
		return 'A302'
	endif
	if id =='A0LV' then
		return 'A46A'
	endif
	if id =='Q0BK' then
		return 'QP29'
	endif
	if id =='QF88'then
		return 'A0VC'
	endif
	if id =='A46E' then
		return 'A46D'
	endif
	set k = GetPassiveSkillIndexByLearnedId(id)
	if k > 0 and PassiveSkill_Show[k]> 0 then
		return PassiveSkill_Show[k]
	endif
	return id
endfunction

function QUX takes nothing returns nothing
	call MultiboardDisplay(MainMultiboard, false)
	call QBX()
	call SuspendTimeOfDay(true)
	call DisableTrigger(hChooseHeroTrigger)
endfunction


/*
function Click_CheckBox_Nothing takes player p, integer i returns nothing
	if LocalPlayer == p then
		set IsMenuOptionCheckBoxEnabled[i] = not IsMenuOptionCheckBoxEnabled[i]
		call DzFrameShow(OptionCheckBoxsHighLight[i], IsMenuOptionCheckBoxEnabled[i])
	endif
endfunction

function Set_CheckBox_Nothing takes player p, integer i , boolean b returns nothing
	if LocalPlayer == p then
		set IsMenuOptionCheckBoxEnabled[i] = b
		call DzFrameShow(OptionCheckBoxsHighLight[i], IsMenuOptionCheckBoxEnabled[i])
	endif
endfunction
*/

function ShowAbilityCd_Actions takes player p, boolean isOrder returns nothing
	local integer i = GetPlayerId(p)
	local boolean b
	if not isOrder then
		set b = SPCDB[i]
		set SPCDB[i] = not b
	else
		set b = not SPCDB[i]
	endif
	if not isOrder then
		if p == LocalPlayer then
			call GetSetupText("隐藏有冷却被动技能", not b)
		endif
	endif
	if IsPickingHero then
		return
	endif
	call SetPlayerAbilityAvailable(p,'QP17', b)	//反击螺旋
	
	call SetPlayerAbilityAvailable(p,'A522', b) //水刀
	
	call SetPlayerAbilityAvailable(p,'QP1G', b) //余震
	
	call SetPlayerAbilityAvailable(p,'QP1O', b) //勇气之霎
endfunction

function Q_X takes player p, boolean isOrder returns nothing
	local integer i = 1
	local integer k
	local boolean b
	if not isOrder then
		set b = XD[GetPlayerId(p)]
		set XD[GetPlayerId(p)] = not b
	else
		set b = not XD[GetPlayerId(p)]
	endif
	if not isOrder then
		if p == LocalPlayer then
			call GetSetupText("隐藏被动技能", not b)
		endif
	endif
	if IsPickingHero then
		return
	endif
	loop
		call SetPlayerAbilityAvailable(p, PassiveSkill_Show[i], b)
		set i = i + 1
	exitwhen i > PassiveAbilityMaxCount
	endloop
	// if SPCDB[GetPlayerId(p)] then
	// 	call SetPlayerAbilityAvailable(p,'QP1O', false)
	// 	call SetPlayerAbilityAvailable(p,'QP17', false)
	// 	call SetPlayerAbilityAvailable(p,'QP1G', false)
	// else
	// 	call SetPlayerAbilityAvailable(p,'QP1O', true)
	// 	call SetPlayerAbilityAvailable(p,'QP17', true)
	// 	call SetPlayerAbilityAvailable(p,'QP1G', true)
	// endif
	
	//	call SetPlayerAbilityAvailable(p,'A10S', b)
	
	call SetPlayerAbilityAvailable(p,'A0CQ', b)
	call SetPlayerAbilityAvailable(p,'A1IQ', b)
	call SetPlayerAbilityAvailable(p,'A0BM', b)
	call SetPlayerAbilityAvailable(p,'A46D', b)
	call SetPlayerAbilityAvailable(p,'A1O8', b)
	call SetPlayerAbilityAvailable(p,'A1O7', b)
	call SetPlayerAbilityAvailable(p,'A1O6', b)
	call SetPlayerAbilityAvailable(p,'A1O3', b)
	call SetPlayerAbilityAvailable(p,'A1O2', b)
	call SetPlayerAbilityAvailable(p,'A1O1', b)
	call SetPlayerAbilityAvailable(p,'A1O0', b)
	call SetPlayerAbilityAvailable(p,'A1NZ', b)
	call SetPlayerAbilityAvailable(p,'A1NY', b)
	call SetPlayerAbilityAvailable(p,'A1N9', b)
endfunction

#include "Map\\GamePlay\\HeroLifecycle\\HeroSelection.j"



function AddGoldForIntervalActions takes nothing returns boolean
	local integer gold = 1
	if Mode__EasyMode then
		set gold = 2
	endif
	call SetPlayerState(SentinelPlayers[1], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(SentinelPlayers[1], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(SentinelPlayers[2], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(SentinelPlayers[2], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(SentinelPlayers[3], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(SentinelPlayers[3], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(SentinelPlayers[4], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(SentinelPlayers[4], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(SentinelPlayers[5], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(SentinelPlayers[5], PLAYER_STATE_RESOURCE_GOLD) + gold)

	call SetPlayerState(ScourgePlayers[1], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(ScourgePlayers[1], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(ScourgePlayers[2], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(ScourgePlayers[2], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(ScourgePlayers[3], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(ScourgePlayers[3], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(ScourgePlayers[4], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(ScourgePlayers[4], PLAYER_STATE_RESOURCE_GOLD) + gold)
	call SetPlayerState(ScourgePlayers[5], PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(ScourgePlayers[5], PLAYER_STATE_RESOURCE_GOLD) + gold)
	return false
endfunction
function SEX takes nothing returns nothing
	local integer IMX = R2I(GetGameTime()-PickModeElapsed)
	local integer minute = IMX / 60 -1 / 2
	local integer second = ModuloInteger(IMX, 60)
	if B3 then
		call SetResourceBarTime(minute, second, false)
	elseif A3 == false then
		set IMX = R2I(16 -GetGameTime())
		set minute = IMX / 60 -1 / 2
		set second = ModuloInteger(IMX, 60)
		call SetResourceBarTime(minute, second, true)
	endif
	set QS = minute
	set TS = second
endfunction

function SOX takes nothing returns nothing
	local integer i = 0
	loop
	exitwhen(i > 13)
		set PlayerUltimateAbility1Timer[i] = CreateTimer()
		set PlayerUltimateAbility2Timer[i] = CreateTimer()
		set E[i] = CreateUnit(Player(i),'e00E', 0, 0, 0)
		set i = i + 1
	endloop
endfunction
function SRX takes nothing returns boolean
	local player p
	local integer i
	local integer id
	local integer g
	set i = 1
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		set id = GetPlayerId(p)
		set g = GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)
		if g < PlayersReliableGold[id] then
			set PlayersReliableGold[id] = g
		endif
		set p = ScourgePlayers[i]
		set id = GetPlayerId(p)
		set g = GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)
		if g < PlayersReliableGold[id] then
			set PlayersReliableGold[id] = g
		endif
		set i = i + 1
	endloop
	return false
endfunction
function IsSoldierTypeId takes integer id returns boolean
	return id =='ugho' or id =='unec' or id =='esen' or id =='edry' or id =='u001' or id =='u002' or id =='e00V' or id =='e00W' or id =='ebal' or id =='e026' or id =='umtw' or id =='u00R'
endfunction
function SUX takes unit u, integer pid returns nothing
	local texttag t = CreateTextTag()
	call SetTextTagText(t, "!", .03)
	call SetTextTagPosUnit(t, u, 0)
	call SetTextTagColorBJ(t, VQV[pid], VSV[pid], VTV[pid], 15)
	call SetTextTagVelocity(t, 0, .035)
	call SetTextTagFadepoint(t, 3)
	call SetTextTagLifespan(t, 1.5)
	call SetTextTagPermanent(t, false)
	call SetTextTagVisibility(t, F6V[LocalPlayerId]or(GameHasObservers and(LocalPlayer== ObserverPlayer1 or LocalPlayer== ObserverPlayer2)))
	set t = null
endfunction
function SWX takes unit killingUnit, unit triggerUnit returns nothing
	local integer id = GetUnitTypeId(triggerUnit)
	local integer pid = GetPlayerId(GetOwningPlayer(killingUnit))
	if GetOwningPlayer(triggerUnit) == NeutralCreepPlayer then
		set PlayerNeutralCreepDenyCount[pid] = PlayerNeutralCreepDenyCount[pid] + 1
		//set PlayerCreepLastHitCount[pid] = PlayerCreepLastHitCount[pid] + 1
		call SaveInteger(HY, 400 + pid, 79, LoadInteger(HY, 400 + pid, 79) + 1)
	else
		if IsSoldierTypeId(id) and(GetOwningPlayer(triggerUnit) == SentinelPlayers[0]or GetOwningPlayer(triggerUnit) == ScourgePlayers[0]) then
			if IsUnitAlly(triggerUnit, GetOwningPlayer(killingUnit)) then
				set PlayerCreepDenyCount[pid] = PlayerCreepDenyCount[pid] + 1
				call SUX(triggerUnit, pid)
			else
				set PlayerCreepLastHitCount[pid] = PlayerCreepLastHitCount[pid] + 1
			endif
		endif
	endif
endfunction
function S9X takes nothing returns boolean
	if GetItemPlayer(GetFilterItem()) == Player(15) then
		call RemoveItem(GetFilterItem())
	endif
	return false
endfunction
function TVX takes nothing returns nothing
	call EnumItemsInRect(NI, Filter(function S9X), null)
endfunction

function TCX takes nothing returns nothing
	// 意义不明的羊
	set NI = Rect(6592,-7872, 7392,-7264)
	set BI = CreateUnit(Player(15),'nshe', GetRectCenterX(NI), GetRectCenterY(NI), 0)
	call UnitAddAbility(BI,'Asid')
	call UnitRemoveAbility(BI,'Amov')
	call UnitAddAbility(BI,'Aloc')
	call SetUnitX(BI, GetRectCenterX(NI))
	call SetUnitY(BI, GetRectCenterY(NI))
	call ShowUnit(BI, false)
endfunction

#include "Map\\GamePlay\\HeroLifecycle\\Death\\_include"

function THX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit TJX =(LoadUnitHandle(HY, h, 335))
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local real x
	local real y
	local real a
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		if GetTriggerUnit() != TJX then
			call KillUnit(TJX)
		endif
	else
		set a = GetUnitFacing(targetUnit)* bj_RADTODEG
		set x = GetUnitX(targetUnit) + 75
		set y = GetUnitY(targetUnit) + 75
		call SetUnitX(TJX, x)
		call SetUnitY(TJX, y)
		call IssueTargetOrderById(TJX, 851983, targetUnit)
	endif
	set t = null
	set TJX = null
	set targetUnit = null
	return false
endfunction
function TKX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local unit dummyCaster =(LoadUnitHandle(HY, h, 19))
	local unit TJX
	if GetSummoningUnit() == dummyCaster then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		set TJX = GetSummonedUnit()
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterDeathEvent(t, TJX)
		call TriggerRegisterDeathEvent(t, targetUnit)
		call TriggerRegisterTimerEvent(t, .05, true)
		call TriggerAddCondition(t, Condition(function THX))
		call SaveUnitHandle(HY, h, 335,(TJX))
		call SaveUnitHandle(HY, h, 17,(targetUnit))
		call UnitAddAbility(TJX,'Aloc')
		call SetUnitPosition(TJX, GetUnitX(targetUnit) + 100 , GetUnitY(targetUnit) + 100 )
		call IssueTargetOrderById(TJX, 851983, targetUnit)
		call SetUnitMoveSpeed(TJX, 522)
	endif
	set t = null
	set targetUnit = null
	set whichUnit = null
	set dummyCaster = null
	set TJX = null
	return false
endfunction
function TLX takes unit whichUnit, unit TMX returns nothing
	local unit targetUnit = TMX
	local unit dummyCaster
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	if OZX(targetUnit) then
		set targetUnit =(PlayerHeroes[GetPlayerId(GetOwningPlayer((targetUnit)))])
	endif
	set dummyCaster = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SUMMON)
	call TriggerAddCondition(t, Condition(function TKX))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveUnitHandle(HY, h, 17,(targetUnit))
	call SaveUnitHandle(HY, h, 19,(dummyCaster))
	call UnitAddPermanentAbility(dummyCaster,'A2E7')
	call IssueTargetOrderById(dummyCaster, 852274, targetUnit)
	set t = null
	set targetUnit = null
	set dummyCaster = null
endfunction
function W9X takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local player p
	local real YVX
	local unit u =(LoadUnitHandle(HY, h, 0))
	local integer c =(LoadInteger(HY, h, 34))
	if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
		set c = c + 1
		call SaveInteger(HY, h, 34,(c))
	endif
	if c > 5 / .05 or(GetTriggerEventId() == EVENT_UNIT_DAMAGED and GetEventDamage()> 20) or GetUnitAbilityLevel(u,'A3KL') == 0 then
		call FlushChildHashtable(HY,(h))
		call DestroyTrigger(t)
	else
		call SetUnitState(u, UNIT_STATE_LIFE, GetUnitState(u, UNIT_STATE_LIFE) + .2 * GetUnitState(u, UNIT_STATE_MAX_LIFE)* .05)
		call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MANA) + .2 * GetUnitState(u, UNIT_STATE_MAX_MANA)* .05)
	endif
	set t = null
	set u = null
endfunction
function YEX takes unit u returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .05, true)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DAMAGED)
	call TriggerAddCondition(t, Condition(function W9X))
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	call UnitAddAbilityToTimed(u,'A3KL', 1, 5,'B3KL')
	call SaveReal(HY, GetHandleId(t), 0, GetGameTime() + 5)
	set t = null
endfunction
function YXX takes nothing returns nothing
	local integer i = 1
	local unit u
	set E7V = null
	loop
	exitwhen i > 5
		set u = PlayerHeroes[GetPlayerId(SentinelPlayers[i])]
		if u != null and GetItemOfTypeFromUnit(u, ItemRealId[Item_AegisOfTheImmortal]) != null then
			call DisableTrigger(UnitManipulatItemTrig)
			call StoreDrCacheData("AegisOff", GetPlayerId(GetOwningPlayer(u)))
			call RemoveItem(GetItemOfTypeFromUnit(u, ItemRealId[Item_AegisOfTheImmortal]))
			call EnableTrigger(UnitManipulatItemTrig)
			call YEX(u)
		endif
		set u = PlayerHeroes[GetPlayerId(ScourgePlayers[i])]
		if u != null and GetItemOfTypeFromUnit(u, ItemRealId[Item_AegisOfTheImmortal]) != null then
			call DisableTrigger(UnitManipulatItemTrig)
			call StoreDrCacheData("AegisOff", GetPlayerId(GetOwningPlayer(u)))
			call RemoveItem(GetItemOfTypeFromUnit(u, ItemRealId[Item_AegisOfTheImmortal]))
			call EnableTrigger(UnitManipulatItemTrig)
			call YEX(u)
		endif
		set i = i + 1
	endloop
	set u = null
endfunction
function YOX takes string YRX, string YIX returns string
	local string s = GetObjectName('n0CA')
	set s = StringReplace(s, "$team", YRX)
	set s = StringReplace(s, "$team", YIX)
	return s
endfunction

function YBX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local group g = AllocationGroup(17)
	local real rDamage = 70 + R2I(GetGameTime()/240)* 20
	local unit firstUnit = null
	call GroupEnumUnitsInRange(g, GetUnitX(Roshan), GetUnitY(Roshan), 375, null)
	call GroupRemoveUnit( g, Roshan )
	loop
		set firstUnit = FirstOfGroup( g )
		exitwhen firstUnit == null
		call GroupRemoveUnit( g, firstUnit )
		if UnitAlive(firstUnit) and GetUnitAbilityLevel(firstUnit,'BCtc')> 0 then
			call UnitDamageTargetEx(Roshan, firstUnit, 1, rDamage)
		endif
	endloop
	call DeallocateGroup(g)
	call DestroyTimer(t)
	set g = null
	set t = null
endfunction
function YCX takes nothing returns nothing
	call TimerStart(CreateTimer(), 0, false, function YBX)
endfunction

function IsHero takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO)))
endfunction

function YGX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local real time = GetGameTime()-PickModeElapsed
	local integer abilLevel = R2I(time / 600)
	if abilLevel > 4 then
		set abilLevel = 4
	endif
	if IsUnitDeath(Roshan) == false and abilLevel > 0 and PickModeElapsed > 0 then
		call UnitAddPermanentAbility(Roshan,'A43T')
		call UnitAddPermanentAbility(Roshan,'A43U')
		call SetUnitAbilityLevel(Roshan,'A43T', abilLevel)
		call SetUnitAbilityLevel(Roshan,'A43U', abilLevel)
	endif
	set t = null
endfunction
function YHX takes nothing returns nothing
	local integer hp = E9V * 500
	local integer YJX = LoadInteger(HY, GetHandleId(Roshan),'MXHP')
	if hp != YJX then
		call UnitAddMaxLife(Roshan, IMaxBJ(hp -YJX, 0))
		call SaveInteger(HY, GetHandleId(Roshan),'MXHP', hp)
	endif
endfunction
function YKX takes nothing returns nothing
	local integer YLX ='A3BA'
	local integer level = 0
	local integer IMX = 0
	local integer YMX = IMinBJ(E9V, 20)
	if E9V == 0 then
		return
	endif
	set IMX = R2I((YMX -1)/ 4)
	set level = YMX -IMX * 4
	call UnitAddPermanentAbilitySetLevel(Roshan, YLX + IMX, level)
endfunction
function YPX takes nothing returns boolean
	set E9V = GetTriggerEvalCount(GetTriggeringTrigger())
	if Roshan != null and GetUnitState(Roshan, UNIT_STATE_LIFE)> 1 then
		call YHX()
		call SetPlayerTechResearched(GetOwningPlayer(Roshan),'R00F', E9V)
		call YKX()
	endif
	return false
endfunction
function YQX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = null
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call ExecuteFunc("YSX")
		call FlushChildHashtable(HY,(h))
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
		call YCX()
	else
		if GetUnitAbilityLevel(Roshan,'B0BI') == 0 then
			call SaveInteger(HY, h, 0, LoadInteger(HY, h, 0) + 1)
		endif
		if LoadInteger(HY, h, 0) == 15 or GetTriggerEvalCount(t) == 1 then
			call SaveInteger(HY, h, 0, 0)
			set u = CreateUnit(NeutralCreepPlayer,'e00E', GetUnitX(Roshan), GetUnitY(Roshan), 0)
			call UnitAddAbility(u,'A3KM')
			call IssueTargetOrderById(u, 852572, Roshan)
			set u = null
		endif
		if GetOwningPlayer(Roshan) == NeutralCreepPlayer and ModuloInteger(GetTriggerEvalCount(t), 10) == 0 then
			if not RectContainsUnit(FI, Roshan) then
				if (LoadBoolean(HY,(h), 91)) then
					call SaveBoolean(HY,(h), 91,(false))
				else
					call SetUnitPosition(Roshan, GetRectCenterX(gg_rct_RoshanSpawn), GetRectCenterY(gg_rct_RoshanSpawn))
					call SaveBoolean(HY,(h), 91,(true))
				endif
			endif
		endif
	endif
	set t = null
	return false
endfunction
function YTX takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterUnitEvent(t, Roshan, EVENT_UNIT_DEATH)
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerAddCondition(t, Condition(function YQX))
	call SaveBoolean(HY,(h), 91,(true))
	
	call TriggerRegisterUnitEvent(t, Roshan, EVENT_UNIT_SPELL_EFFECT)
	call TriggerRegisterUnitEvent(t, Roshan, EVENT_UNIT_SPELL_CAST)

	set t = null
endfunction
function YUX takes nothing returns nothing
	set Roshan = CreateUnit(Player(12),'n00L', GetRectCenterX(gg_rct_RoshanSpawn), GetRectCenterY(gg_rct_RoshanSpawn), 180.)
	call SetUnitAcquireRange(Roshan, 150)
	call YTX()
	if XEV > 1 then
		call UnitRemoveAbility(Roshan,'A0K2')
		call UnitAddAbility(Roshan,'A0Q6')
		call UnitAddItem(Roshan, CreateItem(ItemRealId[Item_Cheese_Roshan], 0, 0))
	endif
	call UnitAddItem(Roshan, CreateItem(ItemRealId[Item_AegisOfTheImmortal_Roshan], 0, 0))
	call YKX()
endfunction
function YWX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local real XEX
	local integer WTX = LoadInteger(HY, GetHandleId(t), 0)
	if GetTriggerEvalCount(t) == WTX or FPV then
		set FPV = false
		call YXX()
		set XEV = XEV + 1
		call YUX()
		call YHX()
		call SetPlayerTechResearched(GetOwningPlayer(Roshan),'R00F', E9V)
		call DestroyTrigger(t)
	elseif GetTriggerEvalCount(t) == 300 then
		call YXX()
	endif
	set t = null
	return false
endfunction
function YSX takes nothing returns nothing
	local trigger t = CreateTrigger()
	local item it
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerAddCondition(t, Condition(function YWX))
	if TEST_MODE then
		call SaveInteger(HY, GetHandleId(t), 0, GetRandomInt(4, 6))
	else
		call SaveInteger(HY, GetHandleId(t), 0, GetRandomInt(480, 660))
	endif
	set FPV = false
	set E8V = false
	set it = CreateItem(ItemPowerUpId[Item_AegisOfTheImmortal], GetUnitX(Roshan), GetUnitY(Roshan))
	call SetItemCharges(it, 1)
	if GetUnitAbilityLevel(Roshan,'A0Q6') == 1 then
		set it = CreateItem(ItemPowerUpId[Item_Cheese], GetUnitX(Roshan), GetUnitY(Roshan))
		call SetItemCharges(it, 1)
	endif
	call RemoveItem(UnitRemoveItemFromSlot(Roshan, 0))
	call RemoveItem(UnitRemoveItemFromSlot(Roshan, 1))
	call CreateUnitAtLoc(Player(12),'e01V', GetRectCenter(gg_rct_RoshanSpawn), 0)
	if (IsPlayerSentinel(GetOwningPlayer(GetKillingUnit()))) then
		call StoreDrCacheData("Roshan", 0)
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId], YOX("|c00ff0000" + GetObjectName('n065') + "|r", GetObjectName('n065')))
		set GN = 0
		call AddPlayerResourceGold(SentinelPlayers[1], 200)
		call AddPlayerResourceGold(SentinelPlayers[2], 200)
		call AddPlayerResourceGold(SentinelPlayers[3], 200)
		call AddPlayerResourceGold(SentinelPlayers[4], 200)
		call AddPlayerResourceGold(SentinelPlayers[5], 200)
	endif
	if (IsPlayerScourge(GetOwningPlayer(GetKillingUnit()))) then
		call StoreDrCacheData("Roshan", 1)
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId], YOX("|c00004000" + GetObjectName('n06C') + "|r", GetObjectName('n06C')))
		set GN = 1
		call AddPlayerResourceGold(ScourgePlayers[1], 200)
		call AddPlayerResourceGold(ScourgePlayers[2], 200)
		call AddPlayerResourceGold(ScourgePlayers[3], 200)
		call AddPlayerResourceGold(ScourgePlayers[4], 200)
		call AddPlayerResourceGold(ScourgePlayers[5], 200)
	endif
	set it = null
	set t = null
endfunction
function YYX takes integer id, player triggerUnit, player killingUnit returns string
	local string s
	if id == 'np00' then
		set s = GetObjectName('n0ZJ')
	elseif id == 'n00I' then
		set s = GetObjectName('n0ZC')
	else
		set s = GetObjectName('n0AP')
	endif
	set s = StringReplace(s, "$dead", PlayersName[GetPlayerId(triggerUnit)])
	return s
endfunction
function YZX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local real x =(LoadReal(HY, h, 6))
	local real y =(LoadReal(HY, h, 7))
	call SetTerrainPathable(x, y, PATHING_TYPE_WALKABILITY, false)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function Y_X takes unit whichUnit returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real x = GetUnitX(whichUnit)
	local real y = GetUnitY(whichUnit)
	call SetTerrainPathable(x, y, PATHING_TYPE_WALKABILITY, true)
	call TriggerRegisterTimerEvent(t, 0, false)
	call TriggerAddCondition(t, Condition(function YZX))
	call SaveReal(HY, h, 6,((x)* 1.))
	call SaveReal(HY, h, 7,((y)* 1.))
	set whichUnit = null
	set t = null
endfunction
function Y0X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit Y1X =(LoadUnitHandle(HY, h, 2))
	local integer count = GetTriggerEvalCount(t)
	local integer Y2X = LoadInteger(HY, h, 0)-count
	local integer i = 1
	local integer id
	local real x =(LoadReal(HY, h, 6))
	local real y =(LoadReal(HY, h, 7))
	loop
	exitwhen i > 5
		if IsPlayerAlly(GetOwningPlayer(Y1X), SentinelPlayers[0]) then
			set id = GetPlayerId(SentinelPlayers[i])
		else
			set id = GetPlayerId(ScourgePlayers[i])
		endif
		set i = i + 1
		if Y2X == 0 then
			if IsPlayerAlly(SentinelPlayers[0], Player(id)) then
				set RL[GetPlayerId(SentinelPlayers[0])] = false
			endif
			if IsPlayerAlly(ScourgePlayers[0], Player(id)) then
				set RL[GetPlayerId(ScourgePlayers[0])] = false
			endif
		endif
	endloop
	if Y2X == 2 then
		call SetUnitPosition(Y1X, x, y)
	endif
	if Y2X == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set Y1X = null
	return false
endfunction
function Y3X takes nothing returns nothing
	if ((GetUnitLevel(GetEnumUnit())< 25 or Mode__UnlimitedLevel) and not IsUnitDummy(GetEnumUnit())) then
		call AddHeroXPSimple(GetEnumUnit(), WB, true)
	endif
endfunction
function Y4X takes integer xp, player p, unit killingUnit returns nothing
	if (xp > 0 and p != NeutralCreepPlayer and p != null) then
		if IsUnitType(GetTriggerUnit(), UNIT_TYPE_SUMMONED) then
			set xp = R2I(xp * .5)
		endif
		set SB = killingUnit
		call UDX()
		if (FirstOfGroup(IV) != null) then
			set WB = R2I(xp / CountUnitsInGroup(IV))
			call ForGroup(IV, function Y3X)
		endif
		set SB = null
	endif
endfunction
function Y5X takes nothing returns boolean
	local real x
	local real y
	local unit Y1X = GetTriggerUnit()
	local integer i = 1
	local integer Y6X = 175
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	if IsUnitGroundCourier(Y1X) then
		set Y6X = 150
		call SaveInteger(HY, h, 0, 140)
		call SaveReal(HY, GetHandleId(Y1X),'DEAD', GetGameTime() + 140)
	else
		call SaveInteger(HY, h, 0, 180)
		call SaveReal(HY, GetHandleId(Y1X),'DEAD', GetGameTime() + 180)
	endif
	call StoreDrCacheData("Courier" + I2S(GetPlayerId(GetOwningPlayer(Y1X))), GetPlayerId(GetOwningPlayer(GetKillingUnit())))
	
	call DisplayTimedTextToAllPlayer(AllPlayerForce, 10., YYX(GetUnitTypeId(Y1X), GetOwningPlayer(Y1X), GetOwningPlayer(GetKillingUnit())))
	if IsUnitEnemy(LoadUnitHandle(HY, GetHandleId(Y1X),'lstd'), GetOwningPlayer(Y1X)) then
		call Y4X(349, GetOwningPlayer(LoadUnitHandle(HY, GetHandleId(Y1X),'lstd')), LoadUnitHandle(HY, GetHandleId(Y1X),'lstd'))
	endif
	call PingMinimapEx(GetUnitX(Y1X), GetUnitY(Y1X), 6, 255, 0, 0, false)
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerAddCondition(t, Condition(function Y0X))
	call SaveUnitHandle(HY, h, 2,(Y1X))
	if IsPlayerAlly(GetOwningPlayer(Y1X), SentinelPlayers[0]) and RL[GetPlayerId(SentinelPlayers[0])]== false then
		set RL[GetPlayerId(SentinelPlayers[0])] = true
		loop
		exitwhen i > 5
			call GivePlayerGoldBonus(ScourgePlayers[i], Y6X)
			set i = i + 1
		endloop
	endif
	set i = 1
	if IsPlayerAlly(GetOwningPlayer(Y1X), ScourgePlayers[0]) and RL[GetPlayerId(ScourgePlayers[0])]== false then
		set RL[GetPlayerId(ScourgePlayers[0])] = true
		loop
		exitwhen i > 5
			call GivePlayerGoldBonus(SentinelPlayers[i], Y6X)
			set i = i + 1
		endloop
	endif
	if GetPlayerTeam(GetOwningPlayer(Y1X)) == 0 then
		set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	call SaveReal(HY, h, 6,((x)* 1.))
	call SaveReal(HY, h, 7,((y)* 1.))
	if IsTerrainPathable(GetUnitX(Y1X), GetUnitY(Y1X), PATHING_TYPE_WALKABILITY) then
		call Y_X(Y1X)
	endif
	set t = null
	set Y1X = null
	return false
endfunction
function Y7X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 2)
	local real x = SENTINEL_FOUNTAIN_X
	local real y = SENTINEL_FOUNTAIN_Y
	if IsPlayerScourge(GetOwningPlayer(whichUnit)) then
		set x = SCOURGE_FOUNTAIN_X
		set y = SCOURGE_FOUNTAIN_Y
	endif
	if MessengerIsDead(whichUnit) == false then
		if GetDistanceBetween(GetUnitX(whichUnit), GetUnitY(whichUnit), x, y)< 800 then
			call UPV(whichUnit, "在家")
			//	call UnitAddPermanentAbility(whichUnit,'Avul')
			//	else
			//	call UnitRemoveAbility(whichUnit,'Avul')
		endif
	endif
	set t = null
	set whichUnit = null
	return false
endfunction
function Y8X takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	if HaveSavedHandle(OtherHashTable, GetHandleId(p),'COUR') == false then
		call SaveUnitHandle(OtherHashTable, GetHandleId(p),'COUR', u)
	endif
endfunction
function Y9X takes player p returns nothing
	if HaveSavedHandle(OtherHashTable, GetHandleId(p),'COUR') then
		if GetPlayerAlliance(GetOwningPlayer(LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR')), p, ALLIANCE_SHARED_CONTROL) then
			return
		endif
	endif
	call SaveUnitHandle(OtherHashTable, GetHandleId(p),'COUR', HJX(p))
endfunction
function ZVX takes unit c returns nothing
	if UnitAlive(c) == false then
		call UnitRemoveAbility(c,'A00D')
		call UnitRemoveAbility(c,'A2HR')
		call UnitRemoveAbility(c,'A1VR')
		call UnitRemoveAbility(c,'A38Z')
		call UnitRemoveAbility(c,'A12V')
		call UnitRemoveAbility(c,'A05U')
		call UnitRemoveAbility(c,'AIms')
		call UnitRemoveAbility(c,'A2I9')
		call UnitRemoveAbility(c,'EUL1')
		call UnitRemoveAbility(c,'EUL2')
		call SetUnitState(c, UNIT_STATE_MANA, 0)
		call UnitRemoveAbility(c,'AImb')
	endif
endfunction
function ZEX takes nothing returns nothing
	local integer id
	local unit u
	local integer h = GetHandleId(GetTriggeringTrigger())
	local integer c
	local real x
	local real y
	if GetTriggerEventId() != EVENT_GAME_TIMER_EXPIRED then
		set id = GetIssuedOrderId()
		if id >=852008 and id <= 852013 then
			set id = GetItemIndexEx(UnitItemInSlot(GetTriggerUnit(), id -852008))
			// and not( id == Item_BlackKingBar10 or id == Item_BlackKingBar9 or id == Item_BlackKingBar8 or id == Item_BlackKingBar7 or id == Item_BlackKingBar6 or id == Item_BlackKingBar5 ) 让信使能用BKB
			if id != Item_HealingSalve and id != Item_ClarityPotion and id != Item_EnchantedMango and id != Item_SmokeOfDeceit then
				call EXStopUnit(GetTriggerUnit())
			endif
		elseif id !='h085' and id != 852663 and id != 851973 and id !='h0DE' and id !='h0BV' and id != 852252 and id != 852247 and id != 852246 and id != 852100 and(GetIssuedOrderId()< 852002 or GetIssuedOrderId()>852013) then
			if UQV(GetTriggerUnit()) == false then
				call UPV(GetTriggerUnit(), "控制中")
			endif
		endif
	else
		set u = LoadUnitHandle(HY, h, 0)
		if MessengerIsDead(u) then
			set u = null
			return
		endif
		set id = GetUnitCurrentOrder(u)
		set x = SENTINEL_FOUNTAIN_X
		set y = SENTINEL_FOUNTAIN_Y
		//	if IsPlayerScourge(GetOwningPlayer(u)) then//测试
		if GetPlayerTeam(GetOwningPlayer(u)) == 0 then
			set x = SCOURGE_FOUNTAIN_X
			set y = SCOURGE_FOUNTAIN_Y
		endif
		if GetDistanceBetween(GetUnitX(u), GetUnitY(u), x, y)< 800 then
			call UPV(GetTriggerUnit(), "在家")
		elseif id == 852001 then
			call UPV(GetTriggerUnit(), "控制中")
		elseif LoadReal(HY, h, 0) == GetUnitX(u) and LoadReal(HY, h, 1) == GetUnitY(u) then
			call SaveInteger(HY, h, 0, LoadInteger(HY, h, 0) + 1)
			if LoadInteger(HY, h, 0)>= 5 then
				call UPV(u, "待命")
			endif
		else
			if LoadInteger(HY, h, 0)> 0 then
				call SaveInteger(HY, h, 0, 0)
				call UPV(u, "移动中")
			endif
			call SaveReal(HY, h, 0, GetUnitX(u))
			call SaveReal(HY, h, 1, GetUnitY(u))
		endif
		if ModuloInteger(GetTriggerEvalCount(GetTriggeringTrigger()), 10) == 1 then
			call ZVX(u)
		endif
	endif
	set u = null
endfunction
function ZXX takes nothing returns nothing
	local unit targetUnit = GetTriggerUnit()
	local unit sourceUnit = GetEventDamageSource()
	if GetEventDamage()> 0 then
		call SaveUnitHandle(HY, GetHandleId(targetUnit),'lstd', sourceUnit)
		if SpellDamageCount < 1 and IsUnitType(sourceUnit, UNIT_TYPE_MELEE_ATTACKER) and IsUnitIdType(GetUnitTypeId(sourceUnit), UNIT_TYPE_HERO) then
			call IOX(sourceUnit, targetUnit, 10, GetEventDamage()* .5, .0)
		endif
	endif
	set targetUnit = null
	set sourceUnit = null
endfunction
function ZOX takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterDeathEvent(t, u)
	call TriggerAddCondition(t, Condition(function Y5X))
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddCondition(t, Condition(function Y7X))
	call SaveUnitHandle(HY, h, 2,(u))
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ISSUED_ORDER)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ISSUED_POINT_ORDER)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ISSUED_TARGET_ORDER)
	call TriggerRegisterTimerEvent(t, .1, true)
	call TriggerAddCondition(t, Condition(function ZEX))
	call SaveUnitHandle(HY, h, 0, u)
	call Y8X(u)
	set t = null
	if MV == null then
		set MV = CreateTrigger()
		call TriggerAddCondition(MV, Condition(function ZXX))
	endif
	call TriggerRegisterUnitEvent(MV, u, EVENT_UNIT_DAMAGED)
endfunction
function ZRX takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	local integer pid = GetPlayerId(p)
	if IsUnitCourier(u) and IsUnitIllusion(u) == false then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 10., PlayerColorHex[pid] + PlayersName[pid] + "|r的信使被 |c00ff0000永久地|r 杀死了.它不会再复活.")
		call PingMinimapEx(GetUnitX(u), GetUnitY(u), 6, 255, 0, 0, false)
	endif
endfunction

#include "Map\\GamePlay\\Runes\\_include"


#include "Map\\GamePlay\\ItemTransactions\\_include"





function ObsWardAttacked takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer c = LoadInteger(HY, h, 0)
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
		if GetUnitTypeId(GetTriggerUnit())=='oeye' or GetUnitTypeId(GetTriggerUnit())=='o004' then
			call UnitAddPermanentAbility(GetAttacker(),'A3AW')
			call UnitMakeAbilityPermanent(GetAttacker(), true,'A3AV')
		elseif GetUnitAbilityLevel(GetAttacker(),'A3AV')> 0 then
			call UnitRemoveAbility(GetAttacker(),'A3AW')
		endif
	else
		call SaveInteger(HY, h, 0, IMaxBJ(c -1, 0))
		if LoadInteger(HY, h, 0)< 1 then
			call DisableTrigger(t)
		endif
	endif
	set t = null
	return false
endfunction
function R2O takes unit R3O, unit R4O returns nothing
	local string s = ""
	local string s2 = "items\\wards\\"
	local string s3 = "war3mapImported\\"
	if GetUnitTypeId(R3O)=='oeye'then
		set s2 = s2 + "SentryWard.mdx"
		set s3 = s3 + "EnemySentryWardMark.mdx"
	else
		set s2 = s2 + "ObserverWard.mdx"
		set s3 = s3 + "EnemyObserverWardMark.mdx"
	endif
	if IsPlayerEnemy(LocalPlayer, GetOwningPlayer(R4O)) and IsPlayerObserverEx(LocalPlayer) == false then
		set s = s3
		set s2 = ""
	endif
	call AddSpecialEffectTarget(s, R3O, "origin")
	call AddSpecialEffectTarget(s2, R3O, "origin")
endfunction
function R5O takes nothing returns nothing
	local unit u = GetSummonedUnit()
	local unit whichUnit = GetSummoningUnit()
	local integer unitTypeId = GetUnitTypeId(u)
	local integer i
	if unitTypeId =='osp4' or unitTypeId =='o008' or unitTypeId =='o009' or unitTypeId =='o01C' or unitTypeId =='o01D' or unitTypeId =='o01E' then
		call W1E(u)
	elseif unitTypeId =='o000' or unitTypeId =='o001' or unitTypeId =='o00A' or unitTypeId =='o00X' then
		call W1E(u)
	endif
	set u = null
	set whichUnit = null
endfunction

#include "Map\\GamePlay\\Courier\\_forms"

#include "Map\\GamePlay\\Courier\\_include"



function NQO takes nothing returns boolean
	local unit trigUnit = GetTriggerUnit()
	local item whichItem = GetManipulatedItem()
	local integer id = GetItemTypeId(whichItem)
	local integer i
	// tp最后的xy，用于检测双击对自己施法
	if (id == ItemRealId[Item_TownPortalScroll]or id == ItemRealId[Item_BootsOfTravel]or id == ItemRealId[Item_BootsOfTravelUpgraded]) and IsUnitType(trigUnit, UNIT_TYPE_HERO) then
		set C9V[GetPlayerId(GetOwningPlayer(trigUnit))] = GetItemX(whichItem)
		set DVV[GetPlayerId(GetOwningPlayer(trigUnit))] = GetItemY(whichItem)
	endif
	// 使用一些物品例如魔瓶神符
	call RCO(trigUnit, whichItem)
	if (GetItemTypeId(whichItem) == ItemRealId[Item_ArmletOfMordiggianActivated]or GetItemTypeId(whichItem) == ItemRealId[Item_ArmletOfMordiggianDeactivated]) and IsUnitCourier(trigUnit) then
		call UnitRemoveItem(trigUnit, whichItem)
	elseif (GetItemTypeId(whichItem)) == ItemRealId[Item_MagicWand]and IsUnitType(trigUnit, UNIT_TYPE_HERO) then
		// 如果拿了魔杖 还是英雄 设置
		set i = LoadInteger(HY, GetHandleId(trigUnit), 750)
		if i > 0 then
			if (LoadBoolean(HY, GetHandleId(trigUnit), 751)) == false then
				call SaveBoolean(HY, GetHandleId(trigUnit), 751, true)
				call SetItemCharges(whichItem, i)
			endif
		endif
	elseif GetItemTypeId(whichItem) == ItemRealId[Item_AegisOfTheImmortal]and GetUnitTypeId(trigUnit)!='n00L' and E8V == false then
		set E7V = trigUnit
		set E8V = true
		call StoreDrCacheData("AegisOn", GetPlayerId(GetOwningPlayer(trigUnit)))
		if (IsPlayerSentinel(GetOwningPlayer(trigUnit)) and GN == 0) or(IsPlayerScourge(GetOwningPlayer(trigUnit)) and GN == 1) then
			call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId], PlayerColorHex[GetPlayerId(GetOwningPlayer(trigUnit))] + GetUnitName(trigUnit) + "|r " + GetObjectName('n0EQ'))
		else
			call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId], PlayerColorHex[GetPlayerId(GetOwningPlayer(trigUnit))] + GetUnitName(trigUnit) + "|r " + "获得了不朽的守护!")
		endif
	elseif GetItemTypeId(whichItem) == ItemRealId[Recipe_FlyingCourier]and IsUnitGroundCourier(trigUnit) then
		call NPO(trigUnit, false)
	endif
	set trigUnit = null
	set whichItem = null
	return false
endfunction

#include "Map\\_CoreSystems\\AbilitySystem\\Break.j"
#include "Map\\_CoreSystems\\AbilitySystem\\DelayedImmunityRemoval.j"
#include "Map\\Behaviors\\Items\\_effects"


#include "Map\\GamePlay\\Structures\\GlyphOfFortification.j"

// 删除一些永久隐身
function L6X takes unit u returns nothing
	if GetUnitAbilityLevel(u,'A40E') == 1 then
		call UnitRemoveAbility(u,'A40E')
	endif
	//if GetUnitAbilityLevel(u,'B09Y') == 1 then
	//	call UnitRemoveAbility(u,'B09Y')
	//endif
	//if GetUnitAbilityLevel(u,'B3JQ') == 1 then
	//	call UnitRemoveAbility(u,'B3JQ')
	//endif
endfunction

function D1O takes nothing returns nothing
	if IsUnitEnemy(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) then
		call UnitDamageTargetEx(GetTriggerUnit(), GetSpellTargetUnit(), 2, 500)
	endif
endfunction
function H9E takes nothing returns nothing
	if (GetUnitTypeId(GetSpellTargetUnit())=='o004' or GetUnitTypeId(GetSpellTargetUnit())=='oeye' or IsUnitGoblinLandMine(GetSpellTargetUnit())) then
		call D1O()
	endif
endfunction


function GFE takes nothing returns nothing
	call EnableAttackEffectByTime(19, 20)
endfunction
function GGE takes nothing returns nothing
	local unit u = GetSpellTargetUnit()
	if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) then
		call UnitAddAbilityToTimed(u,'C033', 1, 3,'D033')
		call UnitAddAbilityToTimed(u,'A3KC', 1, 3, 0)
	else
		call UnitAddAbilityToTimed(u,'C033', 1, 4.5,'D033')
		call UnitAddAbilityToTimed(u,'A3KC', 1, 4.5, 0)
	endif
	set u = null
endfunction

function SpellEffect__Rabid takes nothing returns nothing
	local unit spellUnit = GetSpellAbilityUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local integer level = GetUnitAbilityLevel(spellUnit, GetSpellAbilityId())
	local real dur = 50
	local real scale = 0.2 + 0.1 * level

	call AddUnitModelScalePercentByDuration(targetUnit, dur, scale, 'B016', HTKEY_SCALE_RABID_TRIGGER)
	
	set spellUnit = null
	set targetUnit = null
endfunction

function H4E takes nothing returns nothing
	local integer D7O = 0
	if GetSpellAbilityId()=='A02O' then
		set D7O = 1
	elseif GetSpellAbilityId()=='A08Y' then
		set D7O = 2
	elseif GetSpellAbilityId()=='A08Z' then
		set D7O = 3
	elseif GetSpellAbilityId()=='A090' then
		set D7O = 4
	elseif GetSpellAbilityId()=='A092' then
		set D7O = 5
	endif
	if D7O > 0 then
		if not UnitHasSpellShield(GetSpellTargetUnit()) then
			call UnitDamageTargetEx(GetTriggerUnit(), GetSpellTargetUnit(), 1, 300 + 100 * D7O)
		else
			call UnitRemoveSpellShield(GetSpellTargetUnit())
		endif
	endif
endfunction
function H2E takes nothing returns nothing
	if GetSpellAbilityId()=='A2HQ' then
		call TLX(GetTriggerUnit(), GetSpellTargetUnit())
	endif
endfunction
function FOO takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit dummyCaster = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
	if GetSpellAbilityId()=='AIpl' then
		call UnitAddAbility(dummyCaster,'A1WA')
	elseif GetSpellAbilityId()=='AIpr' then
		call UnitAddAbility(dummyCaster,'AIpr')
	endif
	call IssueTargetOrderById(dummyCaster, 852609, whichUnit)
	set whichUnit = null
	set dummyCaster = null
endfunction
function FRO takes nothing returns nothing
	if GetSpellAbilityId()=='AIpl' or GetSpellAbilityId()=='AIpr' or GetSpellAbilityId()=='A1WA' then
		if GetSpellTargetItem() != null then
			call FOO()
		else
			if (GetUnitAbilityLevel(GetSpellTargetUnit(),'BIrm') == 0 and GetSpellAbilityId()!='AIpr') then
				//call O0O(0, 150, 30,'BIrm', GetSpellTargetUnit())
			elseif (GetUnitAbilityLevel(GetSpellTargetUnit(),'B02Z') == 0 and GetSpellAbilityId()=='AIpr') then
				//call O0O(400, 0, 8,'B02Z', GetSpellTargetUnit())
			endif
		endif
	elseif GetSpellAbilityId()=='A0FO' and GetUnitAbilityLevel(GetTriggerUnit(),'B04A') == 0 then
		//call O0O(110, 70, 3,'B04A', GetTriggerUnit())
	endif
endfunction

function FMO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local unit u = LoadUnitHandle(HY, GetHandleId(t), 0)
	local integer i = GetUnitTypeId(u)
	call FlushChildHashtable(HY, GetHandleId(t))
	call DestroyTimer(t)
	if i !='ncop' then
		call UnitResetCooldownEx(u)
		call SetUnitState(u, UNIT_STATE_MANA, 999999)
	endif
	set u = null
	set t = null
endfunction
function FPO takes nothing returns nothing
	local timer t = CreateTimer()
	call TimerStart(t, 0, false, function FMO)
	call SaveUnitHandle(HY, GetHandleId(t), 0, GetTriggerUnit())
	set t = null
endfunction
function FSO takes nothing returns boolean
	local integer id = GetSpellAbilityId()
	// 如果是变身技能就返回
	if IsSpellingMorph() then
		return false
	endif
	if WTF__Status then
		call FPO()
	endif
	// 使用消耗品
	// call FRO()

	// 12 = OnSpellEffect
	if HaveSavedString(ObjectHashTable, id, 12) then
		call ExecuteFunc(LoadStr(ObjectHashTable, id, 12))
	endif

	if GetUnitTypeId(GetTriggerUnit())=='e00E' then
		return false
	endif
	// 魔棒
	call CPO()

	return false
endfunction

#include "Map\\GamePlay\\ItemTransactions\\ItemUse.j"


#include "Map\\GamePlay\\Structures\\BarracksAnimation.j"
#include "Map\\GamePlay\\MatchStats\\Progress.j"
#include "Map\\GamePlay\\Creeps\\_include"



#include "Map\\UI\\GameplayUI\\Multiboard\\_include"

function SaveFogClicksData takes string p, real time, string targetUnit returns nothing
	local integer i = LoadInteger(AbilityDataHashTable,-1, 0)
	local integer LPO = R2I(time / 60 -1 / 2)
	local integer LQO = R2I(time -LPO * 60)
	call SaveStr(AbilityDataHashTable,-1, i, p + " selected " + targetUnit + " at " + I2S(LPO) + ":" + I2S(LQO))
	call SaveInteger(AbilityDataHashTable,-1, 0, i + 1)
endfunction
function CheckFogClicks takes unit u returns nothing
	if GetUnitTypeId(u)!='hfoo' and IsUnitVisibleToPlayer(u, GetTriggerPlayer()) == false then
		call SaveFogClicksData(PlayersName[GetPlayerId(GetTriggerPlayer())], GetGameTime(), GetUnitName(u))
	endif
endfunction

function LWO takes unit u returns boolean
	return(GetOwningPlayer(u) == SentinelPlayers[0]or GetOwningPlayer(u) == ScourgePlayers[0]) and GetUnitTypeId(u)!='hFFD'
endfunction

function L5O takes nothing returns nothing
	if HaveSavedReal(OtherHashTable, GetHandleId(LocalPlayer),'CAMD') and GetCameraField(CAMERA_FIELD_TARGET_DISTANCE) != LoadReal(OtherHashTable, GetHandleId(LocalPlayer),'CAMD') and LoadReal(OtherHashTable, GetHandleId(LocalPlayer),'CAMD') != 1650 then
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_TARGET_DISTANCE, LoadReal(OtherHashTable, GetHandleId(LocalPlayer),'CAMD'), 0)
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_FARZ, 100000, 0)
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_ZOFFSET, 0, 0)
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_ROTATION, 90, 0)
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_ANGLE_OF_ATTACK, 304, 0)
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_ROLL, 0, 0)
		call SetCameraFieldForPlayer(LocalPlayer, CAMERA_FIELD_FIELD_OF_VIEW, 70, 0)
	endif
endfunction
function L6O takes nothing returns boolean
	return IsSoldierTypeId(GetUnitTypeId(GetFilterUnit())) and GetUnitCurrentOrder(GetFilterUnit()) == 0
endfunction
function L7O takes nothing returns nothing
	call IssuePointOrderByIdLoc(GetEnumUnit(), 851983, CreepNextWaypoint[GetUnitAbilityLevel(GetEnumUnit(),'A06G')])
endfunction
// 命令 = 0时继续攻击
function ResumeCreepAttackOrder takes nothing returns nothing
	local group g 		  = AllocationGroup(47)
	local unit  firstUnit = null
	
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[0], null)
	loop
		set firstUnit = FirstOfGroup(g)
		exitwhen firstUnit == null
		call GroupRemoveUnit(g, firstUnit)
		
		if IsSoldierTypeId(GetUnitTypeId(firstUnit)) and GetUnitCurrentOrder(firstUnit) == 0 then
			call IssuePointOrderByIdLoc(firstUnit, 851983, CreepNextWaypoint[GetUnitAbilityLevel(firstUnit,'A06G')])
		endif

	endloop

	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[0], null)
	loop
		set firstUnit = FirstOfGroup(g)
		exitwhen firstUnit == null
		call GroupRemoveUnit(g, firstUnit)
		
		if IsSoldierTypeId(GetUnitTypeId(firstUnit)) and GetUnitCurrentOrder(firstUnit) == 0 then
			call IssuePointOrderByIdLoc(firstUnit, 851983, CreepNextWaypoint[GetUnitAbilityLevel(firstUnit,'A06G')])
		endif

	endloop

	call DeallocateGroup(g)
	set firstUnit = null
	set g 	      = null
endfunction

function MVO takes nothing returns boolean
	call DestroyTrigger(GetTriggeringTrigger())
	call TriggerEvaluate(SpawnAllCreepsTrig)
	return false
endfunction
function MEO takes nothing returns boolean
	if GetUnitTypeId(GetFilterUnit())=='ntav' then
		if PlayerHeroes[GetPlayerId(GetOwningPlayer(GetFilterUnit()))]!= null or IsPlayerPlaying(GetOwningPlayer(GetFilterUnit())) == false then
			call KillUnit(GetFilterUnit())
		else
			set Q2 = Q2 + 1
		endif
	endif
	return false
endfunction
function MXO takes nothing returns nothing
	local group g = AllocationGroup(48)
	set Q2 = 0
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[1], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[2], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[3], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[4], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[5], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[1], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[2], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[3], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[4], Condition(function MEO))
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[5], Condition(function MEO))
	if Q2 == 0 then
		call DestroyTimer(GetExpiredTimer())
		call CreateFogModifierTimedForPlayer(SentinelPlayers[0], 10,-7000, 6800, 1000)
		call CreateFogModifierTimedForPlayer(ScourgePlayers[0], 10,-7000, 6800, 1000)
	endif
	call DeallocateGroup(g)
	set g = null
endfunction
function MOO takes nothing returns nothing
	if Mode__SingleDraft or Mode__MirrorDraft then
		call TimerStart(CreateTimer(), 5, true, function MXO)
	endif
endfunction
function MRO takes nothing returns boolean
	local real r = TimerGetRemaining(NK)
	local real Y2X = r
	local integer time = R2I(Y2X)
	local integer minute = time / 60 -1 / 2
	local integer second = ModuloInteger(time, 60)
	local trigger t
	local integer i
	local integer pid
	if r == 0 then
		if IsPickingHero then
			set IsPickingHero = false
			call RemoveUnit(HR)
			call RemoveUnit(JR)
			call RemoveUnit(KR)
			call RemoveUnit(LR)
			call RemoveUnit(IR)
			call ExecuteFunc("MIO")
			return false
		endif
		set FRV = true
		call FlushGameCache(InitGameCache("start"))
		call StoreMapIdCacheData("i", "d", 3)
		call CreateFogModifierTimedForPlayer(SentinelPlayers[0], 2,-6990., 6840, 800)
		call CreateFogModifierTimedForPlayer(ScourgePlayers[0], 2,-6990., 6840, 800)
		call MOO()
		set i = 1
		loop
			if IsPlayerPlaying(Player(i)) then
				set pid = GetPlayerId(Player(i))
				call StoreDrCacheData("SP1_" + I2S(i), HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 1]])
				call StoreDrCacheData("SP2_" + I2S(i), HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 2]])
				call StoreDrCacheData("SP3_" + I2S(i), HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 3]])
				call StoreDrCacheData("SP4_" + I2S(i), HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4]])
				if ExtraSkillsCount >= 1 then
					call StoreDrCacheData("SP5_" + I2S(i), HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 5]])
				endif
				if ExtraSkillsCount >= 2 then
					call StoreDrCacheData("SP6_" + I2S(i), HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 6]])
				endif
			endif
			set i = i + 1
			if i == 6 then
				set i = 7
			endif
		exitwhen i > 11
		endloop
		call SetResourceBarTime(minute, second, true)
		set B3 = true
		set PickModeElapsed = GetGameTime()
		call DestroyTrigger(GetTriggeringTrigger())
		call SetFloatGameState(GAME_STATE_TIME_OF_DAY, 6.)
		call SuspendTimeOfDay(false)
		if Mode__NoPowerups == false then
			call TriggerRegisterTimerEvent(RuneRefreshTrigger, 120, true)
			call TriggerEvaluate(RuneRefreshTrigger)
		endif
		call TriggerRegisterTimerEvent(SpawnAllCreepsTrig, 60, true)
		if not Mode__FastNeutrals then
			set t = CreateTrigger()
			call TriggerRegisterTimerEvent(t, 30, false)
			call TriggerAddCondition(t, Condition(function MVO))
			set t = null
		endif
		call TriggerRegisterTimerEvent(SpawnAttackCreepTrigger, 30, true)
		call TriggerExecute(SpawnAttackCreepTrigger)
		call TriggerRegisterTimerEvent(CreepUpgerTrig, 450, true)
		call TriggerRegisterTimerEvent(C1, 2699-30, false)
		call TriggerRegisterTimerEvent(D1, 999  -150, false)
		call TriggerRegisterTimerEvent(D1, 1999- 240, false)
		call TriggerRegisterTimerEvent(D1, 2999-330, false)
		call TriggerRegisterTimerEvent(XVV, 240, true)
		call TriggerRegisterTimerEvent(FKV, 300, true)
		call TriggerRegisterTimerEvent(PN, 30, true)
		call TriggerEvaluate(PN)
		if Mode__SuperCreeps then
			call TriggerRegisterTimerEvent(SpawnSuperCreepsTrig, 600, true)
		endif
	elseif r == 7 and not IsPickingHero then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 30, true)
		call TriggerAddCondition(t, Condition(function GGO))
	elseif Y2X < 12 and PK == false and not IsPickingHero then
		set PK = true
		call PlaySoundBJ(snd_HornOfCenarius)
		call SetResourceBarTime(minute, second, true)
	elseif Y2X == 20 then
	elseif Y2X == 15 and IsPickingHero and(CK[0]> 0 or CK[1]> 0) then
		if not FP[LocalPlayerId] then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, DisplayTextDuration[LocalPlayerId], "|c006699CC" + "如果你需要更多时间来挑选技能，请输入 -addtime" + "|r")
		endif
	else
		call SetResourceBarTime(minute, second, true)
	endif
	return false
endfunction
function MAO takes nothing returns boolean
	if IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(GetAttacker())) and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(GetAttacker())) and not IsUnitWard(GetFilterUnit()) and GetWidgetLife(GetFilterUnit())> 1 and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) == false and GetOwningPlayer(GetFilterUnit()) != NeutralCreepPlayer then
		if IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) then
			set FIV = GetFilterUnit()
		else
			set FAV = GetFilterUnit()
		endif
	endif
	return false
endfunction
function MNO takes nothing returns nothing
	local unit GPO = GetAttacker()
	local unit targetUnit = GetTriggerUnit()
	local group g = AllocationGroup(49)
	call GroupEnumUnitsInRange(g, GetUnitX(GPO), GetUnitY(GPO), 900, Condition(function MAO))
	call DeallocateGroup(g)
	call DisableTrigger(GetTriggeringTrigger())
	if FIV != null then
		call IssueTargetOrderById(GPO, 851983, FIV)
		call GroupAddUnit(FNV, GPO)
	elseif IsUnitType(targetUnit, UNIT_TYPE_HERO) and FAV != null then
		call IssueTargetOrderById(GPO, 851983, FAV)
		call GroupAddUnit(FNV, GPO)
	endif
	call EnableTrigger(GetTriggeringTrigger())
	set FIV = null
	set FAV = null
	set GPO = null
	set targetUnit = null
	set g = null
endfunction
function MBO takes nothing returns nothing
	if GetWidgetLife(GetEnumUnit())< 1 then
		call GroupRemoveUnit(FNV, GetEnumUnit())
	endif
	if GetUnitCurrentOrder(GetEnumUnit()) != 851983then
		call GroupRemoveUnit(FNV, GetEnumUnit())
		call IssuePointOrderByIdLoc(GetEnumUnit(), 851983, CreepNextWaypoint[GetUnitAbilityLevel(GetEnumUnit(),'A06G')])
	endif
endfunction
function MCO takes nothing returns boolean
	call ForGroup(FNV, function MBO)
	return false
endfunction
//function MDO takes string s returns nothing
//	set FBV = FBV + 1
//	set FCV[FBV] = s
//endfunction

function MJO takes nothing returns nothing
	if IsUnitCourier(GetEnumUnit()) and IsUnitAlly(GetEnumUnit(), SentinelPlayers[0]) == false and GetWidgetLife(GetEnumUnit())> .5 then
		call UnitRemoveAbility(GetEnumUnit(),'B08H')
		call UnitDamageTargetEx(SentinelFountainOfLifeUnit, GetEnumUnit(), 2, 500)
	endif
endfunction
function MKO takes nothing returns nothing
	if IsUnitCourier(GetEnumUnit()) and IsUnitAlly(GetEnumUnit(), ScourgePlayers[0]) == false and GetWidgetLife(GetEnumUnit())> .5 then
		call UnitRemoveAbility(GetEnumUnit(),'B08H')
		call UnitDamageTargetEx(ScourgeFountainOfLifeUnit, GetEnumUnit(), 2, 500)
	endif
endfunction
function CourierFountainCheck takes nothing returns boolean
	local group g = AllocationGroup(50)
	call GroupEnumUnitsInRect(g, gg_rct_SentinelFountainOfLifeRange, null)
	call ForGroup(g, function MJO)
	call GroupClear(g)
	call GroupEnumUnitsInRect(g, gg_rct_ScourgeFountainOfLifeRange, null)
	call ForGroup(g, function MKO)
	call DeallocateGroup(g)
	set g = null
	return false
endfunction
function PreloadFogClicks takes nothing returns nothing
	local integer i = LoadInteger(AbilityDataHashTable,-1, 0)
	local integer k = 0
	call PreloadEndEx()
	call PreloadGenClear()
	call PreloadGenStart()
	loop
		if HaveSavedString(AbilityDataHashTable,-1, k) then
			call Preload(LoadStr(AbilityDataHashTable,-1, k))
		endif
		set k = k + 1
	exitwhen k > i
	endloop
	call PreloadGenEnd("FogClicks.txt")
	call PreloadGenClear()
endfunction
function L4X takes nothing returns nothing
	local player p = FFV
	local integer pid = GetPlayerId(p)
	local string id = I2S(pid)
	call StoreInteger(DrCache, id, "8_0", GetItemTypeId(UnitItemInSlot(PlayerHeroes[pid], 0)))
	call StoreInteger(DrCache, id, "8_1", GetItemTypeId(UnitItemInSlot(PlayerHeroes[pid], 1)))
	call StoreInteger(DrCache, id, "8_2", GetItemTypeId(UnitItemInSlot(PlayerHeroes[pid], 2)))
	call StoreInteger(DrCache, id, "8_3", GetItemTypeId(UnitItemInSlot(PlayerHeroes[pid], 3)))
	call StoreInteger(DrCache, id, "8_4", GetItemTypeId(UnitItemInSlot(PlayerHeroes[pid], 4)))
	call StoreInteger(DrCache, id, "8_5", GetItemTypeId(UnitItemInSlot(PlayerHeroes[pid], 5)))
	if LocalPlayer== HostPlayer then
		call SyncStoredInteger(DrCache, id, "8_0")
		call SyncStoredInteger(DrCache, id, "8_1")
		call SyncStoredInteger(DrCache, id, "8_2")
		call SyncStoredInteger(DrCache, id, "8_3")
		call SyncStoredInteger(DrCache, id, "8_4")
		call SyncStoredInteger(DrCache, id, "8_5")
	endif
	set p = null
endfunction

function IsUnitCanDeny takes unit whichUnit, real value returns boolean
	return( 100 * GetWidgetLife(whichUnit)/ GetUnitState(whichUnit, UNIT_STATE_MAX_LIFE))<= value
endfunction
function IsUnitHasDotBuff takes unit u returns boolean
	return GetUnitAbilityLevel(u,'A464')> 0 or GetUnitAbilityLevel(u,'BNdo')> 0 or GetUnitAbilityLevel(u,'BEsh')> 0 or GetUnitAbilityLevel(u,'B001')> 0 or GetUnitAbilityLevel(u,'B0AQ')> 0 or GetUnitAbilityLevel(u,'B0AP')> 0
endfunction
function OnAllyUnitAttacked takes nothing returns nothing 
	local unit attackedUnit = GetTriggerUnit()
	local unit attackerUnit = null

	// 返回即代表允许反补

	// 反补建筑 不能反补基地 10%血
	if (IsUnitCanDeny(attackedUnit, 10) and IsUnitType(attackedUnit, UNIT_TYPE_STRUCTURE) and GetUnitTypeId(attackedUnit) != 'etol' and GetUnitTypeId(attackedUnit) != 'unpl') then
		set attackedUnit = null
		return
	endif

	// 反补英雄 中了DOT 25%血
	if IsUnitCanDeny(attackedUnit, 25) and IsUnitHasDotBuff(attackedUnit) then
		set attackedUnit = null
		return
	endif

	// 反补兵 非建筑非英雄 50%
	if IsUnitCanDeny(attackedUnit, 50) and not IsUnitIdType(GetUnitTypeId(attackedUnit), UNIT_TYPE_HERO) and not IsUnitType(attackedUnit, UNIT_TYPE_STRUCTURE) then
		set attackedUnit = null
		return
	endif

	set attackerUnit = GetAttacker()

	// 真假眼反补相关 自己可以反补真眼
	// 非自己的真假眼时，在野怪刷新区域也可以反补
	if IsObserverSentryWardsById(GetUnitTypeId(attackedUnit)) /*
		*/ and (IsUnitInRegion(NeutralSpawnRegion, attackedUnit) or IsUnitOwnedByPlayer(attackedUnit, GetOwningPlayer(attackerUnit))) then
		set attackedUnit = null
		set attackerUnit = null
		return
	endif
	
	// 能量齿轮 或 寒冬诅咒
	if GetUnitTypeId(attackedUnit) == 'u00S' or LoadInteger(HY, GetHandleId(attackerUnit), 4328) == 1 then
		set attackedUnit = null
		set attackerUnit = null
		return
	endif

	call IssueImmediateOrderById(attackerUnit, 851972) 

	set attackedUnit = null
	set attackerUnit = null
endfunction
function OnUnitAttacked takes nothing returns boolean
	local boolean b
	// 阻止攻击友军
	if IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(GetAttacker())) then
		call OnAllyUnitAttacked()
	elseif IsUnitType(GetAttacker(), UNIT_TYPE_HERO) or IsUnitSpiritBear(GetAttacker()) then
		set b = IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false and IsUnitIllusion(GetAttacker()) == false
		set FGV = GetPlayerId(GetOwningPlayer(GetAttacker()))
		if CDV[FGV]> 0 and b and GetUnitTypeId(GetTriggerUnit())!='n00L'and GYX(GetAttacker(), ItemRealId[Item_Javelin]) then
			call IMO()
		endif
		if CKV[FGV]> 0 and b and GYX(GetAttacker(), ItemRealId[Item_SangeAndYasha]) then
			call IUO()
		elseif (CLV[FGV]> 0 or C1V[FGV]> 0 or C1Z[FGV]> 0) and b and(GYX(GetAttacker(), ItemRealId[Item_Sange]) or GYX(GetAttacker(), ItemRealId[Item_SilverEdge]) or GYX(GetAttacker(), ItemRealId[Item_HeavenHalberd])) then
			call I_O()
		endif
	elseif GetUnitAbilityLevel(GetAttacker(),'A17S')> 0 and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false then
		call MNO()
	endif
	return false
endfunction
function M3O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit trigUnit = LoadUnitHandle(HY, h, 14)
	local real x = LoadReal(HY, h, 6)
	local real y = LoadReal(HY, h, 7)
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT or LoadBoolean(HY, GetHandleId(trigUnit), 140) then
		if LoadBoolean(HY, GetHandleId(trigUnit), 140) then
			call SaveBoolean(HY, GetHandleId(trigUnit), 140, false)
			call SaveInteger(HY, GetHandleId(trigUnit), 4259, 2)
			call UnitRemoveAbility(trigUnit,'A04R')
			call UnitRemoveAbility(trigUnit,'Avul')
			call PauseUnit(trigUnit, false)
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		elseif GetSpellTargetUnit() == trigUnit and GetSpellAbilityId() == FJV and(GetPlayerSlotState(GetOwningPlayer(trigUnit)) == PLAYER_SLOT_STATE_LEFT) and LoadInteger(HY, GetHandleId(trigUnit), 4259) == 1 then
			call SaveInteger(HY, GetHandleId(trigUnit), 4259, 2)
			call UnitRemoveAbility(trigUnit,'A04R')
			call UnitRemoveAbility(trigUnit,'Avul')
			call PauseUnit(trigUnit, false)
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		endif
	elseif IsUnitDeath(trigUnit) == false then
		call SetUnitX(trigUnit, x)
		call SetUnitY(trigUnit, y)
		call SaveInteger(HY, GetHandleId(trigUnit), 4259, 1)
		call UnitAddAbility(trigUnit,'A04R')
		call UnitAddPermanentAbility(trigUnit,'Avul')
		call PauseUnit(trigUnit, true)
	endif
	set trigUnit = null
	set t = null
	return false
endfunction
function M4O takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit trigUnit = GetSpellTargetUnit()
	call SaveBoolean(HY, GetHandleId(trigUnit), 140, false)
	call SaveInteger(HY, GetHandleId(trigUnit), 4259, 1)
	call UnitAddAbility(trigUnit,'A04R')
	call UnitAddPermanentAbility(trigUnit,'Avul')
	call PauseUnit(trigUnit, true)
	call SaveUnitHandle(HY, h, 14, trigUnit)
	call SaveReal(HY, h, 6, GetUnitX(trigUnit)* 1.)
	call SaveReal(HY, h, 7, GetUnitY(trigUnit)* 1.)
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerAddCondition(t, Condition(function M3O))
	set t = null
	set trigUnit = null
endfunction
function M5O takes nothing returns nothing
	local integer i = GetSpellAbilityId()
	if i =='A1WE' or i =='A0B8' or i =='A063' or i =='A03O' or i =='A1AY' or i =='A0MQ' or i =='A1B6' then
		call UnitDispelBuffs(GetTriggerUnit(), false)
	endif
endfunction
function M6O takes nothing returns boolean
	if GetSpellAbilityId() == FHV and GetPlayerSlotState(GetOwningPlayer(GetSpellTargetUnit())) == PLAYER_SLOT_STATE_LEFT and LoadInteger(HY, GetHandleId(GetSpellTargetUnit()), 4259) != 1 then
		call M4O()
	elseif (GetSpellAbilityId() == FJV or GetSpellAbilityId() == FHV) and GetPlayerSlotState(GetOwningPlayer(GetSpellTargetUnit())) != PLAYER_SLOT_STATE_LEFT then
		call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n02N'))
	endif
	if FDX(GetSpellAbilityId()) then
		if FCX(GetSpellAbilityId()) == false then
			call UnitDispelBuffs(GetSpellTargetUnit(), IsUnitEnemy(GetSpellTargetUnit(), GetTriggerPlayer()))
		else
			call UnitDispelBuffs(GetSpellTargetUnit(), IsUnitEnemy(GetSpellTargetUnit(), GetOwningPlayer(LoadUnitHandle(HY, GetHandleId(GetTriggerUnit()), 0))))
		endif
	else
		call M5O()
	endif
	return false
endfunction
function M7O takes destructable d returns boolean
	local real x = GetDestructableX(d)
	local real y = GetDestructableY(d)
	local group g = AllocationGroup(52)
	local boolean M8O
	call GroupEnumUnitsInRange(g, x, y, 250, Condition(function FEX))
	set M8O = FirstOfGroup(g) != null
	call DeallocateGroup(g)
	set g = null
	return M8O
endfunction
function M9O takes nothing returns nothing
	if IsTreeDestructable(GetEnumDestructable()) and GetDestructableLife(GetEnumDestructable())< 1 and GetDestructableTypeId(GetEnumDestructable())!='B002' and GetDestructableTypeId(GetEnumDestructable())!='B003' then
		if M7O(GetEnumDestructable()) == false then
			call DestructableRestoreLife(GetEnumDestructable(), GetDestructableMaxLife(GetEnumDestructable()), false)
			call SetDestructableAnimation(GetEnumDestructable(), "birth")
			if SL[LocalPlayerId]== 1 and GetDestructableTypeId(GetEnumDestructable())=='ATtr' then
				call SetDestructableAnimation(GetEnumDestructable(), "stand alternate")
			endif
		endif
	endif
endfunction
function PVO takes nothing returns nothing
	call EnumDestructablesInRectAll(bj_mapInitialPlayableArea, function M9O)
endfunction

function RoshanAttackedTrig takes nothing returns boolean
	if GetUnitTypeId(GetTriggerUnit())=='n00L' then
		if IsUnitInRegion(RoshanAllowedAttackRect, GetAttacker()) == false or RectContainsUnit(ZV, GetAttacker()) then
			call InterfaceErrorForPlayer(GetOwningPlayer(GetAttacker()), GetObjectName('n035'))
			call IssueImmediateOrderById(GetAttacker(), 851972)
		endif
	endif
	return false
endfunction
// 马甲单位进入地图
function PXO takes nothing returns boolean
	local unit u = GetEnteringUnit()
	if GetUnitTypeId(u)=='e00E' or GetUnitTypeId(u)=='e022' then
		call ShowUnit(u, false)
		call SetUnitPathing(u, false)
		call SetUnitInvulnerable(u, true)
		call UnitApplyTimedLife(u,'BTLF', 20.)
	endif
	set u = null
	return false
endfunction

function ResetGlyphCooldownToTeam takes integer team returns nothing
	if team == 0 then
		call UnitResetCooldownEx(SentinelCircle1)
		call UnitResetCooldownEx(SentinelCircle2)
		call UnitResetCooldownEx(SentinelCircle3)
		call UnitResetCooldownEx(SentinelCircle4)
		call UnitResetCooldownEx(SentinelCircle5)
	else
		call UnitResetCooldownEx(ScourgeCircle1)
		call UnitResetCooldownEx(ScourgeCircle2)
		call UnitResetCooldownEx(ScourgeCircle3)
		call UnitResetCooldownEx(ScourgeCircle4)
		call UnitResetCooldownEx(ScourgeCircle5)
	endif
endfunction
function PGO takes nothing returns boolean
	local integer x = 0
	if GetPlayerSlotState(SentinelPlayers[1]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(SentinelPlayers[2]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(SentinelPlayers[3]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(SentinelPlayers[4]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(SentinelPlayers[5]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(ScourgePlayers[1]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(ScourgePlayers[2]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(ScourgePlayers[3]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(ScourgePlayers[4]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	if GetPlayerSlotState(ScourgePlayers[5]) == PLAYER_SLOT_STATE_EMPTY then
		set x = x + 1
	endif
	return x == 9
endfunction
function TestChat_SpawnOnAction takes nothing returns nothing
	set IsDisableSpawn = false
endfunction
function PJO takes nothing returns nothing
	set FPV = true
endfunction
function TestCaht_SpawnOffAction takes nothing returns nothing
	set IsDisableSpawn = true
endfunction
function PLO takes nothing returns nothing
	set IsNoHeroLimit = false
endfunction
function PMO takes nothing returns boolean
	if IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false then
		call KillUnit(GetFilterUnit())
	endif
	return false
endfunction
function PPO takes nothing returns nothing
	local group g = AllocationGroup(53)
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[0], Condition(function PMO))
	call DeallocateGroup(g)
	set g = null
endfunction
function PQO takes nothing returns nothing
	local group g = AllocationGroup(54)
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[0], Condition(function PMO))
	call DeallocateGroup(g)
	set g = null
endfunction
function PSO takes nothing returns boolean
	if GetUnitTypeId(GetFilterUnit())=='o004' or GetUnitTypeId(GetFilterUnit())=='oeye' then
		call KillUnit(GetFilterUnit())
	endif
	return false
endfunction
function PTO takes nothing returns nothing
	local group g = AllocationGroup(55)
	call GroupEnumUnitsInRange(g, 0, 0, 9999, Condition(function PSO))
	call DeallocateGroup(g)
	set g = null
endfunction
function PUO takes nothing returns nothing
	call PQO()
	call PPO()
endfunction
function PWO takes nothing returns boolean
	if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and not IsUnitDummy(GetFilterUnit()) then
		call SetHeroLevelAndXP(GetFilterUnit(), IMaxBJ(Q2, 1), true, 0)
	endif
	return false
endfunction
function PYO takes nothing returns nothing
	local string s = SubString(GetEventPlayerChatString(), 2, StringLength(GetEventPlayerChatString()))
	local integer level = S2I(s)
	local group g = AllocationGroup(56)
	if GetEventPlayerChatString() == "-l" then
		set Q2 = 25
		call GroupEnumUnitsOfPlayer(g, GetTriggerPlayer(), Condition(function PWO))
		call DeallocateGroup(g)
		set g = null
		return
	endif
	if level == 0 then
		set level = S2I(SubString(GetEventPlayerChatString(), 6, StringLength(GetEventPlayerChatString())))
	endif
	if level < 1 then
		set level = 1
	endif
	set Q2 = level
	call GroupEnumUnitsOfPlayer(g, GetTriggerPlayer(), Condition(function PWO))
	call DeallocateGroup(g)
	set g = null
endfunction
function PZO takes nothing returns nothing
	call TriggerExecute(SpawnAttackCreepTrigger)
endfunction
function P_O takes nothing returns boolean
	local unit u = GetFilterUnit()
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call UnitResetCooldownEx(u)
		call TimerStart(PlayerUltimateAbility1Timer[GetPlayerId((GetOwningPlayer(u)))], 0, false, null)
		call TimerStart(PlayerUltimateAbility2Timer[GetPlayerId((GetOwningPlayer(u)))], 0, false, null)
		call SetWidgetLife(u, GetUnitState(u, UNIT_STATE_MAX_LIFE))
		call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MAX_MANA))
	endif
	set u = null
	return false
endfunction
function P0O takes nothing returns nothing
	local group g = AllocationGroup(57)
	call GroupEnumUnitsOfPlayer(g, GetTriggerPlayer(), Condition(function P_O))
	call DeallocateGroup(g)
	set g = null
endfunction
function P1O takes nothing returns nothing
	call KillUnit(PlayerHeroes[GetPlayerId(GetTriggerPlayer())])
endfunction
function P2O takes nothing returns nothing
	local string P3O = SubString(GetEventPlayerChatString(), 5, StringLength(GetEventPlayerChatString()))
	local integer KGX = S2I(P3O)
	if KGX < 0 or KGX > 24 then
		set KGX = 0
	endif
	call SetFloatGameState(GAME_STATE_TIME_OF_DAY, KGX)
endfunction
function P4O takes nothing returns nothing
	local string s = SubString(GetEventPlayerChatString(), 2, StringLength(GetEventPlayerChatString()))
	local integer g = S2I(s)
	if GetEventPlayerChatString() == "-g" then
		call SetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD, 999999)
		return
	endif
	if g == 0 then
		set g = S2I(SubString(GetEventPlayerChatString(), 5, StringLength(GetEventPlayerChatString())))
	endif
	call SetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD) + g)
endfunction
function P5O takes nothing returns nothing
	local unit SDX = PlayerHeroes[GetPlayerId(GetTriggerPlayer())]
	local player T6X = GetTriggerPlayer()
	local location S1X
	if IsPlayerScourge(T6X) then
		set S1X = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	else
		set S1X = GetRectCenter(gg_rct_SentinelRevivalPoint)
	endif
	if IsGameEnd == false and IsUnitDeath(SDX) then
		call MEX(SDX, T6X, GetLocationX(S1X), GetLocationY(S1X), true)
		if S_X(SDX) == false or GetUnitAbilityLevel(SDX,'A0MW') == 0 then
			call ReviveHeroLoc(SDX, S1X, true)
		else
			call S0X(SDX, S1X)
		endif
	endif
	call RemoveLocation(S1X)
	set SDX = null
	set T6X = null
	set S1X = null
endfunction
function P6O takes nothing returns nothing
	local unit whichUnit = PlayerHeroes[GetPlayerId(GetTriggerPlayer())]
	local player p
	local unit u
	local string s = SubString(GetEventPlayerChatString(), 2, StringLength(GetEventPlayerChatString()))
	local integer i = 1
	if (S2I(s)> 0) then
		set i = S2I(s)
	endif
	if IsPlayerScourge(GetOwningPlayer(whichUnit)) then
		set p = SentinelPlayers[1]
	else
		set p = ScourgePlayers[1]
	endif
	loop
		set u = CreateUnit(ScourgePlayers[1],'H000',-400,-400, 0)
		call SetHeroLevel(u, 10, false)
		set PlayerHeroes[GetPlayerId(ScourgePlayers[1])] = u
		set i = i -1
	exitwhen i == 0
	endloop
	call UnitAddAbility(u,'A00S')
	call UnitAddAbility(u,'A00L')
	set whichUnit = null
	set u = null
	set p = null
endfunction

function ydweleak takes nothing returns nothing
	call GetLocalizedHotkey("yd_leak_monitor::create_report")
endfunction

function P7O takes nothing returns nothing
	call TriggerEvaluate(RuneRefreshTrigger)
endfunction
function P8O takes nothing returns nothing
	call TriggerEvaluate(SpawnAllCreepsTrig)
endfunction
function P9O takes nothing returns nothing
	call EnumDestructablesInRectAll(bj_mapInitialPlayableArea, function M9O)
endfunction
function QVO takes nothing returns boolean
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, "**** 注意 ****")
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, "系统检测到你正在使用单机模式，所以你可以使用如下命令 -lvlup xx, -refresh, -spawncreeps, -powerup, -neutrals, -kill, -gold xxxx, -time xx, -killsent, -killscourge, -killall, -noherolimit, -trees, -killwards, -spawnoff, -spawnon, -roshan, -respawn, -dummy")
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, "**** 注意 ****")
	return false
endfunction
function QEO takes nothing returns nothing
	set WTF__Status = not WTF__Status
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, "WTF status: " + B2S(WTF__Status))
endfunction
function QXO takes nothing returns nothing
	local player QOO = HostPlayer 
	local trigger t
	set IsSinglePlayerMode = true

	// 单机也能看到伤害减免
	//set GameHasObservers = true
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60, "系统检测到你正在使用单机模式，所以你可以使用如下命令 -lvlup xx, -refresh, -spawncreeps, -powerup, -neutrals, -kill, -gold xxxx, -time xx, -killsent, -killscourge, -killall, -noherolimit, -trees, -killwards, -spawnoff, -spawnon, -roshan, -respawn, -dummy")
	set t = CreateTrigger()
	call TriggerAddCondition(t, Condition(function QVO))
	call TriggerRegisterTimerEvent(t, GetRandomReal(60, 100), false)
	set t = CreateTrigger()
	call TUV(t, "-lvlup", false)
	call TUV(t, "-l ", false)
	call TUV(t, "-l", true)
	call TriggerAddAction(t, function PYO)
	set t = CreateTrigger()
	call TUV(t, "-spawncreeps", true)
	call TUV(t, "-sc", true)
	call TriggerAddAction(t, function PZO)
	set t = CreateTrigger()
	call TUV(t, "-refresh", true)
	call TriggerAddAction(t, function P0O)
	set t = CreateTrigger()
	call TUV(t, "-kill", true)
	call TriggerAddAction(t, function P1O)
	set t = CreateTrigger()
	call TUV(t, "-wtf", true)
	call TriggerAddAction(t, function QEO)
	set t = CreateTrigger()
	call TUV(t, "-gold", false)
	call TUV(t, "-g ", false)
	call TUV(t, "-g", true)
	call TriggerAddAction(t, function P4O)
	set t = CreateTrigger()
	call TUV(t, "-time", false)
	call TriggerAddAction(t, function P2O)
	set t = CreateTrigger()
	call TUV(t, "-powerup", true)
	call TriggerAddAction(t, function P7O)
	set t = CreateTrigger()
	call TUV(t, "-killall", true)
	call TUV(t, "-ka", true)
	call TriggerAddAction(t, function PUO)
	set t = CreateTrigger()
	call TUV(t, "-killsent", true)
	call TriggerAddAction(t, function PQO)
	set t = CreateTrigger()
	call TUV(t, "-killscourge", true)
	call TriggerAddAction(t, function PPO)
	set t = CreateTrigger()
	call TUV(t, "-neutrals", true)
	call TUV(t, "-n", true)
	call TriggerAddAction(t, function P8O)
	set t = CreateTrigger()
	call TUV(t, "-noherolimit", true)
	call TUV(t, "-nhl", true)
	call TriggerAddAction(t, function PLO)
	set t = CreateTrigger()
	call TUV(t, "-trees", true)
	call TriggerAddAction(t, function P9O)
	set t = CreateTrigger()
	call TUV(t, "-killwards", true)
	call TriggerAddAction(t, function PTO)
	set t = CreateTrigger()
	call TUV(t, "-spawnoff", true)
	call TriggerAddAction(t, function TestCaht_SpawnOffAction)
	set t = CreateTrigger()
	call TUV(t, "-spawnon", true)
	call TriggerAddAction(t, function TestChat_SpawnOnAction)
	set t = CreateTrigger()
	call TUV(t, "-roshan", true)
	call TriggerAddAction(t, function PJO)
	set t = CreateTrigger()
	call TUV(t, "-respawn", true)
	call TriggerAddAction(t, function P5O)
	set t = CreateTrigger()
	call TUV(t, "-dummy", true)
	call TUV(t, "-d", true)
	call TUV(t, "-d ", false)
	call TriggerAddAction(t, function P6O)
	set t = CreateTrigger()
	call TUV(t, "-ydweleak ", true)
	call TriggerAddAction(t, function ydweleak)
	set QOO = null
	set t = null
endfunction
function QRO takes nothing returns boolean
	return not GS
endfunction
function QIO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit ZWX =(LoadUnitHandle(HY, h, 26))
	if GetUnitTypeId(ZWX)!='ncop' then
		call UnitResetCooldownEx(ZWX)
		call SetUnitManaPercentBJ(ZWX, 100)
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set ZWX = null
	return false
endfunction
function QAO takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, 0, false)
	call TriggerAddCondition(t, Condition(function QIO))
	call SaveUnitHandle(HY, h, 26,(GetTriggerUnit()))
	set t = null
endfunction
function QNO takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer QBO = XKX(SentinelForce) + XKX(ScourgeForce)
	local integer NumRequired = IMinBJ(QBO, QBO / 2 + 1)
	local integer h = GetHandleId(t)
	if GGV == false then
		set FQV = true
		call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 60., " ")
		call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 90., GetObjectName('n077'))
		call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 90., GetObjectName('n078'))
		set t = CreateTrigger()
		call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
		call TriggerAddAction(t, function QAO)
	endif
	set t = null
endfunction
// 英雄升级
function HeroLevelUpCondition takes nothing returns boolean
	if IsNotDummyHero(GetTriggerUnit()) and IsUnitIllusion(GetTriggerUnit()) == false then
		call KTX(GetOwningPlayer(GetTriggerUnit()))
		call StoreDrCacheData("Level" + I2S(GetHeroLevel(GetTriggerUnit())), GetPlayerId(GetOwningPlayer(GetTriggerUnit())))
	endif
	return false
endfunction
function QDO takes nothing returns nothing
	if GGV == false then
		call QXO()
		call DestroyTrigger(GetTriggeringTrigger())
	endif
endfunction
function QFO takes nothing returns boolean
	if GS == false and(bj_isSinglePlayer and PGO()) == false then
		call QDO()
	endif
	return false
endfunction
function QGO takes nothing returns nothing
	call SetUnitUserData(GetEnumUnit(), 0)
	call IssuePointOrderByIdLoc(GetEnumUnit(), 851983,(CreepNextWaypoint[GetUnitAbilityLevel((GetEnumUnit()),'A06G')]))
endfunction
function QHO takes nothing returns nothing
	call IssueTargetOrderById(GetEnumUnit(), 851983, FUV)
	call GroupAddUnit(FTV, GetEnumUnit())
	call SetUnitUserData(GetEnumUnit(), FWV)
endfunction
function QJO takes nothing returns boolean
	local integer id = GetUnitTypeId(GetFilterUnit())
	if id =='ebal' or id =='e026' or id =='umtw' or id =='u00R' then
		return false
	endif
	if IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(FUV)) and(GetOwningPlayer(GetFilterUnit()) == SentinelPlayers[0]or GetOwningPlayer(GetFilterUnit()) == ScourgePlayers[0]) and GetUnitUserData(GetFilterUnit()) == 0 then
		return true
	endif
	return false
endfunction
function QKO takes nothing returns nothing
	if GetUnitCurrentOrder(GetEnumUnit()) == 0 and IsUnitInRange(GetEnumUnit(), FUV, GetUnitAcquireRange(GetEnumUnit())) == false then
		call GroupRemoveUnit(FTV, GetEnumUnit())
		call SetUnitUserData(GetEnumUnit(), 0)
		call IssuePointOrderByIdLoc(GetEnumUnit(), 851983,(CreepNextWaypoint[GetUnitAbilityLevel((GetEnumUnit()),'A06G')]))
	endif
endfunction
function QLO takes nothing returns nothing
	local integer h = GetHandleId((LoadUnitHandle(HY,(GetHandleId(GetExpiredTimer())), 2)))
	local integer id =(LoadInteger(HY, h, 143))
	local group QMO =(LoadGroupHandle(HY, h, 144))
	set FSV[id] = null
	call ForGroup(QMO, function QGO)
	call GroupClear(QMO)
	set QMO = null
endfunction
function QPO takes unit triggerUnit, unit QQO returns nothing
	local integer h = GetHandleId(triggerUnit)
	local group QMO = LoadGroupHandle(HY, h, 144)
	local integer id = LoadInteger(HY, h, 143)
	local unit QSO = FSV[id]
	local group g
	if QSO != null and QSO != QQO then
		call ForGroup(QMO, function QGO)
		call GroupClear(QMO)
	endif
	set FSV[id] = QQO
	set FTV = QMO
	set FUV = QQO
	set FWV = id
	call ForGroup(QMO, function QKO)
	set g = AllocationGroup(58)
	call GroupEnumUnitsInRange(g, GetUnitX(QQO), GetUnitY(QQO), 500, Condition(function QJO))
	call ForGroup(g, function QHO)
	call DeallocateGroup(g)
	call TimerStart(LoadTimerHandle(HY, h, 141), 2, false, function QLO)
	set QMO = null
	set QSO = null
	set g = null
endfunction
function QTO takes nothing returns boolean
	local unit trigUnit = GetTriggerUnit()
	local unit targetUnit = GetOrderTargetUnit()
	local integer orderId = GetIssuedOrderId()
	local integer id
	if IsUnitType(targetUnit, UNIT_TYPE_HERO) and IsUnitIllusion(targetUnit) == false and(orderId == 851983 or orderId ==851971) and IsUnitEnemy(targetUnit, GetOwningPlayer(trigUnit)) and IsUnitVisibleToPlayer(trigUnit, GetOwningPlayer(targetUnit)) and EI == false then
		set id =(LoadInteger(HY,(GetHandleId(targetUnit)), 143))
		if FSV[id]== null or FSV[id]== targetUnit or IsUnitDeath(FSV[id]) then
			call QPO(targetUnit, trigUnit)
		endif
	endif
	set trigUnit = null
	set targetUnit = null
	return false
endfunction
function QUO takes nothing returns boolean
	local unit u = GetAttacker()
	local unit trigUnit = GetTriggerUnit()
	local integer id
	if LWO(u) == false and EI == false then
		set id =(LoadInteger(HY,(GetHandleId(trigUnit)), 143))
		if FSV[id]== null or FSV[id]== trigUnit or IsUnitDeath(FSV[id]) then
			call QPO(trigUnit, u)
		endif
	endif
	set u = null
	set trigUnit = null
	return false
endfunction
function QWO takes unit trigUnit returns nothing
	local group g
	local trigger t
	local timer tm
	local integer h = GetHandleId(trigUnit)
	set FYV = FYV + 1
	call SaveBoolean(HY, h, 142,(true))
	call SaveInteger(HY, h, 143,(FYV))
	set g = AllocationGroup(59)
	call SaveGroupHandle(HY, h, 144,(g))
	set t = CreateTrigger()
	call TriggerRegisterUnitEvent(t, trigUnit, EVENT_UNIT_ISSUED_TARGET_ORDER)
	call TriggerAddCondition(t, Condition(function QTO))
	set t = CreateTrigger()
	call TriggerRegisterUnitEvent(t, trigUnit, EVENT_UNIT_ATTACKED)
	call TriggerAddCondition(t, Condition(function QUO))
	set tm = CreateTimer()
	call SaveTimerHandle(HY,(GetHandleId(trigUnit)), 141,(tm))
	call SaveUnitHandle(HY,(GetHandleId(tm)), 2,(trigUnit))
	set g = null
	set t = null
	set tm = null
endfunction
function QYO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer id
	local unit u
	if GetTriggerEventId() == EVENT_UNIT_CHANGE_OWNER then
		set u = GetTriggerUnit()
		set id = GetUnitTypeId(u)
		if id =='n026' or id =='n127' then
			call UnitAddPermanentAbility(u,'A36I')
		elseif id =='ndtw' then
			call UnitAddPermanentAbility(u,'ACen')
		elseif id =='nomg' then
			call UnitAddPermanentAbility(u,'ACf2')
		elseif id =='n0HX' then
			call UnitAddPermanentAbility(u,'ACcl')
		elseif id =='nsat' then
			call UnitAddPermanentAbility(u,'ACpu')
		elseif id =='nstl' then
			call UnitAddPermanentAbility(u,'Ambd')
		endif
		set u = null
		call DestroyTrigger(t)
	else
		call DestroyTrigger(t)
	endif
	return false
endfunction
function QZO takes unit u returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_CHANGE_OWNER)
	call TriggerRegisterDeathEvent(t, u)
	call TriggerAddCondition(t, Condition(function QYO))
	set t = null
endfunction
function Q_O takes unit u returns nothing
	local integer id = GetUnitTypeId(u)
	if id =='n127' or id =='n128' then
		call UnitApplyTimedLife(u,'BTLF', 60)
		if GetOwningPlayer(u) != NeutralCreepPlayer then
			call UnitAddPermanentAbility(u,'A36I')
		endif
	endif
	if GetOwningPlayer(u) == NeutralCreepPlayer then
		if id =='n127' or id =='n026' or id =='ndtw' or id =='nomg' or id =='n0HX' or id =='nsat' or id =='nstl' then
			call QZO(u)
		endif
		if id =='ndtw' or id =='ndtr' or id =='nftb' or id =='nfsh' or id =='ngns' or id =='n0HX' then
			call SetUnitAcquireRange(u, 300)
		endif
	endif
endfunction
function Q0O takes nothing returns boolean
	if O4X(GetTriggerUnit()) and(LoadBoolean(HY,(GetHandleId(GetTriggerUnit())), 142)) == false and(not IsPickingHero) then
		call QWO(GetTriggerUnit())
	endif
	if HaveSavedInteger(SightDataHashTable, GetUnitTypeId(GetTriggerUnit()), ExperienceHash) then
		call Q_O(GetTriggerUnit())
	endif
	return false
endfunction
function Q1O takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == SentinelPlayers[0] then
		call SetUnitAbilityLevel(GetTriggerUnit(),'A06G', 5)
		if FSV[GetUnitUserData(GetTriggerUnit())]== null then
			call SetUnitUserData(GetTriggerUnit(), 0)
			call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983,(CreepNextWaypoint[GetUnitAbilityLevel((GetTriggerUnit()),'A06G')]))
		endif
	elseif GetOwningPlayer(GetTriggerUnit()) == ScourgePlayers[0] then
		call SetUnitAbilityLevel(GetTriggerUnit(),'A06G', 1)
		if FSV[GetUnitUserData(GetTriggerUnit())]== null then
			call SetUnitUserData(GetTriggerUnit(), 0)
			call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983,(CreepNextWaypoint[GetUnitAbilityLevel((GetTriggerUnit()),'A06G')]))
		endif
	endif
	return false
endfunction
function Q2O takes nothing returns nothing
	local unit CSO = GetTriggerUnit()
	local unit Q3O =(LoadUnitHandle(HY,(GetHandleId(CSO)), 145))
	call RemoveUnit(Q3O)
	set CSO = null
	set Q3O = null
endfunction
function Q4O takes nothing returns nothing
	local group g
	local unit CSO
	local unit Q3O
	local trigger t
	local integer i
	set t = CreateTrigger()
	call TriggerAddAction(t, function Q2O)
	set g = AllocationGroup(60)
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[0], null)
	loop
		set CSO = FirstOfGroup(g)
	exitwhen CSO == null
		call GroupRemoveUnit(g, CSO)
		if GetUnitAbilityLevel(CSO,'Adts')> 0 or GetUnitAbilityLevel(CSO,'Atru')> 0 then
			call TriggerRegisterUnitEvent(t, CSO, EVENT_UNIT_DEATH)
			// 近卫ob真视
			set Q3O = CreateUnit(SentinelPlayers[1],('u00B'),-5000,-5100, 0)
			call SetUnitScale(Q3O, 0, 0, 0)
			call SetUnitPathing(Q3O, false)
			call SetUnitInvulnerable(Q3O, true)
			call SetUnitX(Q3O, GetUnitX(CSO))
			call SetUnitY(Q3O, GetUnitY(CSO))
			call SaveUnitHandle(HY,(GetHandleId(CSO)), 145,(Q3O))
		endif
	endloop
	call DeallocateGroup(g)
	set g = AllocationGroup(61)
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[0], null)
	loop
		set CSO = FirstOfGroup(g)
	exitwhen CSO == null
		call GroupRemoveUnit(g, CSO)
		if GetUnitAbilityLevel(CSO,'Adts')> 0 or GetUnitAbilityLevel(CSO,'Atru')> 0 then
			call TriggerRegisterUnitEvent(t, CSO, EVENT_UNIT_DEATH)
			// 天灾ob真视
			set Q3O = CreateUnit(ScourgePlayers[1],('u00B'), 3400, 4400, 0)
			call SetUnitScale(Q3O, 0, 0, 0)
			call SetUnitPathing(Q3O, false)
			call SetUnitInvulnerable(Q3O, true)
			call SetUnitX(Q3O, GetUnitX(CSO))
			call SetUnitY(Q3O, GetUnitY(CSO))
			call SaveUnitHandle(HY,(GetHandleId(CSO)), 145,(Q3O))
		endif
	endloop
	call DeallocateGroup(g)
	set g = null
	set t = null
	set Q3O = null
	set CSO = null
endfunction
function Q5O takes nothing returns nothing
	local unit Q6O = GetTriggerUnit()
	local unit targetUnit = FSV[GetUnitUserData(Q6O)]
	call SetUnitPosition(Q6O, GetUnitX(Q6O), GetUnitY(Q6O))
	if targetUnit != null and IsUnitDeath(targetUnit) == false and IsUnitVisibleToPlayer(targetUnit, GetOwningPlayer(targetUnit)) then
		call IssueTargetOrderById(Q6O, 851983, targetUnit)
	else
		call DisableTrigger(GetTriggeringTrigger())
		call IssuePointOrderByIdLoc(Q6O, 851983,(CreepNextWaypoint[GetUnitAbilityLevel((Q6O),'A06G')]))
		call EnableTrigger(GetTriggeringTrigger())
	endif
	set Q6O = null
	set targetUnit = null
endfunction
function Q7O takes nothing returns boolean
	if LWO(GetTriggerUnit()) then
		call Q5O()
	endif
	return false
endfunction
function Q8O takes nothing returns nothing
	local unit Q6O = GetTriggerUnit()
	local unit targetUnit = FSV[GetUnitUserData(Q6O)]
	call SetUnitPosition(Q6O, GetUnitX(Q6O), GetUnitY(Q6O))
	if targetUnit != null and IsUnitDeath(targetUnit) == false and IsUnitVisibleToPlayer(targetUnit, GetOwningPlayer(targetUnit)) then
		call IssueTargetOrderById(Q6O, 851983, targetUnit)
	else
		call DisableTrigger(GetTriggeringTrigger())
		call IssuePointOrderByIdLoc(Q6O, 851983,(CreepNextWaypoint[GetUnitAbilityLevel((Q6O),'A06G')]))
		call EnableTrigger(GetTriggeringTrigger())
	endif
	set Q6O = null
	set targetUnit = null
endfunction
function Q9O takes nothing returns boolean
	if GetIssuedOrderId()== 851986 then
		call Q8O()
	endif
	return false
endfunction
function SVO takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == SentinelPlayers[0] then
		if IsUnitFogged(GetAttacker(), SentinelPlayers[1]) or IsUnitFogged(GetAttacker(), ScourgePlayers[1]) then
			call BEX(CreateFogModifierRadius(SentinelPlayers[1], FOG_OF_WAR_VISIBLE, GetUnitX(GetAttacker()), GetUnitY(GetAttacker()), 128, true, false), 1)
		endif
	elseif GetOwningPlayer(GetTriggerUnit()) == ScourgePlayers[0] then
		if IsUnitFogged(GetAttacker(), SentinelPlayers[1]) or IsUnitFogged(GetAttacker(), ScourgePlayers[1]) then
			call BEX(CreateFogModifierRadius(ScourgePlayers[1], FOG_OF_WAR_VISIBLE, GetUnitX(GetAttacker()), GetUnitY(GetAttacker()), 128, true, false), 1)
		endif
	endif
	return false
endfunction
function SEO takes nothing returns boolean
	local trigger t
	local group g
	local unit u
	call ExecuteFunc("PreloadNeutralCreeps")
	if GameHasObservers then
		set t = CreateTrigger()
		call TriggerRegisterPlayerUnitEvent(t, SentinelPlayers[0], EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER, null)
		call TriggerRegisterPlayerUnitEvent(t, ScourgePlayers[0], EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER, null)
		call TriggerAddCondition(t, Condition(function Q9O))
		set t = CreateTrigger()
		set g = AllocationGroup(62)
		call GroupEnumUnitsOfPlayer(g, SentinelPlayers[0], null)
		loop
			set u = FirstOfGroup(g)
		exitwhen u == null
			call GroupRemoveUnit(g, u)
			if GetUnitAcquireRange(u) != 0 then
				call TriggerRegisterUnitInRange(t, u, 600, null)
			endif
		endloop
		call DeallocateGroup(g)
		set g = AllocationGroup(63)
		call GroupEnumUnitsOfPlayer(g, ScourgePlayers[0], null)
		loop
			set u = FirstOfGroup(g)
		exitwhen u == null
			call GroupRemoveUnit(g, u)
			if GetUnitAcquireRange(u) != 0 and IsUnitType(u, UNIT_TYPE_STRUCTURE) then
				call TriggerRegisterUnitInRange(t, u, 600, null)
			endif
		endloop
		call DeallocateGroup(g)
		call TriggerAddCondition(t, Condition(function Q7O))
		set t = CreateTrigger()
		call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
		call TriggerAddCondition(t, Condition(function SVO))
	endif
	call DestroyTrigger(GetTriggeringTrigger())
	set t = null
	set g = null
	set u = null
	return false
endfunction
// 修正视野 向友军玩家开放视野
function SOO takes unit whichUnit returns nothing
	local integer i = 0
	loop
	exitwhen(i == 16)
		if IsUnitAlly(whichUnit, Player(i)) then
			call UnitShareVision(whichUnit, Player(i), true)
		endif
		set i = i + 1
	endloop
endfunction
function SRO takes nothing returns nothing
	call SOO(GetEnumUnit())
endfunction
function SIO takes nothing returns nothing
	local integer x
	local group g
	set x = 1
	loop
	exitwhen x > 5
		call SetPlayerAlliance(SentinelPlayers[0], SentinelPlayers[x], ALLIANCE_SHARED_VISION, false)
		call SetPlayerAlliance(ScourgePlayers[0], ScourgePlayers[x], ALLIANCE_SHARED_VISION, false)
		set x = x + 1
	endloop
	set g = AllocationGroup(64)
	call GroupEnumUnitsOfPlayer(g, SentinelPlayers[0], null)
	call ForGroup(g, function SRO)
	call DeallocateGroup(g)
	set g = AllocationGroup(65)
	call GroupEnumUnitsOfPlayer(g, ScourgePlayers[0], null)
	call ForGroup(g, function SRO)
	call DeallocateGroup(g)
	set g = null
endfunction
function SAO takes nothing returns nothing
	local integer x
	set x = 0
	loop
	exitwhen x > 5
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_SPELLS, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_VISION, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_CONTROL, false)
		call SetPlayerAlliance(SentinelPlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_ADVANCED_CONTROL, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_SPELLS, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_VISION, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_CONTROL, false)
		call SetPlayerAlliance(ScourgePlayers[x], NeutralCreepPlayer, ALLIANCE_SHARED_ADVANCED_CONTROL, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_SHARED_SPELLS, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_SHARED_VISION, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_SHARED_CONTROL, false)
		call SetPlayerAlliance(NeutralCreepPlayer, SentinelPlayers[x], ALLIANCE_SHARED_ADVANCED_CONTROL, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_SHARED_SPELLS, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_SHARED_VISION, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_SHARED_CONTROL, false)
		call SetPlayerAlliance(NeutralCreepPlayer, ScourgePlayers[x], ALLIANCE_SHARED_ADVANCED_CONTROL, false)
		set x = x + 1
	endloop
endfunction
function SNO takes nothing returns boolean
	return LWO(GetTriggerUnit())
endfunction
function SBO takes nothing returns nothing
	call SOO(GetTriggerUnit())
endfunction
// 如果有ob 则会注册一些触发器
function SCO takes nothing returns nothing
	local trigger t = null
	if not GameHasObservers then
		return
	endif
	call SIO()
	call SAO()
	set t = CreateTrigger()
	call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
	call TriggerAddCondition(t, Condition(function SNO))
	call TriggerAddAction(t, function SBO)
	set t = null
endfunction
function SDO takes nothing returns boolean
	local integer playerIndex = 1
	local integer i
	local unit trigUnit
	local integer SFO
	local integer SGO
	loop
	exitwhen playerIndex > 11
		set trigUnit = PlayerHeroes[playerIndex]
		if trigUnit != null and IsUnitDeath(trigUnit) == false and GetUnitTypeId(trigUnit) == PlayerHeroTypeId[playerIndex]and IsUnitHexed(trigUnit) == false then
			loop
				set i = GetRandomInt(1,108)
			exitwhen(IsUnitIdType(HeroListTypeId[i], UNIT_TYPE_MELEE_ATTACKER) and IsUnitIdType(PlayerHeroTypeId[playerIndex], UNIT_TYPE_MELEE_ATTACKER)) or(IsUnitIdType(HeroListTypeId[i], UNIT_TYPE_RANGED_ATTACKER) and IsUnitIdType(PlayerHeroTypeId[playerIndex], UNIT_TYPE_RANGED_ATTACKER))
			endloop
			call SaveInteger(HY, GetHandleId(LoadTriggerHandle(HY, GetHandleId(trigUnit),'0PAS')), 100, 1)
			call TriggerEvaluate(LoadTriggerHandle(HY, GetHandleId(trigUnit),'0PAS'))
			set SFO = REX(PlayerHeroTypeId[playerIndex])
			set SGO = REX(HeroListTypeId[i])
			call UnitAddAbility(trigUnit, SFO)
			call UnitRemoveAbility(trigUnit, SFO)
			call UnitAddAbility(trigUnit, SGO + 1)
			call UnitRemoveAbility(trigUnit, SGO + 1)
			set PlayerHeroTypeId[playerIndex] = HeroListTypeId[i]
		endif
		set playerIndex = playerIndex + 1
	endloop
	set trigUnit = null
	return false
endfunction
function ShowSkillsOnSelecting takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local player t = GetOwningPlayer(GetTriggerUnit())
	local integer i
	if p != t and JI[GetPlayerId(p)]and GetTriggerUnit() == PlayerHeroes[GetPlayerId(t)]and IsPlayerAlly(p, t) then
		set i = PlayerSkillIndices[GetPlayerId(t)* MAX_SKILL_SLOTS]
		call DisplayTimedTextToPlayer(p, 0, 0, 10, "|c00a0a0f8" + GetObjectName(HeroSkill_BaseId[i + 1]) + "|r level: |c00f8a0a0" + I2S(ZTE(GetTriggerUnit(), 1)) + "|r")
		call DisplayTimedTextToPlayer(p, 0, 0, 10, "|c00a0a0f8" + GetObjectName(HeroSkill_BaseId[i + 2]) + "|r level: |c00f8a0a0" + I2S(ZTE(GetTriggerUnit(), 2)) + "|r")
		call DisplayTimedTextToPlayer(p, 0, 0, 10, "|c00a0a0f8" + GetObjectName(HeroSkill_BaseId[i + 3]) + "|r level: |c00f8a0a0" + I2S(ZTE(GetTriggerUnit(), 3)) + "|r")
		call DisplayTimedTextToPlayer(p, 0, 0, 10, "|c00ff54f2" + GetObjectName(HeroSkill_BaseId[i + 4]) + "|r level: |c00f8a0a0" + I2S(ZTE(GetTriggerUnit(), 4)) + "|r")
		if ExtraSkillsCount > 0 then
			call DisplayTimedTextToPlayer(p, 0, 0, 10, "|c00a0a0f8" + GetObjectName(HeroSkill_BaseId[i + 5]) + "|r level: |c00f8a0a0" + I2S(ZTE(GetTriggerUnit(), 5)) + "|r")
			if (HeroSkill_BaseId[PlayerSkillIndices[GetPlayerId(p)* MAX_SKILL_SLOTS + 6]]> 0) then
				call DisplayTimedTextToPlayer(p, 0, 0, 10, "|c00ff54f2" + GetObjectName(HeroSkill_BaseId[i + 6]) + "|r level: |c00f8a0a0" + I2S(ZTE(GetTriggerUnit(), 6)) + "|r")
			endif
		endif
	endif
	if GetUnitTypeId(GetTriggerUnit())!='hfoo' and IsUnitEnemy(GetTriggerUnit(), p) and IsUnitVisibleToPlayer(GetTriggerUnit(), p) == false then
		if GetObjectName('TEST') == "L1ch" then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, "|c00ff0303可能的开图点击|r " + PlayerColorHex[GetPlayerId(p)] + PlayersName[GetPlayerId(p)] + "|r on " + GetUnitName(GetTriggerUnit()))
		endif
	endif
endfunction
function SLO takes nothing returns nothing
	call UnitRemoveAbility(GetChangingUnit(),'A44F')
endfunction
// ?死循环了
function SMO takes nothing returns nothing
	local integer i
	local integer T0V
	local integer TTV
	local player p
	local integer k = 1
	local integer te = 0
	loop
		set p = Player(k)
		set i = k
		if FP[i]== false and GetPlayerController(p) == MAP_CONTROL_USER and GetPlayerSlotState(p) == PLAYER_SLOT_STATE_PLAYING then
			loop
			exitwhen FP[i]
				// 似乎是遍历英雄池找到技能，失败就无限尝试 多了就字节码超限制
				if MainModeName =="sd" or MainModeName =="md" then
					loop
						set TTV = UIE(GetRandomInt(1, MAX_HERO_INDEX))
					exitwhen(DP[i * MAX_HERO_INDEX + TTV]and ZQ[TTV]== false)
					endloop
					set T0V =(TTV * 4)-4
					set T0V = T0V + GetRandomInt(1, 4)
					call SaveInteger(HY,'0REA','0PID', i)
					call SaveInteger(HY,'0REA','0SID', T0V)
					call SaveBoolean(HY,'0REA','000B', false)
					call ExecuteFunc("SPO")
				else
					loop
						set T0V =(GetRandomInt(1, MAX_HERO_INDEX * 4))
						set te = UIE((T0V + 3)/ 4)
					exitwhen ZQ[te]== false
					endloop
					call SaveInteger(HY,'0REA','0PID', i)
					call SaveInteger(HY,'0REA','0SID', T0V)
					call SaveBoolean(HY,'0REA','000B', false)
					call ExecuteFunc("SPO")
				endif
			endloop
		endif
		set k = k + 1
		if k == 6 then
			set k = 7
		endif
	exitwhen k > 11
	endloop
	call ExecuteFunc("SQO")
endfunction

#include "Map\\GamePlay\\ChatCommands\\Handlers\\_include"
#include "Map\\GamePlay\\Teams\\_include"
#include "Map\\GamePlay\\Controls\\AbilityHotkeys.j"
#include "Map\\GamePlay\\SkillDraft\\RandomHero.j"
#include "Map\\GamePlay\\SkillDraft\\RepickHero.j"
#include "Map\\GamePlay\\SkillDraft\\HeroSwap.j"



function VWR takes nothing returns nothing
	local integer i = 1
	local integer pid
	local boolean VYR
	local boolean Y1X
	local boolean U5V
	local player p
	local boolean VZR = not(M3 or IsGameEnd)
	local string s = ""
	local integer time
	local integer V_R
	local real N3X
	local unit u
	local integer V0R
	local integer k = 1
	local integer c = LoadInteger(HY, GetHandleId(GetExpiredTimer()), 0) + 1
	call SaveInteger(HY, GetHandleId(GetExpiredTimer()), 0, c)
	loop
		set i = 1
		loop
			set V_R = 0
			set s = "	"
			if k == 1 then
				set p = SentinelPlayers[i]
			else
				set p = ScourgePlayers[i]
			endif
			if IsPlayerPlaying(p) then
				set pid = GetPlayerId(p)
				set time = R2I(TimerGetRemaining(PS[pid]))
				set VYR = time > 0 and F4V[pid]and VZR
				if VYR then
					set s = s + "即将复活: " + I2S(time) + "|n"
					set V_R = 1
				endif
				if ModuloInteger(c, 2) == 1 then
					call Y9X(p)
				endif
				if HaveSavedHandle(OtherHashTable, GetHandleId(p),'COUR') and(LoadBoolean(OtherHashTable, GetHandleId(p),'UIds') or IsUnitDeath(LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR'))) then
					set V_R = 1
					set u = LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR')
					set V0R = GetPlayerId(GetOwningPlayer(u))
					set s = s + PlayerColorHex[V0R] + "信使|r: "
					if IsUnitDeath(u) then
						set s = s + "|c00ff0000死亡|r (" + I2S(R2I(GetGameTime()-LoadReal(HY, GetHandleId(u),'DEAD'))*-1) + "s)"
					else
						set s = s + LoadStr(OtherHashTable, GetHandleId(u),'ORDR')
					endif
				endif
				if V_R > 0 then
					call LeaderboardDisplay(F5V[pid], true)
					call LeaderboardSetLabel(F5V[pid], s)
					call PlayerSetLeaderboard(p, F5V[pid])
				elseif IsLeaderboardDisplayed(F5V[pid]) then
					call LeaderboardDisplay(F5V[pid], false)
				endif
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
		set k = k + 1
	exitwhen k > 2
	endloop
	set u = null
endfunction
function CreateLeaderboards takes nothing returns nothing
	local integer i = 1
	local integer pid
	local timer t = CreateTimer()
	call TimerStart(t, 1, true, function VWR)
	set t = null
	loop
		set pid = GetPlayerId(SentinelPlayers[i])
		set F5V[pid] = CreateLeaderboard()
		call PlayerSetLeaderboard(SentinelPlayers[i], F5V[pid])
		call LeaderboardDisplay(F5V[pid], false)
		call LeaderboardSetLabel(F5V[pid], "Default string")
		set pid = GetPlayerId(ScourgePlayers[i])
		set F5V[pid] = CreateLeaderboard()
		call PlayerSetLeaderboard(ScourgePlayers[i], F5V[pid])
		call LeaderboardDisplay(F5V[pid], false)
		call LeaderboardSetLabel(F5V[pid], "Default string")
		set i = i + 1
	exitwhen i > 5
	endloop
endfunction
function HeroGPS takes nothing returns nothing
	local integer i = 1
	local player p
	local integer pid
	local integer k = 0
	loop
		set k = 0
		set p = SentinelPlayers[i]
		if IsPlayerPlaying(p) then
			set pid = GetPlayerId(p)
			call StoreDrCacheData("LoD_HeroX_" + I2S(R2I(GetUnitX(PlayerHeroes[pid]))), pid)
			call StoreDrCacheData("LoD_HeroY_" + I2S(R2I(GetUnitY(PlayerHeroes[pid]))), pid)
		endif
		set p = ScourgePlayers[i]
		if IsPlayerPlaying(p) then
			set pid = GetPlayerId(p)
			call StoreDrCacheData("LoD_HeroX_" + I2S(R2I(GetUnitX(PlayerHeroes[pid]))), pid)
			call StoreDrCacheData("LoD_HeroY_" + I2S(R2I(GetUnitY(PlayerHeroes[pid]))), pid)
		endif
		set i = i + 1
	exitwhen i > 5
	endloop
endfunction
function EKR takes nothing returns boolean
	local integer i = 1
	local player p
	local real KGX =(GetGameTime())
	if GOV then
		loop
		exitwhen i > 5
			set p = SentinelPlayers[i]
			if IsPlayerPlaying(p) and(KGX -TQ[GetPlayerId(p)])> 300. and GRV[GetPlayerId(p)]== false then
				set GRV[GetPlayerId(p)] = true
				call DisplayTimedTextToAllPlayer(SentinelForce, 15, PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n05G') + " " + R2S((KGX -TQ[GetPlayerId(p)])/ 60) + " " + GetObjectName('N05F'))
				call DisplayTimedTextToAllPlayer(SentinelForce, 15, GetObjectName('n05O') + " |cff99ccff-kickafk " + I2S(GetPlayerId(p)) + " |r " + GetObjectName('n05P'))
				call DisplayTimedTextToAllPlayer(SentinelForce, 15, " ")
			endif
			set p = ScourgePlayers[i]
			if IsPlayerPlaying(p) and(KGX -TQ[GetPlayerId(p)])> 300. and GRV[GetPlayerId(p)]== false then
				set GRV[GetPlayerId(p)] = true
				call DisplayTimedTextToAllPlayer(ScourgeForce, 15, PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n05G') + " " + R2S((KGX -TQ[GetPlayerId(p)])/ 60) + " " + GetObjectName('N05F'))
				call DisplayTimedTextToAllPlayer(ScourgeForce, 15, GetObjectName('n05O') + " |cff99ccff-kickafk " + I2S(GetPlayerId(p)) + " |r " + GetObjectName('n05P'))
				call DisplayTimedTextToAllPlayer(ScourgeForce, 15, " ")
			endif
			set i = i + 1
		endloop
	endif
	set p = null
	return false
endfunction
function OnUnitOrderAttackItemDenied takes nothing returns boolean
	local unit    u = GetTriggerUnit()
	local player  p = GetOwningPlayer(u)
	local integer id = GetIssuedOrderId()
	local player  p2
	if p != SentinelPlayers[0]and p != ScourgePlayers[0] then
		set SQ[GetPlayerId(p)] = SQ[GetPlayerId(p)] + 1
		if id != 851983 then
			set TQ[GetPlayerId(p)] = GetGameTime()
			set GRV[GetPlayerId(p)] = false
		endif
		if (id == 851983 or id ==851971) and GetOrderTargetItem() != null then
			if id == 851983 or(id ==851971 and LoadBoolean(HY, GetHandleId(GetItemPlayer(GetOrderTargetItem())), 139)) then
				set p2 = GetItemPlayer(GetOrderTargetItem())
				if p2 != p and IsPlayerEnemy(p2, p) == false and IsPlayerOffline(p2) == false and IsPointInRegion(ShopBuyAreaRegion, GetItemX(GetOrderTargetItem()), GetItemY(GetOrderTargetItem())) then
					call DisableTrigger(GetTriggeringTrigger())
					call EXStopUnit(u)
					call InterfaceErrorForPlayer(p, GetObjectName('n0G7'))
					call EnableTrigger(GetTriggeringTrigger())
				endif
			endif
		endif
	endif
	set u = null
	return false
endfunction
function XZR takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer i = 1
	local player p
	loop
		set p = Player(i)
		if XD[i]== false then
			call DisplayTimedTextToPlayer(p, 0, 0, 15, "|c006699CC提示：你可以输入 -SP(-SPCD)来隐藏被动技能,技能仍然可被正常使用和升级）|r")
		endif
		set i = i + 1
	exitwhen i > 11
	endloop
	call DestroyTimer(t)
	set t = null
endfunction
function X_R takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer i = 1
	local player p
	loop
		set p = Player(i)
		if IsPlayersEnableSkillInfo[i]== false then
			call DisplayTimedTextToPlayer(p, 0, 0, 15, "|c006699CC提示：你可以输入 -SI 来查看队友技能|r")
		endif
		set i = i + 1
	exitwhen i > 11
	endloop
	call DestroyTimer(t)
	set t = null
endfunction
function X0R takes nothing returns nothing
	local trigger t
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .25, true)
	call TriggerAddCondition(t, Condition(function MRO))
	set NK = CreateTimer()
	if IsPickingHero then
		if MainModeName =="sd" then
			set N3 = KL +(ExtraSkillsCount * 30)
		elseif MainModeName =="md" then
			set N3 = LL +(ExtraSkillsCount * 30)
		elseif MainModeName =="ap" then
			set N3 = JL +(ExtraSkillsCount * 30)
		else
			set N3 = 90
		endif
		if Mode__RandomExtraAbilities then
			set N3 = N3 -(ExtraSkillsCount * 30)
		endif
	else
		if MainModeName =="rd"then
			set N3 = ML
		else
			set N3 = 90
		endif
	endif
	call TimerStart(NK, N3 + 1, false, function SMO)
	set Q3V[1] = false
	set Q3V[2] = false
	set Q3V[3] = false
	if Mode__AllRandom == false and Mode__RandomDraft == false then
		call ExecuteFunc("X1R")
	endif
	set t = null
endfunction
// 2次施法限制的技能
function X2R takes integer abilId returns boolean
	return abilId =='A0FW' or abilId =='A3OD' or abilId =='A0GP' or abilId =='A1EL' or abilId =='A2BE' or abilId =='A1S4' or abilId =='A020' or abilId =='A02Z'
endfunction
// 2次施法才行
function X3R takes unit u, integer abilId returns nothing
	local integer h = GetHandleId(u)
	local boolean b = LoadBoolean(ObjectHashTable, h, abilId)
	call SaveBoolean(ObjectHashTable, h, abilId, b == false)
endfunction
function X4R takes integer abilId returns boolean
	if X2R(abilId) then
		return LoadBoolean(ObjectHashTable, GetHandleId(GetTriggerUnit()), abilId)
	endif
	return true
endfunction
// 不可增删技能(物品技能+切换技能+0cd技能)
function X5R takes integer x returns boolean
	return x =='A3FJ' or x =='QM01' or x =='A0JT' or x =='A2TH' or x =='A0DI' or x =='A231' or x =='A1ZH' or x =='A1ZI' or x =='A1ZW' or x =='A28D' or x =='A2KG' or x =='A2K3' or x =='A2EA' or x =='A2K1' or x =='A2K4' or x =='A2K7' or x =='A06X' or x =='A0AQ' or x =='A14O' or x =='A0NE' or x =='A1C0' or x =='A418' or x =='A0K7' or x =='A1AC' or x =='A1QD' or x =='A0JL' or x =='AIpg' or x =='A11F' or x =='A0T9' or x =='A1T7' or x =='AIcy' or x =='A19M' or x =='A02O' or x =='A0FD' or x =='AChx' or x =='A1EW' or x =='A332' or x =='A2N1' or x =='A590' or x =='A591' or x =='A592' or x =='A593' or x =='A02Z' or x =='A0GC' or x =='A3UH' or x =='A3W8'
endfunction
// 无形技能。多个施法判定在英雄模块展开前共用。
function IsFormlessHeroSkill takes integer id returns boolean
	return id =='A40K' or id =='A40L' or id =='A40M' or id =='A40N' or id =='A590' or id =='A591' or id =='A592' or id =='A593'
endfunction
function X7R takes integer abilId returns boolean
	return abilId =='A02Z'
endfunction
function X8R takes integer abilId returns boolean
	return abilId != 0 and X4R(abilId) and IsAutocastOrb(abilId) == false and X5R(abilId) == false and LNX(abilId) == false and IsNotItemAbility(abilId) and not IsUnitWard(GetTriggerUnit()) and IsFormlessHeroSkill(abilId) == false and X7R(abilId) == false
endfunction

function X9R takes integer playerIndex, integer abilityId returns boolean
	local integer SQV
	if abilityId == 0 then
		return false
	endif
	// 如果 存了不能多重 并且另外个不能多重? 是攻击特效技能 是物品技能 那就返回
	if LoadBoolean(AbilityDataHashTable,'MCRS', abilityId) or X5R(abilityId) or IsAutocastOrb(abilityId) or not IsNotItemAbility(abilityId) or IsFormlessHeroSkill(abilityId) then
		return false
	endif
	set SQV = ZME(playerIndex, abilityId)
	if SQV != 0 then
		// 如果是变身 或者 灼热之箭类技能 就返回
		if CheckSkillOrderIdByIndex(SQV,-1, "metamorphosis", null) then
			return false
		elseif CheckSkillOrderIdByIndex(SQV,-1, "arrows", null) then
			return false
		endif
	endif
	return true
endfunction
function OER takes integer abilId returns boolean
	return IsAutocastOrb(abilId) == false and X5R(abilId) == false and LNX(abilId) == false and IsNotItemAbility(abilId) and IsFormlessHeroSkill(abilId) == false
endfunction
function OVR takes integer id returns boolean
	return id =='A2T5' or id =='A2TJ' or id =='A2QI' or id =='A43J' or id =='A1A1' or id =='A1B3' or id =='A0QR' or id =='A1DP' or id =='A461' or id =='A46H' or id =='A46J'
endfunction
// 可以触发特效的技能id
function OXR takes integer si returns boolean
	// 硬编码了 风暴双雄 嚎叫 科多4个技能
	return OVR(si) == false and X5R(si) == false and LNX(si) == false and IsNotItemAbility(si) and si !='A2M0' and si !='A32G' and si !='A32E' and si !='A32C' and si !='A32A' and si !='A0ZF'
endfunction
function OOR takes nothing returns nothing
	local integer     playerIndex
	local integer     hn
	local integer     xx
	local integer     skillIndex
	local integer     passiveIndex
	local integer     scepterUpgradeIndex
	local SubAbility  sb
	local integer     count
	local integer     i
	local ToggleSkill toggleSkillIndex

	set playerIndex = 0
	if not IsPlayerObserverEx(LocalPlayer) then
		call ClearSelection()
	endif
	loop
		if not IsPlayerObserverEx(Player(playerIndex)) then
			// call ShowAbilityCd_Actions(Player(playerIndex), true)
			call Q_X(Player(playerIndex), true)
			call B4X(Player(playerIndex))
			call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "|cff99ccff" + " " + "你的技能:" + "|r")
			set xx = 1
			loop
				set skillIndex = PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]

				if skillIndex != 0 then
					// 直接在此预读技能
					call PreloadAbilityById(HeroSkill_BaseId[skillIndex])
					// 神杖
					set scepterUpgradeIndex = GetScepterUpgradeIndexById(HeroSkill_BaseId[skillIndex])
					if scepterUpgradeIndex > 0 then
						call PreloadAbilityById(ScepterUpgrade_UpgradedId[scepterUpgradeIndex])
					endif
					// 被动技能
					set passiveIndex = GetPassiveSkillIndexByLearnedId(HeroSkill_BaseId[skillIndex])
					if passiveIndex > 0 then
						call PreloadAbilityById(PassiveSkill_Show[passiveIndex])
					endif
					// 切换形技能
					set toggleSkillIndex = ToggleSkill.GetIndexById(HeroSkill_BaseId[skillIndex])
					if toggleSkillIndex > 0 then
						call PreloadAbilityById(toggleSkillIndex.GetAlternateId())
					endif
					// 子技能
					set count = GetSkillSubAbilityCountByIndex(skillIndex)
					if count > 0 then
						set i = 1
						loop
							exitwhen i > count
							set sb  = GetSkillSubAbilityByIndex(skillIndex, i)
							loop
								call PreloadAbilityById(sb.abilityId)
								set sb = sb.next
								exitwhen sb == 0
							endloop
							set i = i + 1
						endloop
					endif

					if skillIndex > 600 then
						call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "	" + GetObjectName(HeroSkill_BaseId[skillIndex]) + "|cffffcc00" + " (" + "Invoker" + ")" + "|r")
					else
						if xx == 4 or xx == 6 then
							call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "	" + "|c00ff0303" + GetObjectName(HeroSkill_BaseId[skillIndex]) + "|r" + "|cffffcc00" + " (" + GetObjectName(HeroListTypeId[(skillIndex + 3)/ 4]) + ")" + "|r")
						else
							call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "	" + GetObjectName(HeroSkill_BaseId[skillIndex]) + "|cffffcc00" + " (" + GetObjectName(HeroListTypeId[(skillIndex + 3)/ 4]) + ")" + "|r")
						endif
					endif
				endif

				set xx = xx + 1
				exitwhen xx > 4 + ExtraSkillsCount
			endloop
			if PP[playerIndex]== 1 then
				call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, " ")
				call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "|c00FF0000[LoD]|r|c006699CC" + " " + "你只能选择近战英雄." + "|r")
			elseif PP[playerIndex]== 2 then
				call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, " ")
				call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "|c00FF0000[LoD]|r|c006699CC" + " " + "你只能选择远程英雄." + "|r")
			endif
			call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, " ")
			call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, " ")
			call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, "|cff99ccff" + "你现在能选择英雄模型了." + "|r")
			call DisplayTimedTextToPlayer(Player(playerIndex), 0, 0, 15, " ")
			call IRX(Player(playerIndex), "Sound\\Interface\\Rescue.wav")
			call SuspendTimeOfDay(false)
			set hn = 1
			call ZFO(Player(playerIndex), PP[playerIndex])
		endif
		set playerIndex = playerIndex + 1
	exitwhen playerIndex > 11
	endloop
endfunction

function OAR takes nothing returns nothing
	call DestroyTimer(GetExpiredTimer())
	set WN = true
endfunction
function ONR takes nothing returns nothing
	local unit u
	set WN = true
	set u = CreateUnit(Player(15),'uC74',-7360  -128,-6388, 270)
	call SetUnitVertexColor(u, 255, 100, 0, 255)
	set u = CreateUnit(Player(15),'uC74', 6724, 6592, 270)
	call SetUnitVertexColor(u, 255, 100, 0, 255)
	set u = null
endfunction
function OBR takes nothing returns nothing
	set Z3 = true
endfunction

function fnDoubleClickSpellTips takes nothing returns nothing
	local timer t = GetExpiredTimer()
	// 没有启用双击施法 并且不是裁判才发
	if not PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST) and not IsPlayerObserverEx(LocalPlayer) then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|c006699CC提示：你可以输入 -dch来开启双击对己施法(仅适用于游戏内的快捷键)|r")
	endif
	call DestroyTimer(t)
	set t = null
endfunction

function OCR takes nothing returns nothing
	if Mode__FiveSkills or Mode__SixSkills then
		call TimerStart(CreateTimer(), 20 +180, false, function XZR)
	endif
	call TimerStart(CreateTimer(), 20 + 300, false, function X_R)
	call TimerStart(CreateTimer(), 20 + 420, false, function fnDoubleClickSpellTips)
	call TimerStart(CreateTimer(), 15, false, function OBR)
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|c00FF0000原图作者:  DracoL1ch & ResQ|r")
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|c006699CC汉化作者:  紫心芥蓝|r")
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|c006699CC感谢贴吧汉化组|r")
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|c006699CC修改者：vcccv|r")
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, " ")
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|cFFFF8000OMG ay|r")
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "|c006699CCtieba.baidu.com/omgay|r")
	call TimerStart(CreateTimer(), 20 +180, false, function OAR)
endfunction
function InitShopItemCooldown takes nothing returns nothing
	// 游戏开始时添加经验书
	call StartSellUnitCooldown(SentinelPigKing, ItemSellDummyId[Item_TomeOfKnowledge], -1000. + 60 * 10. + GetGameTime())
	call StartSellUnitCooldown(ScourgePigKing , ItemSellDummyId[Item_TomeOfKnowledge], -1000. + 60 * 10. + GetGameTime())
endfunction
function OFR takes nothing returns boolean
	return GetUnitTypeId(GetFilterUnit())=='n00C' or GetUnitTypeId(GetFilterUnit())=='ntav'
endfunction
function OGR takes nothing returns nothing
	call ShowUnit(GetEnumUnit(), true)
endfunction
function OHR takes nothing returns nothing
	call ShowUnit(GetEnumUnit(), false)
endfunction
function OJR takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local group g = LoadGroupHandle(HY, h, 0)
	call ForGroup(g, function OGR)
	call DeallocateGroup(g)
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set g = null
	set t = null
endfunction
function OKR takes integer pid returns nothing
	local timer t = CreateTimer()
	local group g = AllocationGroup(111)
	call TimerStart(t, 4, false, function OJR)
	call GroupEnumUnitsOfPlayer(g, Player(pid), Condition(function OFR))
	call ForGroup(g, function OHR)
	call SaveGroupHandle(HY, GetHandleId(t), 0, g)
	set g = null
	set t = null
endfunction
function SQO takes nothing returns nothing
	local trigger t
	local integer playerIndex
	local timer OLR
	if Mode__RandomDraft then
		return
	endif
	set playerIndex = 0
	if TimerGetRemaining(NK)> 0 then
		loop
			if T6E(playerIndex) then
				if not(FP[playerIndex]) then
					return
				endif
			endif
			set playerIndex = playerIndex + 1
		exitwhen playerIndex > 12
		endloop
	endif
	set GP = true
	set playerIndex = 0
	loop
		if T6E(playerIndex) then
			call KillPlayerAllZoneIndicator(Player(playerIndex))
			call YCE(Player(playerIndex))
			call HeroSkillInitializerByPlayerId(playerIndex)
		endif
		if bj_isSinglePlayer == false then
			call OKR(playerIndex)
		endif
		call FlushChildHashtable(HY, GetHandleId(PickSkillDummyUnit[playerIndex]))
		call RemoveUnit(PickSkillDummyUnit[playerIndex])
		set playerIndex = playerIndex + 1
	exitwhen playerIndex > 12
	endloop
	call PanCameraToTimed(-6990., 6840., .0)
	call RemoveUnit(HR)
	call RemoveUnit(JR)
	call RemoveUnit(KR)
	call RemoveUnit(LR)
	call RemoveUnit(IR)

	call DestroyMultiboard(JP)
	call MultiboardDisplay(MainMultiboard, true)
	set BJ_Multiboard = MainMultiboard
	call AddUnitToStock(ScourgeTombOfRelics,'h02C', 2, 4)	//游戏开始时添加贩卖
	call AddUnitToStock(SentinelAncientOfWonders,'h02C', 2, 4)

	call InitShopItemCooldown()
	call ClearSelection()
	set IsPickingHero = false
	call DestroyTimer(NK)
	set NK = CreateTimer()
	call TimerStart(NK, 90 + 1, false, null)
	set OLR = CreateTimer()
	call TimerStart(OLR, 70, false, function OCR)
	if Mode__FastNeutrals then
		call SpawnAllNeutralCreepsAction()
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 30, false)
		call TriggerRegisterTimerEvent(t, 90, false)
		call TriggerAddCondition(t, Condition(function SpawnAllNeutralCreepsAction))
		set t = null
	endif
	call EnableTrigger(hChooseHeroTrigger)
	set OLR = null
	call ExecuteFunc("OOR")
endfunction

// 全部随机
function Q7X takes nothing returns nothing
	local unit u = LoadUnitHandle(HY,'hRUT', 1)
	local integer playerIndex = GetPlayerId(GetOwningPlayer(u))
	local integer ZKE
	local integer i = 0
	local integer te
	set PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 1] = SKILL_INDEX_SUMMON_SPIRIT_BEAR//LoadInteger(HY,'hRUT', 2)
	set PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 2] = LoadInteger(HY,'hRUT', 3)
	set PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 3] = LoadInteger(HY,'hRUT', 4)
	set PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 4] = LoadInteger(HY,'hRUT', 5)
	set PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 5] = LoadInteger(HY,'hRUT', 6)
	set PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 6] = LoadInteger(HY,'hRUT', 7)
	set IP[playerIndex * 2 + 1] = LoadInteger(HY,'hRUT', 8)
	set IP[playerIndex * 2 + 2] = LoadInteger(HY,'hRUT', 9)
	loop
		set ZKE =(GetRandomInt(1, MAX_HERO_INDEX * 4))
		if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) then
			if not CheckSkillOrderIdByIndex(ZKE,-1, "range only", null) then
				call SaveInteger(HY,'0REA','0PID', playerIndex)
				call SaveInteger(HY,'0REA','0SID', ZKE)
				call SaveBoolean(HY,'0REA','000B', false)
				call ExecuteFunc("SPO")
			endif
		else
			if not CheckSkillOrderIdByIndex(ZKE,-1, "melee only", null) then
				call SaveInteger(HY,'0REA','0PID', playerIndex)
				call SaveInteger(HY,'0REA','0SID', ZKE)
				call SaveBoolean(HY,'0REA','000B', false)
				call ExecuteFunc("SPO")
			endif
		endif
		set i = i + 1
	exitwhen FP[playerIndex]
	endloop
	if not FP[playerIndex] then
		call SaveInteger(HY,'hRUT', 2, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 1])
		call SaveInteger(HY,'hRUT', 3, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 2])
		call SaveInteger(HY,'hRUT', 4, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 3])
		call SaveInteger(HY,'hRUT', 5, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 4])
		call SaveInteger(HY,'hRUT', 6, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 5])
		call SaveInteger(HY,'hRUT', 7, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 6])
		call SaveInteger(HY,'hRUT', 8, IP[playerIndex * 2 + 1])
		call SaveInteger(HY,'hRUT', 9, IP[playerIndex * 2 + 2])
		call ExecuteFunc("Q7X")
	endif
	call FlushChildHashtable(HY,'hRUT')
	call AddHeroSkills(u, Player(playerIndex))
	call HeroSkillInitializerByPlayerId(playerIndex)
	set FP[playerIndex] = false
	set u = null
endfunction
function MIO takes nothing returns nothing
	local integer ZKE
	local integer UXO
	local integer playerIndex
	local integer te
	set playerIndex = 0
	loop
		if T6E(playerIndex) then
			loop
			exitwhen FP[playerIndex]
				if MainModeName =="sd" or MainModeName =="md" then
					loop
						set UXO = UIE(GetRandomInt(1, MAX_HERO_INDEX))
					exitwhen(DP[playerIndex * MAX_HERO_INDEX + UXO]and ZQ[UXO]== false)
					endloop
					set ZKE =(UXO * 4)-4
					set ZKE = ZKE + GetRandomInt(1, 4)
					call SaveInteger(HY,'0REA','0PID', playerIndex)
					call SaveInteger(HY,'0REA','0SID', ZKE)
					call SaveBoolean(HY,'0REA','000B', false)
					call ExecuteFunc("SPO")
				else
					loop
						set ZKE =(GetRandomInt(1, MAX_HERO_INDEX * 4))
						set te = UIE((ZKE + 3)/ 4)
					exitwhen(ZQ[te]== false and GetPlayerTechMaxAllowed(GetTriggerPlayer(), HeroListTypeId[te])> 0)
					endloop
					call SaveInteger(HY,'0REA','0PID', playerIndex)
					call SaveInteger(HY,'0REA','0SID', ZKE)
					call SaveBoolean(HY,'0REA','000B', false)
					call ExecuteFunc("SPO")
				endif
			endloop
			call SQO()
		endif
		set playerIndex = playerIndex + 1
	exitwhen playerIndex > 12
	endloop
endfunction
function RIR takes integer pid, integer skillIndex returns boolean
	local integer xx
	local integer YTE
	local integer sn
	local integer V0R
	local integer unitTypeId = GetUnitPointValueByType(HeroListTypeId[skillIndex / 4])
	set sn = R2I((I2R(skillIndex) + 3.)/ 4.)
	set sn = skillIndex -((sn -1)* 4)
	if Mode__RandomExtraAbilities then
		if PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 5]== skillIndex and ExtraSkillsCount >= 1 then
			call DisplayLoDWarningForPlayer(Player(pid), true, "你不能在\"额外随机技能\"模式下移除该技能.")
			return false
		endif
		if PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 6]== skillIndex and ExtraSkillsCount >= 2 then
			call DisplayLoDWarningForPlayer(Player(pid), true, "你不能在\"额外随机技能\"模式下移除该技能.")
			return false
		endif
	endif
	set xx = 1
	loop
		if (PlayerSkillIndices[pid * MAX_SKILL_SLOTS + xx]== skillIndex) then
			set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + xx] = 0
			call OMR(pid, xx, 0)
		exitwhen true
		endif
		set xx = xx + 1
	exitwhen xx > 4 + ExtraSkillsCount
	endloop
	set PP[pid] = 0
	set xx = 1
	loop
		if CheckSkillOrderIdByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + xx],-1, "melee only", null) then
			set PP[pid] = 1
		exitwhen true
		elseif CheckSkillOrderIdByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + xx],-1, "range only", null) then
			set PP[pid] = 2
		exitwhen true
		endif
		set xx = xx + 1
	exitwhen xx > 4 + ExtraSkillsCount
	endloop
	if GetUnitAbilityLevel(PickSkillDummyUnit[pid],'Z004'-1 + sn)> 0 then
		call UnitRemoveAbility(PickSkillDummyUnit[pid],('Z004'-1) + sn)
		call UnitAddAbility(PickSkillDummyUnit[pid],('Z000'-1) + sn)
	endif
	if Mode__OneSkill then
		set xx = 0
		loop
			if IsPlayerSentinel(Player(pid)) then
				set V0R = GetPlayerId(SentinelPlayers[xx])
			else
				set V0R = GetPlayerId(ScourgePlayers[xx])
			endif
			if LoadBoolean(HY, GetHandleId(Player(V0R)), unitTypeId) then
				if GetUnitAbilityLevel(PickSkillDummyUnit[V0R], HeroSkill_BaseId[skillIndex])> 0 then
					call UnitRemoveAbility(PickSkillDummyUnit[V0R],('Z010'-1) + sn)
					call UnitAddAbility(PickSkillDummyUnit[V0R],('Z000'-1) + sn)
				endif
			endif
			set xx = xx + 1
		exitwhen xx > 5
		endloop
		if IsPlayerSentinel(Player(pid)) then
			set YTE = 1
		else
			set YTE = 2
		endif
		if XP[YTE * OP + skillIndex]== pid then
			set XP[YTE * OP + skillIndex] = 0
		endif
	endif
	return true
endfunction

#include "Map\\GamePlay\\SkillDraft\\DraftCommands.j"

function Reset_Ability takes nothing returns nothing
	call reset_choice(TempPlayer, true)
endfunction
function RNR takes nothing returns boolean
	if GetUnitTypeId(GetFilterUnit())=='n00C' or GetUnitTypeId(GetFilterUnit())=='ntav' then
		call ShowUnit(GetFilterUnit(), true)
		call KillUnit(GetFilterUnit())
	endif
	return false
endfunction
function RBR takes nothing returns nothing
	local integer playerIndex = GetPlayerId(GetTriggerPlayer())
	local integer xx
	local group g = AllocationGroup(112)
	if not(GP) and MainModeName != "ar" then
		set xx = 1
		loop
			call RIR(playerIndex, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx])
			set xx = xx + 1
		exitwhen xx > 4 + ExtraSkillsCount
		endloop
	endif
	call GroupEnumUnitsOfPlayer(g, GetTriggerPlayer(), Condition(function RNR))
	call DeallocateGroup(g)
	set g = null
endfunction
function RCR takes nothing returns nothing
	local integer playerIndex = GetPlayerId(GetOwningPlayer(GetSpellAbilityUnit()))
	local integer index =(PlayerNowPackedHeroIndex[playerIndex]* 4)-4
	local integer sn
	if GetSpellAbilityId()=='Z004' then
		set index = index + 1
		set sn = 1
	elseif GetSpellAbilityId()=='Z005' then
		set index = index + 2
		set sn = 2
	elseif GetSpellAbilityId()=='Z006' then
		set index = index + 3
		set sn = 3
	elseif GetSpellAbilityId()=='Z007' then
		set index = index + 4
		set sn = 4
	else
		return
	endif
	if RIR(playerIndex, index) then
		set FP[playerIndex] = false
	endif
endfunction

// 创建酒馆和添加英雄
function RGR takes player p, integer iHeroTypeId, integer i2 returns nothing
	local integer h = GetHandleId(p)
	local integer c = LoadInteger(OtherHashTable, h, 32)
	// 十个英雄一个酒馆
	local integer i = R2I(c / 10)
	local integer RJR = 32 + i
	local real x = -7400 + i * 192
	local real y = 7128 -192 *(ModuloInteger(GetPlayerId(p)-1, 6))
	local integer h2
	local unit u = null
	local integer j = 1
	if p == Player(12) then
		return
	endif
	if Mode__ShufflePlayers then
		loop
		exitwhen j > 5
			if SentinelPlayers[j]== p or ScourgePlayers[j]== p then
				set y = 7128 -192 *(j -1)
			endif
			set j = j + 1
		endloop
	endif
	if i == 2 then
		set x = x + 16
	endif
	if not HaveSavedHandle(OtherHashTable, h, RJR) then
		set u = CreateUnit(p,'ntav', x, y, 270)
		// 自己的酒馆大一点无可厚非吧
		if LocalPlayer!= p then
			call SetUnitScale(u, .3, .3, .3)
		endif
		call SaveUnitHandle(OtherHashTable, h, RJR, u)
		// 选中第一个酒馆
		if c == 0 then
			call SelectUnitForPlayerSingle(u, p)
		endif
		set h2 = GetHandleId(u)
		// 光圈
		call SaveUnitHandle(HY, h2, RJR, CreateUnit(p,'n12C', x, y, 0))
		// 异步光圈颜色 只有自己能看见
		if LocalPlayer!= p then
			call SetUnitVertexColor(LoadUnitHandle(HY, h2, RJR), 0, 0, 0, 0)
		endif
		set u = null
	endif
	call AddUnitToStock(LoadUnitHandle(OtherHashTable, h, RJR), iHeroTypeId, 1, 1)
	call SaveInteger(OtherHashTable, h, 32, c + 1)
	call SetPlayerTechMaxAllowed(p, iHeroTypeId, 999)
	call SaveBoolean(HY, h, iHeroTypeId, true)
	call SaveInteger(HY, h,'hrpl'+ c, iHeroTypeId)
	call SaveInteger(HY, h,'bapl'+ c, i2)
endfunction
function RKR takes nothing returns nothing
	local integer playerIndex = 0
	local integer i = 1
	local integer j
	local integer n
	local integer f
	local integer WOV = MAX_HERO_INDEX
	local boolean RLR = true
	if Mode__AllAgility then
		loop
			set QP[i] = V_V[i]
			set i = i + 1
		exitwhen V_V[i]== 0
		endloop
	elseif Mode__AllIntelligence then
		loop
			set QP[i] = V3V[i]
			set i = i + 1
		exitwhen V3V[i]== 0
		endloop
	elseif Mode__AllStrength then
		loop
			set QP[i] = V1V[i]
			set i = i + 1
		exitwhen V1V[i]== 0
		endloop
	else
		loop
			set QP[i] = i
			set i = i + 1
		exitwhen i > MAX_HERO_INDEX
		endloop
		set RLR = false
	endif
	set WV = i -1
	set WOV = WV * 4
	set i = 1
	loop
		set j = GetRandomInt(1, WV)
		set n = GetRandomInt(1, WV)
		if j != n then
			set f = QP[j]
			set QP[j] = QP[n]
			set QP[n] = f
		endif
		set i = i + 1
	exitwhen i > WOV
	endloop
	set UV = RLR == false and(Mode__Draft20 == false or Mode__MirrorDraft) and Mode__Draft30 == false and Mode__Draft40 == false and Mode__Draft50 == false
	if RLR == false then
		return
	endif
	set i = 1
	loop
		set QP[i] = TVE(QP[i])
		set i = i + 1
	exitwhen QP[i]== 0
	endloop
endfunction
function RMR takes integer playerIndex, integer i returns boolean
	local boolean b = false
	set b = DP[GetPlayerId(SentinelPlayers[1])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(SentinelPlayers[2])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(SentinelPlayers[3])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(SentinelPlayers[4])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(SentinelPlayers[5])* MAX_HERO_INDEX + i]== false
	set b = b and(DP[GetPlayerId(ScourgePlayers[1])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(ScourgePlayers[2])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(ScourgePlayers[3])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(ScourgePlayers[4])* MAX_HERO_INDEX + i]== false and DP[GetPlayerId(ScourgePlayers[5])* MAX_HERO_INDEX + i]== false)
	return b
endfunction

// 给玩家分配酒馆
function RPR takes integer iPlayerId, boolean RQR returns nothing
	local integer i
	local integer c = 10 + BP
	if c <= LoadInteger(HY, iPlayerId,'sdcn') then
		return
	endif
	loop
		set i = GetRandomInt(1, WV)
		if UV then
		exitwhen not DP[iPlayerId * MAX_HERO_INDEX + QP[i]] and RMR(iPlayerId, QP[i])
		else
		exitwhen not DP[iPlayerId * MAX_HERO_INDEX + QP[i]]
		endif
	exitwhen WV < c
	endloop
	if DP[iPlayerId * MAX_HERO_INDEX + QP[i]]== false then
		call RGR(Player(iPlayerId), HeroListTypeId[QP[i]], QP[i])
		set DP[iPlayerId * MAX_HERO_INDEX + QP[i]] = true
		if RQR then
			call RGR(Player(iPlayerId + 6), HeroListTypeId[QP[i]], QP[i])
			set DP[(iPlayerId + 6)* MAX_HERO_INDEX + QP[i]] = true
		endif
	endif
	call SaveInteger(HY, iPlayerId,'sdcn', LoadInteger(HY, iPlayerId,'sdcn') + 1)
endfunction

// 给玩家分配酒馆 专门给MD模式的
function InitBarAndHeroByMDMode takes integer iTeamIndex, boolean bIsSentinelPlayer returns nothing
	local integer i
	local integer c = 10 + BP
	local integer iPlayerIndex// = GetPlayerId(SentinelPlayers[iTeamIndex])
	if bIsSentinelPlayer then
		set iPlayerIndex = GetPlayerId(SentinelPlayers[iTeamIndex])
	else
		set iPlayerIndex = GetPlayerId(ScourgePlayers[iTeamIndex])
	endif
	if c <= LoadInteger(HY, iTeamIndex,'sdcn') then
		return
	endif
	loop
		set i = GetRandomInt(1, WV)
		if UV then
		exitwhen not DP[iPlayerIndex * MAX_HERO_INDEX + QP[i]] and RMR(iPlayerIndex, QP[i])
		else
		exitwhen not DP[iPlayerIndex * MAX_HERO_INDEX + QP[i]]
		endif
	exitwhen WV < c
	endloop
	if not DP[iPlayerIndex * MAX_HERO_INDEX + QP[i]] then
		call RGR(Player(iPlayerIndex), HeroListTypeId[QP[i]], QP[i])
		set DP[iPlayerIndex * MAX_HERO_INDEX + QP[i]] = true
		// 如果是近卫军团 就给天灾军团也弄一个
		if bIsSentinelPlayer and IsPlayerPlaying(ScourgePlayers[iTeamIndex]) then
			call RGR(ScourgePlayers[iTeamIndex], HeroListTypeId[QP[i]], QP[i])
			set DP[(GetPlayerId(ScourgePlayers[iTeamIndex]))* MAX_HERO_INDEX + QP[i]] = true
		endif
	endif
	call SaveInteger(HY, iTeamIndex,'sdcn', LoadInteger(HY, iTeamIndex,'sdcn') + 1)
endfunction

// 近卫SentinelPlayers[] 天灾ScourgePlayers[]
function RSR takes integer iTeamIndex, integer i returns nothing
	// 如果是近卫或天灾就返回
	if iTeamIndex == 0 or iTeamIndex == 6 or i == 0 then
		return
	endif
	if not IsPlayerPlaying(SentinelPlayers[iTeamIndex]) then
		// 如果 近卫没玩家 天灾有玩家
		if IsPlayerPlaying(ScourgePlayers[iTeamIndex]) then
			call InitBarAndHeroByMDMode(iTeamIndex, false)
			//if i == 1 then
			//	call BJDebugMsg("天灾存在玩家"+I2S(iTeamIndex))
			//endif
			// 如果两边没有玩家就返回
			return
		endif
	else
		// 那么就是近卫有玩家的情况
		call InitBarAndHeroByMDMode(iTeamIndex, true)
		//if i == 1 then
		//	call BJDebugMsg("近卫天灾存在玩家"+I2S(iTeamIndex))
		//endif
	endif
endfunction

function RemoveAllPickTavern takes nothing returns nothing
	call RemoveUnit(EVV)
	call RemoveUnit(EEV)
	call RemoveUnit(EXV)
	call RemoveUnit(EOV)
	call RemoveUnit(ERV)
	call RemoveUnit(EIV)
	call RemoveUnit(EAV)
	call RemoveUnit(ENV)
	call RemoveUnit(EBV)
	call RemoveUnit(ECV)
	call RemoveUnit(EDV)
	call RemoveUnit(EFV)
endfunction
// MD初始化酒馆
function RWR takes nothing returns nothing
	local integer i
	local integer iPlayerIndex = 1
	local integer c = 10 + BP
	loop
		set i = 1
		loop
			call RSR(iPlayerIndex, i)
			set i = i + 1
		exitwhen(i > c)
		endloop
		set iPlayerIndex = iPlayerIndex + 1
	exitwhen iPlayerIndex > 5
	endloop
endfunction
// MD初始化
function RYR takes nothing returns nothing
	call RemoveAllPickTavern()
	call RKR()
	call ExecuteFunc("RWR")
	call ExecuteFunc("QUX")
	call PanCameraToTimed(-7008., 6816., .0)
endfunction

function R7R takes integer iPlayerIndex, integer i returns nothing
	// 如果是近卫或天灾就拉倒
	if iPlayerIndex == 0 or iPlayerIndex == 6 or i == 0 then
		return
	endif
	// 玩家不存在也拉倒 并且没有玩家名字等于"df" (不知道什么鬼 也许是俄国作者想要和谐玩家) 2025年2月2日17:01:46 现在我猜是RGC平台主机名
	if not IsPlayerPlaying(Player(iPlayerIndex)) and not TEST_MODE then
		return
	endif
	call RPR(iPlayerIndex, false)
endfunction
// SD初始化酒馆
function R8R takes nothing returns nothing
	local integer iPlayerIndex = 0
	local integer i
	local integer c = 10 + BP
	loop
		set i = 1
		loop
			call R7R(iPlayerIndex, i)
			set i = i + 1
		exitwhen(i > c)
		endloop
		set iPlayerIndex = iPlayerIndex + 1
		if iPlayerIndex == 6 then
			set iPlayerIndex = 7
		endif
	exitwhen(iPlayerIndex > 11)
	endloop
endfunction
// SD初始化
function R9R takes nothing returns nothing
	call RemoveAllPickTavern()
	call RKR()
	call ExecuteFunc("R8R")
	call ExecuteFunc("QUX")
	call PanCameraToTimed(-7008., 6816., .0)
endfunction
function SPO takes nothing returns nothing
	local integer playerIndex = LoadInteger(HY,'0REA','0PID')
	local integer ZKE = LoadInteger(HY,'0REA','0SID')
	local boolean expression = LoadBoolean(HY,'0REA','000B')
	call SkillDraftOnPlayerPickSkill(ZKE, playerIndex, expression)
endfunction
function IVR takes nothing returns nothing
	local integer playerIndex = 0
	local integer ZKE = 0
	local integer UXO = 0
	set playerIndex = 1
	loop
		if T6E(playerIndex) then
			if ExtraSkillsCount >= 1 then
				loop
					if MainModeName =="sd" or MainModeName =="md" then
						loop
							set UXO = UIE(GetRandomInt(1, MAX_HERO_INDEX))
						exitwhen DP[playerIndex * MAX_HERO_INDEX + UXO]and ZQ[UXO]== false
						endloop
						set UXO = QP[UXO]
					else
						loop
							set UXO = UIE(GetRandomInt(1, MAX_HERO_INDEX))
						exitwhen(ZQ[UXO]== false and GetPlayerTechMaxAllowed(Player(playerIndex), HeroListTypeId[UXO -1])> 0)
						endloop
					endif
					set ZKE =(UXO -1)* 4
					set ZKE = ZKE + GetRandomInt(1, 3)
					call SaveInteger(HY,'0REA','0PID', playerIndex)
					call SaveInteger(HY,'0REA','0SID', ZKE)
					call SaveBoolean(HY,'0REA','000B', false)
					call ExecuteFunc("SPO")
				exitwhen PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 5]!= 0
				endloop
			endif
			if ExtraSkillsCount >= 2 then
				loop
					if MainModeName =="sd" or MainModeName =="md" then
						loop
							set UXO = UIE(GetRandomInt(1, MAX_HERO_INDEX))
						exitwhen DP[playerIndex * MAX_HERO_INDEX + UXO]and ZQ[UXO]== false
						endloop
						set UXO = QP[UXO]
					else
						loop
							set UXO = UIE(GetRandomInt(1, MAX_HERO_INDEX))
						exitwhen(ZQ[UXO]== false and GetPlayerTechMaxAllowed(Player(playerIndex), HeroListTypeId[UXO])> 0)
						endloop
					endif
					set ZKE =(UXO -1)* 4 + 4
					call SaveInteger(HY,'0REA','0PID', playerIndex)
					call SaveInteger(HY,'0REA','0SID', ZKE)
					call SaveBoolean(HY,'0REA','000B', false)
					call ExecuteFunc("SPO")
				exitwhen PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 6]!= 0
				endloop
			endif
		endif
		set playerIndex = playerIndex + 1
		if playerIndex == 6 then
			set playerIndex = 7
		endif
	exitwhen(playerIndex > 12)
	endloop
endfunction
function IER takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local image im
	local integer timeout = LoadInteger(HY, h, 0)-1
	local real x = LoadReal(HY, h, 10)
	local real y = LoadReal(HY, h, 11)
	local string s
	set im = LoadImageHandle(HY, h, 1)
	call DestroyImage(im)
	set im = LoadImageHandle(HY, h, 2)
	call DestroyImage(im)
	if timeout < 0 then
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
		set t = null
		return
	endif
	set s = I2S(timeout)
	if timeout < 10 then
		set s = "0" + s
	endif
	call TXV("Fonts\\" + SubString(s, 0, 1) + ".blp", 60, 60, x, y, 0, true)
	call SaveImageHandle(HY, h, 1, R3)
	call SetImageColor(R3, 255, 255, 255, 255)
	call TXV("Fonts\\" + SubString(s, 1, 2) + ".blp", 60, 60, x + 40, y, 0, true)
	call SaveImageHandle(HY, h, 2, R3)
	call SetImageColor(R3, 255, 255, 255, 255)
	call SaveInteger(HY, h, 0, timeout)
	set t = null
endfunction
function IXR takes real timeout returns nothing
	local integer ht = GetHandleId(GetTriggeringTrigger())
	local timer IOR = LoadTimerHandle(HY, ht, 5)
	local integer oh = GetHandleId(IOR)
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local image IRR
	local image IIR
	local string s = I2S(R2I(timeout))
	local real x =-7030
	local real y = 6766
	if oh > 1 then
		set IRR = LoadImageHandle(HY, oh, 1)
		set IIR = LoadImageHandle(HY, oh, 2)
		call DestroyImage(IRR)
		call DestroyImage(IIR)
		call PauseTimer(IOR)
		call DestroyTimer(IOR)
		call FlushChildHashtable(HY, oh)
	endif
	call SaveTimerHandle(HY, ht, 5, t)
	call SaveReal(HY, h, 10, x)
	call SaveReal(HY, h, 11, y)
	call TXV("Fonts\\" + SubString(s, 0, 1) + ".blp", 60, 60, x, y, 0, true)
	call SaveImageHandle(HY, h, 1, R3)
	call SetImageColor(R3, 255, 255, 255, 255)
	call TXV("Fonts\\" + SubString(s, 1, 2) + ".blp", 60, 60, x + 40, y, 0, true)
	call SaveImageHandle(HY, h, 2, R3)
	call SetImageColor(R3, 255, 255, 255, 255)
	call TimerStart(t, 1, true, function IER)
	call SaveInteger(HY, h, 0, R2I(timeout))
	set IOR = null
	set t = null
endfunction
function IAR takes integer h, real x, real y returns nothing
	local integer i = 0
	local string s = "YOUR PICK"
	local integer k = 0
	call TXV("Fonts\\Y.blp", 60, 60, x -40 * 4, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 0, R3)
	call TXV("Fonts\\O.blp", 60, 60, x -40 * 3, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 1, R3)
	call TXV("Fonts\\U.blp", 60, 60, x -40 * 2, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 2, R3)
	call TXV("Fonts\\R.blp", 60, 60, x -40 * 1, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 3, R3)
	call TXV("Fonts\\P.blp", 60, 60, x + 40 * 1, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 4, R3)
	call TXV("Fonts\\I.blp", 60, 60, x + 40 * 2, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 5, R3)
	call TXV("Fonts\\C.blp", 60, 60, x + 40 * 2.5, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 6, R3)
	call TXV("Fonts\\K.blp", 60, 60, x + 40 * 3.5, y, 0, true)
	call SetImageColor(R3, 255, 0, 0, k)
	call SaveImageHandle(HY, h, 200+ 7, R3)
endfunction
function INR takes player p, unit IBR returns nothing
	local integer pid = GetPlayerId(p)
	local unit u
	local integer hu = GetHandleId(IBR)
	local integer h = GetHandleId(GetTriggeringTrigger())
	local integer i = LoadInteger(HY, hu, 0)
	set FP[pid] = true
	set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 1] = LoadInteger(HY, h, 100 * i + 1)
	set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 2] = LoadInteger(HY, h, 100 * i + 2)
	set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 3] = LoadInteger(HY, h, 100 * i + 3)
	set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4] = LoadInteger(HY, h, 100 * i + 4)
	set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 5] = LoadInteger(HY, h, 100 * i + 5)
	set PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 6] = LoadInteger(HY, h, 100 * i + 6)
	call HeroSkillInitializerByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 1])
	call HeroSkillInitializerByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 2])
	call HeroSkillInitializerByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 3])
	call HeroSkillInitializerByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4])
	call HeroSkillInitializerByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 5])
	call HeroSkillInitializerByIndex(PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 6])
	call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -250)
	if IsPlayerSentinel(p) then
		set PlayerHeroes[pid] = CreateUnit(p, HeroListTypeId[GetUnitUserData(IBR)], GetRectCenterX(gg_rct_SentinelRevivalPoint), GetRectCenterY(gg_rct_SentinelRevivalPoint), 0)
		call ShowUnit(IBR, false)
		call UnitApplyTimedLife(IBR,'BTLF', 120)
		set u = CreateUnit(p, RX[GetUnitUserData(IBR)],-7250 +(GetPlayerId(p)-1)* 110, 6900, 270)
	else
		set PlayerHeroes[pid] = CreateUnit(p, HeroListTypeId[GetUnitUserData(IBR)], GetRectCenterX(gg_rct_ScourgeRevivalPoint), GetRectCenterY(gg_rct_ScourgeRevivalPoint), 0)
		call ShowUnit(IBR, false)
		call UnitApplyTimedLife(IBR,'BTLF', 120)
		set u = CreateUnit(p, RX[GetUnitUserData(IBR)],-7250 +(GetPlayerId(p)-7)* 110, 6590, 90)
	endif
	call PauseUnit(u, true)
	call SaveUnitHandle(HY, h, 100 + i, u)
	call SetUnitUserData(IBR, 0)
	set u = null
endfunction
function ICR takes integer pid returns nothing
	local player p = Player(pid)
	local integer i = 0
	local integer h = GetHandleId(GetTriggeringTrigger())
	local unit u
	loop
		set i = GetRandomInt(1, RandomDraftHeroCount)
		set u = LoadUnitHandle(HY, h, 50 + i)
	exitwhen GetUnitUserData(u) != 0
	endloop
	call INR(p, u)
	set u = null
endfunction
function IDR takes nothing returns nothing
	local unit u = GetSoldUnit()
	local player p = GetOwningPlayer(u)
	local integer pid = GetPlayerId(p)
	local integer h = GetHandleId(GetTriggeringTrigger())
	local unit IBR
	if GetUnitTypeId(u)=='h06N'then
		call RemoveUnit(u)
		set u = null
		if pid != LoadInteger(HY, h, 10) and pid != LoadInteger(HY, h, 11) then
			call InterfaceErrorForPlayer(p, "还未到你选择.")
		else
			set IBR = GetSellingUnit()
			call INR(p, IBR)
			if pid == LoadInteger(HY, h, 10) then
				call RemoveSavedInteger(HY, h, 10)
			else
				call RemoveSavedInteger(HY, h, 11)
			endif
		endif
	endif
endfunction
function IFR takes integer h returns nothing
	call DestroyImage(LoadImageHandle(HY, h, 200+ 0))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 1))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 2))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 3))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 4))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 5))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 6))
	call DestroyImage(LoadImageHandle(HY, h, 200+ 7))
endfunction
function IGR takes integer h returns nothing
	call SetImageColor(LoadImageHandle(HY, h, 200+ 0), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 1), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 2), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 3), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 4), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 5), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 6), 255, 0, 0, 0)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 7), 255, 0, 0, 0)
endfunction
function IHR takes integer h returns nothing
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, GetObjectName('n068'))
	call SetImageColor(LoadImageHandle(HY, h, 200+ 0), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 1), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 2), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 3), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 4), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 5), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 6), 255, 0, 0, 255)
	call SetImageColor(LoadImageHandle(HY, h, 200+ 7), 255, 0, 0, 255)
endfunction
function IJR takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u
	local integer c = LoadInteger(HY, h, 0)
	local integer i
	local string s
	local string s1
	local string s2
	local integer IKR
	local integer V0R
	local integer ILR
	local integer IMR
	if GetTriggerEventId() == EVENT_UNIT_SELL then
		call IDR()
		set t = null
		return false
	endif
	if LoadBoolean(HY, h, 0) then
		set i = 1
		call DestroyMultiboard(JP)
		call MultiboardDisplay(MainMultiboard, true)
		set BJ_Multiboard = MainMultiboard
		call AddUnitToStock(ScourgeTombOfRelics,'h02C', 2, 4) 		//游戏开始时添加贩卖
		call AddUnitToStock(SentinelAncientOfWonders,'h02C', 2, 4)
		
		call InitShopItemCooldown()
		loop
			set u = LoadUnitHandle(HY, h, 50 + i)
			call FlushChildHashtable(HY, GetHandleId(u))
			call RemoveUnit(u)
			if HaveSavedHandle(HY, h, 100 + i) then
				set u = LoadUnitHandle(HY, h, 100 + i)
				call FlushChildHashtable(HY, GetHandleId(u))
				call RemoveUnit(u)
			endif
			set i = i + 1
		exitwhen i > RandomDraftHeroCount
		endloop
		call IFR(h)
		call FogModifierStop(LoadFogModifierHandle(HY, h, 220))
		call DestroyFogModifier(LoadFogModifierHandle(HY, h, 220))
		call FogModifierStop(LoadFogModifierHandle(HY, h, 221))
		call DestroyFogModifier(LoadFogModifierHandle(HY, h, 221))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		set t = null
		return false
	endif
	if c == 0 then
		set i = GetRandomInt(1, 2)
		if i == 1 then
			set s = "1221122112"
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(SentinelPlayers[0])] + GetObjectName('n065') + "|r 将会以 1-2-2-2-2-1 的顺序选取英雄")
		else
			set s = "2112211221"
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(ScourgePlayers[0])] + GetObjectName('n06C') + "|r 将会以 1-2-2-2-2-1 的顺序选取英雄")
		endif
		call SaveStr(HY, h, 0, s)
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15., " ")
	endif
	set s = LoadStr(HY, h, 0)
	if LoadInteger(HY, h, 10)> 0 and PlayerHeroes[LoadInteger(HY, h, 10)]== null then
		call ICR(LoadInteger(HY, h, 10))
	endif
	if LoadInteger(HY, h, 11)> 0 and PlayerHeroes[LoadInteger(HY, h, 11)]== null then
		call ICR(LoadInteger(HY, h, 11))
	endif
	if StringLength(s)>= c + 1 then
		call IGR(h)
		set s1 = SubString(s, c, c + 1)
		set s2 = SubString(s, c + 1, c + 2)
		set IMR = LoadInteger(HY, h, 5) + 1
		set ILR = LoadInteger(HY, h, 6) + 1
		set IKR = S2I(s1)
		set V0R = S2I(s2)
		if IKR != V0R then
			if IKR == 1 then
				call SaveInteger(HY, h, 10, GetPlayerId(SentinelPlayers[IMR]))
				call SaveInteger(HY, h, 5, IMR)
				call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(SentinelPlayers[IMR])] + PlayersName[GetPlayerId(SentinelPlayers[IMR])] + "|r " + GetObjectName('n064'))
				if LocalPlayer== SentinelPlayers[IMR] then
					call IHR(h)
				endif
			else
				call SaveInteger(HY, h, 10, GetPlayerId(ScourgePlayers[ILR]))
				call SaveInteger(HY, h, 6, ILR)
				call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(ScourgePlayers[ILR])] + PlayersName[GetPlayerId(ScourgePlayers[ILR])] + "|r " + GetObjectName('n064'))
				if LocalPlayer== ScourgePlayers[ILR] then
					call IHR(h)
				endif
			endif
			call SaveInteger(HY, h, 0, c + 1)
		else
			if IKR == 1 then
				call SaveInteger(HY, h, 10, GetPlayerId(SentinelPlayers[IMR]))
				call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(SentinelPlayers[IMR])] + PlayersName[GetPlayerId(SentinelPlayers[IMR])] + "|r " + GetObjectName('n064'))
				if LocalPlayer== SentinelPlayers[IMR] then
					call IHR(h)
				endif
				if IMR + 1 < 6 then
					call SaveInteger(HY, h, 11, GetPlayerId(SentinelPlayers[IMR + 1]))
					call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(SentinelPlayers[IMR + 1])] + PlayersName[GetPlayerId(SentinelPlayers[IMR + 1])] + "|r " + GetObjectName('n064'))
					if LocalPlayer== SentinelPlayers[IMR + 1] then
						call IHR(h)
					endif
				endif
				call SaveInteger(HY, h, 5, IMR + 1)
			else
				call SaveInteger(HY, h, 10, GetPlayerId(ScourgePlayers[ILR]))
				call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(ScourgePlayers[ILR])] + PlayersName[GetPlayerId(ScourgePlayers[ILR])] + "|r " + GetObjectName('n064'))
				if LocalPlayer== ScourgePlayers[ILR] then
					call IHR(h)
				endif
				if ILR + 1 < 6 then
					call SaveInteger(HY, h, 11, GetPlayerId(ScourgePlayers[ILR + 1]))
					call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, PlayerColorHex[GetPlayerId(ScourgePlayers[ILR + 1])] + PlayersName[GetPlayerId(ScourgePlayers[ILR + 1])] + "|r " + GetObjectName('n064'))
					if LocalPlayer== ScourgePlayers[ILR + 1] then
						call IHR(h)
					endif
				endif
				call SaveInteger(HY, h, 6, ILR + 1)
			endif
			call SaveInteger(HY, h, 0, c + 2)
		endif
		call TriggerRegisterTimerEvent(t, 20, false)
		call IXR(20)
	else
		call SaveBoolean(HY, h, 0, true)
		call TriggerRegisterTimerEvent(t, 20, false)
	endif
	set t = null
	return false
endfunction
// takes integer c, unit u, integer h
function IPR takes nothing returns nothing
	local integer i = 0
	local integer ZKE
	local integer te
	local unit u = TempUnit
	local integer c = Temp__ArrayInt[0]
	local integer h = Temp__ArrayInt[1]
	set FP[i] = false
	set PlayerSkillIndices[1] = 0
	set PlayerSkillIndices[2] = 0
	set PlayerSkillIndices[3] = 0
	set PlayerSkillIndices[4] = 0
	set PlayerSkillIndices[5] = 0
	set PlayerSkillIndices[6] = 0

	loop
	exitwhen FP[i]
		set ZKE =(GetRandomInt(1, MAX_HERO_INDEX * 4))
		set te =((ZKE + 3)/ 4)
		call SaveInteger(HY,'0REA','0PID', i)
		call SaveInteger(HY,'0REA','0SID', ZKE)
		call SaveBoolean(HY,'0REA','000B', false)
		call SaveUnitHandle(HY,'0REA','000U', u)
		call ExecuteFunc("SPO")
	endloop
	call SaveInteger(HY, h, 100 * c + 1, PlayerSkillIndices[1])
	call SaveInteger(HY, h, 100 * c + 2, PlayerSkillIndices[2])
	call SaveInteger(HY, h, 100 * c + 3, PlayerSkillIndices[3])
	call SaveInteger(HY, h, 100 * c + 4, PlayerSkillIndices[4])
	call SaveInteger(HY, h, 100 * c + 5, PlayerSkillIndices[5])
	call SaveInteger(HY, h, 100 * c + 6, PlayerSkillIndices[6])
	call UnitAddAbility(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[1]]))
	call SetUnitAbilityLevel(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[1]]), 4)
	call UnitAddAbility(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[2]]))
	call SetUnitAbilityLevel(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[2]]), 4)
	call UnitAddAbility(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[3]]))
	call SetUnitAbilityLevel(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[3]]), 4)
	call UnitAddAbility(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[4]]))
	call SetUnitAbilityLevel(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[4]]), 4)
	
	//call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "循环:"+I2S( c ) + " 技能名" + GetObjectName( QGX(HeroSkill_BaseId[PlayerSkillIndices[4]]) ))
	if ExtraSkillsCount > 0 then
		call UnitAddAbility(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[5]]))
		call SetUnitAbilityLevel(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[5]]), 4)
		call SaveInteger(HY, GetHandleId(u),'RDIN'+ 5, PlayerSkillIndices[5])
	endif
	if ExtraSkillsCount > 1 then
		call UnitAddAbility(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[6]]))
		call SetUnitAbilityLevel(u, QGX(HeroSkill_BaseId[PlayerSkillIndices[6]]), 4)
		call SaveInteger(HY, GetHandleId(u),'RDIN'+ 6, PlayerSkillIndices[6])
	endif
	call SaveInteger(HY, GetHandleId(u),'RDIN'+ 1, PlayerSkillIndices[1])
	call SaveInteger(HY, GetHandleId(u),'RDIN'+ 2, PlayerSkillIndices[2])
	call SaveInteger(HY, GetHandleId(u),'RDIN'+ 3, PlayerSkillIndices[3])
	call SaveInteger(HY, GetHandleId(u),'RDIN'+ 4, PlayerSkillIndices[4])

	set u = null
endfunction
// 初始化 随机征召
function InitMode__RandomDraft takes nothing returns nothing
	local integer array QSX
	local integer i = 1
	local integer iHeroIndex = 0
	local unit u
	local real x
	local real y
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local fogmodifier fm
	local timer OLR = CreateTimer()
	call TimerStart(OLR, 180, false, function OCR)
	set OLR = null
	call IAR(h,-7000, 7080)
	// 设置选择英雄状态为否
	set IsPickingHero = false
	set IY = false
	set RY = false
	// 隐藏原本的酒馆
	call ShowUnit(EVV, false)
	call ShowUnit(EEV, false)
	call ShowUnit(EXV, false)
	call ShowUnit(EOV, false)
	call ShowUnit(ERV, false)
	call ShowUnit(EIV, false)
	call ShowUnit(EAV, false)
	call ShowUnit(ENV, false)
	call ShowUnit(EBV, false)
	call ShowUnit(ECV, false)
	call ShowUnit(EDV, false)
	call ShowUnit(EFV, false)
	// 创建单位
	loop
		loop
			set iHeroIndex = GetRandomInt(1, MAX_HERO_INDEX)
		exitwhen not HaveSavedBoolean(HY,'00RD', iHeroIndex)
		endloop
		call SaveBoolean(HY,'00RD', iHeroIndex, true)
		set x =-7030 + 450 * Cos(i *(360. / RandomDraftHeroCount * 1.)* bj_DEGTORAD)
		set y = 6766 + 450 * Sin(i *(360. / RandomDraftHeroCount * 1.)* bj_DEGTORAD)
		set u = CreateUnit(Player(15), RX[iHeroIndex], x, y, AngleBetweenXY(x, y,-7030, 6766))
		call SetUnitPathing(u, false)
		call SetUnitPosition(u, x, y)
		call SetUnitUserData(u, iHeroIndex)
		call SaveUnitHandle(HY, h, 50 + i, u)
		set QSX[i] = iHeroIndex
		call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_SELL)
		set TempUnit = u
		set Temp__ArrayInt[0] = i
		set Temp__ArrayInt[1] = h
		// call IPR(i, u, h)
		call ExecuteFunc("IPR")
		call SaveInteger(HY, GetHandleId(u), 0, i)
		set i = i + 1
	exitwhen i > RandomDraftHeroCount
	endloop
	set fm = CreateFogModifierRadius(SentinelPlayers[1], FOG_OF_WAR_VISIBLE,-7030, 6766, 900, true, true)
	call SaveFogModifierHandle(HY, h, 220, fm)
	call FogModifierStart(fm)
	set fm = CreateFogModifierRadius(ScourgePlayers[1], FOG_OF_WAR_VISIBLE,-7030, 6766, 900, true, true)
	call SaveFogModifierHandle(HY, h, 221, fm)
	call FogModifierStart(fm)
	set fm = null
	// 对RD的英雄进行沉默
	set u = CreateUnit(ScourgePlayers[0],'e00E',-7030, 6766, 0)
	call UnitAddAbility(u,'A457')
	call IssuePointOrderById(u, 852592,-7030, 6766)
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, "所有玩家在开始挑选英雄前都有60秒的准备时间")
	call TriggerRegisterTimerEvent(t, 60, false)
	call TriggerAddCondition(t, Condition(function IJR))
	if Mode__FastNeutrals then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 210, false)
		call TriggerAddCondition(t, Condition(function SpawnAllNeutralCreepsAction))
		set t = null
	endif
	set t = null
	set u = null
endfunction
function ISR takes nothing returns nothing
	local string mn = NY
	local trigger t
	local timer OLR
	// 死亡竞赛模式或者全部随机 那就立即开始游戏(不需要选英雄)
	if mn == GetObjectName('n0I7') or mn == GetObjectName('n0II') then
		set MainModeName = "ar"
		set IsPickingHero = false
		// 游戏开始时添加贩卖经验书和假眼
		call AddUnitToStock(ScourgeTombOfRelics,'h02C', 2, 4)	
		call AddUnitToStock(SentinelAncientOfWonders,'h02C', 2, 4)
		
		call InitShopItemCooldown()
		set OLR = CreateTimer()
		call TimerStart(OLR, 70, false, function OCR)
		set OLR = null
		// 如果允许立即刷野 那就刷野罢
		if Mode__FastNeutrals then
			call SpawnAllNeutralCreepsAction()
			set t = CreateTrigger()
			call TriggerRegisterTimerEvent(t, 30, false)
			call TriggerRegisterTimerEvent(t, 90, false)
			call TriggerAddCondition(t, Condition(function SpawnAllNeutralCreepsAction))
			set t = null
		endif
	elseif mn == GetObjectName('n0ID') then
		set MainModeName = "ap"
		call QUX()
		if Mode__RandomExtraAbilities then
			call IVR()
		endif
	elseif mn == GetObjectName('n0IF') then
		set MainModeName = "rd"
		// 直接运行似乎会遇到字节码上限
		call ExecuteFunc("InitMode__RandomDraft")
	elseif mn == GetObjectName('n0I4') then
		set MainModeName = "sd"
		call R9R()
		if Mode__RandomExtraAbilities then
			call IVR()
		endif
	elseif mn == GetObjectName('n0I0') then
		set MainModeName = "md"
		call RYR()
		if Mode__RandomExtraAbilities then
			call IVR()
		endif
	endif
endfunction

function AER takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local unit KKX = LoadUnitHandle(HY, h, 1)
	if UnitAlive(u) then
		if KKX == null or IsUnitType(u, UNIT_TYPE_HERO) then
			if GetUnitCurrentOrder(u)== 852558 then
				call SaveUnitHandle(HY, h, 1, GetOrderTargetUnit())
			endif
		else
			if GetUnitDistanceEx(u, KKX)> 1500 then
				if GetUnitCurrentOrder(u)== 852557 then
					call SetUnitPosition(u, GetUnitX(KKX), GetUnitY(KKX))
					call IssueImmediateOrderById(u, 852557)
				elseif GetUnitCurrentOrder(u)== 852558 then
					call SetUnitPosition(u, GetUnitX(KKX), GetUnitY(KKX))
					call IssueTargetOrderById(u, 852558, KKX)
				endif
			endif
		endif
	else
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
	endif
	set u = null
	set t = null
endfunction
function AXR takes unit u returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, .02, true, function AER)
	call SaveUnitHandle(HY, h, 0, u)
	call SaveUnitHandle(HY, h, 1, PlayerHeroes[GetPlayerId(GetOwningPlayer(u))])
	set t = null
endfunction
function AOR takes nothing returns boolean
	return GetUnitAbilityLevel(GetFilterUnit(),'B0HL')> 0 and IsUnitAlly(GetFilterUnit(), TempPlayer) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
function GraniteAura__Actions takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local group AIR = LoadGroupHandle(HY, h, 1)
	local unit u = LoadUnitHandle(HY, h, 0)
	local unit u2
	local group g
	local group gg
	local integer AAR
	local integer ANR
	if not UnitAlive(u) or u == null then
		call FlushChildHashtable(HY, h)
		call PauseTimer(t)
		call DestroyTimer(t)
		loop
			set u2 = FirstOfGroup(AIR)
		exitwhen u2 == null
			call GroupRemoveUnit(AIR, u2)
			call UnitAddMaxLife(u2,-1 * LoadInteger(ObjectHashTable, GetHandleId(u2),'BHPA'))
			call SaveInteger(ObjectHashTable, GetHandleId(u2),'BHPA', 0)
			call UnitRemoveAbility(u2,'B0HL')
		endloop
		call DeallocateGroup(AIR)
	else
		set g = AllocationGroup(113)
		set TempPlayer = GetOwningPlayer(u)
		call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 925, Condition(function AOR))
		set gg = AllocationGroup(114)
		call GroupAddGroup(AIR, gg)
		loop
			set u2 = FirstOfGroup(gg)
		exitwhen u2 == null
			if IsUnitInGroup(u2, g) == false then
				call GroupRemoveUnit(AIR, u2)
				call UnitAddMaxLife(u2,-1 * LoadInteger(ObjectHashTable, GetHandleId(u2),'BHPA'))
				call SaveInteger(ObjectHashTable, GetHandleId(u2),'BHPA', 0)
				call UnitRemoveAbility(u2,'B0HL')
			endif
			call GroupRemoveUnit(gg, u2)
		endloop
		call DeallocateGroup(gg)
		loop
			set u2 = FirstOfGroup(g)
		exitwhen u2 == null
			set ANR = LoadInteger(ObjectHashTable, GetHandleId(u2),'BHPA')
			set AAR = R2I(R2I(GetUnitState(u2, UNIT_STATE_MAX_LIFE)-ANR)* .15)
			if ANR != 0 then
				if ANR != AAR then
					call UnitAddMaxLife(u2, AAR -ANR)
				endif
			else
				call UnitAddMaxLife(u2, AAR)
			endif
			call SaveInteger(ObjectHashTable, GetHandleId(u2),'BHPA', AAR)
			call GroupRemoveUnit(g, u2)
			call GroupAddUnit(AIR, u2)
		endloop
		call DeallocateGroup(g)
	endif
	set t = null
	set AIR = null
	set u = null
	set g = null
	set gg = null
endfunction
// 宝石傀儡光环
function UnitAddGraniteAura takes unit u returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, .5, true, function GraniteAura__Actions)
	call SaveUnitHandle(HY, h, 0, u)
	call SaveGroupHandle(HY, h, 1, AllocationGroup(115))
	set t = null
endfunction
function IsChatCommands takes string chatString returns boolean
	if chatString == "-ma"or chatString == "-ms"or chatString == "-cs"or chatString == "-cson"or chatString == "-disablehelp"or chatString == "-enablehelp"or chatString == "-unstuck"or chatString == "-recreate"then
		return true
	elseif chatString == "-swaphero"or chatString == "-showmsg"or chatString == "-hidemsg"or chatString == "-showdeny"or chatString == "-hidedeny"or chatString == "-weather rain"or chatString == "-weather snow"or chatString == "-weather moonlight"or chatString == "-weather wind"or chatString == "-weather random"or chatString == "-weather off"or chatString == "-denyinfo"or chatString == "-di"or chatString == "-deathon"or chatString == "-don"or chatString == "-deathoff"or chatString == "-doff"or chatString == "-roll"or chatString == "-hideheronames"or chatString == "-hhn"or chatString == "-test"or chatString == "-mute"or chatString == "-wtf"or chatString == "-fleshstr"or chatString == "-fs"or chatString == "-switchon"then
		return true
	endif
	return false
endfunction
function AFR takes nothing returns boolean
	return not GS
endfunction
function AddMainModeName takes string AHR returns nothing
	if UW == ""then
		set UW = "|c006699CC" + AHR + "|r"
	else
		set UW = UW + "/|c006699CC" + AHR + "|r"
	endif
endfunction
function AddModeName takes string s returns nothing
	if UW == "" then
		set UW = "|c00C83264" + s + "|r"
	else
		set UW = UW + "/|c00C83264" + s + "|r"
	endif
endfunction
function AKR takes string ALR, integer AMR, integer APR returns string
	return SubString(ALR, 0, AMR) + SubString(ALR, APR, StringLength(ALR))
endfunction
function AQR takes string ALR returns string
	return StringCase(SubString(ALR, 1, StringLength(ALR)), false)
endfunction

function ShowGameStartTopTips takes nothing returns nothing
	local string array tipList
	local integer randomTipIndex = GetRandomInt(1, 3)
	set tipList[1] = " |CFFFF8000 能量圈有改键指令的提示 |R  "
	set tipList[2] = " |CFFFF8000 输入 \"-更新\" 来查看更新日志 |R "
	set tipList[3] = " |CFFFF0000 左上角地图设置内可以进行游戏设置|R "

	call SetTopMessageText(tipList[randomTipIndex], 10)
endfunction
function AYR takes string AZR, integer A_R returns nothing
	local string EVR = AQR(AZR)
	local string array CGD
	local string array A0R
	local boolean array A1R
	local integer Z6X
	local integer A2R = StringLength(EVR)
	local integer x = 0
	local integer y = 0
	local integer z = 0
	local trigger t
	local boolean AP = false
	local boolean AR = false
	local boolean LM = false
	local boolean MM = false
	local boolean TR = false
	local boolean DM = false
	local boolean MR = false
	local boolean SP = false
	local boolean AA = false
	local boolean AI = false
	local boolean AS = false
	local boolean ID = false
	local boolean NP = false
	local boolean SC = false
	local boolean EM = false
	local boolean DU = false
	local boolean SH = false
	local boolean VR = false
	local boolean RV = false
	local boolean RD = false
	local boolean OM = false
	local boolean NT = false
	local boolean NB = false
	local boolean NM = false
	local boolean NS = false
	local boolean NR = false
	local boolean XL = false
	local boolean SD = false
	local boolean PM = false
	local boolean OI = false
	local boolean MI = false
	local boolean CM = false
	local boolean FR = false
	local boolean MO = false
	local boolean RO = false
	local boolean CD = false
	local boolean RS = false
	local boolean CP = false
	local boolean ZM = false
	local boolean UB = false
	local boolean UL = false
	local boolean SS = false
	local boolean AB = false
	local boolean S5 = false
	local boolean S6 = false
	local boolean FN = false
	local boolean D2 = false
	local boolean D3 = false
	local boolean D4 = false
	local boolean D5 = false
	local boolean OS = false
	local boolean BO = false
	local boolean MD = false
	local boolean RA = false
	local boolean LS = false
	local boolean A3R = false
	local boolean DFF = false
	local boolean A4R = false
	local boolean A5R = false
	local boolean A6R = false
	local boolean RC = false
	local boolean AH = false
	local boolean NN = false
	local boolean SO = false
	local boolean M1 = false
	local boolean MM2 = false
	local boolean MM5 = false
	set EP = EVR
	set A0R[1] = "ap"
	set A0R[2] = "ar"
	set A0R[3] = "dm"
	set A0R[4] = "sp"
	set A0R[5] = "aa"
	set A0R[6] = "ai"
	set A0R[7] = "as"
	set A0R[8] = "id"
	set A0R[9] = "np"
	set A0R[10] = "sc"
	set A0R[11] = "em"
	set A0R[12] = "du"
	set A0R[13] = "sh"
	set A0R[14] = "om"
	set A0R[15] = "nm"
	set A0R[16] = "nt"
	set A0R[17] = "nb"
	set A0R[18] = "ns"
	set A0R[19] = "nr"
	set A0R[20] = "sd"
	set A0R[21] = "pm"
	set A0R[22] = "oi"
	set A0R[23] = "mi"
	set A0R[24] = "fr"
	set A0R[25] = "mo"
	set A0R[26] = "ro"
	set A0R[27] = "zm"
	set A0R[28] = "ul"
	set A0R[29] = "ss"
	set A0R[30] = "ab"
	set A0R[31] = "s5"
	set A0R[32] = "s6"
	set A0R[33] = "fn"
	set A0R[34] = "d2"
	set A0R[35] = "d3"
	set A0R[36] = "d4"
	set A0R[37] = "d5"
	set A0R[38] = "os"
	set A0R[39] = "bo"
	set A0R[40] = "md"
	set A0R[41] = "ra"
	set A0R[42] = "3ls"
	set A0R[43] = "ls"
	set A0R[44] = "ff"
	set A0R[45] = "eb"
	set A0R[46] = "fh"
	set A0R[47] = "ma"
	set A0R[48] = "rc"
	set A0R[49] = "rd"
	set A0R[50] = "ah"
	set A0R[51] = "nn"
	set A0R[52] = "so"
	
	set A0R[53] = "m1"
	set A0R[54] = "m2"
	set A0R[55] = "m5"
	set A0R[55] = "m5"
	set Z6X = 55
	set x =-1
	loop
	exitwhen x == A2R -1
		set x = x + 1
		set y = x
		loop
		exitwhen y == A2R
			set y = y + 1
			set z = 1
			loop
			exitwhen z > Z6X
				if A0R[z]== SubString(EVR, x, y) then
					set A1R[z] = true
					set z = Z6X + 1
					set EVR = AKR(EVR, x, y)
					set x =-1
					set A2R = StringLength(EVR)
					set y = A2R
				else
					set z = z + 1
				endif
			endloop
		endloop
	endloop
	set AP = A1R[1]
	set AR = A1R[2]
	set DM = A1R[3]
	set SP = A1R[4]
	set AA = A1R[5]
	set AI = A1R[6]
	set AS = A1R[7]
	set ID = A1R[8]
	set NP = A1R[9]
	set SC = A1R[10]
	set EM = A1R[11]
	set DU = A1R[12]
	set SH = A1R[13]
	set OM = A1R[14]
	set NM = A1R[15]
	set NT = A1R[16]
	set NB = A1R[17]
	set NS = A1R[18]
	set NR = A1R[19]
	set SD = A1R[20]
	set PM = A1R[21]
	set OI = A1R[22]
	set MI = A1R[23]
	set FR = A1R[24]
	set MO = A1R[25]
	set RO = A1R[26]
	set ZM = A1R[27]
	set UL = A1R[28]
	set SS = A1R[29]
	set AB = A1R[30]
	set S5 = A1R[31]
	set S6 = A1R[32]
	set FN = A1R[33]
	set D2 = A1R[34]
	set D3 = A1R[35]
	set D4 = A1R[36]
	set D5 = A1R[37]
	set OS = A1R[38]
	set BO = A1R[39]
	set MD = A1R[40]
	set RA = A1R[41]
	set A3R = A1R[42]
	set LS = A1R[43]
	set DFF = A1R[44]
	set A5R = A1R[45]
	set A4R = A1R[46]
	set A6R = A1R[47]
	set RC = A1R[48]
	set RD = A1R[49]
	set AH = A1R[50]
	set NN = A1R[51]
	set SO = A1R[52]
	set M1 = A1R[53]
	set MM2 = A1R[54]
	set MM5 = A1R[55]
	if EVR != ""or IsChatCommands(AZR) then
		return
	endif
	if A3R and LS then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02U'))
		return
	endif
	if (AR and(AP or SD or MD)) then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02U'))
		return
	endif
	if (AA and(AI or AS or DM)) or(AS and(AI or DM)) or(AI and DM) then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02U'))
		return
	endif
	if (RO and(MO or DM)) or(MO and DM) then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02U'))
		return
	endif
	if (DM and(SH or SD or MD)) or(SH and DM) then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02T'))
		return
	endif
	if SD and(AP or AR or DM or SH or RO or MO or MD) then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02U'))
		return
	endif
	if S5 and S6 then
		call InterfaceErrorForPlayer(HostPlayer, "模式 <s5> 和 <s6> 不能叠加。")
		return
	endif
	if RA and not(S5 or S6) then
		call InterfaceErrorForPlayer(HostPlayer, "模式 <ra> 仅适用于 <s5> 和 <s6>。")
		return
	endif
	if RA and not(AP or SD or MD) then
		call InterfaceErrorForPlayer(HostPlayer, "模式 <ra> 仅适用于 <sd>, <ap> 和 <md>。")
		return
	endif
	if (D2 and(D3 or D4 or D5)) or(D3 and(D2 or D4 or D5)) or(D4 and(D2 or D3 or D5)) or(D5 and(D2 or D3 or D4)) then
		call InterfaceErrorForPlayer(HostPlayer, "模式 <d#> 不能叠加。")
		return
	endif
	if not(SD or MD or RD) and(D2 or D3 or D4 or D5) then
		call InterfaceErrorForPlayer(HostPlayer, "模式 <d#> 仅适用于 <sd>, <rd> 和 <md>。")
		return
	endif
	if not(AP or SD or MD) and SS then
		call InterfaceErrorForPlayer(HostPlayer, "模式 <ss> 仅适用于 <sd>, <ap> 和 <md>。")
		return
	endif
	if not(AP or SD or MD or AR) and SP then
		call InterfaceErrorForPlayer(HostPlayer, "模式 -sp 仅适用于 <sd>, <ap>, <ar> 和 <md>。")
		return
	endif
	if AP or AR or SD or MD or RD then
		call DisableTrigger(GHV)
	else
		return
	endif
	call XZX()
	call JIO()
	call LKO()
	set GS = true
	set GameModeString = AQR(AZR)
	if GGV then
		call StoreDrCacheData("Mode" + GameModeString, 0)
	else
		call StoreDrCacheData("Mode" + GameModeString, GetPlayerId(HostPlayer))
	endif
	set YW = false
	if DM then
		set NY = GetObjectName('n0II')
	elseif AP then
		set NY = GetObjectName('n0ID')
	elseif AR then
		set NY = GetObjectName('n0I7')
	elseif SD then
		set NY = GetObjectName('n0I4')
	elseif MD then
		set NY = GetObjectName('n0I0')
	elseif RD then
		set NY = GetObjectName('n0IF')
	endif
	if MD then
		set Mode__MirrorDraft = true
		call AddModeName("镜像模式")
		set Mode__FastFinish = true
		call AddModeName("快速结束")
		set Mode__AntiHack = true
		call AddModeName("反作弊")
	endif
	if RD then
		set Mode__RandomDraft = true
		if D2 then
			set RandomDraftHeroCount = RandomDraftHeroCount + 4
		elseif D3 then
			set RandomDraftHeroCount = RandomDraftHeroCount + 8
		elseif D4 then
			set RandomDraftHeroCount = RandomDraftHeroCount + 12
		elseif D5 then
			set RandomDraftHeroCount = RandomDraftHeroCount + 16
		endif
		call AddMainModeName("随机征召")
	endif
	if DM then
		call AddMainModeName(GetObjectName('n0IA'))
	endif
	if AP then
		call AddMainModeName(GetObjectName('n0IL'))
		set Mode__FastFinish = true
		call AddModeName("快速结束")
		set Mode__AntiHack = true
		call AddModeName("反作弊")
	endif
	if M1 then
		set Mode__FastFinish = true
		call AddModeName("快速结束")
		set Mode__AntiHack = true
		call AddModeName("反作弊")
		call AddModeName("天朝平衡")
		set Mode__BalanceOff = true
		call AddModeName("快速刷野")
		set Mode__FastNeutrals = true
		call AddModeName("六技能")
		set ExtraSkillsCount = 2
		call JIO()
		set Mode__SixSkills = true
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'A1BY')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'A1BY')
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第5个技能将在<5>, <8>, <11>, <14>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第6个技能将在<8>, <13>, <18>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
	endif
	if MM2 then
		set Mode__Draft20 = true
		call AddModeName("20英雄")
		set BP = 10
		set Mode__FastFinish = true
		call AddModeName("快速结束")
		set Mode__AntiHack = true
		call AddModeName("反作弊")
		call AddModeName("天朝平衡")
		set Mode__BalanceOff = true
		call AddModeName("快速刷野")
		set Mode__FastNeutrals = true
		call AddModeName("六技能")
		set ExtraSkillsCount = 2
		call JIO()
		set Mode__SixSkills = true
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'A1BY')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'A1BY')
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第5个技能将在<5>, <8>, <11>, <14>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第6个技能将在<8>, <13>, <18>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
	endif
	if MM5 then
		set Mode__Draft50 = true
		call AddModeName("50英雄")
		set BP = 40
		set Mode__FastFinish = true
		call AddModeName("快速结束")
		set Mode__AntiHack = true
		call AddModeName("反作弊")
		call AddModeName("天朝平衡")
		set Mode__BalanceOff = true
		call AddModeName("快速刷野")
		set Mode__FastNeutrals = true
		call AddModeName("六技能")
		set ExtraSkillsCount = 2
		call JIO()
		set Mode__SixSkills = true
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'A1BY')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'A1BY')
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第5个技能将在<5>, <8>, <11>, <14>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第6个技能将在<8>, <13>, <18>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
	endif
	if AR then
		call AddMainModeName(GetObjectName('n0IQ'))
	endif
	if SP then
		call AddMainModeName(GetObjectName('n0IO'))
	endif
	if AA then
		call AddMainModeName(GetObjectName('n0IU'))
	endif
	if AS then
		call AddMainModeName(GetObjectName('n0IP'))
	endif
	if AI then
		call AddMainModeName(GetObjectName('n0IS'))
	endif
	if RO then
		call AddMainModeName(GetObjectName('n0IT'))
	endif
	if MO then
		call AddMainModeName(GetObjectName('n032'))
	endif
	if DU then
		call AddMainModeName(GetObjectName('n0IX'))
	endif
	if ID then
		call AddMainModeName(GetObjectName('n0IZ'))
	endif
	if NP then
		call AddMainModeName(GetObjectName('n0J6'))
	endif
	if SC then
		call AddMainModeName(GetObjectName('n0J7'))
	endif
	if EM then
		call AddMainModeName(GetObjectName('n0J9'))
	endif
	if SH then
		call AddMainModeName(GetObjectName('n0JA'))
	endif
	if OM then
		call AddMainModeName(GetObjectName('n0IV'))
	endif
	if NM then
		call AddMainModeName(GetObjectName('n0IR'))
	endif
	if NB then
		call AddMainModeName(GetObjectName('n0JB'))
	endif
	if NT then
		call AddMainModeName(GetObjectName('n0J8'))
	endif
	if NS then
		call AddMainModeName(GetObjectName('n0JC'))
	endif
	if NR then
		call AddMainModeName(GetObjectName('n0JF'))
	endif
	if SD then
		call AddMainModeName(GetObjectName('n0J0'))
		set Mode__SingleDraft = true
		
		set Mode__FastFinish = true
		call AddModeName("快速结束")
		set Mode__AntiHack = true
		call AddModeName("反作弊")
	endif
	if PM then
		call AddMainModeName(GetObjectName('n0IY'))
	endif
	if OI then
		call AddMainModeName(GetObjectName('n0J5'))
	endif
	if FR then
		call AddMainModeName(GetObjectName('n0JD'))
	endif
	if SO then
		call AddMainModeName(GetObjectName('n0J2'))
		set Mode__SwitchOn = true
	endif
	if ZM then
		call AddMainModeName(GetObjectName('n0KA'))
	endif
	if D2 then
		call AddModeName("20英雄")
		set Mode__Draft20 = true
		set BP = 10
	endif
	if D3 then
		call AddModeName("30英雄")
		set Mode__Draft30 = true
		set BP = 20
	endif
	if D4 then
		call AddModeName("40英雄")
		set Mode__Draft40 = true
		set BP = 30
	endif
	if D5 then
		call AddModeName("50英雄")
		set Mode__Draft50 = true
		set BP = 40
	endif
	if S5 then
		call AddModeName("五技能")
		set ExtraSkillsCount = 1
		set Mode__FiveSkills = true
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'A1BY')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'A1BY')
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第5个技能将在<5>, <8>, <11>, <14>级时自动升级" + "|r")
	endif
	if S6 then
		call AddModeName("六技能")
		set ExtraSkillsCount = 2
		call JIO()
		set Mode__SixSkills = true
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'ACrk')
		call UnitAddAbility(ScourgeFountainOfLifeUnit,'A1BY')
		call UnitAddAbility(SentinelFountainOfLifeUnit,'A1BY')
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第5个技能将在<5>, <8>, <11>, <14>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, "|c0066FF66" + "注意：第6个技能将在<8>, <13>, <18>级时自动升级" + "|r")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 30, " ")
	endif
	if DFF then
		call AddModeName("快速结束")
		set Mode__FastFinish = true
	endif
	if AH then
		set Mode__AntiHack = true
		call AddModeName("反作弊")
	endif
	if OS then
		call AddModeName("技能唯一")
		set Mode__OneSkill = true
	endif
	if RA then
		call AddModeName("额外随机技能")
		set Mode__RandomExtraAbilities = true
	endif
	if BO then
		call AddModeName("天朝平衡")
		set Mode__BalanceOff = true
	endif
	if NN then
		call AddModeName("无野怪")
		set Mode__NoNeutrals = true
	endif
	if UL then
		call AddModeName("无限等级")
		set TL = 2048
		set Mode__UnlimitedLevel = true
	endif
	if SS then
		call AddModeName("技能可见")
		set Mode__SeeSkills = true
	endif
	if AB then
		call AddModeName("防偷塔")
		set Mode__AntiBackdoor = true
	endif
	if FN then
		call AddModeName("快速刷野")
		set Mode__FastNeutrals = true
	endif
	if LS then
		call AddModeName("限制技能")
		set Mode__LimitSkills = true
	endif
	if A4R then
		call AddMainModeName("Fun heroes")
	endif
	if A3R then
		call AddModeName("限制技能 3")
		set Mode__LimitSkills = true
		set Mode__LimitSkills3 = true
	endif
	if RC then
		call AddModeName("限制解除")
		set Mode__RearmCombos = true
	endif
	if LS or A3R then
		call ControlSkillList_Init()
	endif
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., " ")
	if A_R == 1 then
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., PlayerColorHex[GetPlayerId(HostPlayer)] +(PlayersName[GetPlayerId((HostPlayer))]) + "|r" + " 选择了 " + UW)
	else
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., "系统将游戏模式默认选择为 " + UW)
	endif
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., " ")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., "该版本移植了部分高版本内容。")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., " ")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., "现在可以通过指令“-更新”来查看更新日志。")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., " ")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 20., "地图内置了二种命令改键方式，详细可在能量圈查看。")
	call ShowGameStartTopTips()
	// 初始化技能表
	call ExecuteFunc("HeroSkills_Init")
	call ExecuteFunc("HeroPassiveSkills_Init")
	call ExecuteFunc("HeroSkillsAghanimScepterUpgrade_Init")

	call ExecuteFunc("AbilityCustomOrderId_Init")
	call ExecuteFunc("AbilityCustomCastType_Init")
	call ExecuteFunc("ToggleSkills_Init")
	// 技能初始化定义
	call ExecuteFunc("InitSkillInitializerMethod")
	// 初始化技能双击施法

	call ExecuteFunctionConditionally("A8R", SP)
	call ExecuteFunctionConditionally("A9R", DM)
	call ExecuteFunctionConditionally("NVR", SH)
	call ExecuteFunctionConditionally("NER", AA)
	call ExecuteFunctionConditionally("NXR", AI)
	call ExecuteFunctionConditionally("NOR", AS)
	call ExecuteFunctionConditionally("NRR", RO)
	call ExecuteFunctionConditionally("NIR", MO)
	call ExecuteFunctionConditionally("NAR", DU)
	call ExecuteFunctionConditionally("NNR", AR)
	call ExecuteFunctionConditionally("NBR", AP)
	call ExecuteFunctionConditionally("NCR", ID)
	call ExecuteFunctionConditionally("NDR", NP)
	call ExecuteFunctionConditionally("NFR", SC)
	call ExecuteFunctionConditionally("NGR", EM)
	call ExecuteFunctionConditionally("PickMode_OnlyMid", OM)
	call ExecuteFunctionConditionally("PickMode_NotBot" , NB)
	call ExecuteFunctionConditionally("PickMode_NotTop" , NT)
	call ExecuteFunctionConditionally("PickMode_NoMid"  , NM)
	call ExecuteFunctionConditionally("NMR", NS)
	call ExecuteFunctionConditionally("NPR", NR)
	call ExecuteFunctionConditionally("NQR", PM)
	call ExecuteFunctionConditionally("NSR", OI)
	call ExecuteFunctionConditionally("NTR", FR)
	call ExecuteFunctionConditionally("NUR", ZM)
	call ExecuteFunctionConditionally("NWR", AH)
	call ExecuteFunc("NYR")
	// 初始化主模式
	call ExecuteFunc("ISR")
	
	set A3 = true
	// 设置 木头和人口 即资源栏的游戏时间
	call SetResourceBarTime(0, 0, false)
	call X0R()
	set t = null
endfunction
function NZR takes nothing returns nothing
	call AYR(GetEventPlayerChatString(), 1)
endfunction
function N_R takes nothing returns boolean
	set CV = GameHasObservers and(GetPlayerName(ObserverPlayer1) == "|cFFFF0000RGC" or GetPlayerName(ObserverPlayer2) == "|cFFFF0000RGC")
	if G2 == "rgc" then
		set G2 = "sdzm3lsso"
	elseif G2 == "rgc2" then
		set G2 = "sds5zm3lsso"
	elseif G2 == "rgc3" then
		set G2 = "sdd2s6osso"
	elseif G2 == "rgc4" then
		set G2 = "md3lszmso"
	elseif G2 == "rgc5" then
		set G2 = "mdd2s5zmulos3lsso"
	elseif G2 == "rgc6" then
		set G2 = "mdd2s6zmulosso"
	elseif G2 == "rgc7" then
		set G2 = "rdd2s6zmso"
	elseif G2 == "rgc8" then
		set G2 = "rdd2lszmso"
	elseif G2 == "md" then
		set G2 = "mds6d5ulabosfnzmso"
	elseif G2 == "sd" then
		set G2 = "sds6d5ulabosfnzmso"
	elseif G2 == "ap" then
		set G2 = "aps6ulabosfnzmso"
	elseif G2 == "ar" then
		set G2 = "ardms6omfrulabzmso"
	elseif G2 == "ru0" then
		set G2 = "mdabduffso"
	elseif G2 == "ru1" then
		set G2 = "mdulabfnduffso"
	elseif G2 == "ru2" then
		set G2 = "mds6ulabfnduffso"
	elseif G2 == "ru3" then
		set G2 = "mds6ulabfnduffso"
	elseif G2 == "ru4" then
		set G2 = "mdd2s6ulabfnduffso"
	elseif G2 == "ru5" then
		set G2 = "mdd2s6ulabfnduboffso"
	elseif G2 == "ru6" then
		set G2 = "sds6ulabfnduffso"
	elseif G2 == "ru7" then
		set G2 = "sdd2s6ulabfnduffso"
	elseif G2 == "ru8" then
		set G2 = "sdd2s6ulabfnduboffso"
	elseif G2 == "ru9" then
		set G2 = "sdd5s6ulabfnduboffso"
	elseif G2 == "ru10" then
		set G2 = "ardms6ulabfndubofrscffso"
	elseif G2 == "ru11" then
		set G2 = "ardms6ulabfndubofrnpomffso"
	elseif G2 == "ru12" then
		set G2 = "ardms6ulfndubofrscffnpntnmnbso"
	elseif G2 == "i1" then
		set G2 = "mds6omnpd2abnnso"
	elseif G2 == "i2" then
		set G2 = "sds6omnpd2abnnso"
	elseif G2 == "i3" then
		set G2 = "sds6omnpd3abnnso"
	elseif G2 == "ohs1" then
		set G2 = "sds6fnulboabd3ahso"
	elseif G2 == "ohs2" then
		set G2 = "ardms6fnulboabahso"
	elseif G2 == "ohs3" then
		set G2 = "aps6fnulboabssoslsahso"
	elseif G2 == "ohs4" then
		set G2 = "sdd5s6ulabbofnfrahso"
	elseif G2 == "ohs5" then
		set G2 = "mds6d2ombo"
	elseif G2 == "o1" then
		set G2 = "ardms6boomfnulso"
	elseif G2 == "o2" then
		set G2 = "mds6d3scfnulbonmso"
	elseif G2 == "rm1" then
		set G2 = "mdd2s6fnfrboulscduabrcffah"
	elseif G2 == "rm2" then
		set G2 = "sdd3s6fnfrboulscduabrcffmaah"
	elseif G2 == "ib1" then
		set G2 = "sds6d2ulabosfnzm"
	elseif G2 == "ib2" then
		set G2 = "sds6d3ulabosfnzm"
	elseif G2 == "ib3" then
		set G2 = "mds6d3fnffulosab"
	elseif G2 == "ib4" then
		set G2 = "mds6d4fnffulosab"
	endif
	// 强制开局指令-ars6fromdmnnnpulrcbo

	// fn快速刷野，ab防偷塔，bo关闭平衡，rc无限制，du复选，sc超级士兵，ul无限等级，sp洗牌

	
	if DzAPI_Map_GetMatchType() == 1000 then
		// 无限制洗牌六技能三酒馆(306)
		set G2 = "sdd3s6fnabborcdusculsp"
	elseif DzAPI_Map_GetMatchType() == 10000 then 
		// 洗牌中路死亡随机
		set G2 = "ars6fromdmnnnpulrcbosp"
	elseif DzAPI_Map_GetMatchType() == 5000 then
		// 有平衡限制洗牌六技能二酒馆(206)
		set G2 = "sdd2s6abborcdusp"
	elseif DzAPI_Map_GetMatchType() == 2000 then 
		// 镜像无限制洗牌六技能三酒馆(306)
		set G2 = "mdd3s6fnabborcdusculsp"
	endif

	if (G2) != ""and A3 == false then
		set GGV = true
		call AYR("-" +(G2), 2)
	else
		call TriggerRegisterPlayerChatEvent(GHV, HostPlayer, "-", false)
	endif
	return false
endfunction
function NBR takes nothing returns nothing
	local location LIX = GetRectCenter(gg_rct_SentinelTavernCamera)
	local location LAX = GetRectCenter(gg_rct_ScourgeTavernCamera)
	local integer x = 1
	local trigger t
	local integer h
	set Mode__AllPick = true
	set N3 = 120
	loop
	exitwhen x > 5
		if IsPlayerPlaying(SentinelPlayers[x]) then
			call YCE(SentinelPlayers[x])
		endif
		if IsPlayerPlaying(ScourgePlayers[x]) then
			call YCE(ScourgePlayers[x])
		endif
		set x = x + 1
	endloop
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	set LIX = null
	set LAX = null
	set t = null
endfunction
function N0R takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer BOX =(LoadInteger(HY, h, 55))
	local player p
	local integer X1X
	local location LIX = GetRectCenter(gg_rct_SentinelRevivalPoint)
	local location LAX = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	if BOX < 6 then
		set p = SentinelPlayers[BOX]
	elseif BOX < 11 then
		set p = ScourgePlayers[BOX -5]
	endif
	if BOX > 10 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		if not Mode__DeathMatch then
			set IY = true
		endif
	elseif BOX < 6 then
		call SaveInteger(HY, h, 55,(BOX + 1))
		set PlayerHeroes[GetPlayerId(p)] = null
		set PlayerHeroTypeId[GetPlayerId(p)] = 0
		if IsPlayerPlaying(p) then
			loop
			exitwhen PlayerHeroes[GetPlayerId(p)]!= null
				set X1X = X0X()
				if ZQ[X1X]== false then
					if not Mode__DuplicateMode then
						set YQ[X1X] = true
						set ZQ[X1X] = true
					endif
					set PlayerHeroes[GetPlayerId(p)] = CreateUnitAtLoc(p, HeroListTypeId[X1X], LIX, bj_UNIT_FACING)
					set PlayerHeroTypeId[GetPlayerId(p)] = HeroListTypeId[X1X]
				endif
			endloop
		endif
	elseif BOX < 11 then
		call SaveInteger(HY, h, 55,(BOX + 1))
		set PlayerHeroes[GetPlayerId(p)] = null
		set PlayerHeroTypeId[GetPlayerId(p)] = 0
		if IsPlayerPlaying(p) then
			loop
			exitwhen PlayerHeroes[GetPlayerId(p)]!= null
				set X1X = X0X()
				if ZQ[X1X]== false then
					if not Mode__DuplicateMode then
						set YQ[X1X] = true
						set ZQ[X1X] = true
					endif
					set PlayerHeroes[GetPlayerId(p)] = CreateUnitAtLoc(p, HeroListTypeId[X1X], LAX, bj_UNIT_FACING)
					set PlayerHeroTypeId[GetPlayerId(p)] = HeroListTypeId[X1X]
				endif
			endloop
		endif
	endif
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	set LIX = null
	set LAX = null
	set p = null
	set t = null
	return false
endfunction
function NNR takes nothing returns nothing
	local location LIX = GetRectCenter(gg_rct_SentinelRevivalPoint)
	local location LAX = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	local location N1R = GetRectCenter(gg_rct_SentinelRevivalPoint)
	local location N2R = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	local integer loop_i = 1
	local integer loop_max = 5
	local integer X1X
	local trigger t
	set Mode__AllRandom = true
	set RY = false
	if not Mode__DuplicateMode then
		call XWX()
	endif
	set GT = 250
	call PanCameraToTimedLocForPlayer(SentinelPlayers[1], N1R, 0)
	call PanCameraToTimedLocForPlayer(SentinelPlayers[2], N1R, 0)
	call PanCameraToTimedLocForPlayer(SentinelPlayers[3], N1R, 0)
	call PanCameraToTimedLocForPlayer(SentinelPlayers[4], N1R, 0)
	call PanCameraToTimedLocForPlayer(SentinelPlayers[5], N1R, 0)
	call PanCameraToTimedLocForPlayer(ScourgePlayers[1], N2R, 0)
	call PanCameraToTimedLocForPlayer(ScourgePlayers[2], N2R, 0)
	call PanCameraToTimedLocForPlayer(ScourgePlayers[3], N2R, 0)
	call PanCameraToTimedLocForPlayer(ScourgePlayers[4], N2R, 0)
	call PanCameraToTimedLocForPlayer(ScourgePlayers[5], N2R, 0)
	if Mode__SameHero then
		loop
			set X1X = X0X()
		exitwhen ZQ[X1X]== false
		endloop
		if IsPlayerSentinel(HostPlayer) then
			set PlayerHeroes[GetPlayerId(HostPlayer)] = CreateUnit(HostPlayer, HeroListTypeId[X1X], GetLocationX(LIX), GetLocationY(LIX), 270)
			set PlayerHeroTypeId[GetPlayerId(HostPlayer)] = HeroListTypeId[X1X]
		else
			set PlayerHeroes[GetPlayerId(HostPlayer)] = CreateUnit(HostPlayer, HeroListTypeId[X1X], GetLocationX(LAX), GetLocationY(LAX), 270)
			set PlayerHeroTypeId[GetPlayerId(HostPlayer)] = HeroListTypeId[X1X]
		endif
		call RemoveLocation(LIX)
		call RemoveLocation(LAX)
		call RemoveLocation(N1R)
		call RemoveLocation(N2R)
		set LIX = null
		set LAX = null
		set N1R = null
		set N2R = null
		set t = null
		return
	endif
	set IY = false
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddCondition(t, Condition(function N0R))
	call SaveInteger(HY,(GetHandleId(t)), 55, 1)
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	call RemoveLocation(N1R)
	call RemoveLocation(N2R)
	set LIX = null
	set LAX = null
	set N1R = null
	set N2R = null
	set t = null
endfunction
function N3R takes nothing returns nothing
	set M3 = true
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10, GetObjectName('n06K') + " " + GetObjectName('n06L'))
	call DisableTrigger(GetTriggeringTrigger())
endfunction
function N4R takes nothing returns nothing
	local integer N5R = S2I(SubString(GetEventPlayerChatString(), 6, StringLength(GetEventPlayerChatString())))
	if N5R > 666 then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n03C'))
	elseif N5R < 10 then
		call InterfaceErrorForPlayer(HostPlayer, GetObjectName('n02I'))
	else
		set DeathMatch__MaxLives = N5R
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10, GetObjectName('n06X') + " " + I2S(DeathMatch__MaxLives) + " " + GetObjectName('n06N'))
		call DisableTrigger(GetTriggeringTrigger())
	endif
endfunction
function N6R takes nothing returns nothing
	call DisableTrigger((LoadTriggerHandle(HY,(GetHandleId(GetTriggeringTrigger())),170)))
	call DisableTrigger((LoadTriggerHandle(HY,(GetHandleId(GetTriggeringTrigger())),171)))
	call DisableTrigger((LoadTriggerHandle(HY,(GetHandleId(GetTriggeringTrigger())),172)))
	call DisableTrigger(GetTriggeringTrigger())
endfunction
function EnableHolyShitLimit takes nothing returns nothing
	set Mode__HolyShitLimit = true
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10, "开启了超神限制，现在，超神后会立即死亡，并增加我方队伍5条生命。")
	call DisableTrigger(GetTriggeringTrigger())
endfunction

function CheckLifes takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., "近卫军团已使用生命：" + I2S(TeamHeroUseLivesCount[0]) )
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., "天灾军团已使用生命：" + I2S(TeamHeroUseLivesCount[1]) )
endfunction

function N7R takes nothing returns nothing
	local trigger N8R = CreateTrigger()
	local trigger N9R = CreateTrigger()
	local trigger nd = CreateTrigger()
	local trigger hsl = CreateTrigger()
	local trigger lifes = CreateTrigger()
	set DeathMatch__MaxLives = 66
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., " ")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., GetObjectName('n06O') + " -nd " + GetObjectName('n067') + " -lives xx " + GetObjectName('n06Q'))
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., GetObjectName('n06O') + " -hsl 开启超神限制" )
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., GetObjectName('n060') + " " + I2S(DeathMatch__MaxLives))
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., " 输入-life来查看双方生命值" )
	call TriggerRegisterTimerEvent(N8R, 15, false)
	call TriggerAddAction(N8R, function N6R)
	call SaveTriggerHandle(HY,(GetHandleId(N8R)), 170,(nd))
	call SaveTriggerHandle(HY,(GetHandleId(N8R)), 171,(N9R))
	call SaveTriggerHandle(HY,(GetHandleId(N8R)), 172,(hsl))

	call TriggerRegisterPlayerChatEvent(nd, HostPlayer, "-nd", true)
	call TriggerAddAction(nd, function N3R)

	call TriggerRegisterPlayerChatEvent(N9R, HostPlayer, "-lives", false)
	call TriggerAddAction(N9R, function N4R)

	call TriggerRegisterPlayerChatEvent(hsl, HostPlayer, "-hsl", true)
	call TriggerAddAction(hsl, function EnableHolyShitLimit)

	call TriggerRegisterPlayerChatEvent(lifes, HostPlayer, "-life", true)
	call TriggerAddAction(lifes, function CheckLifes)

	set hsl = null
	set N8R = null
	set N9R = null
	set nd = null
endfunction
function BVR takes nothing returns nothing
	local integer BER =(LoadInteger(HY,(GetHandleId(GetTriggeringTrigger())), 173))
	local integer loop_i
	local integer loop_max
	local integer X1X
	local integer BOX
	local location LIX = GetRectCenter(gg_rct_SentinelTavernCamera)
	local location LAX = GetRectCenter(gg_rct_ScourgeTavernCamera)
	if IsGameEnd then	
		call RemoveLocation(LIX)
		call RemoveLocation(LAX)
		set LIX = null
		set LAX = null
		return
	endif
	if IsPlayerSentinel(Player(BER)) then
		set loop_i = 1
		set loop_max = VWV
		set BOX = 0
	else
		set loop_i = VYV
		set loop_max = HeroTypeMaxCount
		set BOX = 1
	endif
	set loop_i = 1
	set loop_max = HeroTypeMaxCount
	call YCE(Player(BER))
	set Q2 = BER
	if not Mode__AllRandom then
		loop
		exitwhen loop_i > loop_max
			if ZQ[loop_i]== false then
				call SetPlayerTechMaxAllowed(Player(BER), HeroListTypeId[loop_i], 999)
			endif
			set loop_i = loop_i + 1
		endloop
		if (GetPlayerState(Player(BER), PLAYER_STATE_RESOURCE_GOLD)< 250) then
			call SetPlayerState(Player(BER), PLAYER_STATE_RESOURCE_GOLD, 250)
		endif
	elseif (TeamHeroUseLivesCount[BOX]< DeathMatch__MaxLives) then
		//if PlayerHeroes[BER]!= null then
		//	call RemoveUnit(PlayerHeroes[BER])
		//endif
		set PlayerHeroes[BER] = null
		set PlayerHeroTypeId[BER] = 0
		if IsPlayerPlaying(Player(BER)) then
			loop
				if IsPlayerSentinel(Player(BER)) then
					set PlayerHeroes[BER] = CreateUnitAtLoc(Player(BER), UFE(), LIX, bj_UNIT_FACING)
					set PlayerHeroTypeId[BER] = GetUnitTypeId(PlayerHeroes[BER])
				else
					set PlayerHeroes[BER] = CreateUnitAtLoc(Player(BER), UFE(), LAX, bj_UNIT_FACING)
					set PlayerHeroTypeId[BER] = GetUnitTypeId(PlayerHeroes[BER])
				endif
			exitwhen PlayerHeroes[BER]!= null
			endloop
		endif
	endif
	call TimerStart(PlayerUltimateAbility1Timer[BER], 0, false, null)
	call TimerStart(PlayerUltimateAbility2Timer[BER], 0, false, null)
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	if not Mode__AllRandom then
	endif
	set LIX = null
	set LAX = null
endfunction
function A9R takes nothing returns nothing
	local location loc
	local real BXR
	local trigger t
	local integer BOR
	local integer x
	set Mode__DeathMatch = true
	set x = 1
	loop
	exitwhen x > 5
		set BOR = GetPlayerId(SentinelPlayers[x])
		set t = CreateTrigger()
		call TriggerRegisterTimerExpireEvent(t, PS[BOR])
		call TriggerAddAction(t, function BVR)
		call SaveInteger(HY,(GetHandleId(t)), 173,(BOR))
		set BOR = GetPlayerId(ScourgePlayers[x])
		set t = CreateTrigger()
		call TriggerRegisterTimerExpireEvent(t, PS[BOR])
		call TriggerAddAction(t, function BVR)
		call SaveInteger(HY,(GetHandleId(t)), 173,(BOR))
		set x = x + 1
	endloop
	call UnitRemoveAbility(SentinelCircle1,'Aawa')
	call UnitRemoveAbility(SentinelCircle2,'Aawa')
	call UnitRemoveAbility(SentinelCircle3,'Aawa')
	call UnitRemoveAbility(SentinelCircle4,'Aawa')
	call UnitRemoveAbility(SentinelCircle5,'Aawa')
	call UnitRemoveAbility(ScourgeCircle1,'Aawa')
	call UnitRemoveAbility(ScourgeCircle2,'Aawa')
	call UnitRemoveAbility(ScourgeCircle3,'Aawa')
	call UnitRemoveAbility(ScourgeCircle4,'Aawa')
	call UnitRemoveAbility(ScourgeCircle5,'Aawa')
	call ExecuteFunc("N7R")
	set loc = null
	set t = null
endfunction
function NAR takes nothing returns nothing
	set Mode__DuplicateMode = true
endfunction
function A8R takes nothing returns nothing
	local integer BRR = XKX(SentinelForce)
	local integer BIR = XKX(ScourgeForce)
	local integer WXV = BRR + BIR
	local integer k
	local integer o
	local integer x
	local integer y
	local integer z
	local player array BAR
	local player array BNR
	local integer w
	local location N1R = GetRectCenter(gg_rct_SentinelRevivalPoint)
	local location N2R = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	local location LIX = GetRectCenter(gg_rct_SentinelTavernCamera)
	local location LAX = GetRectCenter(gg_rct_ScourgeTavernCamera)
	local integer i
	set Mode__ShufflePlayers = true
	call KillPlayerAllZoneIndicator(SentinelPlayers[1])
	call KillPlayerAllZoneIndicator(SentinelPlayers[2])
	call KillPlayerAllZoneIndicator(SentinelPlayers[3])
	call KillPlayerAllZoneIndicator(SentinelPlayers[4])
	call KillPlayerAllZoneIndicator(SentinelPlayers[5])
	call KillPlayerAllZoneIndicator(ScourgePlayers[1])
	call KillPlayerAllZoneIndicator(ScourgePlayers[2])
	call KillPlayerAllZoneIndicator(ScourgePlayers[3])
	call KillPlayerAllZoneIndicator(ScourgePlayers[4])
	call KillPlayerAllZoneIndicator(ScourgePlayers[5])
	set x = 1
	loop
	exitwhen x > 5
		if IsPlayerPlaying(SentinelPlayers[x]) then
			call YCE(SentinelPlayers[x])
		endif
		if IsPlayerPlaying(ScourgePlayers[x]) then
			call YCE(ScourgePlayers[x])
		endif
		set x = x + 1
	endloop
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	set BAR[1] = null
	set BAR[2] = null
	set BAR[3] = null
	set BAR[4] = null
	set BAR[5] = null
	set BAR[6] = null
	set BAR[7] = null
	set BAR[8] = null
	set BAR[9] = null
	set BAR[10] = null
	set z = 1
	set w = 1
	set k = 1
	loop
	exitwhen k > 5
		if (IsPlayerPlaying(SentinelPlayers[k])) then
			set BAR[w] = SentinelPlayers[k]
			set w = w + 1
		else
			set BNR[z] = SentinelPlayers[k]
			set z = z + 1
		endif
		set k = k + 1
	endloop
	set k = 1
	loop
	exitwhen k > 5
		if (IsPlayerPlaying(ScourgePlayers[k])) then
			set BAR[w] = ScourgePlayers[k]
			set w = w + 1
		else
			set BNR[z] = ScourgePlayers[k]
			set z = z + 1
		endif
		set k = k + 1
	endloop
	set SentinelPlayers[1] = null
	set SentinelPlayers[2] = null
	set SentinelPlayers[3] = null
	set SentinelPlayers[4] = null
	set SentinelPlayers[5] = null
	set ScourgePlayers[1] = null
	set ScourgePlayers[2] = null
	set ScourgePlayers[3] = null
	set ScourgePlayers[4] = null
	set ScourgePlayers[5] = null
	set k = 1
	loop
	exitwhen k >(WXV / 2)
		set o = GetRandomInt(1, WXV)
		if (BAR[o]!= null) then
			set SentinelPlayers[k] = BAR[o]
			set BAR[o] = null
			set k = k + 1
		endif
	endloop
	set x = k
	set k = 1
	loop
	exitwhen k > WXV -x + 1
		set o = GetRandomInt(1, WXV)
		if (BAR[o]!= null) then
			set ScourgePlayers[k] = BAR[o]
			set BAR[o] = null
			set k = k + 1
		endif
	endloop
	set z = k
	set k = x
	set y = 1
	loop
	exitwhen k > 5
		set SentinelPlayers[k] = BNR[y]
		set y = y + 1
		set k = k + 1
	endloop
	set k = z
	loop
	exitwhen k > 5
		set ScourgePlayers[k] = BNR[y]
		set y = y + 1
		set k = k + 1
	endloop
	set k = 0
	loop
	exitwhen k > 5
		set k = k + 1
	endloop
	call SetPlayerTeam(SentinelPlayers[0], 0)
	call SetPlayerTeam(SentinelPlayers[1], 0)
	call SetPlayerTeam(SentinelPlayers[2], 0)
	call SetPlayerTeam(SentinelPlayers[3], 0)
	call SetPlayerTeam(SentinelPlayers[4], 0)
	call SetPlayerTeam(SentinelPlayers[5], 0)
	call SetPlayerTeam(ScourgePlayers[0], 1)
	call SetPlayerTeam(ScourgePlayers[1], 1)
	call SetPlayerTeam(ScourgePlayers[2], 1)
	call SetPlayerTeam(ScourgePlayers[3], 1)
	call SetPlayerTeam(ScourgePlayers[4], 1)
	call SetPlayerTeam(ScourgePlayers[5], 1)
	set i = 1
	loop
		set ZL[i] = GetPlayerId(SentinelPlayers[i])
		set i = i + 1
	exitwhen i > 5
	endloop
	set i = 7
	loop
		set ZL[i] = GetPlayerId(ScourgePlayers[i -6])
		set i = i + 1
	exitwhen i > 11
	endloop
	call K_X()
	set x = 0
	set y = 0
	loop
	exitwhen x > 5
		loop
		exitwhen y > 5
			call SetPlayerAllianceStateBJ(SentinelPlayers[x], SentinelPlayers[y], 3)
			call SetPlayerAllianceStateBJ(ScourgePlayers[x], ScourgePlayers[y], 3)
			call SetPlayerAllianceStateBJ(SentinelPlayers[x], ScourgePlayers[y], 0)
			call SetPlayerAllianceStateBJ(ScourgePlayers[x], SentinelPlayers[y], 0)
			set y = y + 1
		endloop
		set y = 0
		set x = x + 1
	endloop
	call ForceClear(SentinelForce)
	call ForceClear(ScourgeForce)
	call ForceAddPlayer(SentinelForce, SentinelPlayers[0])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[1])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[2])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[3])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[4])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[5])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[0])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[1])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[2])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[3])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[4])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[5])
	call ExecuteFunc("K1X")
	call JIO()
	set BRR = XKX(SentinelForce)
	set BIR = XKX(ScourgeForce)
	set k = 1
	loop
	exitwhen k > 5
		if (IsPlayerPlaying(SentinelPlayers[k])) then
			call SetPlayerStateBJ(SentinelPlayers[k], PLAYER_STATE_RESOURCE_GOLD,(4375 / BRR))
			call SetPlayerStateBJ(SentinelPlayers[k], PLAYER_STATE_RESOURCE_LUMBER, 0)
		endif
		if (IsPlayerPlaying(ScourgePlayers[k])) then
			call SetPlayerStateBJ(ScourgePlayers[k], PLAYER_STATE_RESOURCE_GOLD,(4375 / BIR))
			call SetPlayerStateBJ(ScourgePlayers[k], PLAYER_STATE_RESOURCE_LUMBER, 0)
		endif
		set k = k + 1
	endloop
	if GameHasObservers then
		set x = 0
		loop
		exitwhen x > 5
			call SetPlayerAlliance(Player(0), SentinelPlayers[x], ALLIANCE_PASSIVE, true)
			call SetPlayerAlliance(Player(0), SentinelPlayers[x], ALLIANCE_SHARED_SPELLS, true)
			call SetPlayerAlliance(Player(0), ScourgePlayers[x], ALLIANCE_PASSIVE, false)
			call SetPlayerAlliance(Player(0), ScourgePlayers[x], ALLIANCE_SHARED_SPELLS, false)
			set x = x + 1
		endloop
	endif
	call KZX()
	call RemoveLocation(N1R)
	call RemoveLocation(N2R)
	set N1R = null
	set N2R = null
	set LIX = null
	set LAX = null
endfunction
function NER takes nothing returns nothing
	local integer i
	local integer k
	set Mode__AllAgility = true
	set i = 1
	set k = V4V
	loop
	exitwhen i > k
		call XSX(V3V[i])
		set YQ[TVE(V3V[i])] = true
		set i = i + 1
	endloop
	set i = 1
	set k = V2V
	loop
	exitwhen i > k
		call XSX(V1V[i])
		set YQ[TVE(V1V[i])] = true
		set i = i + 1
	endloop
endfunction
function BBR takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer VXR =(LoadInteger(HY, h, 172))
	local player p
	local integer x = 1
	loop
	exitwhen x > 5
		set p = SentinelPlayers[x]
		if IsPlayerPlaying(p) and p != HostPlayer then
			set PlayerHeroes[GetPlayerId(p)] = CreateUnit(p, VXR, GetRectCenterX(gg_rct_SentinelRevivalPoint), GetRectCenterY(gg_rct_SentinelRevivalPoint), 270)
			set PlayerHeroTypeId[GetPlayerId(p)] = VXR
		endif
		set p = ScourgePlayers[x]
		if IsPlayerPlaying(p) and p != HostPlayer then
			set PlayerHeroes[GetPlayerId(p)] = CreateUnit(p, VXR, GetRectCenterX(gg_rct_ScourgeRevivalPoint), GetRectCenterY(gg_rct_ScourgeRevivalPoint), 270)
			set PlayerHeroTypeId[GetPlayerId(p)] = VXR
		endif
		set x = x + 1
	endloop
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set p = null
	return false
endfunction
function BCR takes nothing returns nothing
	local integer x = 1
	local player p
	local unit trigUnit = GetTriggerUnit()
	local integer VXR = GetUnitTypeId(trigUnit)
	local trigger t
	local integer h
	if (GetOwningPlayer(trigUnit) == HostPlayer and IsUnitType(trigUnit, UNIT_TYPE_HERO)) then
		call DisableTrigger(GetTriggeringTrigger())
		if FT[GetPlayerId(HostPlayer)]== false and Mode__AllRandom == false and OT == false then
			call SetPlayerState(HostPlayer, PLAYER_STATE_RESOURCE_GOLD, 250+ GetPlayerState(HostPlayer, PLAYER_STATE_RESOURCE_GOLD))
		endif
		set KS[GetPlayerId(HostPlayer)] = true
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, .01, false)
		call TriggerAddCondition(t, Condition(function BBR))
		call SaveInteger(HY, h, 172,(VXR))
	endif
	set p = null
	set trigUnit = null
	set t = null
endfunction
function NVR takes nothing returns nothing
	local integer x = 1
	local trigger t = CreateTrigger()
	local region r = CreateRegion()
	set Mode__SameHero = true
	loop
	exitwhen x > 5
		if (SentinelPlayers[x]!= HostPlayer ) then
			call XUX(SentinelPlayers[x])
			set FT[GetPlayerId(SentinelPlayers[x])] = true
			set KS[GetPlayerId(SentinelPlayers[x])] = true
		endif
		if (ScourgePlayers[x]!= HostPlayer ) then
			call XUX(ScourgePlayers[x])
			set FT[GetPlayerId(ScourgePlayers[x])] = true
			set KS[GetPlayerId(ScourgePlayers[x])] = true
		endif
		set x = x + 1
	endloop
	call RegionAddRect(r, bj_mapInitialPlayableArea)
	call TriggerRegisterEnterRegion(t, r, null)
	call TriggerAddAction(t, function BCR)
	set r = null
	set t = null
endfunction
function NOR takes nothing returns nothing
	local integer i
	local integer k
	set Mode__AllStrength = true
	set i = 1
	set k = V4V
	loop
	exitwhen i > k
		call XSX(V3V[i])
		set YQ[TVE(V3V[i])] = true
		set ZQ[TVE(V3V[i])] = true
		set i = i + 1
	endloop
	set i = 1
	set k = V0V
	loop
	exitwhen i > k
		call XSX(V_V[i])
		set i = i + 1
	endloop
endfunction
function NXR takes nothing returns nothing
	local integer i
	local integer k
	set Mode__AllIntelligence = true
	set i = 1
	set k = V0V
	loop
	exitwhen i > k
		call XSX(V_V[i])
		set YQ[TVE(V_V[i])] = true
		set ZQ[TVE(V_V[i])] = true
		set i = i + 1
	endloop
	set i = 1
	set k = V2V
	loop
	exitwhen i > k
		call XSX(V1V[i])
		set YQ[TVE(V1V[i])] = true
		set ZQ[TVE(V1V[i])] = true
		set i = i + 1
	endloop
endfunction
function NIR takes nothing returns nothing
	local integer i
	local integer k
	set Mode__MeleeOnly = true
	set i = 1
	set k = RangeHeroMax
	loop
	exitwhen i > k
		call XSX(RangeHeroList[i])
		set YQ[TVE(RangeHeroList[i])] = true
		set ZQ[TVE(RangeHeroList[i])] = true
		set i = i + 1
	endloop
endfunction
function NRR takes nothing returns nothing
	local integer i
	local integer k
	set Mode__RangeOnly = true
	set i = 1
	set k = MeleeHeroMax
	loop
	exitwhen i > k
		call XSX(MeleeHeroList[i])
		set YQ[TVE(MeleeHeroList[i])] = true
		set ZQ[TVE(MeleeHeroList[i])] = true
		set i = i + 1
	endloop
endfunction
function NCR takes nothing returns nothing
	set Mode__ItemDrop = true
endfunction
function NGR takes nothing returns nothing
	set Mode__EasyMode = true

	call SetPlayerTechResearched(SentinelPlayers[0], 'R004', 1)
	call SetPlayerTechResearched(ScourgePlayers[0], 'R004', 1)

	//设置经验获取不再有用，因为是脚本给予的经验值
	//call SetPlayerHandicapXP(SentinelPlayers[1], 1.5)
	//call SetPlayerHandicapXP(SentinelPlayers[2], 1.5)
	//call SetPlayerHandicapXP(SentinelPlayers[3], 1.5)
	//call SetPlayerHandicapXP(SentinelPlayers[4], 1.5)
	//call SetPlayerHandicapXP(SentinelPlayers[5], 1.5)
	//call SetPlayerHandicapXP(ScourgePlayers[1], 1.5)
	//call SetPlayerHandicapXP(ScourgePlayers[2], 1.5)
	//call SetPlayerHandicapXP(ScourgePlayers[3], 1.5)
	//call SetPlayerHandicapXP(ScourgePlayers[4], 1.5)
	//call SetPlayerHandicapXP(ScourgePlayers[5], 1.5)
endfunction
function NDR takes nothing returns nothing
	set Mode__NoPowerups = true
	call DestroyTrigger(RuneRefreshTrigger)
endfunction
function NFR takes nothing returns nothing
	set Mode__SuperCreeps = true
endfunction
function BDR takes nothing returns nothing
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10, GetObjectName('n0HA'))
	call DisableTrigger(GetTriggeringTrigger())
endfunction
function BFR takes nothing returns nothing
	call DisableTrigger((LoadTriggerHandle(HY,(GetHandleId(GetTriggeringTrigger())), 174)))
	call DisableTrigger(GetTriggeringTrigger())
endfunction
function BGR takes nothing returns nothing
	local trigger N8R = CreateTrigger()
	local trigger t = CreateTrigger()
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., " ")
	call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, 10., "额外指令: 可以在15秒内输入 -noneutrals 取消野怪。")
	call TriggerRegisterTimerEvent(N8R, 15, false)
	call TriggerAddAction(N8R, function BFR)
	call SaveTriggerHandle(HY,(GetHandleId(N8R)), 174,(t))
	call TriggerRegisterPlayerChatEvent(t, HostPlayer, "-noneutrals", true)
	call TriggerAddAction(t, function BDR)
	set N8R = null
	set t = null
endfunction
function PickMode_OnlyMid takes nothing returns nothing
	set Mode__OnlyMid = true
	if Mode__NoNeutrals == false then
		call ExecuteFunc("BGR")
	endif
endfunction
function PickMode_NotBot takes nothing returns nothing
	set Mode__NotBot = true
endfunction
function PickMode_NoMid takes nothing returns nothing
	set Mode__NoMid = true
endfunction
function PickMode_NotTop takes nothing returns nothing
	set Mode__NotTop = true
endfunction
function NMR takes nothing returns nothing
	set Mode__NoRepick = true
	set Mode__NoSwap = true
endfunction
function NPR takes nothing returns nothing
	set GUV = true
endfunction
function NQR takes nothing returns nothing
	set Mode__PoolMode = true
endfunction
function BHR takes nothing returns nothing
	local integer i = 0
	local integer pid
	loop
	exitwhen i > 5
		set pid = GetPlayerId(SentinelPlayers[i])
		call SetPlayerName(SentinelPlayers[i], PlayersName[pid] + " (" + I2S(PlayerKillHerosCount[pid]) + "/" + I2S(PlayerHeroDeathCount[pid]) + " | " + I2S(PlayerCreepLastHitCount[pid]) + "-" + I2S(PlayerCreepDenyCount[pid]) + ")")
		set pid = GetPlayerId(ScourgePlayers[i])
		call SetPlayerName(ScourgePlayers[i], PlayersName[pid] + " (" + I2S(PlayerKillHerosCount[pid]) + "/" + I2S(PlayerHeroDeathCount[pid]) + " | " + I2S(PlayerCreepLastHitCount[pid]) + "-" + I2S(PlayerCreepDenyCount[pid]) + ")")
		set i = i + 1
	endloop
endfunction
function BJR takes nothing returns boolean
	if Mode__ObserverInfo == false then
		if LocalPlayer== ObserverPlayer1 or LocalPlayer== ObserverPlayer2 then
			call BHR()
		endif
	endif
	return false
endfunction
function NSR takes nothing returns nothing
	set Mode__ObserverInfo = true
endfunction
function NTR takes nothing returns nothing
	set Mode__FastRespawn = true
endfunction
function BKR takes nothing returns boolean
	if LocalPlayer== ObserverPlayer1 or LocalPlayer== ObserverPlayer2 then
		if GetTriggerEvalCount(GetTriggeringTrigger()) == 1 then
			call CameraSetupSetDestPosition(G_V, 0, 0, .0)
		else
			call CameraSetupSetDestPosition(G_V, GetCameraTargetPositionX(), GetCameraTargetPositionY(), .0)
		endif
		call CameraSetupApplyForPlayer(true, G_V, LocalPlayer, 0)
		call SetTerrainFogEx(0, .0, 100000., .5, .353, .314, .235)
	endif
	return false
endfunction
function NUR takes nothing returns nothing
	local trigger t = CreateTrigger()
	set Mode__ZoomMode = true
	set G_V = CreateCameraSetup()
	call CameraSetupSetField(G_V, CAMERA_FIELD_ZOFFSET, .0, .0)
	call CameraSetupSetField(G_V, CAMERA_FIELD_ROTATION, 90., .0)
	call CameraSetupSetField(G_V, CAMERA_FIELD_ANGLE_OF_ATTACK, 304., .0)
	call CameraSetupSetField(G_V, CAMERA_FIELD_TARGET_DISTANCE, 2500., .0)
	call CameraSetupSetField(G_V, CAMERA_FIELD_ROLL, .0, .0)
	call CameraSetupSetField(G_V, CAMERA_FIELD_FIELD_OF_VIEW, 70., .0)
	call CameraSetupSetField(G_V, CAMERA_FIELD_FARZ, 16000., .0)
	call CameraSetupSetDestPosition(G_V, .0, .0, .0)
	call TriggerRegisterTimerEvent(t, 180, true)
	call TriggerRegisterTimerEvent(t, .1, false)
	call TriggerAddCondition(t, Condition(function BKR))
	set t = null
endfunction
function BLR takes nothing returns nothing
	local integer i = 1
	local string id
	local player p
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		set id = I2S(GetPlayerId(p))
		call StoreInteger(DrCache, id, "id", i)
		set p = ScourgePlayers[i]
		set id = I2S(GetPlayerId(p))
		call StoreInteger(DrCache, id, "id", i + 5)
		if LocalPlayer == HostPlayer then
			call SyncStoredInteger(DrCache, I2S(GetPlayerId(SentinelPlayers[i])), "id")
			call SyncStoredInteger(DrCache, I2S(GetPlayerId(ScourgePlayers[i])), "id")
		endif
		set i = i + 1
	endloop
	set p = null
endfunction

function BMR takes nothing returns boolean
	if YW then
		call AYR("-sdd3s6fnabborcdusculsp", 2)
	endif
	call BLR()
	call DestroyTrigger(GetTriggeringTrigger())
	return false
endfunction
function BPR takes nothing returns boolean
	set GS = true
	call DestroyTrigger(GetTriggeringTrigger())
	return false
endfunction
function BQR takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	if UnitRemoveAbility(LoadUnitHandle(HY, h, 0), LoadInteger(HY, h, 0)) and GetUnitAbilityLevel(LoadUnitHandle(HY, h, 0), LoadInteger(HY, h, 0)) == 0 then
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
	endif
	set t = null
endfunction
function BSR takes unit u, integer id returns nothing
	local timer t
	local integer h
	if UnitRemoveAbility(u, id) == false then
		set t = CreateTimer()
		set h = GetHandleId(t)
		call TimerStart(t, .5, true, function BQR)
		call SaveUnitHandle(HY, h, 0, u)
		call SaveInteger(HY, h, 0, id)
		set t = null
	endif
endfunction
function BTR takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local real BUR = LoadReal(HY, h, 0)
	local integer buffId = LoadInteger(HY, h, 0)
	local unit d
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call RemoveSavedHandle(HY, GetHandleId(u),'STFU')
		call BSR(u,'B463')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		if BUR < GetGameTime() or GetUnitAbilityLevel(u, buffId) == 0 or LoadBoolean(HY, h,'SLDR') then
			call RemoveSavedHandle(HY, GetHandleId(u),'STFU')
			call UnitRemoveAbility(u,'B463')
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		elseif GetUnitAbilityLevel(u, buffId)> 0 and GetUnitAbilityLevel(u,'B463') == 0 then
			set d = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
			call UnitAddAbility(d,'A463')
			call IssueTargetOrderById(d, 852668, u)
			set d = null
		endif
	else
		if GetUnitAbilityLevel(u, buffId)> 0 then
			if GetIssuedOrderId()>=852008 and GetIssuedOrderId()<= 852013 then
				call EXStopUnit(u)
			endif
		endif
	endif
	set u = null
	set t = null
endfunction
function BWR takes unit u, integer buffId, real durtaion returns nothing
	local trigger t
	local integer h
	local integer hu = GetHandleId(u)
	local unit d
	local real BUR
	if HaveSavedHandle(HY, hu,'STFU') then
		set t = LoadTriggerHandle(HY, hu,'STFU')
		set h = GetHandleId(t)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call SaveTriggerHandle(HY, hu,'STFU', t)
		call TriggerRegisterTimerEvent(t, .02, true)
		call TriggerRegisterDeathEvent(t, u)
		call SaveUnitHandle(HY, h, 0, u)
		call TriggerAddCondition(t, Condition(function BTR))
		call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ISSUED_ORDER)
		call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ISSUED_TARGET_ORDER)
		call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ISSUED_POINT_ORDER)
		set d = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
		call UnitAddAbility(d,'A463')
		call IssueTargetOrderById(d, 852668, u)
		set d = null
	endif
	set BUR = GetGameTime() + durtaion * 1.
	if BUR > LoadReal(HY, h, 0) then
		call SaveInteger(HY, h, 0, buffId)
		call SaveReal(HY, h, 0, BUR)
	endif
	set t = null
endfunction
function BZR takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	call SaveUnitHandle(HY, GetHandleId(p),'wrth', CreateUnit(p,'e00K', 0, 0, 0))
	call ShowUnit(LoadUnitHandle(HY, GetHandleId(p),'wrth'), false)
	call PauseUnit(LoadUnitHandle(HY, GetHandleId(p),'wrth'), true)
	call UnitRemoveAbility(u,'A3DC')
endfunction
// 禁用单位的血精石
function DisableUnitBloodstone takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	call KillUnit(LoadUnitHandle(HY, GetHandleId(p),'wrth'))
	call UnitAddPermanentAbility(u,'A3DC')
	call SetPlayerAbilityAvailable(p,'A3DC', false)
endfunction
function B0R takes unit u, unit t, integer id returns boolean
	local integer i = 0
	local real a
	local boolean b = false
	if IssueTargetOrderById(u, id, t) then
		return true
	else
		call UnitShareVision(t, GetOwningPlayer(u), true)
		if IssueTargetOrderById(u, id, t) then
			set b = true
		else
			set i = 0
			set a = AngleBetweenUnit(u, t)
			loop
				call SetUnitX(u, GetUnitX(u) + 20 * Cos(a * bj_DEGTORAD))
				call SetUnitY(u, GetUnitY(u) + 20 * Sin(a * bj_DEGTORAD))
				set i = i + 1
				if IssueTargetOrderById(u, id, t) then
					set b = true
				endif
			exitwhen GetUnitDistanceEx(u, t)> 1200 or b
			endloop
		endif
		call UnitShareVision(t, GetOwningPlayer(u), false)
	endif
	// debug call SingleDebug(I2S(i) + " steps")
	return b
endfunction
function B1R takes unit d, string orderId, real x, real y returns nothing
	local real cx = GetUnitX(d)
	local real cy = GetUnitY(d)
	local real a = AngleBetweenXY(cx, cy, x, y)* bj_DEGTORAD
	local real B2R = 20 * Cos(a)
	local real B3R = 20 * Sin(a)
	local integer i = 0
	loop
	exitwhen IssuePointOrder(d, orderId, x, y) or i > 20
		call SetUnitX(d, GetUnitX(d) + B2R)
		call SetUnitY(d, GetUnitY(d) + B3R)
		call SaveReal(OtherHashTable2,'wave','000x', x)
		call SaveReal(OtherHashTable2,'wave','000y', y)
		set x = x + B2R
		set y = y + B3R
		set i = i + 1
	endloop
	if i > 20 then
		call UnitRemoveAbility(d,'Avul')
		call IssueTargetOrder(d, orderId, d)
	endif
endfunction
function B4R takes unit u returns real
	if GetUnitAbilityLevel(u,'A1CN') == 1 then	//撒旦主动
		return 2.
	endif
	if GetUnitAbilityLevel(u,'A04T') == 1 then	//撒旦被动
		return .25
	endif
	if GetUnitAbilityLevel(u,'A0II') == 1 then	//疯脸
		return .2
	endif
	if GetUnitAbilityLevel(u,'A09P') == 1 then	//死亡面具和支配头盔
		return .15
	endif
	return .0
endfunction
function B6R takes unit t returns nothing
	call UnitAddAbilityToTimed(t,'A3K2', 1, 15, 0)
	call UnitAddAbilityToTimed(t,'A3K3', 1, 15,'BIcb')
endfunction
function B7R takes unit u, unit t returns boolean
	if GetUnitAbilityLevel(u,'AIcb')> 0 then	//黯灭
		call B6R(t)
		return true
	endif
	return false
endfunction
function CVR takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer hu = LoadInteger(HY, h, 0)
	local real CER = LoadReal(HY, h, 0)
	local real hp = GetWidgetLife(u)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or u == null or LoadReal(HY, h, 1)< GetGameTime() then
		call RemoveSavedHandle(HY, hu,'FRZH')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		if hp < CER or LoadInteger(HY, hu,'AFRZ') == 1 then
			call SaveReal(HY, h, 0, hp)
		else
			call SetWidgetLife(u, CER)
		endif
	endif
	set t = null
	set u = null
endfunction
function CXR takes unit u, real durtaion returns nothing
	local trigger t
	local integer h
	local integer hu = GetHandleId(u)
	if HaveSavedHandle(HY, hu,'FRZH') then
		set t = LoadTriggerHandle(HY, hu,'FRZH')
		set h = GetHandleId(t)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, .1, true)
		call TriggerRegisterDeathEvent(t, u)
		call TriggerAddCondition(t, Condition(function CVR))
		call SaveTriggerHandle(HY, hu,'FRZH', t)
		call SaveInteger(HY, h, 0, hu)
		call SaveUnitHandle(HY, h, 0, u)
		call SaveReal(HY, h, 0, GetWidgetLife(u))
	endif
	call SaveReal(HY, h, 1, durtaion + GetGameTime())
	set t = null
endfunction

//玩家是否选择了此技能
function PlayerHaveAbilityByActive takes player p, integer abid returns boolean
	local integer i = 1
	local integer maxi = 4 + ExtraSkillsCount
	local integer pid = GetPlayerId(p)
	loop
		if HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]] == abid then
			return true
		endif
		set i = i + 1
	exitwhen i > maxi
	endloop
	return false
endfunction

//对切换型技能的筛选,防止拉比克大和技能导致的冲突
//先判断是否窃取的技能,再判断玩家是否选择了此技能
function Rubick_AbilityFilter takes unit u, integer abid returns boolean
	local integer h = GetHandleId(u)
	local integer pid = GetPlayerId(GetOwningPlayer(u))
	if LoadInteger(HY, h, 704) == 0 or LoadInteger(HY, h, 704) == abid then
		return true
	endif
	return PlayerHaveAbilityByActive(GetOwningPlayer(u), abid)
endfunction

function F9R takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	call UnitRemoveAbility(whichUnit,'A140')
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set whichUnit = null
	return false
endfunction
function Y3V takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = GetTriggerUnit()
	call UnitAddPermanentAbility(whichUnit,'A140')
	call TriggerRegisterTimerEvent(t, 6, false)
	call TriggerAddCondition(t, Condition(function F9R))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	set t = null
	set whichUnit = null
endfunction
function GBR takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local integer h = GetHandleId(whichUnit)
	local player p =(LoadPlayerHandle(HY, h, 54))
	local integer level =(LoadInteger(HY, h, 5))
	local texttag tt = CreateTextTag()
	local integer goldBonus
	local integer i = 1
	local unit u
	local player p2
	if level == 1 then
		set goldBonus = 150
	elseif level == 2 then
		set goldBonus = 200
	else
		set goldBonus = 250
	endif
	set goldBonus = AddPlayerResourceGold(p, goldBonus)
	call SetTextTagText(tt, "+" + I2S(goldBonus), .025)
	call SetTextTagPosUnit(tt, PlayerHeroes[GetPlayerId(p)], 100)
	call SetTextTagColor(tt, 255, 220, 0, 255)
	call SetTextTagVelocity(tt, 0, .03)
	call SetTextTagVisibility(tt, LocalPlayer== p)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagLifespan(tt, 3)
	call SetTextTagPermanent(tt, false)
	set PlayersReliableGold[GetPlayerId(p)] = PlayersReliableGold[GetPlayerId(p)] + goldBonus
	set HHV[GetPlayerId(p)] = HHV[GetPlayerId(p)] + goldBonus
	loop
	exitwhen i > 5
		if IsPlayerSentinel(p) then
			set p2 = SentinelPlayers[i]
		else
			set p2 = ScourgePlayers[i]
		endif
		if p2 != p then
			set u = PlayerHeroes[GetPlayerId(p2)]
			if GetUnitDistanceEx(u, whichUnit)< 950 then
				set tt = CreateTextTag()
				if level == 1 then
					set goldBonus = 40
				elseif level == 2 then
					set goldBonus = 80
				else
					set goldBonus = 120
				endif
				set goldBonus = AddPlayerResourceGold(p2, goldBonus)
				call SetTextTagText(tt, "+" + I2S(goldBonus), .025)
				call SetTextTagPosUnit(tt, u, 100)
				call SetTextTagColor(tt, 255, 220, 0, 255)
				call SetTextTagVelocity(tt, 0, .03)
				call SetTextTagVisibility(tt, LocalPlayer== p2)
				call SetTextTagFadepoint(tt, 2)
				call SetTextTagLifespan(tt, 3)
				call SetTextTagPermanent(tt, false)
				set PlayersReliableGold[GetPlayerId(p2)] = PlayersReliableGold[GetPlayerId(p2)] + goldBonus
				set HHV[GetPlayerId(p2)] = HHV[GetPlayerId(p2)] + goldBonus
			endif
		endif
		set i = i + 1
	endloop
	set whichUnit = null
	set p = null
	set p2 = null
	set u = null
	set tt = null
endfunction
function GCR takes nothing returns nothing
	if LoadReal(HY, GetHandleId(GetTriggerUnit()), 314)> GetGameTime() then
		call GBR()
	endif
endfunction
function K7R takes unit u returns nothing
	local boolean K8R = IsPlayerSentinel(GetOwningPlayer(u))
	local boolean K9R = IsPlayerScourge(GetOwningPlayer(u))
	if K9R then
		call UnitShareVision(u, ScourgePlayers[0], false)
		call UnitShareVision(u, ScourgePlayers[1], false)
		call UnitShareVision(u, ScourgePlayers[2], false)
		call UnitShareVision(u, ScourgePlayers[3], false)
		call UnitShareVision(u, ScourgePlayers[4], false)
		call UnitShareVision(u, ScourgePlayers[5], false)
	elseif K8R then
		call UnitShareVision(u, SentinelPlayers[0], false)
		call UnitShareVision(u, SentinelPlayers[1], false)
		call UnitShareVision(u, SentinelPlayers[2], false)
		call UnitShareVision(u, SentinelPlayers[3], false)
		call UnitShareVision(u, SentinelPlayers[4], false)
		call UnitShareVision(u, SentinelPlayers[5], false)
	endif
endfunction
function GEE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local integer OJO = GetPlayerState(GetOwningPlayer(targetUnit), PLAYER_STATE_RESOURCE_GOLD)-GetPlayerState(GetOwningPlayer(whichUnit), PLAYER_STATE_RESOURCE_GOLD)
	local real damageValue
	local unit d = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
	local integer level = GetUnitAbilityLevel(whichUnit,'A44V')
	local integer Z6X = 400 + 400 * level
	call UnitAddAbility(d,'A44W')
	call IssueTargetOrderById(d, 852095, targetUnit)
	set d = null
	if OJO <-Z6X then
		set OJO =-Z6X
	elseif OJO > Z6X then
		set OJO = Z6X
	endif
	if OJO < 0 then
		set damageValue = OJO *(level * .1 + .6)*-1
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, damageValue)
		call CommonTextTag("+" + I2S(R2I(damageValue)), 1, targetUnit, .03, 255, 100, 0, 255)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\ResourceItems\\ResourceEffectTarget.mdl", targetUnit, "origin"))
		call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Other\\ToonBoom\\ToonBoom.mdl", targetUnit, "origin"))
	else
		call SetPlayerState(GetOwningPlayer(targetUnit), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(targetUnit), PLAYER_STATE_RESOURCE_GOLD) + OJO)
		call SetPlayerState(GetOwningPlayer(whichUnit), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(whichUnit), PLAYER_STATE_RESOURCE_GOLD) + OJO)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\ResourceItems\\ResourceEffectTarget.mdl", targetUnit, "origin"))
		call CommonTextTag("+" + I2S(OJO), 1, targetUnit, .03, 255, 200, 0, 255)
		call CommonTextTag("+" + I2S(OJO), 1, whichUnit, .03, 255, 200, 0, 255)
	endif
	set whichUnit = null
	set targetUnit = null
endfunction
function OgreLord_CashInWrap takes nothing returns nothing
	call GEE()
endfunction
// 宇宙兽人大第一次filter 敌对、非建筑、非守卫、存活、非英雄、非熊灵、非元素、非佣兽、非地狱火
// 宇宙兽人大
function LYR takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	call SetUnitAnimationByIndex(whichUnit, 8)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set whichUnit = null
	return false
endfunction
function LZR takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SetUnitAnimationByIndex(whichUnit, 7)
	call TriggerRegisterTimerEvent(t, 2.5, false)
	call TriggerAddCondition(t, Condition(function LYR))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	set t = null
	set whichUnit = null
endfunction
function L_R takes nothing returns nothing
	if GetUnitTypeId(GetTriggerUnit())=='N0M0' then
		call LZR()
	endif
endfunction

function QYR takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call SetUnitAnimationByIndex(LoadUnitHandle(HY, h, 2), 8)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function QZR takes nothing returns nothing
	local timer t
	local unit u = GetTriggerUnit()
	if GetUnitTypeId(u)=='N0MU' then
		set t = CreateTimer()
		call SetUnitAnimationByIndex(u, 7)
		call TimerStart(t, 2.5, false, function QYR)
		call SaveUnitHandle(HY, GetHandleId(t), 2, u)
		set t = null
	endif
	set u = null
endfunction
function SJR takes nothing returns nothing
	call UnitDamageTargetEx(GetTriggerUnit(), GetEnumUnit(), 1, TempReal1)
	call CommonUnitAddStun(GetEnumUnit(), Q2 * .25 + .75, false)
endfunction

function UXR takes unit u returns nothing
	local integer i = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A0A8')
	if i > 0 then
		call UnitAddPermanentAbilitySetLevel(u,'A3IN', i)
		call UnitAddPermanentAbility(u,'AId1'-1 + i)
	endif
endfunction

function YGR takes nothing returns nothing
	call SaveBoolean(ObjectHashTable,'DARK', 0, false)
	call SuspendTimeOfDay(false)
	call SetFloatGameState(GAME_STATE_TIME_OF_DAY, LoadReal(ObjectHashTable,'DARK', 1))
endfunction
function YHR takes real durtaion, boolean b returns nothing
	local real YJR = GetGameTime()
	local real YKR = LoadReal(ObjectHashTable,'DARK', 0)
	local real endTime
	local real YLR
	local real YMR
	set YLR = durtaion / 20.
	if YJR + durtaion > YKR then
		call TimerStart(ZC, durtaion + .1, false, function YGR)
		call SaveReal(ObjectHashTable,'DARK', 0, YJR + durtaion)
		call SuspendTimeOfDay(true)
		if LoadBoolean(ObjectHashTable,'DARK', 0) == false then
			set YJR = GetFloatGameState(GAME_STATE_TIME_OF_DAY)
			set YMR = YJR + YLR
			if YMR >= 24 then
				set YMR = YMR -24.
			endif
			call SaveReal(ObjectHashTable,'DARK', 1, YMR)
		endif
		// debug call SingleDebug(R2S(YMR) + " " + R2S(YLR))
		if b then
			call SetFloatGameState(GAME_STATE_TIME_OF_DAY, 0)
		endif
		call SaveBoolean(ObjectHashTable,'DARK', 0, true)
	endif
endfunction
function ZYR takes nothing returns boolean
	local unit ZZR = GetFilterUnit()
	if IsUnitInGroup(ZZR, LW) then
		set ZZR = null
		return false
	endif
	if IsUnitEnemy(ZZR, GetOwningPlayer(GW)) and GetUnitAbilityLevel(ZZR,'A04R') != 1 and GetWidgetLife(ZZR)> 0 and IsUnitType(ZZR, UNIT_TYPE_STRUCTURE) == false then
		set ZZR = null
		return true
	endif
	set ZZR = null
	return false
endfunction


function VAI takes nothing returns nothing
	local unit K4X =(LoadUnitHandle(HY,(GetHandleId(GetTriggeringTrigger())), 326))
	local real r
	local real g
	local real b
	local integer VNI
	local integer VBI
	local real VCI
	local real BXE
	if GetUnitTypeId(K4X)!='O00P' then
		call DisableTrigger(GetTriggeringTrigger())
	elseif IsUnitDeath(K4X) == false and(LoadBoolean(HY,(GetHandleId(K4X)), 225)) == false then
		set VNI = GetHeroAgi(K4X, true)
		set VBI = GetHeroStr(K4X, true)
		set VCI = RMaxBJ(75 + 2 *(VNI -VBI), 35)
		set r = VCI
		set g = VCI
		set b = VCI
		call SetUnitVertexColorBJ(K4X, r, g, b, GetRandomReal(.0, 10.))
	endif
	set K4X = null
endfunction
function VDI takes nothing returns boolean
	return not IsPickingHero and GetUnitTypeId(GetTriggerUnit())=='O00P' and IsUnitIllusion(GetTriggerUnit()) == false
endfunction
function VFI takes nothing returns nothing
	local trigger t
	if ((LoadBoolean(HY,(GetHandleId(GetTriggerUnit())), 327)) == false) then
		set t = CreateTrigger()
		call SaveUnitHandle(HY,(GetHandleId(t)), 326,(GetTriggerUnit()))
		call SaveTriggerHandle(HY,(GetHandleId(GetTriggerUnit())), 328,(t))
		call TriggerAddAction(t, function VAI)
		call TriggerRegisterTimerEvent(t, 1., true)
		call SaveBoolean(HY,(GetHandleId(GetTriggerUnit())), 327,(true))
		set t = null
	endif
endfunction
// 水人转属性颜色
function MSX takes nothing returns nothing
	local trigger t = CreateTrigger()
	call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
	call TriggerAddCondition(t, Condition(function VDI))
	call TriggerAddAction(t, function VFI)
	set t = null
endfunction

function GetGroupList takes nothing returns nothing
	local string s = null
	local integer i = 100
	set GourpListStr = null
	if UIFrame__DebugLog == 0 then
		return
	endif
	if GetTriggerPlayer() == LocalPlayer then
		loop
		exitwhen i == 240
			if GroupsIsAllocated[i] then
				set s = "单位组" + I2S(i) + "已使用Id:" + I2S(GroupsId[i]) + "\n"
			else
				set s = "单位组" + I2S(i) + "号 空闲\n"
			endif
			set GourpListStr = GourpListStr + s
			set i = i + 1
		endloop
		call DzFrameShow( UIFrame__DebugLog, true )
		call DzFrameSetText(DzFrameFindByName("DebugLogArea", 0), GourpListStr)
	endif
endfunction

function X5I takes nothing returns boolean
	local destructable d = GetFilterDestructable()
	local real x
	local real y
	if (IsTreeDestructable(d) or GetDestructableTypeId(d)=='B005') and GetWidgetLife(d)> 0 then
		set x = GetWidgetX(d)-Temp__ArrayReal[ 201]
		set y = GetWidgetY(d)-Temp__ArrayReal[ 202]
		if Temp__ArrayReal[ 200]> SquareRoot(x * x + y * y) then
			call SaveBoolean(ObjectHashTable, 99999, 99995, true)
		endif
	endif
	set d = null
	return false
endfunction
// 坐标的范围内是否有树
function IsPointHaveTreeInRange takes real x, real y, real ZRO returns boolean
	local rect r = null
	set Temp__ArrayReal[ 200] = ZRO
	set Temp__ArrayReal[ 201] = x
	set Temp__ArrayReal[ 202] = y
	set ZRO = ZRO + 150
	set r = Rect(x -ZRO, y -ZRO, x + ZRO, y + ZRO)
	call SaveBoolean(ObjectHashTable, 99999, 99995, false)
	call EnumDestructablesInRect(r, Condition(function X5I), null)
	call RemoveRect(r)
	set r = null
	return LoadBoolean(ObjectHashTable, 99999, 99995)
endfunction

function D2IIII takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit D3I = LoadUnitHandle(HY, h, 0)
	local boolean b = GetUnitAbilityLevel( D3I, 'C022' ) == 0
	local real damageValue
	local unit u
	local integer j = LoadInteger(HY, h, 0)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or b == true then
		if j > 0 then
			loop
				set u = LoadUnitHandle(HY, h, j)
				call UnitRemoveAbility(u,'A3KG')
				call UnitRemoveAbility(u,'B3KG')
				call RemoveSavedHandle(HY, GetHandleId(u),'A3KG')
				set j = j -1
			exitwhen j <= 0
			endloop
		endif
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		if j > 0 then
			loop
				set u = LoadUnitHandle(HY, h, j)
				if GetUnitDistanceEx(D3I, u)< 900 then
					if GetUnitAbilityLevel(u,'A3KG') == 0 then
						call UnitAddPermanentAbility(u,'A3KG')
						call SaveUnitHandle(HY, GetHandleId(u),'A3KG', D3I)
					endif
				else
					call UnitRemoveAbility(u,'A3KG')
					call UnitRemoveAbility(u,'B3KG')
					call RemoveSavedHandle(HY, GetHandleId(u),'A3KG')
				endif
				set j = j -1
			exitwhen j <= 0
			endloop
		endif
	endif
	set u = null
	set t = null
	set D3I = null
endfunction
function D4I takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local player p = GetOwningPlayer(u)
	local integer i = 1
	local integer k = 5
	local boolean b = false
	local integer j = 0
	if IsPlayerScourge(p) then
		set b = true
	endif
	loop
		if b then
			if PlayerHeroes[GetPlayerId(ScourgePlayers[i])]!= null and PlayerHeroes[GetPlayerId(ScourgePlayers[i])]!= u then
				set j = j + 1
				call SaveUnitHandle(HY, h, j, PlayerHeroes[GetPlayerId(ScourgePlayers[i])])
			endif
		else
			if PlayerHeroes[GetPlayerId(SentinelPlayers[i])]!= null and PlayerHeroes[GetPlayerId(SentinelPlayers[i])]!= u then
				set j = j + 1
				call SaveUnitHandle(HY, h, j, PlayerHeroes[GetPlayerId(SentinelPlayers[i])])
			endif
		endif
		set i = i + 1
	exitwhen i > k
	endloop
	call TriggerRegisterDeathEvent(t, u)
	call TriggerRegisterTimerEvent(t, .1, true)
	call SaveInteger(HY, h, 0, j)
	call TriggerAddCondition(t, Condition(function D2IIII))
	call SaveUnitHandle(HY, h, 0, u)
	call TriggerEvaluate(t)
	set t = null
endfunction
//回光返照
function UnitSpellEffect__BorrowedTime takes unit u, integer DSR returns nothing
	local timer t = CreateTimer()
	local player trigPlayer = GetOwningPlayer(u)
	local integer h = GetHandleId(t)
	local integer lv = GetUnitAbilityLevel(u,'A0NS') //技能等级
	local boolean isSelected = IsUnitSelected(u, trigPlayer) //玩家是否选择了该单位
	local real dur = 0
	local integer id ='A0NS'
	local real cool = 100 - lv * 10
	call GBX(u)
	if lv == 0 then
		set lv = GetUnitAbilityLevel(u,'A1DA')
		set dur = 2.5 + lv * 1.
		set id ='A1DA'
	else
		set dur = 2.7 + .3 * lv
	endif
	//if GetUnitAbilityLevel(u,'A39S') == 1 then
	//	set cool = cool * 0.75
	//endif
	call StartUnitAbilityCooldown(u, id)
	if trigPlayer == LocalPlayer and isSelected then
		call SelectUnit(u, true) //让玩家再选择他
	endif
	call UnitAddAbilityLevel1ToTimed(u,'C022','D022', dur) // 添加Buff
	if id == 'A1DA' then
		call D4I(u)
	endif

	//call SaveInteger(ObjectHashTable, h, 1, R2I(YDWEGetUnitAbilityDataReal(u, id, lv, 105))-R2I(dur))
	//call SaveBoolean(ObjectHashTable, DSR,'A0NS', true)
	//call SaveBoolean(ObjectHashTable,'A0NS', DSR, false)
	//call SaveInteger(ObjectHashTable, h, 0, DSR)
	//call SaveBoolean(ObjectHashTable, h, 0, false)
	//call TimerStart(t, dur, false, function D1I)
	//call SaveTimerHandle(HY, DSR,'A0NS', t)
	set t = null
	set trigPlayer = null
endfunction
function D6I takes unit u, real d returns nothing
	local integer hu = GetHandleId(u)
	if LoadBoolean( ExtraHT, hu, HTKEY_HAS_BORROWEDTIME ) and YDWEGetUnitAbilityState(u, 'A0NS', 1) == 0. and YDWEGetUnitAbilityState(u, 'A1DA', 1) == 0. and 400 > GetWidgetLife(u) and not IsUnitBroken(u) then
		call UnitSpellEffect__BorrowedTime(u, hu)
	endif
endfunction
function H0I takes unit u returns nothing
	local integer i = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A0A8')
	if i > 0 then
		if GetUnitTypeId(u)=='n019'then
			call UnitAddPermanentAbilitySetLevel(u,'A3IT', i)
			call UnitAddPermanentAbilitySetLevel(u,'A3IR', i)
		elseif i > 1 then
			call UnitAddPermanentAbilitySetLevel(u,'A3IS', i -1)
		endif
	endif
endfunction

function U1F takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit LHI =(LoadUnitHandle(HY, h, 19))
	call PauseTimer(t)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set LHI = null
endfunction

function LSI takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local unit u = LoadUnitHandle(ObjectHashTable, GetHandleId(t), 0)
	if GetUnitAbilityLevel(u,'B0C2') == 0 then
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u),'A081')
		call DestroyTimerAndFlushHT_P(t)
		set t = null
		set u = null
		return
	endif
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", u, "chest"))
	set t = null
	set u = null
endfunction
function LTI takes unit u, integer h returns nothing
	local timer t = CreateTimer()
	call SaveTimerHandle(ObjectHashTable, h,'A081', t)
	call SaveUnitHandle(ObjectHashTable, GetHandleId(t), 0, u)
	call TimerStart(t, .1, true, function LSI)
	set t = null
endfunction
function LUI takes unit u, unit t returns nothing
	local integer h = GetHandleId(t)
	local integer abilLevel = GetUnitAbilityLevel(u,'A081')
	if abilLevel > 0 and GetUnitAbilityLevel(t,'B0C2') == 1 and HaveSavedHandle(ObjectHashTable, h,'A081') == false then
		call LTI(t, GetHandleId(t))
		if LoadBoolean(HY, h, 4306) then
			call UnitDamageTargetEx(u, t, 1, abilLevel * 10+ 30)
		endif
	endif
endfunction
function LWI takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 30)
	local integer hu = GetHandleId(u)
	local integer c = LoadInteger(HY, h, 1)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or c == 1 then
		call UnitAddStateBonus(u, LoadInteger(HY, h, 2), UNIT_BONUS_ARMOR)
		call RemoveSavedHandle(HY, hu,'A0VW')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call SaveInteger(HY, h, 1, c -1)
	endif
	set t = null
	set u = null
endfunction
function LYI takes unit u returns nothing
	local trigger t
	local integer h
	local integer level
	local integer c
	if HaveSavedHandle(HY, GetHandleId(u),'A0VW') then
		set t = LoadTriggerHandle(HY, GetHandleId(u),'A0VW')
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, 5, false)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call SaveTriggerHandle(HY, GetHandleId(u),'A0VW', t)
		call TriggerRegisterTimerEvent(t, 5, false)
		call TriggerRegisterDeathEvent(t, u)
		call SaveUnitHandle(HY, h, 30, u)
		call TriggerAddCondition(t, Condition(function LWI))
	endif
	set c = LoadInteger(HY, h, 2)
	if c < 10 then
		call SaveInteger(HY, h, 2, c + 1)
		call UnitSubStateBonus(u, 1, UNIT_BONUS_ARMOR)
	endif
	call SaveInteger(HY, h, 1, LoadInteger(HY, h, 1) + 1)
	set t = null
endfunction
function LZI takes nothing returns boolean
	local real d
	if GetUnitAbilityLevel(GetTriggerUnit(),'B091')> 0 and GetUnitAbilityLevel(GetEventDamageSource(),'A0VV')> 0 and(LoadUnitHandle(HY,(GetHandleId(GetTriggeringTrigger())), 2)) == GetEventDamageSource() then
		call UnitRemoveAbility(GetTriggerUnit(),'B091')
		call DisableTrigger(GetTriggeringTrigger())
		call LYI(GetTriggerUnit())
		call FlushChildHashtable(HY,(GetHandleId(GetTriggeringTrigger())))
		call DestroyTrigger(GetTriggeringTrigger())
	endif
	return false
endfunction
function L_I takes nothing returns nothing
	local trigger t
	local unit targetUnit
	local unit whichUnit
	if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
		set targetUnit = GetSpellTargetUnit()
		set whichUnit = GetTriggerUnit()
	else
		set targetUnit = GetTriggerUnit()
		set whichUnit = GetAttacker()
	endif
	if IsUnitIllusion(whichUnit) == false then
		set t = CreateTrigger()
		call SaveUnitHandle(HY,(GetHandleId(t)), 2,(whichUnit))
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
		call TriggerAddCondition(t, Condition(function LZI))
	endif
	set t = null
	set targetUnit = null
	set whichUnit = null
endfunction
function L0I takes nothing returns boolean
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
		if GetUnitAbilityLevel(GetAttacker(),'A0VV')> 0 and(LoadBoolean(HY,(GetHandleId(GetTriggeringTrigger())), 3008)) and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false and GetAttacker()==(LoadUnitHandle(HY,(GetHandleId(GetTriggeringTrigger())), 2)) then
			call L_I()
		endif
	elseif GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER then
		if (GetIssuedOrderId()== 852255) then
			call SaveBoolean(HY,(GetHandleId(GetTriggeringTrigger())), 3008,(true))
		elseif (GetIssuedOrderId()== 852256) then
			call SaveBoolean(HY,(GetHandleId(GetTriggeringTrigger())), 3008,(false))
		endif
	elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId()=='A0VV' then
		call L_I()
	endif
	return false
endfunction
function L1I takes unit whichUnit returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
	call TriggerRegisterUnitEvent(t, whichUnit, EVENT_UNIT_SPELL_EFFECT)
	call TriggerRegisterUnitEvent(t, whichUnit, EVENT_UNIT_ISSUED_ORDER)
	call TriggerAddCondition(t, Condition(function L0I))
	call SaveUnitHandle(HY,(GetHandleId(t)), 2,(whichUnit))
	call SaveBoolean(HY,(GetHandleId(t)), 3008,(true))
	set t = null
endfunction
function L2I takes nothing returns boolean
	if not IsPickingHero then
		if (IsPlayerSkillPickedByIndex(GetOwningPlayer(GetTriggerUnit()), 316) or IsPlayerSkillPickedByIndex(GetOwningPlayer(GetTriggerUnit()), 212)) and IsUnitIllusion(GetTriggerUnit()) == false then
			set TempUnit = GetTriggerUnit()
		elseif IsPlayerSkillPickedByIndex(GetOwningPlayer(GetTriggerUnit()), 356) and IsUnitIllusion(GetTriggerUnit()) == false and GetUnitTypeId(GetTriggerUnit())!='H00J' then
			set TempUnit = GetTriggerUnit()
			call ExecuteFunc("L3I")
		endif
	endif
	return false
endfunction

function Q_A takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if GetGameTime()> LoadReal(HY, h, 0) or GetUnitAbilityLevel(u,'B0DM') == 0 then
		call UnitRemoveAbility(u,'A2OV')
		call UnitRemoveAbility(u,'A2OU')
		call UnitRemoveAbility(u,'B0DM')
		call RemoveSavedHandle(HY, GetHandleId(u),'A2OV')
		call FlushChildHashtable(HY, h)
		call PauseTimer(t)
		call DestroyTimer(t)
	else
		call UnitDamageTargetEx(LoadUnitHandle(HY, h, 1), u, 1, 4)
	endif
	set u = null
	set t = null
endfunction
function Q0A takes unit u, unit sou, boolean b returns nothing
	local timer t = LoadTimerHandle(HY, GetHandleId(u),'A2OV')
	local integer h
	local integer id
	if b then
		set id = 'A2OV'
	else
		set id = 'A2OU'
	endif
	if t != null then
		set h = GetHandleId(t)
		if b != LoadBoolean(HY, h, 1) then
			call UnitRemoveAbility(u,'A2OV')
			call UnitRemoveAbility(u,'A2OU')
			call UnitRemoveAbility(u,'B0DM')
			call UnitAddPermanentAbility(u, id)
		endif
	else
		set t = CreateTimer()
		set h = GetHandleId(t)
		call TimerStart(t, 1., true, function Q_A)
		call UnitAddPermanentAbility(u, id)
		call SaveUnitHandle(HY, h, 0, u)
		call SaveUnitHandle(HY, h, 1, sou)
		call SaveTimerHandle(HY, GetHandleId(u),'A2OV', t)
	endif
	call SaveBoolean(HY, h, 1, b)
	call SaveReal(HY, h, 0, GetGameTime() + 4.)
	set t = null
endfunction

function QYA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	if GetGameTime()> LoadReal(HY, h, 0) or GetUnitAbilityLevel(LoadUnitHandle(HY, h, 0),'A40W') == 0 then
		call ResetUnitVertexColor(LoadUnitHandle(HY, h, 0))
		call UnitRemoveAbility(LoadUnitHandle(HY, h, 0),'A40W')
		call UnitRemoveAbility(LoadUnitHandle(HY, h, 0),'B0HF')
		call RemoveSavedHandle(HY, GetHandleId(LoadUnitHandle(HY, h, 0)),'A40W')
		call FlushChildHashtable(HY, h)
		call PauseTimer(t)
		call DestroyTimer(t)
	endif
	set t = null
endfunction
function QZA takes unit u, boolean ZOO returns nothing
	local timer t = LoadTimerHandle(HY, GetHandleId(u),'A40W')
	local integer h
	if t != null then
		set h = GetHandleId(t)
	else
		set t = CreateTimer()
		set h = GetHandleId(t)
		call TimerStart(t, .1, true, function QYA)
		call UnitAddPermanentAbility(u,'A40W')
		call SaveUnitHandle(HY, h, 0, u)
		call SaveTimerHandle(HY, GetHandleId(u),'A40W', t)
	endif
	if ZOO then
		call SaveReal(HY, h, 0, GetGameTime() + 5)
	else
		call SaveReal(HY, h, 0, GetGameTime() + 2.5)
	endif
	call JFX(u)
	set t = null
endfunction

function TGA takes unit whichUnit, unit targetUnit, integer i returns nothing
	if i == 1 then
		call UnitDamageTargetEx(whichUnit, targetUnit, 2, 40 + 20 * GetUnitAbilityLevel(whichUnit,'A0JJ'))
		call CommonUnitAddStun(targetUnit, 1., true)
	elseif i == 2 then
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, 30 + 10 * GetUnitAbilityLevel(whichUnit,'A081'))
		call CommonUnitAddStun(targetUnit, 1., true)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", targetUnit, "chest"))
	elseif i == 3 then
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, 10 + 10 * GetUnitAbilityLevel(whichUnit,'A09E'))
		call CommonUnitAddStun(targetUnit, .4 + .4 * GetUnitAbilityLevel(whichUnit,'A09E'), true)
	elseif i == 4 then
		call CommonUnitAddStun(targetUnit, 1.4, true)
	elseif i == 5 then
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, 100)
		call CommonUnitAddStun(targetUnit, 0.01, true)
	elseif i == 6 then
		call CommonUnitAddStun(targetUnit, 1., true)
	endif
endfunction
function QJI takes unit whichUnit returns boolean
	return GetUnitTypeId(whichUnit)==('H00I') or GetUnitTypeId(whichUnit)==('H00J')
endfunction
function QKI takes nothing returns nothing
	local integer QLI = GetHandleId(GetTriggeringTrigger())
	local player p =(LoadPlayerHandle(HY,(QLI), 370))
	local integer QMI = GetHandleId(p)
	local unit S2X =(LoadUnitHandle(HY,(QMI), 699))
	local unit S3X =(LoadUnitHandle(HY,(QMI), 700))
	local unit S4X =(LoadUnitHandle(HY,(QMI), 701))
	local unit S5X =(LoadUnitHandle(HY,(QMI), 702))
	local unit S6X =(LoadUnitHandle(HY,(QMI), 703))
	local integer QPI = GetUnitAbilityLevel(S2X,'Aamk')* 2
	local integer VNI = GetHeroAgi(S2X, false)
	local integer QQI = GetHeroAgi(S2X, true)-VNI -QPI
	local integer VBI = GetHeroStr(S2X, false)
	local integer QSI = GetHeroStr(S2X, true)-VBI -QPI
	local integer QTI = GetHeroInt(S2X, false)
	local integer QUI = GetHeroInt(S2X, true)-QTI -QPI
	local real QWI = .25
	local integer QYI = R2I(VNI + QQI * QWI)
	local integer QZI = R2I(VBI + QSI * QWI)
	local integer Q_I = R2I(QTI + QUI * QWI)
	if GetWidgetLife(S2X)> 1 then
		if S3X != null then
			call SetHeroAgi(S3X, QYI, false)
			call SetHeroStr(S3X, QZI, false)
			call SetHeroInt(S3X, Q_I, false)
		endif
		if S4X != null then
			call SetHeroAgi(S4X, QYI, false)
			call SetHeroStr(S4X, QZI, false)
			call SetHeroInt(S4X, Q_I, false)
		endif
		if S5X != null then
			call SetHeroAgi(S5X, QYI, false)
			call SetHeroStr(S5X, QZI, false)
			call SetHeroInt(S5X, Q_I, false)
		endif
		if S6X != null then
			call SetHeroAgi(S6X, QYI, false)
			call SetHeroStr(S6X, QZI, false)
			call SetHeroInt(S6X, Q_I, false)
		endif
	endif
	set p = null
	set S2X = null
	set S3X = null
	set S4X = null
	set S5X = null
	set S6X = null
endfunction
function Q0I takes nothing returns nothing
	local integer QLI = GetHandleId(GetTriggeringTrigger())
	local player p =(LoadPlayerHandle(HY,(QLI), 370))
	local integer QMI = GetHandleId(p)
	local unit S2X =(LoadUnitHandle(HY,(QMI), 699))
	local unit S3X =(LoadUnitHandle(HY,(QMI), 700))
	local unit S4X =(LoadUnitHandle(HY,(QMI), 701))
	local unit S5X =(LoadUnitHandle(HY,(QMI), 702))
	local unit S6X =(LoadUnitHandle(HY,(QMI), 703))
	local integer Q1I = GetHandleId(S2X)
	local integer Q2I = GetHandleId(S3X)
	local integer Q3I = GetHandleId(S4X)
	local integer Q4I = GetHandleId(S5X)
	local integer Q5I = GetHandleId(S6X)
	local integer Q6I =(LoadInteger(HY,(Q1I), 367))
	local integer Q7I =(LoadInteger(HY,(Q1I), 368))
	local integer Q8I =(LoadInteger(HY,(Q2I), 367))
	local integer Q9I =(LoadInteger(HY,(Q2I), 368))
	local integer SVI =(LoadInteger(HY,(Q3I), 367))
	local integer SEI =(LoadInteger(HY,(Q3I), 368))
	local integer SXI =(LoadInteger(HY,(Q4I), 367))
	local integer SOI =(LoadInteger(HY,(Q4I), 368))
	local integer SRI =(LoadInteger(HY,(Q5I), 367))
	local integer SII =(LoadInteger(HY,(Q5I), 368))
	local integer SAI = GetHeroXP(S2X)
	local integer SNI = GetHeroXP(S3X)
	local integer SBI = GetHeroXP(S4X)
	local integer SCI = GetHeroXP(S5X)
	local integer SDI = GetHeroXP(S6X)
	local integer SFI = SAI -Q6I -Q7I
	local integer SGI = SNI -Q8I -Q9I
	local integer SHI = SBI -SVI -SEI
	local integer SJI = SCI -SXI -SOI
	local integer SKI = SDI -SRI -SII
	if GetWidgetLife(S2X)> 1 then
		set Q6I = Q6I + SFI
		set Q8I = Q8I + SGI
		set SVI = SVI + SHI
		set SXI = SXI + SJI
		set SRI = SRI + SKI
		if S2X != null then
			call AddHeroXPSimple(S3X, SFI, false)
			if GetHeroXP(S3X) != SNI then
				set Q9I = Q9I + SFI
			endif
			call AddHeroXPSimple(S4X, SFI, false)
			if GetHeroXP(S4X) != SBI then
				set SEI = SEI + SFI
			endif
			call AddHeroXPSimple(S5X, SFI, false)
			if GetHeroXP(S5X) != SCI then
				set SOI = SOI + SFI
			endif
			call AddHeroXPSimple(S6X, SFI, false)
			if GetHeroXP(S6X) != SDI then
				set SII = SII + SFI
			endif
		endif
		if S3X != null then
			call AddHeroXPSimple(S2X, SGI, false)
			if GetHeroXP(S2X) != SAI then
				set Q7I = Q7I + SGI
			endif
			call AddHeroXPSimple(S4X, SGI, false)
			if GetHeroXP(S4X) != SBI then
				set SEI = SEI + SGI
			endif
			call AddHeroXPSimple(S5X, SGI, false)
			if GetHeroXP(S5X) != SCI then
				set SOI = SOI + SGI
			endif
			call AddHeroXPSimple(S6X, SGI, false)
			if GetHeroXP(S6X) != SDI then
				set SII = SII + SGI
			endif
		endif
		if S4X != null then
			call AddHeroXPSimple(S3X, SHI, false)
			if GetHeroXP(S3X) != SNI then
				set Q9I = Q9I + SHI
			endif
			call AddHeroXPSimple(S2X, SHI, false)
			if GetHeroXP(S2X) != SAI then
				set Q7I = Q7I + SHI
			endif
			call AddHeroXPSimple(S5X, SHI, false)
			if GetHeroXP(S5X) != SCI then
				set SOI = SOI + SHI
			endif
			call AddHeroXPSimple(S6X, SHI, false)
			if GetHeroXP(S6X) != SDI then
				set SII = SII + SHI
			endif
		endif
		if S5X != null then
			call AddHeroXPSimple(S3X, SJI, false)
			if GetHeroXP(S3X) != SNI then
				set Q9I = Q9I + SJI
			endif
			call AddHeroXPSimple(S4X, SJI, false)
			if GetHeroXP(S4X) != SBI then
				set SEI = SEI + SJI
			endif
			call AddHeroXPSimple(S2X, SJI, false)
			if GetHeroXP(S2X) != SAI then
				set Q7I = Q7I + SJI
			endif
			call AddHeroXPSimple(S6X, SJI, false)
			if GetHeroXP(S6X) != SDI then
				set SII = SII + SJI
			endif
		endif
		if S6X != null then
			call AddHeroXPSimple(S3X, SKI, false)
			if GetHeroXP(S3X) != SNI then
				set Q9I = Q9I + SKI
			endif
			call AddHeroXPSimple(S4X, SKI, false)
			if GetHeroXP(S4X) != SBI then
				set SEI = SEI + SKI
			endif
			call AddHeroXPSimple(S2X, SKI, false)
			if GetHeroXP(S2X) != SAI then
				set Q7I = Q7I + SKI
			endif
			call AddHeroXPSimple(S5X, SKI, false)
			if GetHeroXP(S5X) != SCI then
				set SOI = SOI + SKI
			endif
		endif
		call SaveInteger(HY,(Q1I), 367,(Q6I))
		call SaveInteger(HY,(Q1I), 368,(Q7I))
		call SaveInteger(HY,(Q2I), 367,(Q8I))
		call SaveInteger(HY,(Q2I), 368,(Q9I))
		call SaveInteger(HY,(Q3I), 367,(SVI))
		call SaveInteger(HY,(Q3I), 368,(SEI))
		call SaveInteger(HY,(Q4I), 367,(SXI))
		call SaveInteger(HY,(Q4I), 368,(SOI))
		call SaveInteger(HY,(Q5I), 367,(SRI))
		call SaveInteger(HY,(Q5I), 368,(SII))
	endif
	set p = null
	set S2X = null
	set S3X = null
	set S4X = null
	set S5X = null
	set S6X = null
endfunction
function SLI takes nothing returns boolean
	return QJI(GetTriggerUnit()) and IsUnitIllusion(GetTriggerUnit()) == false
endfunction
function SMI takes unit SPI, unit trigUnit returns nothing
	local trigger t =(LoadTriggerHandle(HY,(GetHandleId(GetOwningPlayer(trigUnit))), 369))
	local integer i = 0
	local boolean SQI = false
	local boolean SSI = false
	local boolean STI = false
	local boolean SUI = false
	local boolean SWI = false
	local boolean SYI = false
	local boolean SZI = false
	local boolean S_I = false
	local boolean S0I = false
	call DisableTrigger(t)
	call DisableTrigger(UnitManipulatItemTrig)
	loop
	exitwhen i > 5
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_BootsOfSpeed]) then
			set SQI = true
		endif
		if (GetItemTypeId(UnitItemInSlot(trigUnit, i)))==(ItemRealId[Item_BootsOfTravel]) then
			set SSI = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_PowerTreadsIntelligence]) then
			set STI = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_PowerTreadsStrength]) then
			set SUI = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_PowerTreadsAgility]) then
			set SWI = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_PhaseBoots]) then
			set SYI = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_ArcaneBoots]) then
			set SZI = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_TranquilBoots]) then
			set S_I = true
		endif
		if GetItemTypeId(UnitItemInSlot(trigUnit, i))==(ItemRealId[Item_DisabledTranquilBoots]) then
			set S0I = true
		endif
		set i = i + 1
	endloop
	if S0I then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_DisabledTranquilBoots]), 0, 0))
	elseif S_I then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_TranquilBoots]), 0, 0))
	elseif SZI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_ArcaneBoots]), 0, 0))
	elseif SYI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_PhaseBoots]), 0, 0))
	elseif SWI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_PowerTreadsAgility]), 0, 0))
	elseif SUI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_PowerTreadsStrength]), 0, 0))
	elseif STI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_PowerTreadsIntelligence]), 0, 0))
	elseif SSI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_BootsOfTravel]), 0, 0))
	elseif SQI then
		call UnitAddItem(SPI, CreateItem((ItemRealId[Item_BootsOfSpeed]), 0, 0))
	endif
	call EnableTrigger(t)
	call EnableTrigger(UnitManipulatItemTrig)
	set t = null
endfunction
function S1I takes nothing returns nothing
	local unit S3I = GetTriggerUnit()
	local integer i = 0
	local boolean SQI = false
	local boolean SSI = false
	local boolean STI = false
	local boolean SUI = false
	local boolean SWI = false
	local boolean SYI = false
	local boolean SZI = false
	local boolean S_I = false
	local boolean S0I = false
	local integer QMI = GetHandleId(GetOwningPlayer(S3I))
	local unit S2X =(LoadUnitHandle(HY,(QMI), 699))
	local unit S3X =(LoadUnitHandle(HY,(QMI), 700))
	local unit S4X =(LoadUnitHandle(HY,(QMI), 701))
	local unit S5X =(LoadUnitHandle(HY,(QMI), 702))
	local unit S6X =(LoadUnitHandle(HY,(QMI), 703))
	local integer JCX
	local boolean S4I = false
	local integer S5I = 0
	local integer S6I = 0
	local integer S7I = 0
	local integer S8I = 0
	local integer S9I = 0
	local integer TVI = 0
	local integer TEI = 0
	local integer TXI = 0
	local integer TOI = 0
	call DisableTrigger(GetTriggeringTrigger())
	if GetUnitTypeId(S3I)==('H00J') then
		call UnitRemoveItemFromSlot(S3I, 0)
		call EnableTrigger(GetTriggeringTrigger())
		return
	endif
	if not(GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_BootsOfSpeed]) or(GetItemTypeId(GetManipulatedItem()))==(ItemRealId[Item_BootsOfTravel]) or GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_PowerTreadsIntelligence]) or GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_PowerTreadsStrength]) or GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_PowerTreadsAgility]) or(GetItemTypeId(GetManipulatedItem()))==(ItemRealId[Item_PhaseBoots]) or GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_ArcaneBoots]) or GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_TranquilBoots]) or GetItemTypeId(GetManipulatedItem())==(ItemRealId[Item_DisabledTranquilBoots])) then
		call EnableTrigger(GetTriggeringTrigger())
		return
	endif
	call DisableTrigger(UnitManipulatItemTrig)
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_DROP_ITEM then
		set S4I = true
	endif
	loop
	exitwhen i > 5
		set JCX = GetItemTypeId(UnitItemInSlot(S3I, i))
		if JCX ==(ItemRealId[Item_BootsOfSpeed]) then
			set S5I = S5I + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(S5I > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set SQI = true
			endif
		endif
		if (JCX)==(ItemRealId[Item_BootsOfTravel]) then
			set S6I = S6I + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(S6I > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set SSI = true
			endif
		endif
		if JCX ==(ItemRealId[Item_PowerTreadsIntelligence]) then
			set S7I = S7I + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(S7I > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set STI = true
			endif
		endif
		if JCX ==(ItemRealId[Item_PowerTreadsStrength]) then
			set S8I = S8I + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(S8I > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set SUI = true
			endif
		endif
		if JCX ==(ItemRealId[Item_PowerTreadsAgility]) then
			set S9I = S9I + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(S9I > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set SWI = true
			endif
		endif
		if (JCX)==(ItemRealId[Item_PhaseBoots]) then
			set TVI = TVI + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(TVI > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set SYI = true
			endif
		endif
		if JCX ==(ItemRealId[Item_ArcaneBoots]) then
			set TEI = TEI + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(TEI > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set SZI = true
			endif
		endif
		if JCX ==(ItemRealId[Item_TranquilBoots]) then
			set TXI = TXI + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(TXI > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set S_I = true
			endif
		endif
		if JCX ==(ItemRealId[Item_DisabledTranquilBoots]) then
			set TOI = TOI + 1
			if (not(S4I and JCX == GetItemTypeId(GetManipulatedItem()))) or(TXI > 1 and JCX == GetItemTypeId(GetManipulatedItem())) then
				set S0I = true
			endif
		endif
		set i = i + 1
	endloop
	call RemoveItem(UnitRemoveItemFromSlot(S3X, 0))
	if S4X != null then
		call RemoveItem(UnitRemoveItemFromSlot(S4X, 0))
	endif
	if S5X != null then
		call RemoveItem(UnitRemoveItemFromSlot(S5X, 0))
	endif
	if S6X != null then
		call RemoveItem(UnitRemoveItemFromSlot(S6X, 0))
	endif
	if S0I then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_DisabledTranquilBoots]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_DisabledTranquilBoots]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_DisabledTranquilBoots]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_DisabledTranquilBoots]), 0, 0))
		endif
	elseif S_I then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_TranquilBoots]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_TranquilBoots]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_TranquilBoots]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_TranquilBoots]), 0, 0))
		endif
	elseif SZI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_ArcaneBoots]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_ArcaneBoots]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_ArcaneBoots]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_ArcaneBoots]), 0, 0))
		endif
	elseif SYI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_PhaseBoots]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_PhaseBoots]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_PhaseBoots]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_PhaseBoots]), 0, 0))
		endif
	elseif SWI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_PowerTreadsAgility]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_PowerTreadsAgility]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_PowerTreadsAgility]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_PowerTreadsAgility]), 0, 0))
		endif
	elseif SUI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_PowerTreadsStrength]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_PowerTreadsStrength]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_PowerTreadsStrength]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_PowerTreadsStrength]), 0, 0))
		endif
	elseif STI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_PowerTreadsIntelligence]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_PowerTreadsIntelligence]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_PowerTreadsIntelligence]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_PowerTreadsIntelligence]), 0, 0))
		endif
	elseif SSI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_BootsOfTravel]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_BootsOfTravel]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_BootsOfTravel]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_BootsOfTravel]), 0, 0))
		endif
	elseif SQI then
		call UnitAddItem(S3X, CreateItem((ItemRealId[Item_BootsOfSpeed]), 0, 0))
		if S4X != null then
			call UnitAddItem(S4X, CreateItem((ItemRealId[Item_BootsOfSpeed]), 0, 0))
		endif
		if S5X != null then
			call UnitAddItem(S5X, CreateItem((ItemRealId[Item_BootsOfSpeed]), 0, 0))
		endif
		if S6X != null then
			call UnitAddItem(S6X, CreateItem((ItemRealId[Item_BootsOfSpeed]), 0, 0))
		endif
	endif
	call EnableTrigger(GetTriggeringTrigger())
	call EnableTrigger(UnitManipulatItemTrig)
	set S3I = null
	set S4X = null
	set S5X = null
	set S6X = null
	set S2X = null
	set S3X = null
endfunction
function TRI takes unit TII, integer TAI returns nothing
	local integer QMI = GetHandleId(GetOwningPlayer(TII))
	local unit S2X =(LoadUnitHandle(HY,(QMI), 699))
	local unit S3X =(LoadUnitHandle(HY,(QMI), 700))
	local unit S4X =(LoadUnitHandle(HY,(QMI), 701))
	local unit S5X =(LoadUnitHandle(HY,(QMI), 702))
	local unit S6X =(LoadUnitHandle(HY,(QMI), 703))
	if S2X != null and S2X != TII then
		call SelectHeroSkill(S2X, TAI)
	endif
	if S3X != null and S3X != TII then
		call SelectHeroSkill(S3X, TAI)
	endif
	if S4X != null and S4X != TII then
		call SelectHeroSkill(S4X, TAI)
	endif
	if S5X != null and S5X != TII then
		call SelectHeroSkill(S5X, TAI)
	endif
	if S6X != null and S6X != TII then
		call SelectHeroSkill(S6X, TAI)
	endif
	set S4X = null
	set S5X = null
	set S6X = null
	set S2X = null
	set S3X = null
endfunction
function TNI takes integer E8I, unit TBI, unit TCI returns nothing
	local integer loop_i = 1
	local integer loop_max = GetUnitAbilityLevel(TBI, E8I)
	loop
	exitwhen loop_i > loop_max
		call SelectHeroSkill(TCI, E8I)
		set loop_i = loop_i + 1
	endloop
endfunction
function TDI takes unit SPI, unit TFI returns nothing
	local integer i = GetPlayerId(GetOwningPlayer(TFI))
	local integer Z_E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 1]]
	local integer Z0E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 2]]
	local integer TGI = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 3]]
	local integer THI = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]]
	local integer TJI = HeroSkill_SpecialId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]]
	call UnitAddPermanentAbility(SPI, HeroSkill_Modify[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 1]])
	call UnitAddPermanentAbility(SPI, HeroSkill_Modify[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 2]])
	call UnitAddPermanentAbility(SPI, HeroSkill_Modify[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 3]])
	call UnitAddPermanentAbility(SPI, HeroSkill_Modify[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]])
	call AddHeroXPSimple(SPI, GetHeroXP(TFI), false)
	call SaveInteger(HY,(GetHandleId(SPI)), 368,(GetHeroXP(TFI)))
	call SaveInteger(HY,(GetHandleId(SPI)), 367, 0)
	call TNI(Z_E, TFI, SPI)
	call TNI(Z0E, TFI, SPI)
	call TNI(TGI, TFI, SPI)
	call TNI('A0NR', TFI, SPI)
	call TNI(THI, TFI, SPI)
	call TNI(TJI, TFI, SPI)
endfunction
function TKI takes unit S3X, unit S4X, integer TAI, integer S5I, integer S6I returns nothing
	if S5I > S6I then
		call SelectHeroSkill(S4X, TAI)
	elseif S6I > S5I then
		call SelectHeroSkill(S3X, TAI)
	endif
endfunction
function TLI takes unit S3X, unit S4X returns nothing
	local integer SNI = GetHeroXP(S3X)
	local integer SBI = GetHeroXP(S4X)
	local integer Q2I = GetHandleId(S3X)
	local integer Q3I = GetHandleId(S4X)
	local integer Q9I =(LoadInteger(HY,(Q2I), 368))
	local integer SEI =(LoadInteger(HY,(Q3I), 368))
	local integer ZZO
	if SNI > SBI then
		set ZZO = SNI -SBI
		call AddHeroXPSimple(S4X, ZZO, true)
		if SBI != GetHeroXP(S4X) then
			call SaveInteger(HY,(Q3I), 368,(SEI + ZZO))
		endif
	elseif SNI < SBI then
		set ZZO = SBI -SNI
		call AddHeroXPSimple(S3X, ZZO, true)
		if SNI != GetHeroXP(S3X) then
			call SaveInteger(HY,(Q2I), 368,(Q9I + ZZO))
		endif
	endif
endfunction
function TMI takes unit S3X, unit S4X returns nothing
	local integer i = GetPlayerId(GetOwningPlayer(S3X))
	local integer Z_E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 1]]
	local integer Z0E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 2]]
	local integer TGI = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 3]]
	local integer THI = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]]
	local integer TJI = HeroSkill_SpecialId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]]
	local integer TPI = GetUnitAbilityLevel(S3X, Z_E)
	local integer TQI = GetUnitAbilityLevel(S3X, Z0E)
	local integer TSI = GetUnitAbilityLevel(S3X, TGI)
	local integer TTI = GetUnitAbilityLevel(S3X, THI)
	local integer TUI = GetUnitAbilityLevel(S3X,'A0NR')
	local integer TWI = GetUnitAbilityLevel(S3X, TJI)
	local integer TYI = GetUnitAbilityLevel(S4X, Z_E)
	local integer TZI = GetUnitAbilityLevel(S4X, Z0E)
	local integer T_I = GetUnitAbilityLevel(S4X, TGI)
	local integer T0I = GetUnitAbilityLevel(S4X, THI)
	local integer T1I = GetUnitAbilityLevel(S4X,'A0NR')
	local integer T2Z = GetUnitAbilityLevel(S4X, TJI)
	call TLI(S3X, S4X)
	call TKI(S3X, S4X, Z_E, TPI, TYI)
	call TKI(S3X, S4X, Z0E, TQI, TZI)
	call TKI(S3X, S4X, TGI, TSI, T_I)
	call TKI(S3X, S4X, THI, TTI, T0I)
	call TKI(S3X, S4X, TJI, TWI, T2Z)
	call TKI(S3X, S4X,'A0NR', TUI, T1I)
endfunction
function T3I takes unit S3X, unit S4X returns nothing
	if S3X != null and S4X != null then
		call TMI(S3X, S4X)
	endif
endfunction
function T4I takes nothing returns nothing
	local integer QMI = GetHandleId((LoadPlayerHandle(HY,(GetHandleId(GetTriggeringTrigger())), 370)))
	local unit S2X =(LoadUnitHandle(HY,(QMI), 699))
	local unit S3X =(LoadUnitHandle(HY,(QMI), 700))
	local unit S4X =(LoadUnitHandle(HY,(QMI), 701))
	local unit S5X =(LoadUnitHandle(HY,(QMI), 702))
	local unit S6X =(LoadUnitHandle(HY,(QMI), 703))
	call DisableTrigger(L4V)
	call T3I(S2X, S3X)
	call T3I(S2X, S4X)
	call T3I(S2X, S5X)
	call T3I(S2X, S6X)
	call T3I(S3X, S4X)
	call T3I(S3X, S5X)
	call T3I(S3X, S6X)
	call T3I(S4X, S5X)
	call T3I(S4X, S6X)
	call T3I(S5X, S6X)
	call EnableTrigger(L4V)
	set S4X = null
	set S5X = null
	set S6X = null
	set S2X = null
	set S3X = null
endfunction
function T5I takes nothing returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .2, true)
	call TriggerAddAction(t, function T4I)
	call SavePlayerHandle(HY,(GetHandleId(t)), 370,(GetOwningPlayer(GetTriggerUnit())))
	set t = null
endfunction
function T6I takes unit whichUnit returns nothing
	local trigger t
	call SaveUnitHandle(HY,(GetHandleId(GetOwningPlayer(whichUnit))), 699,(whichUnit))
	call SaveInteger(HY,(GetHandleId(whichUnit)), 367,(GetHeroXP(whichUnit)))
	call SaveInteger(HY,(GetHandleId(whichUnit)), 368, 0)
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .1, true)
	call TriggerAddAction(t, function Q0I)
	call SavePlayerHandle(HY,(GetHandleId(t)), 370,(GetOwningPlayer(whichUnit)))
	call SaveTriggerHandle(HY,(GetHandleId(GetOwningPlayer(whichUnit))), 371,(t))
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .3, true)
	call TriggerAddAction(t, function QKI)
	call SavePlayerHandle(HY,(GetHandleId(t)), 370,(GetOwningPlayer(whichUnit)))
	call SaveTriggerHandle(HY,(GetHandleId(GetOwningPlayer(whichUnit))), 372,(t))
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_DROP_ITEM)
	call TriggerAddAction(t, function S1I)
	call TriggerAddCondition(t, Condition(function SLI))
	call SaveTriggerHandle(HY,(GetHandleId(GetOwningPlayer(whichUnit))), 369,(t))
	call ExecuteFunc("T5I")
	set t = null
endfunction
function T7I takes unit whichUnit, boolean RFO returns nothing
	local player p = GetOwningPlayer(whichUnit)
	local integer h = GetHandleId(p)
	local unit SPI
	set L5V = L5V + 1
	if L5V == 1 then
		call T6I(whichUnit)
		call BJDebugMsg("dividedwestand start")
	endif
	call TriggerExecute((LoadTriggerHandle(HY,(GetHandleId(GetOwningPlayer(whichUnit))), 371)))
	call TriggerExecute((LoadTriggerHandle(HY,(GetHandleId(GetOwningPlayer(whichUnit))), 372)))
	if RFO == false then
		call TRI(whichUnit,'A0MW')
		call TRI(whichUnit,'A27C')
	endif
	set SPI = CreateUnit(GetOwningPlayer(whichUnit),'H00J', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
	call TDI(SPI, whichUnit)
	call SMI(SPI, whichUnit)
	call SaveUnitHandle(HY, h,(699 + L5V),(SPI))
	set p = null
	set SPI = null
endfunction
function T8I takes nothing returns boolean
	local integer i = GetPlayerId(GetOwningPlayer(GetTriggerUnit()))
	local integer Z_E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 1]]
	local integer Z0E = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 2]]
	local integer TGI = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 3]]
	local integer THI = HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]]
	local integer TJI = HeroSkill_SpecialId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 4]]
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	if IsUnitIllusion(GetTriggerUnit()) == false and GetOwningPlayer(GetTriggerUnit()) == GetOwningPlayer(whichUnit) then
		if GetLearnedSkill()=='A0MW' or GetLearnedSkill()=='A27C' then
			call DisableTrigger(GetTriggeringTrigger())
			call T7I(GetTriggerUnit(), false)
			call EnableTrigger(GetTriggeringTrigger())
		elseif GetLearnedSkill()=='A0NR' or GetLearnedSkill() == Z_E or GetLearnedSkill() == Z0E or GetLearnedSkill() == TGI or GetLearnedSkill() == THI or GetLearnedSkill() == TJI then
			call TriggerExecute((LoadTriggerHandle(HY,(GetHandleId(GetOwningPlayer(GetTriggerUnit()))), 371)))
			call TriggerExecute((LoadTriggerHandle(HY,(GetHandleId(GetOwningPlayer(GetTriggerUnit()))), 372)))
			call DisableTrigger(GetTriggeringTrigger())
			call TRI(GetTriggerUnit(), GetLearnedSkill())
			call EnableTrigger(GetTriggeringTrigger())
		endif
	endif
	set whichUnit = null
	set t = null
	return false
endfunction
function L3I takes nothing returns nothing
	local unit whichUnit = TempUnit
	local integer h
	set L3V = CreateTrigger()
	set L4V = L3V
	set h = GetHandleId(L3V)
	call TriggerRegisterAnyUnitEvent(L3V, EVENT_PLAYER_HERO_SKILL)
	call TriggerAddCondition(L3V, Condition(function T8I))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	set whichUnit = null
endfunction

function Z0O takes nothing returns nothing
	local unit whichUnit = IM
	local unit targetUnit = AM
	local unit dummyCaster =(LoadUnitHandle(HY,(GetHandleId(whichUnit)), 219))
	call SaveUnitHandle(HY,(GetHandleId(whichUnit)), 219,(dummyCaster))
	call SetUnitOwner(dummyCaster, GetOwningPlayer(targetUnit), true)
	set whichUnit = null
	set targetUnit = null
	set dummyCaster = null
endfunction
function W4X takes nothing returns nothing
	local unit trigUnit = VK
	local unit dummyCaster =(LoadUnitHandle(HY,(GetHandleId(trigUnit)), 219))
	if dummyCaster != null and GetUnitTypeId(dummyCaster)=='e01V' then
		call RemoveUnit(dummyCaster)
	endif
	set trigUnit = null
	set dummyCaster = null
endfunction
function U3I takes unit u returns nothing
	local integer i = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A0A8')
	if i > 0 then
		call UnitAddPermanentAbilitySetLevel(u,'A3IP', i)
		call UnitAddPermanentAbilitySetLevel(u,'A3IQ', i)
	endif
endfunction
function U8I takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetOrderTargetUnit()
	if IsUnitType(targetUnit, UNIT_TYPE_ANCIENT) and not IsUnitSpiritBear(targetUnit) then
		call EXStopUnit(whichUnit)
		call InterfaceErrorForPlayer(GetOwningPlayer(whichUnit), GetObjectName('n0K9'))
	endif
	set whichUnit = null
	set targetUnit = null
endfunction

function LWF takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	call UnitRemoveAbility(targetUnit,'A1Q6')
	call UnitRemoveAbility(targetUnit,'B0CX')
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set targetUnit = null
	return false
endfunction

function YJI takes nothing returns nothing
	local integer h = GetHandleId(GetTriggeringTrigger())
	local unit whichUnit = TempUnit
	local unit targetUnit = MissileHitTargetUnit
	local real damage =(LoadReal(HY, h, 20))
	local real OCI =(LoadReal(HY, h, 21))
	if IsUnitAlly(targetUnit, GetOwningPlayer(whichUnit)) then
		call SetWidgetLife(targetUnit, GetWidgetLife(targetUnit) + OCI)
	else
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, damage)
	endif
	set whichUnit = null
	set targetUnit = null
endfunction

//设置被动的充能点数，模板必须为照明弹或哨兵，用lua屏蔽点击技能按钮。
function SetAbilitydataD takes unit u, integer ab, integer i returns nothing
	local integer lv = GetUnitAbilityLevel(u, ab)
	call YDWESetUnitAbilityDataReal(u, ab, 1, 111, i * 1.)
	call UnitRemoveAbility(u, ab)
	call UnitAddPermanentAbilitySetLevel(u, ab, lv)
endfunction
function EAA takes unit FAO, real ENA returns nothing
	local real IQX = GetUnitState(FAO, UNIT_STATE_MAX_LIFE)
	local real ISX = GetWidgetLife(FAO)
	if ENA > 0 then
		if ENA >(IQX -ISX) then
			if ENA >= ISX then
				call SetWidgetLife(FAO, IQX)
				call SetUnitToReduceDamage(FAO, ENA -(IQX -ISX))
			else
				call SetUnitToReduceDamage(FAO, ENA)
			endif
		else
			call SetWidgetLife(FAO, GetWidgetLife(FAO) + ENA)
		endif
	endif
endfunction

function X0A takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit = LoadUnitHandle(HY, h, 0)
	local real time = GetGameTime()
	local real WOV = LoadReal(ObjectHashTable, GetHandleId(targetUnit),'A034')
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call UnitRemoveAbility(targetUnit,'A310')
		call UnitRemoveAbility(targetUnit,'B30Z')
		call FlushChildHashtable(HY, h)
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(targetUnit),'A034')
		call DestroyTrigger(t)
	else
		if time > WOV then
			call UnitRemoveAbility(targetUnit,'A310')
			call UnitRemoveAbility(targetUnit,'B30Z')
			call FlushChildHashtable(HY, h)
			call RemoveSavedHandle(ObjectHashTable, GetHandleId(targetUnit),'A034')
			call DestroyTrigger(t)
		endif
	endif
	set t = null
	set targetUnit = null
endfunction
function Slardar_AmplifyDamage takes nothing returns nothing
	local trigger t = null
	local integer h
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local real WLV
	local integer level = GetUnitAbilityLevel(whichUnit, GetSpellAbilityId())
	if (UnitHasSpellShield(targetUnit)) then
		set whichUnit = null
		set targetUnit = null
		return
	endif
	if IsUnitType(targetUnit, UNIT_TYPE_HERO) or IsUnitIllusion(targetUnit) then
		set WLV = 30
	else
		set WLV = 120
	endif
	call SaveReal(ObjectHashTable, GetHandleId(targetUnit),'A034', GetGameTime() + WLV)
	call UnitAddPermanentAbility(targetUnit,'A310')
	call SetPlayerAbilityAvailable(GetOwningPlayer(targetUnit),'A310', false)
	call UnitMakeAbilityPermanent(targetUnit, true,'A30Y')
	call UnitMakeAbilityPermanent(targetUnit, true,'A30Z')
	call SetUnitAbilityLevel(targetUnit,'A30Y', level)
	call GHX(targetUnit, whichUnit,'A310')
	call GQX(targetUnit,'A310','B30Z')
	if LoadTriggerHandle(ObjectHashTable, GetHandleId(targetUnit),'A304') == null then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DEATH)
		call TriggerAddCondition(t, Condition(function X0A))
		call SaveUnitHandle(HY, h, 0, targetUnit)
		call SaveTriggerHandle(ObjectHashTable, GetHandleId(targetUnit),'A034', t)
		set t = null
	endif
	set whichUnit = null
	set targetUnit = null
endfunction
function RSA takes unit u, unit t returns nothing
	local integer level = GetUnitAbilityLevel(t,'A04E')*(1 -GetUnitAbilityLevel(t,'A36D'))
	// debug call SingleDebug(I2S(level))
	if level == 0 then
		call UnitRemoveAbility(u,'A3LB')
	else
		call UnitAddAbilityToTimed(u,'A3LB', level, 2, 0)
	endif
endfunction
function I5A takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call UnitSubStateBonus(LoadUnitHandle(ObjectHashTable, h, 0), LoadInteger(ObjectHashTable, h, 0), UNIT_BONUS_ATTACK_DAMAGE)
	call SaveBoolean(ObjectHashTable, LoadInteger(ObjectHashTable, h, 1),'A1A3', false)
	call DestroyTimerAndFlushHT_P(t)
	set t = null
endfunction
function I6A takes unit u, unit d, integer abilLevel returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local integer O3O = 0
	local real dr = 2.5 * abilLevel
	local real r = 100 * GetWidgetLife(d)/ GetUnitState(d, UNIT_STATE_MAX_LIFE)
	if r > 80 then
	elseif r > 60 then
		set dr = dr * 2
	elseif r > 40 then
		set dr = dr * 4
	elseif r > 20 then
		set dr = dr * 8
	else
		set dr = dr * 16
	endif
	if IsUnitIdType(GetUnitTypeId(d), UNIT_TYPE_HERO) == false and IsUnitType(d, UNIT_TYPE_STRUCTURE) == false then
		set dr = dr / 2
	endif
	set O3O = R2I(dr)
	call UnitAddStateBonus(u, O3O, UNIT_BONUS_ATTACK_DAMAGE)
	call SaveUnitHandle(ObjectHashTable, h, 0, u)
	call SaveInteger(ObjectHashTable, h, 0, O3O)
	call SaveInteger(ObjectHashTable, h, 1, GetHandleId(u))
	call SaveBoolean(ObjectHashTable, GetHandleId(u),'A1A3', true)
	call TimerStart(t, .5, false, function I5A)
	set t = null
endfunction
function I7A takes unit sourceUnit, unit targetUnit returns nothing
	local integer abilLevel = GetUnitAbilityLevel(sourceUnit,'A1A3')*(1 -GetUnitAbilityLevel(sourceUnit,'A36D'))
	if abilLevel == 0 or LoadBoolean(ObjectHashTable, GetHandleId(sourceUnit),'A1A3') then
		return
	endif
	if IsUnitEnemy(sourceUnit, GetOwningPlayer(targetUnit)) then
		call I6A(sourceUnit, targetUnit, abilLevel)
	endif
endfunction

function SIG takes nothing returns boolean
	local integer id = 0
	local unit u
	local real time = GetGameTime()
	local real hp
	local integer BTA
	loop
	exitwhen id > 12
		set u = PlayerHeroes[id]
		set BTA = GetUnitAbilityLevel(u,'B0CD')
		if u != null and BTA == 0 and M2V[id]> time then
			set M2V[id] = 0
		endif
		if u != null and BTA > 0 then
			if M2V[id]> time and UnitAlive(u) then
				set hp = GetWidgetLife(u)
				if hp < M3V[id]or LoadInteger(HY, GetHandleId(u),'AFRZ') == 1 then
					set M3V[id] = hp
				endif
				call SetWidgetLife(u, M3V[id])
				set M5V[id] = M5V[id] + 1
				if M5V[id]== 10 and BTA > 0 then
					set M5V[id] = 0
					call UnitDamageTargetEx(M4V[id], u, 1, 5 + 10* M6V[id])
				endif
			elseif M2V[id]> time and IsUnitDeath(u) then
				set M2V[id] = 0
				set M3V[id] = 99999
			endif
			if (BTA > 0 and M2V[id]< time) then
				call UnitRemoveAbility(u,'A1JA')
				call UnitRemoveAbility(u,'B0CD')
			endif
		endif
		set id = id + 1
	endloop
	set u = null
	return false
endfunction
function CGA takes unit sourceUnit, unit triggerUnit returns boolean
	if GetUnitAbilityLevel(triggerUnit,'A1HX')> 0 then
		call IssueImmediateOrderById(sourceUnit, 851972)
		call InterfaceErrorForPlayer(GetOwningPlayer(sourceUnit), "不能攻击该单位")
		return true
	endif
	return false
endfunction
function C8A takes unit u returns nothing
	local integer level = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A0A8')
	if level > 0 then
		call UnitAddPermanentAbilitySetLevel(u,'A3IO', level)
	endif
endfunction

function KGA takes nothing returns nothing
	local unit u = GetTriggerUnit()
	if GetUnitTypeId(u)=='H00S' then
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", u, "origin"))
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", u, "origin"))
	endif
	set u = null
endfunction
function UnitAddLocked_Actions takes nothing returns boolean
	//local trigger trig = GetTriggeringTrigger()
	local unit whichUnit = GetTriggerUnit()
	local integer id = GetIssuedOrderId()

	if id >=852008 and id <= 852013 then // 說明使用了物品Id
		call EXStopUnit( whichUnit )
	endif

	set whichUnit = null
	//set trig = null
	return false
endfunction

// 给单位添加锁闭效果 有一个计数 当计数 = 0 时 结束锁闭效果
function UnitAddLocked takes unit whichUnit returns nothing
	local integer uHandleId = GetHandleId( whichUnit )
	local trigger trig = LoadTriggerHandle( ExtraHT, uHandleId, HTKEY_LOCKED_BUFF_TRIGGER )
	local integer tHandleId = GetHandleId( trig )
	if trig == null then
		set trig = CreateTrigger()
		call TriggerRegisterUnitEvent( trig, whichUnit, EVENT_UNIT_ISSUED_ORDER )
		call TriggerRegisterUnitEvent( trig, whichUnit, EVENT_UNIT_ISSUED_TARGET_ORDER )
		call TriggerRegisterUnitEvent( trig, whichUnit, EVENT_UNIT_ISSUED_POINT_ORDER )
		call TriggerAddCondition( trig, Condition(function UnitAddLocked_Actions) )

		call SaveUnitHandle( HY, tHandleId, 0, whichUnit )
		call SaveInteger( HY, tHandleId, 0, 1 ) // count
	else
		call SaveInteger( HY, tHandleId, 0, LoadInteger( HY, tHandleId, 0 ) + 1 ) // count ++
	endif
	set trig = null
endfunction

function UnitRemoveLocked takes unit whichUnit returns nothing
	local integer uHandleId = GetHandleId( whichUnit )
	local trigger trig = LoadTriggerHandle( ExtraHT, uHandleId, HTKEY_LOCKED_BUFF_TRIGGER )
	local integer tHandleId = GetHandleId( trig )
	local integer buffCount = LoadInteger( HY, tHandleId, 0 )
	if trig != null then
		set buffCount = buffCount - 1 // count --
		if buffCount == 0 then
			call RemoveSavedHandle( ExtraHT, uHandleId, HTKEY_LOCKED_BUFF_TRIGGER )
			call FlushChildHashtable( HY, tHandleId )
			call DestroyTrigger( trig )
		else
			call SaveInteger( HY, tHandleId, 0, buffCount )
		endif
	endif
	set trig = null
endfunction

// 无形复制技能

// Lod的触发器
function CreateLodTrigger takes nothing returns nothing
	local trigger t

	// 等级上限
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_HERO_LEVEL)
	call TriggerAddAction(t, function Y9E)

	// 选择技能
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerAddAction(t, function RDR)

	// 取消技能
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerAddAction(t, function RCR)

	// 禁止选择技能马甲释放技能
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
	call TriggerAddAction(t, function YAE)

	// 英雄升级时增加技能
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_HERO_LEVEL)
	call TriggerAddAction(t, function HeroLevelUp)

	if LOD_DEBUG_ORDER_MODE then
		// debug Order
		set t = CreateTrigger()
		call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
		call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
		call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
		call TriggerAddAction(t, function T4E)
		// debug skillName
		set t = CreateTrigger()
		call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
		call TriggerAddAction(t, function T3E)
		// debg unitName
		set t = CreateTrigger()
		call TriggerRegisterPlayerSelectionEventBJ(t, Player(1), true)
		call TriggerAddAction(t, function T2E)
	endif
	call Y3E()
	// call TriggerSleepAction(1)
	set t = null
endfunction
function QRA takes unit u returns nothing
	if GetUnitAbilityLevel(u,'D031')> 0 and UnitIsSleeping(u) == false and GetUnitAbilityLevel(u,'B008') == 0 and K0V == false then
		call DisableTrigger(UnitEventMainTrig)
		call IssueTargetOrderById(u, 851983, LoadUnitHandle(ObjectHashTable, GetHandleId(u),'A0Z0'))
		call EnableTrigger(UnitEventMainTrig)
	endif
endfunction
function QDA takes nothing returns nothing
	local unit d = null
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer UYX = LoadInteger(ObjectHashTable, h, 0)
	local unit u = LoadUnitHandle(ObjectHashTable, h, 0)
	if IsUnitDeath(u) or(GetUnitAbilityLevel(u,'B0G8') == 0 and UYX > LoadInteger(ObjectHashTable, h, 2)) or(LoadBoolean(ObjectHashTable, h, 0) and(LoadReal(ObjectHashTable, h, 0) != GetWidgetX(u) or LoadReal(ObjectHashTable, h, 1) != GetWidgetY(u))) then
		call SaveBoolean(ObjectHashTable, GetHandleId(u),'A2N5', false)
		call UnitRemoveAbility(u,'B0G8')
		call DestroyTimerAndFlushHT_P(t)
		set t = null
		set u = null
		return
	endif
	if UYX == LoadInteger(ObjectHashTable, h, 2) then
		set d = CreateUnit(Player(15),'e00E', 0, 0, 0)
		call UnitAddAbility(d,'A2N5')
		call L6X(u)
		call IssueTargetOrderById(d, 852069, u)
		call SaveBoolean(ObjectHashTable, GetHandleId(u),'A2N5', false)
		set d = null
		call IssueImmediateOrderById(u, 851993)
		call SaveReal(ObjectHashTable, h, 0, GetWidgetX(u))
		call SaveReal(ObjectHashTable, h, 1, GetWidgetY(u))
		call SaveBoolean(ObjectHashTable, h, 0, true)
	endif
	call SaveInteger(ObjectHashTable, h, 0, UYX + 1)
	set t = null
	set u = null
endfunction
function QFA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(ObjectHashTable, h, 0)
	call SaveInteger(ObjectHashTable, h, 0, 0)
	call SaveInteger(ObjectHashTable, h, 2, R2I(1.5 / .05))
	call TimerStart(t, .05, true, function QDA)
	set t = null
	set u = null
endfunction
function QGA takes unit u returns nothing
	local timer t = CreateTimer()
	local string s = ""
	if GetOwningPlayer(u) == LocalPlayer then
		set s = "Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayTarget.mdl"
	endif
	call DestroyEffect(AddSpecialEffectTarget(s, u, "chest"))
	call DestroyEffect(AddSpecialEffectTarget(s, u, "hand,left"))
	call DestroyEffect(AddSpecialEffectTarget(s, u, "hand,right"))
	call SaveUnitHandle(ObjectHashTable, GetHandleId(t), 0, u)
	call TimerStart(t, .01, false, function QFA)
	set t = null
endfunction
function FSE takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local integer h = GetHandleId(targetUnit)
	if targetUnit == null and GetSpellTargetItem() != null then
		set targetUnit = u
		set h = GetHandleId(targetUnit)
	endif
	if targetUnit != null then
		if LoadBoolean(ObjectHashTable, h,'A2N5') == false then
			call SaveBoolean(ObjectHashTable, h,'A2N5', true)
			call QGA(targetUnit)
		endif
	endif
	set targetUnit = null
	set u = null
endfunction
function QHA takes nothing returns boolean
	return(IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitAlly(GetFilterUnit(), GetOwningPlayer(TempUnit)) and IsUnitDeath(GetFilterUnit()) == false and LoadInteger(HY, GetHandleId(GetFilterUnit()),'CRMS') != 1) != null
endfunction
function QJA takes nothing returns nothing
	call StartTimedUnitFlag(GetEnumUnit(),'CRMS', 70)
	call CXX(GetEnumUnit(),'A42L', 1, 10)
	call UnitMakeAbilityPermanent(GetEnumUnit(), true,'A42K')
	call CNX(GetEnumUnit(),'A42N', 1, 10,'B0HG')
endfunction
function GOE takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local group g = AllocationGroup(487)
	set TempUnit = u
	call GroupEnumUnitsInArea(g, GetUnitX(u), GetUnitY(u), 900, Condition(function QHA))
	call ForGroup(g, function QJA)
	call DeallocateGroup(g)
	set u = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
	call UnitAddAbility(u,'AIda')
	call IssueImmediateOrderById(u, 852269)
	set g = null
	set u = null
endfunction
function QKA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if LoadReal(HY, h, 0)< GetGameTime() then
		call UnitRemoveAbility(u,'A42Y')
		call UnitRemoveAbility(u,'B0HK')
		if GetItemOfTypeFromUnit(u, ItemRealId[Item_TheButterfly]) != null then
			call UnitAddPermanentAbility(u,'A431')
			call UnitMakeAbilityPermanent(u, true,'AIev')
		endif
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
		call RemoveSavedHandle(HY, GetHandleId(u),'AIev')
		call WAE(u)
	endif
	set t = null
	set u = null
endfunction
function GRE takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local timer t
	if HaveSavedHandle(HY, GetHandleId(u),'AIev') then
		set t = LoadTimerHandle(HY, GetHandleId(u),'AIev')
	else
		set t = CreateTimer()
		call UnitRemoveAbility(u,'AIev')
		call TimerStart(t, .5, true, function QKA)
		call SaveUnitHandle(HY, GetHandleId(t), 0, u)
		call SaveTimerHandle(HY, GetHandleId(u),'AIev', t)
	endif
	call SaveReal(HY, GetHandleId(t), 0, GetGameTime() + 6)
	call UnitRemoveAbility(u,'A431')
	call UnitRemoveAbility(u,'AIev')
	call WAE(u)
	call UnitAddPermanentAbility(u,'A42Y')
	set t = null
	set u = null
endfunction
function GAE takes nothing returns nothing
	if GetSpellTargetItem() != null then
		call SetUnitState(GetTriggerUnit(), UNIT_STATE_MANA, GetUnitState(GetTriggerUnit(), UNIT_STATE_MANA) + 150)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\MoonWell\\MoonWellCasterArt.mdx", GetTriggerUnit(), "origin"))
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIma\\AImaTarget.mdl", GetTriggerUnit(), "origin"))
	else
		call SetUnitState(GetSpellTargetUnit(), UNIT_STATE_MANA, GetUnitState(GetSpellTargetUnit(), UNIT_STATE_MANA) + 150)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\MoonWell\\MoonWellCasterArt.mdx", GetSpellTargetUnit(), "origin"))
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIma\\AImaTarget.mdl", GetSpellTargetUnit(), "origin"))
	endif
endfunction
function QLA takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call UnitRemoveAbility(u,'A38T')
		call UnitRemoveAbility(u,'A38X')
		call UnitRemoveAbility(u,'A3G1')
		call UnitRemoveAbility(u,'B3G1')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		if GetGameTime()>= LoadReal(HY, h, 1) then
			call UnitRemoveAbility(u,'A38T')
			call UnitRemoveAbility(u,'A38X')
			call UnitRemoveAbility(u,'A3G1')
			call UnitRemoveAbility(u,'B3G1')
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		elseif GetGameTime()>= LoadReal(HY, h, 0) then
			call UnitAddPermanentAbility(u,'A38T')
			call UnitAddPermanentAbility(u,'A3G1')
		endif
	else
		if (GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED and u == GetAttacker()) or GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
			call SaveReal(HY, h, 0, GetGameTime() + .4)
			call UnitRemoveAbility(u,'A38T')
			call UnitRemoveAbility(u,'A3G1')
			call UnitRemoveAbility(u,'B3G1')
		endif
	endif
	set t = null
	set u = null
	return false
endfunction
function QMA takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterDeathEvent(t, u)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_SPELL_EFFECT)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
	call TriggerRegisterTimerEvent(t, .1, true)
	call L6X(u)
	call SetAllPlayerAbilityUnavailable('A38T')
	call UnitAddPermanentAbility(u,'A38X')
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Invisibility\\InvisibilityTarget.mdl", u, "origin"))
	call TriggerAddCondition(t, Condition(function QLA))
	call SaveUnitHandle(HY, h, 0, u)
	call SaveReal(HY, h, 1, GetGameTime() + 5.)
	call SaveReal(HY, h, 0, GetGameTime() + .4)
	set t = null
endfunction
function GNE takes nothing returns nothing
	local unit targetUnit
	if GetSpellTargetItem() != null then
		set targetUnit = GetTriggerUnit()
	else
		set targetUnit = GetSpellTargetUnit()
	endif
	call QMA(targetUnit)
	set targetUnit = null
endfunction
function QPA takes nothing returns boolean
	return IsUnitAlly(GetFilterUnit(), GetOwningPlayer(TempUnit)) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
function GDE takes nothing returns nothing
	local group g = AllocationGroup(488)
	local unit u
	call UnitDispelBuffs(GetTriggerUnit(), false)
	set TempUnit = GetTriggerUnit()
	call GroupEnumUnitsInRange(g, GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 775, Condition(function QPA))
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		if LoadInteger(HY, GetHandleId(u), 4258) != 1 then
			if IsUnitType(u, UNIT_TYPE_HERO) then
				call StartTimedUnitFlag(u, 4258, 25)
			endif
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIre\\AIreTarget.mdl", u, "origin"))
			call DestroyEffect(AddSpecialEffectTarget("Unleash.mdx", u, "chest"))
			call SetWidgetLife(u, GetWidgetLife(u) + 250)
		endif
		if GetUnitState(u, UNIT_STATE_MANA)< GetUnitState(u, UNIT_STATE_MAX_MANA) then
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIma\\AImaTarget.mdl", u, "origin"))
			call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MANA) + 160)
		endif
		call GroupRemoveUnit(g, u)
	endloop
	call DeallocateGroup(g)
endfunction
function QQA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 0)
	if GetGameTime()< LoadReal(HY, h, 0) then
		if GetUnitAbilityLevel(whichUnit,'A39G') == 1 then
			call SetUnitAbilityLevel(whichUnit,'A39G', 2)
			call WAE(whichUnit)
		endif
	else
		if HaveSavedHandle(HY, h, 1) then
			call WAE(LoadUnitHandle(HY, h, 1))
		endif
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
		call SetUnitAbilityLevel(whichUnit,'A39G', 1)
		call WAE(whichUnit)
	endif
	set whichUnit = null
	set t = null
endfunction
function GCE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local unit d
	if IsUnitAlly(whichUnit, GetOwningPlayer(targetUnit)) then
		call UnitAddAbilityToTimed(targetUnit,'A39J', 1, 7,'B39J')
		call UnitAddAbilityToTimed(targetUnit,'A39E', 1, 7,'A39E')
		call UnitAddAbilityToTimed(targetUnit,'A3C8', 1, 7,'A39M')
		call SetAllPlayerAbilityUnavailable('A3C8')
		
		call UnitAddAbilityToTimed(whichUnit,'A39F', 1, 7,'A39F')
		call SaveUnitHandle(HY, h, 1, targetUnit)
	else
		call UnitAddAbilityToTimed(targetUnit,'A39F', 1, 7,'A39F')
		call UnitAddAbilityToTimed(whichUnit,'A39F', 1, 7,'A39F')
		call UnitAddAbilityToTimed(targetUnit,'A39I', 1, 7,'B39I')
		call UnitAddAbilityToTimed(targetUnit,'A39D', 1, 2.5,'B39D')
		call CIO(targetUnit, 2.5)
		call EnableAttackEffectByTime(D, 8.)
		if targetUnit == Roshan then
			call SetUnitAbilityLevel(targetUnit,'A39F', 2)
		endif
	endif
	call TimerStart(t, .1, true, function QQA)
	call SaveUnitHandle(HY, h, 0, whichUnit)
	call SetUnitAbilityLevel(whichUnit,'A39G', 2)
	call SaveReal(HY, h, 0, GetGameTime() + 7.01)
	set t = null
	set whichUnit = null
	set targetUnit = null
endfunction
function GBE takes nothing returns nothing
	local unit targetUnit
	if GetSpellTargetItem() != null then
		set targetUnit = GetTriggerUnit()
	else
		set targetUnit = GetSpellTargetUnit()
	endif
	call UnitAddAbilityToTimed(targetUnit,'A3E9', 1, 5.,'B3E9')
	call UnitDispelBuffs(targetUnit, false)
	set targetUnit = null
endfunction
function Q4A takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit targetUnit = LoadUnitHandle(HY, h, 1)
	local unit u
	local real damageValue
	if UnitAlive(targetUnit) then
		set u = LoadUnitHandle(HY, h, 0)
		set damageValue = LoadReal(HY, h, 0)
		if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) then
			call UnitDamageTargetEx(u, targetUnit, 10, damageValue * .32)
		else
			call UnitDamageTargetEx(u, targetUnit, 10, damageValue * .12)
		endif
	endif
	call PauseTimer(t)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set targetUnit = null
	set u = null
	set t = null
endfunction
function Q5A takes unit u, unit tar, real d returns nothing
	local timer t = CreateTimer()
	call TimerStart(t, 0, false, function Q4A)
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	call SaveUnitHandle(HY, GetHandleId(t), 1, tar)
	call SaveReal(HY, GetHandleId(t), 0, d)
	set t = null
endfunction
function CustomUnitBountyAllyFilter takes nothing returns boolean
	return(IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitAlly(GetFilterUnit(), GetOwningPlayer(SB)) and IsUnitDeath(GetFilterUnit()) == false and IsUnitHexed(GetFilterUnit()) == false) != null
endfunction
function CustomUnitBountyEnemyFilter takes nothing returns boolean
	return(IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(SB)) and IsUnitDeath(GetFilterUnit()) == false and IsUnitHexed(GetFilterUnit()) == false) != null
endfunction
function Q6A takes unit killingUnit, unit Q7A returns nothing
	local integer i = 0
	local integer goldBonus = 0
	local integer xp = 0
	local group g = null
	local group gg = null
	local boolean b = false
	local integer Q8A = 0
	local integer Q9A = 0
	local player p
	if IsUnitType(Q7A, UNIT_TYPE_HERO) or IsUnitIllusion(Q7A) or killingUnit == null then
		set Q7A = null
		set killingUnit = null
		return
	endif
	set b = IsUnitAlly(killingUnit, GetOwningPlayer(Q7A))
	if b then
		set i = GetUnitTypeId(Q7A)
		if YB then
			set xp = 0
		else
			set xp = LoadInteger(SightDataHashTable, i, ExperienceHash)/ 2
		endif
		if xp > 0 then
			set SB = killingUnit
			call UDX()
			if (FirstOfGroup(IV) != null) then
				set WB = R2I(xp / CountUnitsInGroup(IV))
				call ForGroup(IV, function Y3X)
			endif
			set SB = null
		endif
	endif
	if b == false or YB then
		set i = GetUnitTypeId(Q7A)
		set p = GetOwningPlayer(killingUnit)
		if (YB == false) and(p != SentinelPlayers[0]and p != ScourgePlayers[0]and p != NeutralCreepPlayer) then
			if IsUnitDummy(killingUnit) then
				set killingUnit = PlayerHeroes[GetPlayerId(p)]
			endif
			set Q9A = GetUnitAbilityLevel(killingUnit,'P155')
			if Q9A > 0 and not IsUnitBroken(killingUnit) then
				if IsUnitType(Q7A, UNIT_TYPE_STRUCTURE) == false and(not IsUnitWard(Q7A)) then
					set Q8A = GrantGoblinsGreedKill.evaluate(killingUnit, Q9A)
					call SaveInteger(ObjectHashTable, GetHandleId(p),'A0O3', LoadInteger(ObjectHashTable, GetHandleId(p),'A0O3') + Q8A)
					call DestroyEffect(AddSpecialEffect("war3mapImported\\GoblinCoin.mdx", GetUnitX(Q7A), GetUnitY(Q7A)))
				endif
			endif
			set goldBonus = GetRandomInt(LoadInteger(SightDataHashTable, i, BountyLowestHash), LoadInteger(SightDataHashTable, i, BountyHighestHash)) + Q8A
			if goldBonus > 0 then
				call PlayerAddUnitUnreliableGold(p, Q7A, goldBonus)
			endif
		endif
		set xp = LoadInteger(SightDataHashTable, i, ExperienceHash)
		if (xp > 0 and p != NeutralCreepPlayer) then
			call Y4X(xp, p, killingUnit)
		endif
		set YB = false
	endif
	set g = null
	set gg = null
endfunction
function ExecuteAttackEvent takes integer i returns nothing
	local integer k = 0
	loop
	exitwhen HaveSavedString(AbilityDataHashTable,'DMGE'+ i, k) == false
		call ExecuteFunc(LoadStr(AbilityDataHashTable,'DMGE'+ i, k))
		set k = k + 1
	endloop
endfunction
function OGO takes nothing returns nothing	//祭品
	local real i
	if GetUnitAbilityLevel(DESource,'B3B5') == 0 then
		return
	endif
	if IsUnitIllusion(DETarget) == false and IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) == false and IsUnitType(DETarget, UNIT_TYPE_MECHANICAL) == false and not IsUnitWard(DETarget) and IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) and IsUnitDeath(DESource) == false then
		if IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) then
			set i = .15
		else
			set i = .1
		endif
		call SetWidgetLife(DESource, GetWidgetLife(DESource) + GetEventDamage()* i)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\VampiricAura\\VampiricAuraTarget.mdl", DESource, "origin"))
	endif
endfunction

function hyzrcd takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 1)
	call SaveInteger(HY, GetHandleId(u), 'echs', 0)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set u = null
endfunction

function hrzycd takes unit u returns nothing
	local timer t = CreateTimer()
	//call YDWESetUnitAbilityState(u,'A3TY', 1, 5)
	call StartUnitAbilityCooldown(u, 'A3TY')
	call SaveInteger(HY, GetHandleId(u), 'echs', 1)
	call SaveUnitHandle(HY, GetHandleId(t), 1, u)
	call TimerStart(t, 5 , false, function hyzrcd)
	set t = null
endfunction

function Hyzr_Actions takes unit u , unit t returns nothing
	if LoadInteger(HY, GetHandleId(DESource),'echs') == 0 then
		call UnitAddAbility(u,'A3TW')
		call hrzycd(u)
		if not IsUnitType(u, UNIT_TYPE_STRUCTURE) and not R_X(t) then
			call UnitAddAbilityToTimed(t,'A3TX', 1, 0.8,'a3TX')
		endif
	endif
endfunction

function Hyzr takes nothing returns nothing
	if GetUnitAbilityLevel(DESource,'A3TW')> 0 then
		call UnitRemoveAbility(DESource,'A3TW')
	endif
	if (GetUnitAbilityLevel(DESource,'A3TY')> 0) and LoadBoolean(HY, EO, 15) and IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) and not IsUnitIllusion(DESource) then
		call Hyzr_Actions(DESource, DETarget)
	endif
endfunction


function OVO takes nothing returns nothing	//压制之刃
	if IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) == false and IsUnitIllusion(DETarget) == false and IsUnitEnemy(DETarget, GetOwningPlayer(DESource)) and IsUnitType(DETarget, UNIT_TYPE_HERO) == false and(GetUnitAbilityLevel(DESource,'A1AB')> 0) and DETarget != Roshan then
		call Q5A(DESource, DETarget, DEDamage)
	endif
endfunction
function X8O takes nothing returns nothing	//雷神之锤and漩涡
	if IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) == false and IsUnitType(DETarget, UNIT_TYPE_MECHANICAL) == false and IsUnitEnemy(DETarget, GetOwningPlayer(DESource)) and(GetUnitAbilityLevel(DESource,'A0JH')> 0 or GetUnitAbilityLevel(DESource,'A0FJ')> 0) then
		call B1O(DESource, DETarget)
	endif
endfunction
function OXO takes nothing returns nothing	//净魂之刃
	if IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) and GetUnitAbilityLevel(DESource,'Afbt')> 0 and GetUnitState(DETarget, UNIT_STATE_MANA)> 0 then
		call B4O(DESource, DETarget)
	endif
endfunction
function Physical_Lifesteal takes unit u, unit t, real d returns nothing
	local real r = B4R(DESource)
	if r == 0. then
		return
	endif
	if IsUnitIllusion(u) == false and IsUnitIllusion(t) == false then
		call SetWidgetLife(u, GetWidgetLife(u) + d * r)
	endif
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\VampiricAura\\VampiricAuraTarget.mdl", u, "origin"))
endfunction
function OPL takes nothing returns nothing	//物品吸血
	if (IsUnitType(DESource, UNIT_TYPE_HERO) or IsUnitIllusion(DESource) ) then
		if LoadBoolean(HY, EO, 11) == false and LoadBoolean(HY, EO, 14) and LoadBoolean(HY, EO, 15) then
			call Physical_Lifesteal(DESource, DETarget, DEDamage)
		endif
	endif
endfunction
function ORO takes nothing returns nothing	//黯灭
	if IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) and GetUnitAbilityLevel(DESource,'AIcb')> 0 then
		call B6R(DETarget)
	endif
endfunction



function OAO takes nothing returns nothing	//淬毒之珠
	if GetUnitAbilityLevel(DESource,'A1V7') > 0 then
		call Q0A(DETarget, DESource, IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER))
	endif
endfunction

function OBO takes nothing returns nothing	//斯嘉蒂之眼
	if GetUnitAbilityLevel(DESource,'A2KV')> 0 then
		call QZA(DETarget, IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER))
	endif
endfunction
function S4A takes nothing returns nothing
	call LUI(DESource, DETarget)
endfunction
function AddingBashOrCritWrapper takes nothing returns nothing
	call RegisterUnitAttackFunc("TJA", 0)
endfunction
function ODO takes nothing returns nothing
	if LoadBoolean(HY, EO, 20) then
		if IsUnitMagicImmune(DETarget) == false then
			call UnitAddAbilityToTimed(DETarget,'A39D', 1, 5.,'B39D')
			call CIO(DETarget, 5.)
		endif
		call RemoveSavedBoolean(HY, EO, 20)
	endif
endfunction
function TKA takes unit u, unit target, real c, real dmg returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, I2S(R2I(dmg * c)) + "!", .025)
	call SetTextTagColor(tt, 255, 0, 0, 255)
	call SetTextTagPos(tt, GetUnitX(u), GetUnitY(u), .0)
	call SetTextTagVelocity(tt, .0, .04)
	call SetTextTagVisibility(tt, IsUnitVisibleToPlayer(u, LocalPlayer))
	call SetTextTagFadepoint(tt, 2.)
	call SetTextTagLifespan(tt, 5.)
	call SetTextTagPermanent(tt, false)
	set tt = null
	call UnitDamageTargetEx(u, target, 10, dmg *(c -1))
endfunction
function H5I takes unit u returns nothing
	call UnitAddAbilityToTimed(u,'A3JG', 1, 8,'B3JG')
	call UnitAddAbilityToTimed(u,'A3JH', 1, 8, 0)
endfunction
function TJA takes nothing returns nothing
	if HaveSavedReal(HY, EO, 16) then
		call TKA(DESource, DETarget, LoadReal(HY, EO, 16), DEDamage)
		call RemoveSavedReal(HY, EO, 16)
		call H5I(DETarget)
	endif
endfunction
// 被动晕眩
function TPA takes nothing returns nothing
	local integer probability
	local boolean isMeleeAttacker = IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER)
	if GetUnitAbilityLevel(DESource,'A3L2')> 0 then	//碎颅锤and深渊之刃
		if isMeleeAttacker then
			set probability = 25
		else
			set probability = 10
		endif
		if LoadInteger(HY, GetHandleId(DESource),'bash') != 1 and GetUnitPseudoRandom(DESource,'A3L2', probability) then
			if GetUnitAbilityLevel(DESource,'A3TZ') == 1 then
				//call YDWESetUnitAbilityState(DESource,'A3TZ', 1, 2.3)
				call StartUnitAbilityCooldownAbsolute(DESource, 'A3TZ')
			endif
			call StartTimedUnitFlag(DESource,'bash', 2.3)
			call TGA(DESource, DETarget, 4)
		endif
	elseif not IsUnitBroken(DESource) then
		if GetUnitAbilityLevel(DESource,'A0JJ')> 0 then	//重击
			if isMeleeAttacker then
				if GetUnitPseudoRandom(DESource,'A0JJ', 5 + 5 * GetUnitAbilityLevel(DESource,'A0JJ')) then
					call TGA(DESource, DETarget, 1)
				endif
			else
				if GetUnitPseudoRandom(DESource,'A0JJ', 4 * GetUnitAbilityLevel(DESource,'A0JJ')) then
					call TGA(DESource, DETarget, 1)
				endif
			endif
		elseif GetUnitAbilityLevel(DESource,'A081')> 0 then	//时间锁定
			if isMeleeAttacker then
				if GetUnitPseudoRandom(DESource,'A081', 5 + 5 * GetUnitAbilityLevel(DESource,'A081')) then
					call TGA(DESource, DETarget, 2)
				endif
			else
				if GetUnitPseudoRandom(DESource,'A081', 4 * GetUnitAbilityLevel(DESource,'A081')) then
					call TGA(DESource, DETarget, 2)
				endif
			endif
		elseif GetUnitAbilityLevel(DESource,'A09E')> 0 then	//狂战士之怒
			if GetUnitPseudoRandom(DESource,'A09E', 10) then
				call TGA(DESource, DETarget, 3)
			endif
		elseif GetUnitAbilityLevel(DESource,'A340')> 0 then	//极度饥渴
			if isMeleeAttacker then
				set probability = 20
			else
				set probability = 10
			endif
			if GetUnitPseudoRandom(DESource,'A340', probability) then
				call TGA(DESource, DETarget, 6)
			endif
		endif
	endif
	if GetUnitAbilityLevel(DESource,'A061') == 1 then	//金箍棒
		if GetUnitPseudoRandom(DESource,'A061', 35) then
			call TGA(DESource, DETarget, 5)
		endif
	endif
endfunction
function OPO takes nothing returns nothing
	call RegisterUnitAttackFunc("TPA", 2)
endfunction
function TTA takes unit u, unit target, real damage returns nothing
	set Event.INDEX = Event.INDEX + 1
	set DESource = u
	set DETarget = target
	set DEDamage = damage
	set EO = GetHandleId(GetTriggeringTrigger())
	call ExecuteAttackEvent(0)
	if not LoadBoolean(HY, EO, 10) then	//攻击者非英雄，非熊灵则返回
		set Event.INDEX = Event.INDEX - 1
		return
	endif
	call ExecuteAttackEvent(1)	
	//攻击目标非建筑，非守卫
	if not LoadBoolean(HY, EO, 11) and LoadBoolean(HY, EO, 14) then
		call ExecuteAttackEvent(2)	//攻击目标非建筑，非守卫
		if LoadBoolean(HY, EO, 15) then	//攻击目标是敌对单位
			call ExecuteAttackEvent(3)	//攻击目标非建筑，非守卫，非友军
			if IsUnitMagicImmune(target) == false then	//攻击目标非魔免
				call ExecuteAttackEvent(4)	//攻击目标非建筑，非守卫，非友军，非魔免
			endif
		endif
	endif
	set Event.INDEX = Event.INDEX - 1
endfunction
// 大部分的攻击特效遍历在这
function TUA takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	if GetTriggerEventId() == EVENT_UNIT_DAMAGED and LoadInteger(HY, h, 0)> 0 then	//右键伤害
		if GetEventDamageSource() == LoadUnitHandle(HY, h, 0) and FK and(EXGetEventDamageData(1) != 0) and(GetEventDamage()> 0 or not LoadBoolean(HY, h, 10)) then
			call DisableTrigger(t)
			call TTA(LoadUnitHandle(HY, h, 0), LoadUnitHandle(HY, h, 1), GetEventDamage())
			call EnableTrigger(t)
			if LoadInteger(HY, h, 0) == 1 then
				call SaveInteger(HY, h, 0, 0)
			else
				call SaveInteger(HY, h, 0, LoadInteger(HY, h, 0)-1)
			endif
		endif
	elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		//call RemoveSavedHandle(HY, GetHandleId(LoadUnitHandle(HY, h, 0)), 'A09J')	//美杜莎分裂箭
		call RemoveSavedHandle(ObjectHashTable, LoadInteger(HY, h, 10), LoadInteger(HY, h, 11))
		call PauseTimer(LoadTimerHandle(HY, h, 3))
		call DestroyTimer(LoadTimerHandle(HY, h, 3))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		set LX = LX -1
	endif
	set t = null
endfunction
function SetUnitMiss takes nothing returns nothing
	//call setmiss(DESource, DETarget)
	local integer probability = 0
	local integer TYA = 0
	local unit d
	// 有金箍棒
	if (IsAttackEffectEnabled[17]and GetUnitAbilityLevel(DESource,'A1FO') == 1 and(not IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) or(GetOwningPlayer(DETarget) != ScourgePlayers[0]and GetOwningPlayer(DETarget) != SentinelPlayers[0]))) or GetUnitAbilityLevel(DETarget,'A3Q3') == 1 then
		call UnitRemoveAbility(DESource,'a3PQ')
		return
	endif
	// 大隐刀 仇杀
	if (IsAttackEffectEnabled[19]and GetUnitAbilityLevel(DESource,'B39C') == 1) or(IsAttackEffectEnabled[20]and GetUnitAbilityLevel(DESource,'B00K') == 1) then
		call UnitRemoveAbility(DESource,'a3PQ')
		return
	endif
	// 攻击者不是近战单位 和 飞行单位
	if not IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) and not IsUnitType(DESource, UNIT_TYPE_FLYING) then
		// 如果悬崖高就有 25% 几率丢失
		if GetTerrainCliffLevel(GetUnitX(DESource), GetUnitY(DESource))< GetTerrainCliffLevel(GetUnitX(DETarget), GetUnitY(DETarget)) then
			set TYA = 25
		endif
	endif
	// 查各种丢失 磁场 和 醉拳百分百闪避
	if (IsAttackEffectEnabled[0]and GetUnitAbilityLevel(DETarget,'ACes')> 0) or(IsAttackEffectEnabled[1]and GetUnitAbilityLevel(DETarget,'A34E')> 0 and not IsUnitBroken(DETarget)) then
		set probability = 100
	else
		set probability = GetUnitMissProbability(DETarget)
	endif
	set TYA = UUE(TYA, GetUnitBlind(DESource))
	//if IsAttackEffectEnabled[18] and GetUnitAbilityLevel(DETarget,'B0F5') == 1 then // 阿托斯的60%致盲？
	//	set probability = R2I(probability * .6)
	//	set TYA = R2I(TYA * .6)
	//endif
	if (probability > 0 or TYA > 0) and(GetRandomInt(1, 100)< probability or GetRandomInt(1, 100)< TYA) then
		set d = IYX(DESource)
		call SetUnitX(d, GetUnitX(DESource))
		call SetUnitY(d, GetUnitY(DESource))
		call UnitAddAbility(d,'A3PQ')
		if not IssueTargetOrderById(d, 852190, DESource) then
			if GetUnitState(DESource, UNIT_STATE_TYPE) == 0 then
				call SetUnitState(DESource, UNIT_STATE_TYPE, 2) 
				call IssueTargetOrderById(d, 852190, DESource)
				call SetUnitState(DESource, UNIT_STATE_TYPE, 0) 
			endif
		endif
		call UnitRemoveAbility(d,'A3PQ')
		set d = null
		set bDodgeAttack = true
	else
		call UnitRemoveAbility(DESource,'a3PQ')
		set bDodgeAttack = false
	endif
endfunction

// 动态注册伤害事件
function TZA takes unit attackerUnit, unit targetUnit, boolean isAbility returns nothing
	local trigger t
	local integer h
	local timer tt
	set Event.INDEX = Event.INDEX + 1
	set DESource = attackerUnit
	set DETarget = targetUnit
	set PV = isAbility
	// 遍历 单位被攻击 事件 会第一时间运行闪避类
	call ExecuteAttackEvent(-1)
	// 是玩家单位 或者 有吸血光环 则继续 否则返回
	if not(IsPlayerValid(GetOwningPlayer(attackerUnit)) or IsPlayerValid(GetOwningPlayer(targetUnit)) or(EE and(GetUnitAbilityLevel(attackerUnit,'BVA1') == 1 or GetUnitAbilityLevel(attackerUnit,'BVA2') == 1 or GetUnitAbilityLevel(attackerUnit,'BVA3') == 1 or GetUnitAbilityLevel(attackerUnit,'BVA4') == 1)) or(EV and GetUnitAbilityLevel(attackerUnit,'B07O') == 1)) then
		set Event.INDEX = Event.INDEX - 1
		return
	endif
	if HaveSavedHandle(ObjectHashTable, GetHandleId(attackerUnit), GetHandleId(targetUnit)) then
		set t = LoadTriggerHandle(ObjectHashTable, GetHandleId(attackerUnit), GetHandleId(targetUnit))
		set h = GetHandleId(t)
		if not bDodgeAttack then
			call SaveInteger(HY, h, 0, LoadInteger(HY, h, 0) + 1)
		endif
		set tt = LoadTimerHandle(HY, h, 3)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		set tt = CreateTimer()
		call SaveTimerHandle(HY, h, 3, tt)
		call SaveTriggerHandle(ObjectHashTable, GetHandleId(attackerUnit), GetHandleId(targetUnit), t)
		if not bDodgeAttack then
			call SaveInteger(HY, h, 0, 1)
		else
			call SaveInteger(HY, h, 0, 0)
		endif
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
		call TriggerRegisterTimerExpireEvent(t, tt)
		call TriggerAddCondition(t, Condition(function TUA))
		call SaveUnitHandle(HY, h, 0, attackerUnit)
		call SaveUnitHandle(HY, h, 1, targetUnit)
		call SaveInteger(HY, h, 10, GetHandleId(attackerUnit))
		call SaveInteger(HY, h, 11, GetHandleId(targetUnit))
		// 攻击单位是否是英雄或者是熊
		call SaveBoolean(HY, h, 10, IsUnitType(attackerUnit, UNIT_TYPE_HERO) or IsUnitSpiritBear(attackerUnit) )
		// 目标单位是否是建筑
		call SaveBoolean(HY, h, 11, IsUnitType(targetUnit, UNIT_TYPE_STRUCTURE))
		// 目标单位不是守卫单位
		call SaveBoolean(HY, h, 14, not IsUnitWard(targetUnit))
		// 攻击单位是否是目标单位的敌军
		call SaveBoolean(HY, h, 15, IsUnitEnemy(attackerUnit, GetOwningPlayer(targetUnit)))
		set LX = LX + 1
	endif
	set EO = h
	if not LoadBoolean(HY, h, 11) and LoadBoolean(HY, h, 14) then
		if GetUnitAbilityLevel(attackerUnit,'B39C')> 0 then
			call SaveBoolean(HY, h, 20, true)
		endif
	endif
	//if GetUnitAbilityLevel(attackerUnit,'A09J') > 0 then
	//	call SaveUnitHandle(HY,GetHandleId(attackerUnit),'A09J',targetUnit)
	//endif
	if IsUnitType(attackerUnit, UNIT_TYPE_HERO) then
		call ExecuteAttackEvent(-2)
	endif
	set Event.INDEX = Event.INDEX - 1
	call TimerStart(tt, 4, false, null)
	call SaveBoolean(HY, h, 0, isAbility)
	set tt = null
	set t = null
endfunction



function T4A takes unit sourceUnit, unit targetUnit, real damageValue returns nothing
	local integer hu = GetHandleId(targetUnit)
	if LoadBoolean(HY, hu,'BMON') then
		if IsUnitType(sourceUnit, UNIT_TYPE_STRUCTURE) == false then
			if R_X(sourceUnit) == false then
				if IsUnitWard(sourceUnit) then
					set sourceUnit = PlayerHeroes[GetPlayerId(GetOwningPlayer(sourceUnit))]
				endif
				call SaveBoolean(HY, hu,'BMON', false)
				call UnitDamageTargetEx(targetUnit, sourceUnit, 3, damageValue)
				call SaveBoolean(HY, hu,'BMON', true)
			endif
		endif
	endif
endfunction

function ZNE takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call CameraClearNoiseForPlayer(LoadPlayerHandle(HY, h, 0) )
	call RemoveSavedHandle(OtherHashTable, GetHandleId(LoadPlayerHandle(HY, h, 0)),'CAMS')
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
endfunction
function ZBE takes unit u, real damageValue returns nothing
	local timer t
	local integer h
	local player p = GetOwningPlayer(u)
	local integer hp = GetHandleId(p)
	local real ZDE = RMinBJ(damageValue, 1000)/ 100 
	if HaveSavedHandle(OtherHashTable, hp,'CAMS') then
		set t = LoadTimerHandle(OtherHashTable, hp,'CAMS')
		set h = GetHandleId(t)
		if LoadReal(HY, h, 0)< ZDE then
			call CameraClearNoiseForPlayer(p)
		endif
		call CameraSetEQNoiseForPlayer(p, ZDE)
	else
		set t = CreateTimer()
		call TimerStart(t, .3, false, function ZNE)
		set h = GetHandleId(t)
		call SavePlayerHandle(HY, h, 0, p)
		call SaveReal(HY, h, 0, ZDE)
		call CameraSetEQNoiseForPlayer(p, ZDE)
		call SaveTimerHandle(OtherHashTable, hp,'CAMS', t)
	endif
	set t = null
endfunction

//function MFO takes nothing returns boolean
	//call ExecuteFunc("SoulAssumptionDamagedEvent")
	//call ExecuteFunc("SetAssistList")
	//call ExecuteFunc("ICO")
	//return false
//endfunction

//function MGO takes unit u returns nothing	//英雄单位挨打
//	local trigger t = CreateTrigger()
//	call SaveBoolean(HY, GetHandleId(u), 38, true)
//	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DAMAGED)
//	call TriggerAddCondition(t, Condition(function MFO))
//	set t = null
//endfunction
//function MHO takes nothing returns boolean
//	if not IsPickingHero and IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) and GetUnitTypeId(GetTriggerUnit())!='H0B8' and GetUnitTypeId(GetTriggerUnit())!='H00M' and GetUnitTypeId(GetTriggerUnit())!='H07G' and GetUnitTypeId(GetTriggerUnit())!='H00Y' and IsUnitIllusion(GetTriggerUnit()) == false and HaveSavedBoolean(HY, GetHandleId(GetTriggerUnit()), 38) == false then
		//if (GetUnitTypeId(GetTriggerUnit())!='O00P') then
			// 注册英雄单位受伤
//			call MGO(GetTriggerUnit())
		//endif
//	endif
//	return false
//endfunction


function N2A takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local unit u =(LoadUnitHandle(HY,(GetHandleId(t)), 221))
	local integer h = GetHandleId(u)
	local integer i = 1
	local integer k = 10
	if h == 0 then
		call FlushChildHashtable(HY, LoadInteger(HY, GetHandleId(t), 0))
		call DestroyTrigger(t)
		return
	endif
	loop
	exitwhen i > k
		call SaveReal(HY, h,(7300 +(i -1)),(((LoadReal(HY, h,(7300 +(i)))))* 1.))
		call SaveReal(HY, h,(7350 +(i -1)),(((LoadReal(HY, h,(7350 +(i)))))* 1.))
		call SaveReal(HY, h,(7200 +(i -1)),(((LoadReal(HY, h,(7200 +(i)))))* 1.))
		call SaveReal(HY, h,(7250 +(i -1)),(((LoadReal(HY, h,(7250 +(i)))))* 1.))
		set i = i + 1
	endloop
	call SaveReal(HY, h,(7300 + 10),((GetUnitX(u))* 1.))
	call SaveReal(HY, h,(7350 + 10),((GetUnitY(u))* 1.))
	call SaveReal(HY, h,(7200 + 10),((GetWidgetLife(u))* 1.))
	call SaveReal(HY, h,(7250 + 10),((GetUnitState(u, UNIT_STATE_MANA))* 1.))
	set t = null
	set u = null
endfunction

// 单位的视野马甲
function ZPI takes nothing returns boolean
	local integer h = GetHandleId(GetTriggeringTrigger())
	local unit ZQI = LoadUnitHandle(HY, h, 304)
	local unit dummyUnit = LoadUnitHandle(HY, h, 305)
	if GetTriggerEvalCount(GetTriggeringTrigger()) == 1 then
		call UnitAddAbility(dummyUnit,'Aloc')
	endif
	if ZQI == null or not UnitAlive(ZQI) or O6X() or GetUnitAbilityLevel(ZQI,'DRKN') + GetUnitAbilityLevel(ZQI,'DRKU') == 0 then
		call ShowUnit(dummyUnit, false)
		call SetUnitX(dummyUnit, GetUnitX(ZQI))
		call SetUnitY(dummyUnit, GetUnitY(ZQI))
		call UnitRemoveAbility(ZQI,'A1VA')
	else
		call ShowUnit(dummyUnit, true)
		call UnitRemoveAbility(dummyUnit, 'Aloc')
		call UnitAddAbility(dummyUnit, 'Aloc')
		call SetUnitX(dummyUnit, GetUnitX(ZQI))
		call SetUnitY(dummyUnit, GetUnitY(ZQI))
		call UnitAddPermanentAbility(ZQI,'A1VA')
	endif
	if GetOwningPlayer(dummyUnit) != GetOwningPlayer(ZQI) then
		call SetUnitOwner(dummyUnit, GetOwningPlayer(ZQI), true)
	endif
	set ZQI = null
	set dummyUnit = null
	return false
endfunction

// 视野马甲和状态记录
function RegisterHeroVisionAndState takes unit u returns nothing
	local trigger t = CreateTrigger()
	local unit d = null
	local integer h
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddAction(t, function N2A)
	call SaveUnitHandle(HY, GetHandleId(t), 221, u)
	call SaveInteger(HY, GetHandleId(t), 0, GetHandleId(u))
	// 创建视野马甲
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddCondition(t, Condition(function ZPI))
	call SaveUnitHandle(HY, h, 304, u)
	set d = CreateUnit(GetOwningPlayer(u),'o01A', GetUnitX(u), GetUnitY(u), 0)
	call SaveUnitHandle(HY, h, 305, d)
	call SaveUnitHandle(OtherHashTable, GetHandleId(u),'DUMM', d)
	// debug call SingleDebug("给" + GetUnitName( u ) + YDWEId2S(GetUnitTypeId( u )) + " 注册视野和坐标记录触发器。")
	set d = null
	set t = null
endfunction

function RegisterOtherEvent takes unit whichUnit returns nothing
	local integer level
	local trigger trig
	local integer i
	// 给英雄注册学习技能事件
	set trig = CreateTrigger()
	call TriggerRegisterUnitEvent(trig, whichUnit, EVENT_UNIT_HERO_SKILL)
	call TriggerAddCondition(trig, Condition(function W5E))
	
	call SaveUnitHandle(HY, GetHandleId(trig), 0, whichUnit)

	/*
	set i = 1
	loop
		set level = GetUnitAbilityLevel(whichUnit, PassiveSkill_Learned[i])
		if level == 0 and PassiveSkill_SpellBook[i]> 0 then
			call UnitRemoveAbility(whichUnit, PassiveSkill_SpellBook[i])
			call UnitRemoveAbility(whichUnit, PassiveSkill_Buff[i])
		endif
		set i = i + 1
	exitwhen i > PassiveAbilityMaxCount
	endloop
	*/
	set trig = null
endfunction

function ZKI takes nothing returns nothing
	call ExecuteFunc("RequiemOfSoulsOnDeath")
endfunction


#include "Map\\GamePlay\\HeroLifecycle\\Events\\_include"



// 该单位是否能注册单位事件
function UnitIsCanRegisterUnitEvent takes unit whichUnit returns boolean
	local integer typeId = GetUnitTypeId(whichUnit)
	//  i!='H00M' and i!='H07G' and i!='H00Y' and i!='H00J' and i!='H0B8'
	// 不是巨石(o01X) 不是区域指示器(n00C) 不是酒馆马甲(hfoo) 不是森林之眼 不是预载英雄 不是冰晶爆轰 不是蓝猫马甲 不是中立被动单位
	return typeId != 'o01X' and typeId != 'hfoo' and typeId != 'n00C' and typeId != 'ewsp' and typeId != 'H00Y' and typeId != 'H0B8' and typeId != 'H07G' and GetOwningPlayer(whichUnit) != Player(15) 
endfunction
// 注册任意单位事件 过滤
function AnyUnitEventRegisterFilter takes nothing returns boolean
	local trigger trig = null
	local unit whichUnit = GetEnteringUnit()
	if not IsUnitDummy(whichUnit) and UnitIsCanRegisterUnitEvent(whichUnit) then
		// 如果是英雄 等0秒后再检查一次是否有效
		if IsUnitType(whichUnit, UNIT_TYPE_HERO) then
			if not IsPickingHero then
				set trig = CreateTrigger() 
				call TriggerRegisterTimerEvent(trig, 0, false)
				call TriggerAddCondition(trig, Condition(function RegisterHeroEventWait0sFilter))
				call SaveUnitHandle(HY, GetHandleId(trig), 0, whichUnit)
				set trig = null
			endif
		//else
			
		endif
	endif
	set whichUnit = null
	return false
endfunction
function T8A takes unit u, integer level returns nothing
	call SetUnitAbilityLevel(u,'A11F', level)
	call SetUnitAbilityLevel(u,'A3BP', level)
	call SetUnitAbilityLevel(u,'A1R5', level)
	call SetUnitAbilityLevel(u,'A11E', level)
	call SetUnitAbilityLevel(u,'A0S3', level)
	call SetUnitAbilityLevel(u,'A11D', level)
	call SetUnitAbilityLevel(u,'A11G', level)
	call SetUnitAbilityLevel(u,'A11H', level)
	call SetUnitAbilityLevel(u,'A0T9', level)
	call SetUnitAbilityLevel(u,'A2TK', level)
	call SetUnitAbilityLevel(u,'A1WE', level)
	call SetUnitAbilityLevel(u,'A0B8', level)
	call SetUnitAbilityLevel(u,'AChx', level)
	call SetUnitAbilityLevel(u,'A0FD', level)
	call SetUnitAbilityLevel(u,'A1T7', level)
	call SetUnitAbilityLevel(u,'A19M', level)
	call SetUnitAbilityLevel(u,'A02O', level)
	call SetUnitAbilityLevel(u,'A08Y', level)
	call SetUnitAbilityLevel(u,'A08Z', level)
	call SetUnitAbilityLevel(u,'A090', level)
	call SetUnitAbilityLevel(u,'A092', level)
	call SetUnitAbilityLevel(u,'A0HB', level)
	call SetUnitAbilityLevel(u,'A0D3', level)
	call SetUnitAbilityLevel(u,'A0DF', level)
	call SetUnitAbilityLevel(u,'A02W', level)
	call SetUnitAbilityLevel(u,'A28D', level)
	call SetUnitAbilityLevel(u,'A2EA', level)
	call SetUnitAbilityLevel(u,'A0CK', level)
	call SetUnitAbilityLevel(u,'A0K7', level)
	call SetUnitAbilityLevel(u,'A1EW', level)
	call SetUnitAbilityLevel(u,'A1MO', level)
	call SetUnitAbilityLevel(u,'A1ZW', level)
	call SetUnitAbilityLevel(u,'A2K7', level)
	call SetUnitAbilityLevel(u,'A017', level)
	call SetUnitAbilityLevel(u,'A1QD', level)
	call SetUnitAbilityLevel(u,'A1FP', level)
	call SetUnitAbilityLevel(u,'AIxk', level)
	call SetUnitAbilityLevel(u,'A0JL', level)
	call SetUnitAbilityLevel(u,'AIpg', level)
	call SetUnitAbilityLevel(u,'A2K4', level)
	call SetUnitAbilityLevel(u,'A231', level)
	call SetUnitAbilityLevel(u,'A28Y', level)
	call SetUnitAbilityLevel(u,'A12W', level)
	call SetUnitAbilityLevel(u,'A1Q8', level)
	call SetUnitAbilityLevel(u,'A0JY', level)
	call SetUnitAbilityLevel(u,'AIbk', level)
	call SetUnitAbilityLevel(u,'A1AC', level)
	call SetUnitAbilityLevel(u,'AItb', level)
	call SetUnitAbilityLevel(u,'A38V', level)
	call SetUnitAbilityLevel(u,'A395', level)
	call SetUnitAbilityLevel(u,'A39C', level)
	call SetUnitAbilityLevel(u,'A3AG', level)
	call SetUnitAbilityLevel(u,'A42I', level)
endfunction
function I8O takes nothing returns nothing
	//	call T8A(TempUnit, 1)
endfunction

#include "Map\\Behaviors\\Items\\LotusOrb.j"


#include "Map\\_CoreSystems\\AbilitySystem\\SpellEffectListeners.j"


// 释放技能事件
function OnHeroSpellEffect takes unit whichUnit, integer id returns nothing
	local integer lv 		     = GetUnitAbilityLevel(whichUnit, id)
	local unit    targetUnit     = GetSpellTargetUnit()
	local real    reduceCooldown = 0.

	// 查克拉魔法
	if GetUnitAbilityLevel(whichUnit, 'B3DU') == 1 then
		// 是物品技能就不减cd
		if not IsAbilityFormItem(GetSpellAbility()) then
			if GetUnitAbilityLevel(whichUnit, 'A3DU') == 1 then
				set reduceCooldown = reduceCooldown + 2.
				call UnitRemoveAbility(whichUnit, 'A3DU')
			elseif GetUnitAbilityLevel(whichUnit, 'A3DV') == 1 then
				set reduceCooldown = reduceCooldown + 3.
				call UnitRemoveAbility(whichUnit, 'A3DV')
			elseif GetUnitAbilityLevel(whichUnit, 'A3DW') == 1 then
				set reduceCooldown = reduceCooldown + 4.
				call UnitRemoveAbility(whichUnit, 'A3DW')
			elseif GetUnitAbilityLevel(whichUnit, 'A3DX') == 1 then
				set reduceCooldown = reduceCooldown + 5.
				call UnitRemoveAbility(whichUnit, 'A3DX')
			endif
			call UnitRemoveAbility(whichUnit, 'B3DU')
		endif
		if reduceCooldown > 0. then
			call ReduceAbilityCooldown(GetSpellAbility(), reduceCooldown)
		endif
	endif

	// 技能施法目标 不等于没有 并且是技能目标的敌对玩家 有莲花 而且施法者不是蝗虫
	// 莲花的判断
	if targetUnit!= null and IsUnitEnemy(whichUnit, GetOwningPlayer(targetUnit)) and GetUnitAbilityLevel(targetUnit,'A3E9') == 1 and(not IsUnitDummy(whichUnit) or LoadBoolean(HY, GetHandleId(whichUnit),'REFL')) then
		// 技能不等于攻击特效 不等于汲取技能(生命魔法) 不等于吞噬技能 不是特殊技能 不是莲花技能 还有一些奇怪的技能不能被反弹
		if not IsAutocastOrb(id) and not UDA(id) and not IsSpecialAbility(id) and not HE and not UHA(id) then
			if IsDrainAbility(id) then
				call URA()
			else
				// 不是枷锁技能
				if not UGA(id) then
					call UXA()
				// 不是恶魔的掌握
				elseif not UFA(id) then
					call UNA()
				endif
			endif
		endif
	endif
	// 遍历释放技能事件 ExecuteFunc(func) 感觉效率有点低
	call UJA()

	if X2R(id) then
		call X3R(whichUnit, id)
	endif
	if IsAutocastOrb(id) then
		call TZA(whichUnit, targetUnit, true)
	endif
	set targetUnit = null
endfunction


function DSA takes unit u, integer orderId returns nothing
	local integer h
	local real x2
	local real y2
	local real x1
	local real y1
	if GetUnitAbilityLevel(u, 'A205')> 0 then
		if orderId == 851983 then
			call DisableTrigger(UnitEventMainTrig)
			call EXStopUnit(u)
			call SetUnitAnimationByIndex(u, LoadInteger(ObjectHashTable, GetUnitTypeId(u), 'A1P8'))
			call EnableTrigger(UnitEventMainTrig)
			return
		endif
		set h = LoadInteger(ObjectHashTable, GetHandleId(u), 'A1YY')
		if orderId == 852177 then
			call SaveBoolean(ObjectHashTable, h, 1, true)
			call SetUnitAnimationByIndex(u, LoadInteger(ObjectHashTable, GetUnitTypeId(u), 'A1P8'))
		elseif orderId == 852178 then
			call SaveBoolean(ObjectHashTable, h, 1, false)
			call SetUnitAnimation(u, "stand")
		endif
		if orderId ==851971 then
			set x1 = GetWidgetX(u)
			set y1 = GetWidgetY(u)
			if GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER then
				set x2 = GetWidgetX(GetOrderTargetUnit())
				set y2 = GetWidgetY(GetOrderTargetUnit())
			else
				set x2 = GetOrderPointX()
				set y2 = GetOrderPointY()
			endif
			set x1 = Atan2(y2 -y1, x2 -x1)
			if 0 > x1 then
				set x1 = x1 + 6.28318
			endif
			call SaveBoolean(ObjectHashTable, h, 0, true)
			call SaveReal(ObjectHashTable, h, 0, x1)
			call SaveReal(ObjectHashTable, h, 1, GetUnitFacing(u)* bj_DEGTORAD)
			call DisableTrigger(UnitEventMainTrig)
			call EXStopUnit(u)
			call EnableTrigger(UnitEventMainTrig)
		endif
	endif
endfunction
function UUA takes unit u, integer orderId, eventid id returns nothing
	if id == EVENT_UNIT_ISSUED_ORDER then
		if GetUnitAbilityLevel(u,'A0QN')> 0 then
			if orderId == 852255 or orderId == 852458 then
				call SaveBoolean(ObjectHashTable, GetHandleId(u),'A0QN', true)
				call UnitAddPermanentAbility(u,'A40H')
			elseif orderId == 852256 or orderId == 852459 then
				call SaveBoolean(ObjectHashTable, GetHandleId(u),'A0QN', false)
				call UnitRemoveAbility(u,'A40H')
			endif
		endif
		if orderId == GetAbilityOrderId('A0NS') and(C5X(u) or IsUnitCyclone(u)) then
			if GetUnitAbilityLevel(u,'A0NS')> 0 or GetUnitAbilityLevel(u,'A1DA')> 0 then
				if YDWEGetUnitAbilityState(u, 'A0NS', 1) == 0. and YDWEGetUnitAbilityState(u, 'A1DA', 1) == 0. then
					call UnitSpellEffect__BorrowedTime(u, GetHandleId(u))
				//else
				//	call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "技能尚未就绪。")
				endif
			endif
		endif
	endif
	if id == EVENT_UNIT_ISSUED_TARGET_ORDER then
		if GetUnitAbilityLevel(u,'A0QN')> 0 then
			if orderId ==852225 then
				call EXStopUnit(u)
				set EI = true
				call IssueTargetOrderById(u, 851985, GetOrderTargetUnit())
				set EI = false
				call UnitAddPermanentAbility(u,'A40H')
				call SaveBoolean(ObjectHashTable, GetHandleId(u),'A0QN'+ 1, true)
				call SaveUnitHandle(ObjectHashTable, GetHandleId(u),'A0QN'+ 1, GetOrderTargetUnit())
			endif
		endif
	endif
	call DSA(u, orderId)
	call QRA(u)
endfunction

function UWA takes unit u, unit t returns nothing	//单位被攻击
	if CGA(u, t) then
		return
	endif
	call TZA(u, t, false)

	// 泉水
	if (GetUnitTypeId(t)=='ndfl' or GetUnitTypeId(t)=='nfoh') and IsUnitType(u, UNIT_TYPE_HERO) then
		call DisplayTextToPlayer(GetOwningPlayer(u), 0, 0, "你这是在自寻死路")
	endif
	if GetUnitTypeId(u)=='ndfl' or GetUnitTypeId(u)=='nfoh' then 
		call UnitAddAbilityToTimed(t,'A39D', 1, 5.,'B39D')
		call CIO(t, 5.)	
		call UnitDamageTargetEx(u, t, 6, 1000)
	endif
endfunction
function U0A takes nothing returns boolean
	return GetUnitAbilityLevel(GetFilterUnit(),'B3JF')> 0 and IsUnitAlly(GetFilterUnit(), TempPlayer) and IsAliveNotStrucNotWard(GetFilterUnit()) and GetFilterUnit() != Roshan
endfunction

function DragonHideAura__Actions takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local group AIR = LoadGroupHandle(HY, h, 1)
	local unit u = LoadUnitHandle(HY, h, 0)
	local unit u2
	local group g
	local group gg
	local integer AAR
	local integer ANR
	if not UnitAlive(u) or u == null then
		call FlushChildHashtable(HY, h)
		call PauseTimer(t)
		call DestroyTimer(t)
		loop
			set u2 = FirstOfGroup(AIR)
		exitwhen u2 == null
			call GroupRemoveUnit(AIR, u2)
			call UnitSubStateBonus(u2, 2, UNIT_BONUS_ARMOR)
		endloop
		call DeallocateGroup(AIR)
	else
		set g = AllocationGroup(492)
		set TempPlayer = GetOwningPlayer(u)
		call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 925, Condition(function U0A))
		set gg = AllocationGroup(493)
		call GroupAddGroup(AIR, gg)
		loop
			set u2 = FirstOfGroup(gg)
		exitwhen u2 == null
			if IsUnitInGroup(u2, g) == false then
				call GroupRemoveUnit(AIR, u2)
				call UnitSubStateBonus(u2, 2, UNIT_BONUS_ARMOR)
			endif
			call GroupRemoveUnit(gg, u2)
		endloop
		call DeallocateGroup(gg)
		loop
			set u2 = FirstOfGroup(g)
		exitwhen u2 == null
			if IsUnitInGroup(u2, AIR) == false then
				call UnitAddStateBonus(u2, 2, UNIT_BONUS_ARMOR)
			endif
			call GroupRemoveUnit(g, u2)
			call GroupAddUnit(AIR, u2)
		endloop
		call DeallocateGroup(g)
	endif
	set t = null
	set AIR = null
	set u = null
	set g = null
	set gg = null
endfunction

// 龙隐光环
function UnitAddDragonHideAura takes unit u returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, .5, true, function DragonHideAura__Actions)
	call SaveUnitHandle(HY, h, 0, u)
	call SaveGroupHandle(HY, h, 1, AllocationGroup(494))
	set t = null
endfunction

// 任意单位进入地图2
function U8A takes nothing returns boolean
	local unit    whichUnit   = GetEnteringUnit()
	local player  whichPlayer = GetOwningPlayer(whichUnit)
	local integer typeId      = GetUnitTypeId(whichUnit)
	local boolean isHero      = IsUnitType(whichUnit, UNIT_TYPE_HERO)
	if isHero then
		set whichUnit = null
		set whichPlayer = null
		return false
	endif
	if not Mode__SixSkills then
		call UnitRemoveAbility(whichUnit, 'A3J6')
	endif
	// 召唤食尸鬼(可能是小狗大)
	if typeId =='u00G' then
		call AXR(whichUnit)
	// 召唤树人(应该是先知的)
	elseif typeId =='efon' or typeId =='efo2' then
		call UXR(whichUnit)
	// 召唤小蜘蛛
	elseif typeId =='n01E' or typeId =='n019' then
		call H0I(whichUnit)
	// 召唤小狼
	elseif typeId =='o005' or typeId =='o006' or typeId =='o007' or typeId =='o00F' then
		call U3I(whichUnit)
	// 召唤蛇棒
	elseif typeId =='osp4' or typeId =='o008' or typeId =='o009' or typeId =='o01C' or typeId =='o01D' or typeId =='o01E'then
		call C8A(whichUnit)
	// 召唤守望者(宇宙兽人)
	elseif typeId =='ushd' then
		call WatcherOnEnter.evaluate(whichUnit)
	// 召唤甲虫(宇宙兽人)
	elseif typeId =='u012' then
		call SightSwarmOnEnter.evaluate(whichUnit)
	// 真假眼
	elseif typeId =='o004' or typeId =='oeye' then
		call R2O(whichUnit, whichUnit)
		// 真眼额外设置视野
		if typeId =='oeye' then
			call CreateFogModifierTimedForPlayer(whichPlayer, 12, GetUnitX(whichUnit), GetUnitY(whichUnit), 150)
		endif
	elseif typeId =='n020' then
		call RaiseDeadOnEnter.evaluate(whichUnit)
	endif
	// 野怪进入
	if whichPlayer == NeutralCreepPlayer or whichPlayer == SentinelPlayers[0] or whichPlayer == ScourgePlayers[0] then
		// 待优化 都是二进制属性系统增加的属性
		// 如果有宝石傀儡光环
		if GetUnitAbilityLevel(whichUnit,'A44G')> 0 then
			call UnitAddGraniteAura(whichUnit)
		endif
		// 龙隐光环
		if GetUnitAbilityLevel(whichUnit,'A3JF')> 0 then
			call UnitAddDragonHideAura(whichUnit)
		endif
	endif
	// 如果是有效英雄 并且不处于选择英雄阶段 还不是风暴双雄
	//if isHero and not IsPickingHero and(bIsDummyHero == false) and LoadBoolean(HY, GetHandleId(whichUnit), QR) == false then
		// 可能是给英雄单位再注册一下死亡和受伤事件
		// 全部移动至AnyUnitEventRegisterFilter
	//endif
	if not isHero or IsPickingHero then
		if not IsUnitIllusion(whichUnit) then
			set whichUnit = null
			// 如果不是镜像 并且不是有效英雄还处于选择英雄阶段 那就直接返回
			return false
		endif
	endif
	//if IsUnitIllusion(whichUnit) then
	//	// 自动选择召唤物
	//	// set hTmpTrigUnit = PlayerHeroes[GetPlayerId(p)]
	//	call W1E(whichUnit)
	//endif
	set whichUnit = null
	return false
endfunction
function NYR takes nothing returns nothing
	local trigger t = CreateTrigger()
	call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
	//call TriggerAddCondition(t, Condition(function AVR))
	call TriggerAddCondition(t, Condition(function U8A))

	
	set t = null
endfunction
function OnDeath_CourierDeath takes nothing returns nothing
	call ZRX(UEDyingUnit)
endfunction

// 无视野单位和幻象不触发
function OnPlayerUnitDeath takes unit killingUnit, unit dyingUnit returns nothing
	if LoadBoolean(SightDataHashTable, GetUnitTypeId(dyingUnit), 0) or IsUnitIllusion(dyingUnit) then
		return
	endif

	set Event.INDEX = Event.INDEX + 1
	set UEKillingUnit = killingUnit
	call AnyUnitEvent.ExecuteEvent(dyingUnit, UNIT_EVENT_DEATH_SIMPLE)
	set Event.INDEX = Event.INDEX - 1

	if IsUnitType(dyingUnit, UNIT_TYPE_HERO) and LoadBoolean(HY, GetHandleId(dyingUnit), TempestHash) == false then
	else
		call SWX(killingUnit, dyingUnit)
		call ZRX(dyingUnit)
		call I6O(killingUnit, dyingUnit)
		call Q6A(killingUnit, dyingUnit)
	endif
endfunction
function W4A takes unit u, unit t, real d returns nothing
	if d > 0 then
		call D6I(t, d)
	endif
endfunction
function W6A takes unit u returns nothing
	if GetUnitAbilityLevel(u,'Aetl')> 0 or GetUnitAbilityLevel(u,'B017')> 0 then
		call EXStopUnit(u)
	endif
endfunction

globals
	key IS_MELEE_ATTACKING_WARD_KEY
	constant integer MELEE_ATTACK_WARD_RANGE_BONUS = 150
endglobals
// 
function UnitAcquiredObserverSentryWard takes unit whichUnit, unit targetUnit returns nothing
	if IsObserverSentryWardsById(GetUnitTypeId(targetUnit)) and IsUnitType(whichUnit, UNIT_TYPE_MELEE_ATTACKER) then
		if not Table[GetHandleId(whichUnit)].boolean[IS_MELEE_ATTACKING_WARD_KEY] then
			call UnitAddAttackRangeBonus(whichUnit, MELEE_ATTACK_WARD_RANGE_BONUS)
			set Table[GetHandleId(whichUnit)].boolean[IS_MELEE_ATTACKING_WARD_KEY] = true
		endif
	elseif Table[GetHandleId(whichUnit)].boolean[IS_MELEE_ATTACKING_WARD_KEY] then
		call UnitAddAttackRangeBonus(whichUnit, - MELEE_ATTACK_WARD_RANGE_BONUS)
		set Table[GetHandleId(whichUnit)].boolean[IS_MELEE_ATTACKING_WARD_KEY] = false
	endif
endfunction

// 应该是多用于英雄的
function W7A takes nothing returns boolean
	local unit u = null
	local integer i = GetSpellAbilityId()
	local integer l
	local eventid id = GetTriggerEventId()
	if i != 0 then
		if id == EVENT_UNIT_SPELL_EFFECT then
			// 发动技能效果
			//	if IsSpellingMorph() == false then
			if G then
				call BJDebugMsg(GetUnitName(u) + " has used " + GetObjectName(i) + " [" + UGV(i) + "]")
			endif
			call OnHeroSpellEffect(GetTriggerUnit(), i)
			// 0 == OnSpellEffect 
			if HaveSavedString(ObjectHashTable, i, 0) then
				call ExecuteFunc(LoadStr(ObjectHashTable, i, 0))
			endif
			//	endif
		elseif id == EVENT_UNIT_SPELL_ENDCAST then
			// 停止施法
			if HaveSavedString(ObjectHashTable, i, 1) then
				call ExecuteFunc(LoadStr(ObjectHashTable, i, 1))
			endif
		elseif id == EVENT_UNIT_SPELL_FINISH then
			// 结束施法
			if HaveSavedString(ObjectHashTable, i, 2) then
				call ExecuteFunc(LoadStr(ObjectHashTable, i, 2))
			endif
		elseif id == EVENT_UNIT_SPELL_CAST then
			// 开始施法
			if IsAutocastOrb(i) then
				call W6A(GetTriggerUnit())
				call I7A(GetTriggerUnit(), GetSpellTargetUnit())
				call RSA(GetTriggerUnit(), GetSpellTargetUnit())
			endif
			if HaveSavedString(ObjectHashTable, i, 3) then
				call ExecuteFunc(LoadStr(ObjectHashTable, i, 3))
			endif
		elseif id == EVENT_UNIT_SPELL_CHANNEL then
			// 准备施法
			if HaveSavedString(ObjectHashTable, i, 7) then
				call ExecuteFunc(LoadStr(ObjectHashTable, i, 7))
			endif
		endif
	endif
	if id == EVENT_UNIT_HERO_SKILL then
		// 学技能
		set u = GetTriggerUnit()
		set i = GetLearnedSkill()
		set l = GetLearnedSkillLevel()
		call W1V(u, i, l)
		if HaveSavedString(ObjectHashTable, i, 5) then
			call ExecuteFunc(LoadStr(ObjectHashTable, i, 5))
		endif
		if l == 1 then
			// 学习 1 级技能
			if HaveSavedString(ObjectHashTable, i, 4) then
				call ExecuteFunc(LoadStr(ObjectHashTable, i, 4))
			endif
		endif
		set u = null
	elseif id == EVENT_PLAYER_UNIT_ATTACKED then
		// 单位被攻击
		call UWA(GetAttacker(), GetTriggerUnit())
	elseif id == EVENT_UNIT_ACQUIRED_TARGET then
		call UnitAcquiredObserverSentryWard(GetTriggerUnit(),GetEventTargetUnit())
	elseif id == EVENT_UNIT_ISSUED_ORDER or id == EVENT_UNIT_ISSUED_POINT_ORDER or id == EVENT_UNIT_ISSUED_TARGET_ORDER then
		call UnitAcquiredObserverSentryWard(GetTriggerUnit(),GetOrderTargetUnit())
		// 发布无目标 指定点目标 指定单位目标
		call UUA(GetTriggerUnit(), GetIssuedOrderId(), id)
	elseif id == EVENT_PLAYER_UNIT_DEATH then
		// 单位死亡
		call OnPlayerUnitDeath(GetKillingUnit(), GetTriggerUnit())
	elseif id == EVENT_UNIT_SUMMON then
		// 单位被召唤
		set u = GetSummoningUnit()
		if HaveSavedString(ObjectHashTable, LoadInteger(ObjectHashTable, GetHandleId(u),'SPEL'), 9) then
			call ExecuteFunc(LoadStr(ObjectHashTable, LoadInteger(ObjectHashTable, GetHandleId(u),'SPEL'), 9))
		endif
		set u = null
	elseif id == EVENT_UNIT_DAMAGED then
		// 单位被伤害
		call W4A(GetEventDamageSource(), GetTriggerUnit(), GetEventDamage())
	endif
	set u = null
	set id = null
	return false
endfunction

function W9A takes integer LQO, integer r, integer g, integer b, integer a, real x, real y, integer h returns nothing
	local string s = I2S(LQO)
	local integer i1
	local integer i2
	local integer i3
	if LQO > 99 then
		set Q3V[1] = true
		set Q3V[2] = true
		set Q3V[3] = true
		call TXV("Fonts\\" + SubString(s, 0, 1) + ".blp", 61, 61, x -50, y, 0, true)
		call SaveImageHandle(HY, h, 1520, R3)
		call SetImageColor(R3, r, g, b, a)
		call TXV("Fonts\\" + SubString(s, 1, 2) + ".blp", 61, 61, x -20, y, 0, true)
		call SaveImageHandle(HY, h, 1521, R3)
		call SetImageColor(R3, r, g, b, a)
		call TXV("Fonts\\" + SubString(s, 2, 3) + ".blp", 61, 61, x + 20, y, 0, true)
		call SaveImageHandle(HY, h, 1522, R3)
		call SetImageColor(R3, r, g, b, a)
	elseif LQO > 9 then
		set Q3V[2] = true
		set Q3V[3] = true
		call TXV("Fonts\\" + SubString(s, 0, 1) + ".blp", 61, 61, x -33, y, 0, true)
		call SaveImageHandle(HY, h, 1521, R3)
		call SetImageColor(R3, r, g, b, a)
		call TXV("Fonts\\" + SubString(s, 1, 2) + ".blp", 61, 61, x -3, y, 0, true)
		call SaveImageHandle(HY, h, 1522, R3)
		call SetImageColor(R3, r, g, b, a)
	else
		set Q3V[2] = true
		set Q3V[3] = true
		call PlaySoundBJ(snd_ChatroomTimerTick)
		call TXV("Fonts\\0.blp", 61, 61, x -33, y, 0, true)
		call SaveImageHandle(HY, h, 1521, R3)
		call SetImageColor(R3, r, g, b, a)
		call TXV("Fonts\\" + s + ".blp", 61, 61, x -3, y, 0, true)
		call SaveImageHandle(HY, h, 1522, R3)
		call SetImageColor(R3, r, g, b, a)
	endif
endfunction
function YVA takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer i = R2I(TimerGetRemaining(NK))
	local image im
	local integer k = 1
	loop
		set TQ[k] = GetGameTime()
		set k = k + 1
	exitwhen k > 11
	endloop
	if Q3V[1] then
		set im = LoadImageHandle(HY, h, 1520)
		call DestroyImage(im)
		set Q3V[1] = false
	endif
	if Q3V[2] then
		set im = LoadImageHandle(HY, h, 1521)
		call DestroyImage(im)
		set Q3V[2] = false
	endif
	if Q3V[3] then
		set im = LoadImageHandle(HY, h, 1522)
		call DestroyImage(im)
		set Q3V[3] = false
	endif
	if i == 0 or GP then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		if (Mode__SingleDraft or Mode__MirrorDraft) and(Mode__Draft30 or Mode__Draft40 or Mode__Draft50) then
			call W9A(i, 255, 2, 2, 255,-6454, 6945, h)
		else
			call W9A(i, 255, 2, 2, 255,-6970, 6726, h)
		endif
	endif
	set t = null
endfunction
function X1R takes nothing returns nothing
	local real x
	local real y
	set Q4V = CreateTrigger()
	set snd_ChatroomTimerTick = CreateSound("Sound\\Interface\\BattleNetTick.wav", false, false, false, 10, 10, "")
	call SetSoundParamsFromLabel(snd_ChatroomTimerTick, "ChatroomTimerTick")
	call SetSoundDuration(snd_ChatroomTimerTick, 476)
	call TriggerRegisterTimerEvent(Q4V, 1, true)
	call TriggerAddCondition(Q4V, Condition(function YVA))
	call TriggerEvaluate(Q4V)
	if Mode__SingleDraft or Mode__MirrorDraft then
		set HR = CreateUnit(Player(15),'h302',-7200, 7300, 270)
		set JR = CreateUnit(Player(15),'h302',-7400, 7300, 270)
		set KR = CreateUnit(Player(15),'h303',-6600, 7300, 270)
		set LR = CreateUnit(Player(15),'h303',-6800, 7300, 270)
		set IR = CreateUnit(Player(15),'h306',-6995, 7300, 270)
	else
		set HR = CreateUnit(Player(15),'h302',-7070, 6936, 270)
		set JR = CreateUnit(Player(15),'h302',-7070, 6616, 270)
		set KR = CreateUnit(Player(15),'h303',-6920, 6616, 270)
		set LR = CreateUnit(Player(15),'h303',-6920, 6936, 270)
		set IR = CreateUnit(Player(15),'h306',-6995, 7200, 270)
	endif
endfunction
function YEA takes nothing returns boolean
	local integer i = 1
	local integer k = 0
	local item it = null
	local boolean f = false
	local integer h = GetHandleId(GetTriggeringTrigger())
	local real time = GetGameTime()
	loop
		if UnitAlive(PlayerHeroes[i]) and TimerGetRemaining(PS[i])<= 0 and time -LoadReal(HY, h, GetHandleId(PlayerHeroes[i]))> 2 then
			call SaveReal(HY, h, GetHandleId(PlayerHeroes[i]), time)
			set k = 0
			loop
			exitwhen k > 5
				set it = UnitItemInSlot(PlayerHeroes[i], k)
				if it != null then
					if GetItemIndexEx(it)==-1 then
						call UnitRemoveItem(PlayerHeroes[i], it)
					else
						call XKO(PlayerHeroes[i], it)
					endif
				endif
				set k = k + 1
			endloop
		endif
		set i = i + 1
		if i == 6 then
			set i = 7
		endif
	exitwhen i > 12
	endloop
	set it = null
	return false
endfunction


#include "Map\\Behaviors\\Items\\EquipmentAuras.j"
#include "Map\\GamePlay\\Controls\\ItemOrders\\_include"

function Y1A takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	if GetUnitTypeId(u)!='hfoo' and not IsUnitDummy(u) then
		if CoordinateX50(x) != x then
			call SetUnitX(u, CoordinateX50(x))
		endif
		if CoordinateY50(y) != y then
			call SetUnitY(u, CoordinateY50(y))
		endif
	endif
	set u = null
endfunction
function Y2A takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	if not IsUnitDummy(u) and GetOwningPlayer(u) != Player(15) then
		call SetUnitPosition(u, x, y)
	endif
	set u = null
endfunction
// 似乎是某种和谐机制 为了让蝗虫可以被选取?
function Y3A takes nothing returns nothing
	local trigger t = CreateTrigger()
	set BX = CreateRegion()
	set CX = CreateRegion()
	call RegionAddRect(BX, Rect(-6424,-7473,-7500,-7885))
	call RegionAddRect(CX, Rect(5744, 6860, 7502, 7240))
	call RegionAddRect(CX, Rect(7300, 5400, 7502, 6800))
	call TriggerRegisterEnterRegion(t, BX, null)
	call TriggerRegisterEnterRegion(t, CX, null)
	call TriggerAddCondition(t, Condition(function Y2A))
	set t = null
endfunction
function Y4A takes nothing returns nothing
	call SetDestructableOccluderHeight(GetEnumDestructable(), 9999)
endfunction
function Y5A takes nothing returns boolean
	return IsTreeDestructable(GetFilterDestructable()) == false
endfunction

function Y6A takes integer i, integer h returns nothing
	local player p = Player(i)
	local integer k = i * 100 
	local unit u = CreateUnit(p, LoadInteger(HY, h, k + 80), LoadReal(HY, h, k), LoadReal(HY, h, k + 1), 90)
	local item it = null
	if LoadInteger(HY, h, k + 1) != 0 then
		set it = CreateItem(LoadInteger(HY, h, k + 1), 0, 0)
		call SetItemPlayer(it, LoadPlayerHandle(HY, h, k + 1), true)
		call UnitAddItem(u, it)
		if LoadInteger(HY, h, k + 11)> 0 then
			call SetItemCharges(it, LoadInteger(HY, h, k + 11))
		endif
	endif
	if LoadInteger(HY, h, k + 2) != 0 then
		set it = CreateItem(LoadInteger(HY, h, k + 2), 0, 0)
		call SetItemPlayer(it, LoadPlayerHandle(HY, h, k + 2), true)
		call UnitAddItem(u, it)
		if LoadInteger(HY, h, k + 12)> 0 then
			call SetItemCharges(it, LoadInteger(HY, h, k + 12))
		endif
	endif
	if LoadInteger(HY, h, k + 3) != 0 then
		set it = CreateItem(LoadInteger(HY, h, k + 3), 0, 0)
		call SetItemPlayer(it, LoadPlayerHandle(HY, h, k + 3), true)
		call UnitAddItem(u, it)
		if LoadInteger(HY, h, k + 13)> 0 then
			call SetItemCharges(it, LoadInteger(HY, h, k + 13))
		endif
	endif
	if LoadInteger(HY, h, k + 4) != 0 then
		set it = CreateItem(LoadInteger(HY, h, k + 4), 0, 0)
		call SetItemPlayer(it, LoadPlayerHandle(HY, h, k + 4), true)
		call UnitAddItem(u, it)
		if LoadInteger(HY, h, k + 14)> 0 then
			call SetItemCharges(it, LoadInteger(HY, h, k + 14))
		endif
	endif
	if LoadInteger(HY, h, k + 5) != 0 then
		set it = CreateItem(LoadInteger(HY, h, k + 5), 0, 0)
		call SetItemPlayer(it, LoadPlayerHandle(HY, h, k + 5), true)
		call UnitAddItem(u, it)
		if LoadInteger(HY, h, k + 15)> 0 then
			call SetItemCharges(it, LoadInteger(HY, h, k + 15))
		endif
	endif
	if LoadInteger(HY, h, k + 6) != 0 then
		set it = CreateItem(LoadInteger(HY, h, k + 6), 0, 0)
		call SetItemPlayer(it, LoadPlayerHandle(HY, h, k + 6), true)
		call UnitAddItem(u, it)
		if LoadInteger(HY, h, k + 16)> 0 then
			call SetItemCharges(it, LoadInteger(HY, h, k + 16))
		endif
	endif
	set IP[GetPlayerId(p)* 2 + 1] = 0
	set IP[GetPlayerId(p)* 2 + 2] = 0
	call SetHeroLevelAndXP(u, LoadInteger(HY, h, k + 30), false, 0)
	call DisplayTimedTextToPlayer(p, 0, 0, 60, "|c00ff0000  你的英雄因为某错误已重置,输入-removeiteminslot 数字来删除额外的物品 |c00ff0000可能会帮助你.|r")
	set u = null
	set it = null
endfunction
function Y7A takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u
	local item it
	local integer i = 1
	local integer k
	local boolean Y8A = false
	loop
		if IN[i]and IsPlayerOffline(Player(i)) == false then
			set Y8A = false
			set u = PlayerHeroes[i]
			if u == null or GetUnitTypeId(u)< 1 or GetHandleId(u)< 1 then
				set Y8A = true
			endif
			set k = i * 100
			if Y8A == false then
				call SaveBoolean(HY, h, k, true)
				call SaveInteger(HY, h, k + 80, GetUnitTypeId(u))
				set it = UnitItemInSlot(u, 0)
				call SaveInteger(HY, h, k + 1, GetItemTypeId(it))
				call SavePlayerHandle(HY, h, k + 1, GetItemPlayer(it))
				call SaveInteger(HY, h, k + 11, GetItemCharges(it))
				set it = UnitItemInSlot(u, 1)
				call SaveInteger(HY, h, k + 2, GetItemTypeId(it))
				call SavePlayerHandle(HY, h, k + 2, GetItemPlayer(it))
				call SaveInteger(HY, h, k + 12, GetItemCharges(it))
				set it = UnitItemInSlot(u, 2)
				call SaveInteger(HY, h, k + 3, GetItemTypeId(it))
				call SavePlayerHandle(HY, h, k + 3, GetItemPlayer(it))
				call SaveInteger(HY, h, k + 13, GetItemCharges(it))
				set it = UnitItemInSlot(u, 3)
				call SaveInteger(HY, h, k + 4, GetItemTypeId(it))
				call SavePlayerHandle(HY, h, k + 4, GetItemPlayer(it))
				call SaveInteger(HY, h, k + 14, GetItemCharges(it))
				set it = UnitItemInSlot(u, 4)
				call SaveInteger(HY, h, k + 5, GetItemTypeId(it))
				call SavePlayerHandle(HY, h, k + 5, GetItemPlayer(it))
				call SaveInteger(HY, h, k + 15, GetItemCharges(it))
				set it = UnitItemInSlot(u, 5)
				call SaveInteger(HY, h, k + 6, GetItemTypeId(it))
				call SavePlayerHandle(HY, h, k + 6, GetItemPlayer(it))
				call SaveInteger(HY, h, k + 16, GetItemCharges(it))
				call SaveReal(HY, h, k, GetUnitX(u))
				call SaveReal(HY, h, k + 1, GetUnitY(u))
				call SaveInteger(HY, h, k + 30, GetHeroLevel(u))
			endif
			if Y8A and LoadBoolean(HY, h, k) then
				call Y6A(i, h)
			endif
		endif
		set i = i + 1
		if i == 6 then
			set i = 7
		endif
	exitwhen i > 11
	endloop
	set u = null
	set it = null
	set t = null
endfunction
function ZRA takes nothing returns nothing
	if GetWidgetLife(GetEnumItem())> 0 and ZNX(GetItemTypeId(GetEnumItem())) and GetDistanceBetween(GetWidgetX(GetEnumItem()), GetWidgetY(GetEnumItem()), GetUnitX(GetOrderTargetUnit()), GetUnitY(GetOrderTargetUnit()))< 150 then
		call IssueTargetOrderById(GetTriggerUnit(),851971, GetEnumItem())
	endif
endfunction
function ZIA takes nothing returns boolean
	if GetIssuedOrderId()==851971 and GetOrderTargetUnit() != null and O4X(GetTriggerUnit()) then
		if (RectContainsUnit(gg_rct_LeftTopRune, GetOrderTargetUnit())) then
			call EnumItemsInRect(gg_rct_LeftTopRune, null, function ZRA)
		elseif RectContainsUnit(gg_rct_RightBottomRune, GetOrderTargetUnit()) then
			call EnumItemsInRect(gg_rct_RightBottomRune, null, function ZRA)
		endif
	endif
	return false
endfunction
function ZAA takes nothing returns nothing
	if IsPickingHero then
		if GetUnitTypeId(GetFilterUnit())=='hfoo' then
			if GetTriggerPlayer() == LocalPlayer then
				call ClearSelection()
				call SelectUnit(LoadUnitHandle(HY, GetHandleId(GetFilterUnit()), 0), true)
			endif
		endif
	endif
endfunction
function ZNA takes nothing returns nothing
	local group g
	if IsPickingHero then
		set g = AllocationGroup(500)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), Condition(function ZAA))
		call DeallocateGroup(g)
		set g = null
	endif
	call EDR()
endfunction
function TreeRestoreStandExpired takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local destructable d = LoadDestructableHandle(HY, h, 0)
	call SetDestructableAnimationSpeed(d, 1)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set d = null
	set t = null
endfunction
function TreeRestoreAnimation takes destructable d returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, 2, false, function TreeRestoreStandExpired)
	if GetDestructableTypeId(d)=='NTtw' then
		call SetDestructableAnimation(d, "birth")
		call SetDestructableAnimationSpeed(d, 600)
	else
		call SetDestructableAnimation(d, "birth")
		call SetDestructableAnimationSpeed(d, 3)
	endif
	call SaveDestructableHandle(HY, h, 0, d)
	set t = null
endfunction
function TreeRestoreExpiredAction takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local destructable d = LoadDestructableHandle(HY, h, 0)
	call DestructableRestoreLife(d, GetDestructableMaxLife(d), false)
	call TreeRestoreAnimation(d)
	call PauseTimer(t)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set d = null
endfunction
function TreeDestructableDeathAction takes nothing returns nothing
	local timer t = CreateTimer()
	local real time = GetRandomReal( 180, 300)
	call TimerStart(t, time, false, function TreeRestoreExpiredAction)
	call SaveDestructableHandle(HY, GetHandleId(t), 0, GetTriggerDestructable())
	set t = null
endfunction
function RegisterEnumTreeDeath takes nothing returns boolean
	if IsTreeDestructable(GetFilterDestructable()) then
		call TriggerRegisterDeathEvent(TreeDestructableDeathTrig, GetFilterDestructable())
	endif
	return false
endfunction
function ZHA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	call RemoveItem(CreateItem('I006'+ GetRandomInt(0, 2), GetLocationX(LeftTopRuneLocatio), GetLocationY(LeftTopRuneLocatio)))
	call RemoveItem(CreateItem('I006'+ GetRandomInt(0, 2), GetLocationX(RightBottomRuneLocatio), GetLocationY(RightBottomRuneLocatio)))
	call RemoveItem(CreateItem(ItemPowerUpId[Item_DivineRapier_Original], GetRandomReal(-6000, 6000), GetRandomReal(-6000, 6000)))
	call RemoveItem(CreateItem(ItemPowerUpId[Item_GemOfTrueSight], GetRandomReal(-6000, 6000), GetRandomReal(-6000, 6000)))
	call TimerStart(t, GetRandomReal(1.5, 3), false, function ZHA)
	set t = null
endfunction
function HeroTrasher takes nothing returns nothing
endfunction
function ZJA takes nothing returns nothing
	local timer t = CreateTimer()
	set t = null
endfunction
function SetCircleIndex takes unit u, integer pid returns nothing
	local player p = Player(pid)
	call UnitAddAbility(u,'A141')
	if LocalPlayer == p then
		call ClearSelection()
		call SelectUnit(u, true)
		call SetUnitVertexColor(u, 255, 255, 255, 255)
	else
		call SetUnitVertexColor(u, 255, 255, 255, 25)
	endif
	set CirclesUnit[pid] = u
	set CirclesX[pid] = GetUnitX(u)
	set CirclesY[pid] = GetUnitY(u)
endfunction
function ZLA takes nothing returns nothing
	local integer h = GetHandleId(GetExpiredTimer())
	local player p = LoadPlayerHandle(HY, h, 0)
	if GetPlayerSlotState(p) == PLAYER_SLOT_STATE_LEFT then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, PlayerColorHex[GetPlayerId(p)] + GetPlayerName(p) + "|r: Maphack detected, kicked.")
	endif
	call FlushChildHashtable(HY, GetHandleId(GetExpiredTimer()))
	call DestroyTimer(GetExpiredTimer())
endfunction
function ZMA takes nothing returns nothing
	local timer t = CreateTimer()
	local player p = GetTriggerPlayer()
	local integer h = GetHandleId(t)
	call TimerStart(t, .1, false, function ZLA)
	call SavePlayerHandle(HY, h, 0, p)
	set t = null
endfunction
function ZPA takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local player p = GetTriggerPlayer()
	local integer id = GetPlayerId(p)
	if u == HO then
		set FO[id] = true
		set GO[id] = true
	endif
	if u == KO then
		if (GetPlayerController(p) == MAP_CONTROL_USER) and(GetPlayerSlotState(p) == PLAYER_SLOT_STATE_PLAYING) then
			if FO[id]== false or GO[id] then
				if IsUnitVisibleToPlayer(LO, p) == false then
					set AO[id] = AO[id] + 1
					if ModuloInteger(AO[id], 30) == 3 then
						call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, PlayerColorHex[id] + GetPlayerName(p) + "|r: 作弊检测 " + I2S(AO[id]) + " 秒")
					endif
					if GV and ModuloInteger(AO[id], 60) == 5 then
						call StoreDrCacheData("MH" + I2S(id), R2I(GetGameTime()))
					endif
				endif
				call SelectUnit(HO, false)
			endif
			set FO[id] = false
			set GO[id] = false
		endif
	endif
	if HO != u and KO != u then
		set DO[id] = DO[id] + 1
		if DO[id]== 12 then
			set NO[id] = u
		endif
		if DO[id]== 11 then
			set CO[id] = u
		endif
		if DO[id]> 12 then
			set DO[id] = 12
		endif
	endif
	call ZMA()
endfunction
function ZQA takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local player p = GetTriggerPlayer()
	local integer id = GetPlayerId(p)
	if HO != u and KO != u then
		set DO[id] = DO[id]-1
		if NO[id]== u then
			set NO[id] = null
		endif
		if CO[id]== u then
			set CO[id] = null
		endif
	endif
	if u == HO then
		set GO[id] = false
	endif
endfunction
function DetectMh takes nothing returns nothing
	if UO then
		call SetUnitX(HO, GetRectMinX(bj_mapInitialPlayableArea) + 600)
		call SetUnitY(HO, GetRectMaxY(bj_mapInitialPlayableArea)-600)
	endif
	if DO[GetPlayerId(GetTriggerPlayer())]<= 10 then
		call SelectUnit(HO, true)
		call SelectUnit(KO, true)
		call SelectUnit(KO, false)
		call SelectUnit(HO, false)
	else
		call DisableTrigger(PO)
		call DisableTrigger(QO)
		call SelectUnit(NO[LocalPlayerId], false)
		call SelectUnit(CO[LocalPlayerId], false)
		call SelectUnit(HO, true)
		call SelectUnit(KO, true)
		call SelectUnit(KO, false)
		call SelectUnit(HO, false)
		call SelectUnit(NO[LocalPlayerId], true)
		call SelectUnit(CO[LocalPlayerId], true)
		call EnableTrigger(PO)
		call EnableTrigger(QO)
	endif
	if UO then
		call SetUnitX(HO, GetRectMaxX(bj_mapInitialPlayableArea))
		call SetUnitY(HO, GetRectMinY(bj_mapInitialPlayableArea))
		set UO = false
	else
		set UO = true
	endif
endfunction
function ZSA takes nothing returns nothing
	local integer i = 1
	set HO = CreateUnit(Player(12),'hfoo', GetRectMaxX(bj_mapInitialPlayableArea), GetRectMinY(bj_mapInitialPlayableArea), .0)
	set KO = CreateUnit(Player(12),'hfoo', GetRectMinX(bj_mapInitialPlayableArea) + 600, GetRectMaxY(bj_mapInitialPlayableArea)-600, .0)
	set LO = CreateUnit(Player(12),'hfoo', GetRectMaxX(bj_mapInitialPlayableArea), GetRectMinY(bj_mapInitialPlayableArea), .0)
	set PO = CreateTrigger()
	set QO = CreateTrigger()
	loop
	exitwhen i > 12
		call TriggerRegisterPlayerUnitEvent(PO, Player(i), EVENT_PLAYER_UNIT_SELECTED, null)
		call TriggerRegisterPlayerUnitEvent(QO, Player(i), EVENT_PLAYER_UNIT_DESELECTED, null)
		set i = i + 1
	endloop
	call TriggerAddAction(PO, function ZPA)
	call TriggerAddAction(QO, function ZQA)
	set TO = CreateTimer()
endfunction
function NWR takes nothing returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .1, false)
	call TriggerAddAction(t, function ZSA)
	//call ZJA()
	set t = null
endfunction
function ZTA takes unit u returns nothing
	local integer i = 0
	local item it
	local integer id
	local integer k = UnitInventorySize(u)
	// 遍历物品栏找到所有魔瓶
	loop
	exitwhen i > k
		set it = UnitItemInSlot(u, i)
		set id = GetItemIndexEx(it)
		if (id == Item_EmptyBottle or id == Item_MagicalBottleCharges1 or id == Item_MagicalBottleCharges2) and GetItemUserData(it)> 0 then
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", u, "overhead"))
			call IRX(GetOwningPlayer(u), "Abilities\\Spells\\Human\\Heal\\HealTarget.wav")
			set TempPlayer = GetItemPlayer(it)
			call SilentRemoveItem(it)
			set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_MagicalBottleCharges3], i)
			call SetItemPlayer(TempItem, TempPlayer, false)
			call SetItemUserData(TempItem, 1)
			call UnitRemoveAbility(u,'B0GI')
		endif
		set i = i + 1
	endloop
	set it = null
endfunction
function ZUA takes nothing returns nothing
	local unit u = GetEnumUnit()
	local integer hu = GetHandleId(u)
	if UnitAlive(u) and(HaveSavedReal(HY, hu,'FnLv') == false or GetGameTime()-LoadReal(HY, hu,'FnLv')< 2.5) then
		if GetWidgetLife(u)< GetUnitState(u, UNIT_STATE_MAX_LIFE) then
			if GetUnitAbilityLevel(u,'A35Y') == 0 then
				call UnitAddPermanentAbility(u,'A35Y')
			endif
			call SetWidgetLife(u, GetWidgetLife(u) + .004 * GetUnitState(u, UNIT_STATE_MAX_LIFE))
		else
			if GetUnitAbilityLevel(u,'A35Y') == 1 then
				call UnitRemoveAbility(u,'A35Y')
			endif
		endif
		if GetUnitState(u, UNIT_STATE_MANA)< GetUnitState(u, UNIT_STATE_MAX_MANA) then
			if GetUnitAbilityLevel(u,'A35Z') == 0 then
				call UnitAddPermanentAbility(u,'A35Z')
			endif
			call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MANA) + .004 * GetUnitState(u, UNIT_STATE_MAX_MANA) + 1.4)
		else
			if GetUnitAbilityLevel(u,'A35Z') == 1 then
				call UnitRemoveAbility(u,'A35Z')
			endif
		endif
		// 对于魔瓶的更新
		if HaveSavedReal(HY, hu,'FnLv') == false and UnitInventorySize(u)> 0 and ModuloInteger(GetTriggerEvalCount(GetTriggeringTrigger()), 2) == 1 then
			call ZTA(u)
		endif
	else
		call UnitRemoveAbility(u,'A35Y')
		call UnitRemoveAbility(u,'A35Z')
		call GroupRemoveUnit(bj_lastCreatedGroup, u)
		call GroupRemoveUnit(AV, u)
	endif
	if IsUnitCourier(u) then
		if HaveSavedReal(HY, hu,'FnLv') then
			call UnitRemoveAbility(u,'Avul')
		elseif GetUnitAbilityLevel(u,'Avul') == 0 then
			call UnitAddPermanentAbility(u,'Avul')
		endif
	endif
	set u = null
endfunction
function ZWA takes nothing returns boolean
	return(GetPlayerTeam(GetOwningPlayer(GetFilterUnit())) == 0 and GetWidgetLife(GetFilterUnit())> .5 and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitDummy(GetFilterUnit())) != null
endfunction
function ZYA takes nothing returns boolean
	return(GetPlayerTeam(GetOwningPlayer(GetFilterUnit())) == 1 and GetWidgetLife(GetFilterUnit())> .5 and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitDummy(GetFilterUnit())) != null
endfunction
function ZZA takes nothing returns boolean
	return GetUnitPointValue(GetTriggerUnit()) != 200
endfunction
function Z_A takes nothing returns nothing
	local group g
	local unit u
	if GetTriggerEventId() == EVENT_GAME_LEAVE_REGION then
		if not IsUnitDummy(GetTriggerUnit()) then
			if (GetTriggeringRegion() == SentinelFountainRegion and GetPlayerTeam(GetOwningPlayer(GetTriggerUnit())) == 0) or(GetTriggeringRegion() == ScourgeFountainRegion and GetPlayerTeam(GetOwningPlayer(GetTriggerUnit())) == 1) then
				call SaveReal(HY, GetHandleId(GetTriggerUnit()),'FnLv', GetGameTime())
				call GroupAddUnit(AV, GetTriggerUnit())
			endif
		endif
		return
	endif
	set g = AllocationGroup(501)
	call GroupClear(ZA)
	call GroupEnumUnitsInRect(g, SentinelFountainRect, Condition(function ZWA))
	call GroupAddGroup(g, ZA)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		call RemoveSavedReal(HY, GetHandleId(u),'FnLv')
		call GroupRemoveUnit(AV, u)
		call GroupRemoveUnit(g, u)
	endloop
	call GroupClear(g)
	call GroupClear(VN)
	call GroupEnumUnitsInRect(g, ScourgeFountainRect, Condition(function ZYA))
	call GroupAddGroup(g, VN)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		call RemoveSavedReal(HY, GetHandleId(u),'FnLv')
		call GroupRemoveUnit(AV, u)
		call GroupRemoveUnit(g, u)
	endloop
	set TempReal1 = GetGameTime()
	set bj_lastCreatedGroup = ZA
	call ForGroup(ZA, function ZUA)
	set bj_lastCreatedGroup = VN
	call ForGroup(VN, function ZUA)
	call ForGroup(AV, function ZUA)
	call DeallocateGroup(g)
endfunction
function LastSpellStateCondition takes nothing returns nothing
	if IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) then
		if GetTriggerEventId() != EVENT_PLAYER_UNIT_SPELL_ENDCAST then
			call S2V(GetTriggerUnit(), true)
		else
			call S2V(GetTriggerUnit(), false)
		endif
	endif
endfunction
function InitSomeLists takes nothing returns nothing
endfunction

#include "Map\\Definitions\\BuybackCosts.j"

function VNN takes nothing returns nothing	//时间锁定
	//call RegisterUnitAttackFunc("S4A", 1)
	call ExecuteFunc("OPO")
endfunction


function EDN takes nothing returns nothing
	if bj_isSinglePlayer then
		if G == false then
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('TX1V'))
		else
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('TX1W'))
		endif
		set G = not G
	endif
endfunction
function EGN takes integer id returns nothing
	set EHV = EHV + 1
	set EGV[EHV] = id
endfunction
function EHN takes nothing returns nothing
	call EGN('Anh1')
	call EGN('A3FA')
endfunction

#include "Map\\Definitions\\ItemAbilityBindings.j"


function ELN takes nothing returns boolean
	// 物品技能
	call InitItemAbilitys()
	// 设置医疗类技能(自动施法)
	call EHN()
	// 创建任务
	call LBX()
	return false
endfunction


#include "Map\\Definitions\\UnitData\\_include"




function PreloadNeutralCreeps takes nothing returns nothing
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeAncientCenter), GetRectCenterY(gg_rct_ScourgeAncientCenter), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeAncientCenter), GetRectCenterY(gg_rct_ScourgeAncientCenter), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_SentinelAncientCenter), GetRectCenterY(gg_rct_SentinelAncientCenter), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_SentinelNeutralCreepCenter3), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter3), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter5), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter5), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter4), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter4), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_SentinelNeutralCreepCenter4), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter4), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter3), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter3), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_SentinelNeutralCreepCenter5), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter5), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter1), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter1), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_SentinelNeutralCreepCenter2), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter2), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter2), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter2), 0))
	call RemoveUnit(CreateUnit(NeutralCreepPlayer,'u001', GetRectCenterX(gg_rct_SentinelNeutralCreepCenter1), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter1), 0))
endfunction
function InitTaverns takes nothing returns nothing
	local player p = Player(15)
	set EVV = CreateUnit(p,'n008',-7360, 6464, 270)
	set EEV = CreateUnit(p,'n0GJ',-7168, 6464, 270)
	set EXV = CreateUnit(p,'n01D',-6848, 6464, 270)
	set EOV = CreateUnit(p,'n0LH',-6656, 6464, 270)
	set ERV = CreateUnit(p,'n01N',-7360, 6784, 270)
	set EIV = CreateUnit(p,'n007',-7168, 6784, 270)
	set EAV = CreateUnit(p,'n005',-6848, 6784, 270)
	set ENV = CreateUnit(p,'n0LI',-6656, 6784, 270)
	set EBV = CreateUnit(p,'n01B',-7360, 7104, 270)
	set ECV = CreateUnit(p,'n01P',-7168, 7104, 270)
	set EDV = CreateUnit(p,'n0GK',-6848, 7104, 270)
	set EFV = CreateUnit(p,'n0LJ',-6656, 7104, 270)
	call SetUnitColor(EVV, ConvertPlayerColor(1))
	call SetUnitColor(EEV, ConvertPlayerColor(1))
	call SetUnitColor(EXV, ConvertPlayerColor(9))
	call SetUnitColor(EOV, ConvertPlayerColor(9))
	call SetUnitColor(ERV, ConvertPlayerColor(6))
	call SetUnitColor(EIV, ConvertPlayerColor(6))
	call SetUnitColor(EAV, ConvertPlayerColor(10))
	call SetUnitColor(ENV, ConvertPlayerColor(10))
	call SetUnitColor(EBV, ConvertPlayerColor(0))
	call SetUnitColor(ECV, ConvertPlayerColor(0))
	call SetUnitColor(EDV, ConvertPlayerColor(11))
	call SetUnitColor(EFV, ConvertPlayerColor(11))
endfunction

#include "Map\\_include"

// function AHC takes boolean b returns nothing
// 	local real a = 0.0
// 	local integer i = 0
// 	set DownAlt = b
// 	if b then
// 		set a = 0.70
// 	endif
// 	loop
// 		call SetLightningColor(CreepsRectIndicatorLightning[i * 4 + 0], 0.211, 0.87, 0, a)
// 		call SetLightningColor(CreepsRectIndicatorLightning[i * 4 + 1], 0.211, 0.87, 0, a)
// 		call SetLightningColor(CreepsRectIndicatorLightning[i * 4 + 2], 0.211, 0.87, 0, a)
// 		call SetLightningColor(CreepsRectIndicatorLightning[i * 4 + 3], 0.211, 0.87, 0, a)
// 		set i = i + 1
// 	exitwhen i > CreepsRectIndicatorCount
// 	endloop
// 	//call SetTowerRangeIndicatorState(b)
// endfunction

function PreloadAbilityLockPos takes nothing returns nothing
	call PreloadAbilityById(SHADOWRAZE_Z_ABILITY_ID) // 毁灭阴影Z
	call PreloadAbilityById(SHADOWRAZE_X_ABILITY_ID) // 毁灭阴影X
	call PreloadAbilityById(SHADOWRAZE_C_ABILITY_ID) // 毁灭阴影C
	 
	call PreloadAbilityById('A08Q') // 伤残恐惧夜晚
	call PreloadAbilityById('A08c') // 伤残恐惧白天
	 
	call PreloadAbilityById('A1C0') // 分裂箭开启
	call PreloadAbilityById('A418') // 分裂箭关闭
	 
	call PreloadAbilityById('A10R') // 吞噬
	call PreloadAbilityById('A10S') // 吞噬-消化
	 
	call PreloadAbilityById('A11N') // 船长X标记
	call PreloadAbilityById('A13D') // 返回X标记
	 
	call PreloadAbilityById('A1A8') // 先祖之魂
	call PreloadAbilityById('A21J') // 先祖之魂 - 取消
	 
	call PreloadAbilityById('A1NI') // 不稳定化合物
	call PreloadAbilityById('A1NH') // 不稳定化合物 - 取消
	 
	call PreloadAbilityById('A1RJ') // 凤凰冲击
	call PreloadAbilityById('A20N') // 凤凰冲击 - 取消
	 
	call PreloadAbilityById('A1YX') // 烈火精灵
	call PreloadAbilityById('A1Z2') // 烈火精灵 - 额外
	 
	call PreloadAbilityById('A2E5') // 锯齿飞轮
	call PreloadAbilityById('A43S') // 锯齿飞轮 - A
	call PreloadAbilityById('A2FX') // 锯齿飞轮 - 关闭
	call PreloadAbilityById('A2E6') // 锯齿飞轮 - 关闭
	 
	call PreloadAbilityById('A0R0') // 黑暗之门
	call PreloadAbilityById('A2MB') // 黑暗之门 - 取消
	 
	call PreloadAbilityById('A0G8') // 水人复制
	call PreloadAbilityById('A0GC') // 水人复制 - 替换
	 
	call PreloadAbilityById('A07U') // 海妖之歌
	call PreloadAbilityById('A38E') // 海妖之歌 - A
	call PreloadAbilityById('A24E') // 海妖之歌 - 关闭
	 
	call PreloadAbilityById('A1RA') // 灵魂汲取 - 取消
	call PreloadAbilityById('A1PH') // 灵魂汲取
	 
	call PreloadAbilityById('A085') // 启明
	call PreloadAbilityById('A121') // 启明 - 发射
	 
	call PreloadAbilityById('A04Y') // 噩梦
	call PreloadAbilityById('A2O9') // 噩梦 - 关闭
	 
	call PreloadAbilityById('A21F') // 脉冲新星
	call PreloadAbilityById('A21G') // 脉冲新星 - A
	call PreloadAbilityById('A21H') // 脉冲新星 - 关闭
	 
	call PreloadAbilityById('A1MI') // 冰晶爆轰
	call PreloadAbilityById('A2QE') // 冰晶爆轰 - A
	call PreloadAbilityById('A1MN') // 冰晶爆轰 - 激活
	 
	 
	call PreloadAbilityById('A2JO') // 火之余烬 - 0-3
	call PreloadAbilityById('A2JQ') // 火之余烬 - 1-3
	call PreloadAbilityById('A2JP') // 火之余烬 - 2-3
	call PreloadAbilityById('A2JR') // 火之余烬 - 3-3
	call PreloadAbilityById('A2JL') // 火烬冲击 - 额外技能
endfunction
// 预读部分技能
function Init_PreloadAbilitys takes nothing returns nothing
	local integer i = 0
	
	// 预加载技能，以固定技能位置，防止跳键位。
	call PreloadAbilityLockPos()
	//
	// 二进制属性系统初始化 - 工程升级 百分比移速加成
	//
	set EC[0]='USS0'
	set EC[1]='USS1'
	set EC[2]='USS2'
	set EC[3]='USS3'
	set EC[4]='USS4'
	set EC[5]='USS5'
	set EC[6]='USS6'
	set EC[7]='USS7'
	set EC[8]='USS8'
	set EC[9]='USS9'
	// 二进制闪避？
	set VC[0]='EVS0'
	set VC[1]='EVS1'
	set VC[2]='EVS2'
	set VC[3]='EVS3'
	set VC[4]='EVS4'
	set VC[5]='EVS5'
	set VC[6]='EVS6'
	set VC[7]='EVS7'
	set VC[8]='EVS8'
	// 二进制属性系统初始化 - 生命值
	// 已优化 删除
	// 二进制属性系统初始化 - 防御
	set T4[0]='A1CM'
	set T4[1]='A1CK'
	set T4[2]='A1CF'
	set T4[3]='A1CI'
	set T4[4]='A1CG'
	set T4[5]='A1CH'
	set PB[0]='ARM0'
	set PB[1]='ARM1'
	set PB[2]='ARM2'
	set PB[3]='ARM3'
	set PB[4]='ARM4'
	// 初始化禁用技能
	call SetAllPlayerAbilityUnavailable('A42L')
	call SetAllPlayerAbilityUnavailable('A344')
	call SetAllPlayerAbilityUnavailable('A27N')
	call SetAllPlayerAbilityUnavailable('A27O')
	call SetAllPlayerAbilityUnavailable('A27M')
	call SetAllPlayerAbilityUnavailable('A1IE')
	call SetAllPlayerAbilityUnavailable('A1IF')
	call SetAllPlayerAbilityUnavailable('A1IG')
	call SetAllPlayerAbilityUnavailable('A2QA')
	call SetAllPlayerAbilityUnavailable('A27P')
	call SetAllPlayerAbilityUnavailable('A1CA')
	call SetAllPlayerAbilityUnavailable('A1C9')
	call SetAllPlayerAbilityUnavailable('A1CB')
	call SetAllPlayerAbilityUnavailable('A1CC')
	call SetAllPlayerAbilityUnavailable('QF9E')
	call SetAllPlayerAbilityUnavailable('A1UH')
	call SetAllPlayerAbilityUnavailable('A1HZ')
	call SetAllPlayerAbilityUnavailable('A1I4')
	call SetAllPlayerAbilityUnavailable('A1I3')
	call SetAllPlayerAbilityUnavailable('A1I6')
	call SetAllPlayerAbilityUnavailable('A29N')
	call SetAllPlayerAbilityUnavailable('A414')
	call SetAllPlayerAbilityUnavailable('A174')
	call SetAllPlayerAbilityUnavailable('A1ET')
	call SetAllPlayerAbilityUnavailable('A1ES')
	call SetAllPlayerAbilityUnavailable('A1EQ')
	call SetAllPlayerAbilityUnavailable('A1ER')
	call SetAllPlayerAbilityUnavailable('A23F')
	call SetAllPlayerAbilityUnavailable('A1VV')
	call SetAllPlayerAbilityUnavailable(VC[0])
	call SetAllPlayerAbilityUnavailable(VC[1])
	call SetAllPlayerAbilityUnavailable(VC[2])
	call SetAllPlayerAbilityUnavailable(VC[3])
	call SetAllPlayerAbilityUnavailable(VC[4])
	call SetAllPlayerAbilityUnavailable(VC[5])
	call SetAllPlayerAbilityUnavailable(VC[6])
	call SetAllPlayerAbilityUnavailable(VC[7])
	call SetAllPlayerAbilityUnavailable(VC[8])
	call SetAllPlayerAbilityUnavailable(EC[0])
	call SetAllPlayerAbilityUnavailable(EC[1])
	call SetAllPlayerAbilityUnavailable(EC[2])
	call SetAllPlayerAbilityUnavailable(EC[3])
	call SetAllPlayerAbilityUnavailable(EC[4])
	call SetAllPlayerAbilityUnavailable(EC[5])
	call SetAllPlayerAbilityUnavailable(EC[6])
	call SetAllPlayerAbilityUnavailable(EC[7])
	call SetAllPlayerAbilityUnavailable(EC[8])
	call SetAllPlayerAbilityUnavailable(EC[9])
	call SetAllPlayerAbilityUnavailable('A431')

endfunction
function Init_PRDRandom takes nothing returns nothing
	call SaveReal(PrdRandomHashTable,-1, 0, .0038)
	call SaveReal(PrdRandomHashTable,-1, 1, .0147)
	call SaveReal(PrdRandomHashTable,-1, 2, .0322)
	call SaveReal(PrdRandomHashTable,-1, 3, .0557)
	call SaveReal(PrdRandomHashTable,-1, 4, .0847)
	call SaveReal(PrdRandomHashTable,-1, 5, .1189)
	call SaveReal(PrdRandomHashTable,-1, 6, .1579)
	call SaveReal(PrdRandomHashTable,-1, 7, .2015)
	call SaveReal(PrdRandomHashTable,-1, 8, .2493)
	call SaveReal(PrdRandomHashTable,-1, 9, .3021)
	call SaveReal(PrdRandomHashTable,-1, 10, .3604)
	call SaveReal(PrdRandomHashTable,-1, 11, .4226)
	call SaveReal(PrdRandomHashTable,-1, 12, .4811)
	call SaveReal(PrdRandomHashTable,-1, 13, .5714)
	call SaveReal(PrdRandomHashTable,-1, 14, .6666)
	call SaveReal(PrdRandomHashTable,-1, 15, .75)
	call SaveReal(PrdRandomHashTable,-1, 16, .8235)
	call SaveReal(PrdRandomHashTable,-1, 17, .8888)
	call SaveReal(PrdRandomHashTable,-1, 18, .9473)
	call SaveReal(PrdRandomHashTable,-1, 19, 1.)
endfunction
// 暗影冲刺循环播放的动画 以序号
function Init_ChargeOfDarknessAnimation takes nothing returns nothing
	call SaveInteger(ObjectHashTable,'H06S','A1P8', 11)
	call SaveInteger(ObjectHashTable,'H00D','A1P8', 0)
	call SaveInteger(ObjectHashTable,'H503','A1P8', 5)
	call SaveInteger(ObjectHashTable,'H000','A1P8', 0)
	call SaveInteger(ObjectHashTable,'Otch','A1P8', 1)
	call SaveInteger(ObjectHashTable,'Harf','A1P8', 12)
	call SaveInteger(ObjectHashTable,'Npbm','A1P8', 0)
	call SaveInteger(ObjectHashTable,'H001','A1P8', 0)
	//	call SaveInteger(ObjectHashTable,'Ucrl','A1P8', 1)
	call SaveInteger(ObjectHashTable,'Ucrl','A1P8', 8)
	call SaveInteger(ObjectHashTable,'O015','A1P8', 1)
	call SaveInteger(ObjectHashTable,'Hamg','A1P8', 8)
	call SaveInteger(ObjectHashTable,'O01F','A1P8', 3)
	call SaveInteger(ObjectHashTable,'N01I','A1P8', 4)
	call SaveInteger(ObjectHashTable,'N01H','A1P8', 15)
	call SaveInteger(ObjectHashTable,'N01T','A1P8', 15)
	call SaveInteger(ObjectHashTable,'N01J','A1P8', 15)
	call SaveInteger(ObjectHashTable,'H600','A1P8', 15)
	call SaveInteger(ObjectHashTable,'H601','A1P8', 15)
	call SaveInteger(ObjectHashTable,'H602','A1P8', 15)
	call SaveInteger(ObjectHashTable,'H00T','A1P8', 0)
	call SaveInteger(ObjectHashTable,'Hlgr','A1P8', 6)
	call SaveInteger(ObjectHashTable,'H00E','A1P8', 4)
	call SaveInteger(ObjectHashTable,'H00F','A1P8', 4)
	call SaveInteger(ObjectHashTable,'H00G','A1P8', 4)
	call SaveInteger(ObjectHashTable,'H00Q','A1P8', 17)
	call SaveInteger(ObjectHashTable,'H008','A1P8', 1)
	call SaveInteger(ObjectHashTable,'E02F','A1P8', 5)
	call SaveInteger(ObjectHashTable,'E02I','A1P8', 12)
	call SaveInteger(ObjectHashTable,'E02K','A1P8', 0)
	call SaveInteger(ObjectHashTable,'E032','A1P8', 6)
	call SaveInteger(ObjectHashTable,'N0MU','A1P8', 0)
	call SaveInteger(ObjectHashTable,'Edem','A1P8', 8)
	call SaveInteger(ObjectHashTable,'Usyl','A1P8', 4)
	call SaveInteger(ObjectHashTable,'Nbbc','A1P8', 6)
	call SaveInteger(ObjectHashTable,'N01O','A1P8', 8)
	call SaveInteger(ObjectHashTable,'N013','A1P8', 13)
	call SaveInteger(ObjectHashTable,'N014','A1P8', 13)
	call SaveInteger(ObjectHashTable,'N015','A1P8', 13)
	call SaveInteger(ObjectHashTable,'E005','A1P8', 1)
	call SaveInteger(ObjectHashTable,'H0DL','A1P8', 1)
	call SaveInteger(ObjectHashTable,'HC49','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Ogrh','A1P8', 0)
	call SaveInteger(ObjectHashTable,'N01V','A1P8', 6)
	call SaveInteger(ObjectHashTable,'HC92','A1P8', 10)
	call SaveInteger(ObjectHashTable,'N016','A1P8', 8)
	call SaveInteger(ObjectHashTable,'N017','A1P8', 8)
	call SaveInteger(ObjectHashTable,'QTW2','A1P8', 8)
	call SaveInteger(ObjectHashTable,'QTW3','A1P8', 8)
	call SaveInteger(ObjectHashTable,'N02B','A1P8', 8)
	call SaveInteger(ObjectHashTable,'E02N','A1P8', 2)
	call SaveInteger(ObjectHashTable,'E02O','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Nbrn','A1P8', 8)
	call SaveInteger(ObjectHashTable,'E01Y','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Huth','A1P8', 0)
	call SaveInteger(ObjectHashTable,'Hvwd','A1P8', 5)
	call SaveInteger(ObjectHashTable,'Naka','A1P8', 2)
	call SaveInteger(ObjectHashTable,'N0M0','A1P8', 0)
	call SaveInteger(ObjectHashTable,'H501','A1P8', 3)
	call SaveInteger(ObjectHashTable,'H502','A1P8', 10)
	call SaveInteger(ObjectHashTable,'H500','A1P8', 9)
	call SaveInteger(ObjectHashTable,'Hjai','A1P8', 6)
	call SaveInteger(ObjectHashTable,'Emoo','A1P8', 8)
	call SaveInteger(ObjectHashTable,'N00B','A1P8', 3)
	call SaveInteger(ObjectHashTable,'H00A','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Hblm','A1P8', 0)
	call SaveInteger(ObjectHashTable,'Hmbr','A1P8', 20)
	call SaveInteger(ObjectHashTable,'Emns','A1P8', 7)
	call SaveInteger(ObjectHashTable,'N01A','A1P8', 1)
	call SaveInteger(ObjectHashTable,'H004','A1P8', 2)
	call SaveInteger(ObjectHashTable,'H00S','A1P8', 0)
	call SaveInteger(ObjectHashTable,'N0MU','A1P8', 0)
	call SaveInteger(ObjectHashTable,'N0EG','A1P8', 8)
	call SaveInteger(ObjectHashTable,'E02J','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Hmkg','A1P8', 11)
	call SaveInteger(ObjectHashTable,'H00K','A1P8', 0)
	call SaveInteger(ObjectHashTable,'E00P','A1P8', 4)
	call SaveInteger(ObjectHashTable,'Ntin','A1P8', 0)
	if GetRandomReal(0, 1)> .9 then
		call SaveInteger(ObjectHashTable,'Ntin','A1P8', 13)
	endif
	call SaveInteger(ObjectHashTable,'Orkn','A1P8', 0)
	call SaveInteger(ObjectHashTable,'E02X','A1P8', 1)
	call SaveInteger(ObjectHashTable,'H0DO','A1P8', 4)
	call SaveInteger(ObjectHashTable,'NOMD','A1P8', 1)
	call SaveInteger(ObjectHashTable,'Opgh','A1P8', 6)
	call SaveInteger(ObjectHashTable,'U00A','A1P8', 7)
	call SaveInteger(ObjectHashTable,'UC42','A1P8', 1)
	call SaveInteger(ObjectHashTable,'U007','A1P8', 1)
	call SaveInteger(ObjectHashTable,'Udea','A1P8', 0)
	call SaveInteger(ObjectHashTable,'U008','A1P8', 2)
	call SaveInteger(ObjectHashTable,'E015','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Udre','A1P8', 4)
	call SaveInteger(ObjectHashTable,'N00R','A1P8', 3)
	call SaveInteger(ObjectHashTable,'U00F','A1P8', 1)
	call SaveInteger(ObjectHashTable,'NC00','A1P8', 2)
	call SaveInteger(ObjectHashTable,'UC91','A1P8', 1)
	call SaveInteger(ObjectHashTable,'H00R','A1P8', 1)
	call SaveInteger(ObjectHashTable,'H07I','A1P8', 8)
	call SaveInteger(ObjectHashTable,'Ofar','A1P8', 1)
	call SaveInteger(ObjectHashTable,'UC11','A1P8', 3)
	call SaveInteger(ObjectHashTable,'O00J','A1P8', 2)
	call SaveInteger(ObjectHashTable,'U00K','A1P8', 1)
	call SaveInteger(ObjectHashTable,'KODO','A1P8', 9)
	call SaveInteger(ObjectHashTable,'Hvsh','A1P8', 3)
	call SaveInteger(ObjectHashTable,'E004','A1P8', 4)
	call SaveInteger(ObjectHashTable,'U006','A1P8', 1)
	call SaveInteger(ObjectHashTable,'U000','A1P8', 13)
	call SaveInteger(ObjectHashTable,'Ubal','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Ewar','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Nfir','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Eevi','A1P8', 7)
	call SaveInteger(ObjectHashTable,'Eevm','A1P8', 14)
	call SaveInteger(ObjectHashTable,'E02V','A1P8', 14)
	call SaveInteger(ObjectHashTable,'E02W','A1P8', 14)
	call SaveInteger(ObjectHashTable,'E02U','A1P8', 14)
	call SaveInteger(ObjectHashTable,'E01B','A1P8', 1)
	call SaveInteger(ObjectHashTable,'EC57','A1P8', 2)
	call SaveInteger(ObjectHashTable,'EC77','A1P8', 5)
	call SaveInteger(ObjectHashTable,'H00I','A1P8', 1)
	call SaveInteger(ObjectHashTable,'E002','A1P8', 1)
	call SaveInteger(ObjectHashTable,'H071','A1P8', 1)
	call SaveInteger(ObjectHashTable,'EC45','A1P8', 0)
	call SaveInteger(ObjectHashTable,'H00V','A1P8', 1)
	call SaveInteger(ObjectHashTable,'N0MK','A1P8', 9)
	call SaveInteger(ObjectHashTable,'Oshd','A1P8', 5)
	call SaveInteger(ObjectHashTable,'H00N','A1P8', 2)
	call SaveInteger(ObjectHashTable,'UC76','A1P8', 2)
	call SaveInteger(ObjectHashTable,'UC18','A1P8', 0)
	call SaveInteger(ObjectHashTable,'Uktl','A1P8', 2)
	call SaveInteger(ObjectHashTable,'Ulic','A1P8', 4)
	call SaveInteger(ObjectHashTable,'U00E','A1P8', 6)
	call SaveInteger(ObjectHashTable,'H00H','A1P8', 3)
	call SaveInteger(ObjectHashTable,'U00P','A1P8', 4)
	call SaveInteger(ObjectHashTable,'UC01','A1P8', 7)
	call SaveInteger(ObjectHashTable,'E01C','A1P8', 5)
	call SaveInteger(ObjectHashTable,'E02H','A1P8', 2)
	call SaveInteger(ObjectHashTable,'O016','A1P8', 3)
	call SaveInteger(ObjectHashTable,'O017','A1P8', 3)
	call SaveInteger(ObjectHashTable,'N01W','A1P8', 8)
	call SaveInteger(ObjectHashTable,'H00U','A1P8', 2)
	call SaveInteger(ObjectHashTable,'UC60','A1P8', 5)
	call SaveInteger(ObjectHashTable,'Ekee','A1P8', 2)
	call SaveInteger(ObjectHashTable,'E01A','A1P8', 8)
	call SaveInteger(ObjectHashTable,'N0HP','A1P8', 9)
	call SaveInteger(ObjectHashTable,'N0M7','A1P8', 3)
	call SaveInteger(ObjectHashTable,'N0MB','A1P8', 3)
	call SaveInteger(ObjectHashTable,'N0MC','A1P8', 3)
	call SaveInteger(ObjectHashTable,'N0MO','A1P8', 3)
	call SaveInteger(ObjectHashTable,'N0MA','A1P8', 3)
endfunction
function fj_Actions takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local unit u = GetTriggerUnit()
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
		if (EXGetEventDamageData(1) != 0) and GetUnitAbilityLevel(u,'A3W0')> 0 and GetEventDamage() > 1.00 then
			call UnitAddAbilityToTimed(u,'A3W9', 1, 0.4,'B3W9')
		endif
	else
		if GetUnitAbilityLevel(u,'A3W0')> 0 then
			if GetIssuedOrderId()>= 852008 and GetIssuedOrderId()<= 852013 then
				call EXStopUnit(u)
			endif
		endif
	endif
	set t = null
	set u = null
	return false
endfunction

function fj_exec takes nothing returns nothing
	local unit u = TempUnit
	local unit u2 = MissileHitTargetUnit
	local trigger t
	call UnitDispelBuffs(u2, true)
	if not IsUnitIllusion(u2) then
		set t = CreateTrigger()
		call UnitAddAbilityToTimed(u2,'A3W0', 1, 6.0,'B3W0')
		call TriggerRegisterTimerEvent(t, 6.00, false)
		call TriggerRegisterDeathEvent(t, u2)
		call TriggerRegisterUnitEvent(t, u2, EVENT_UNIT_DAMAGED)
		call TriggerAddCondition(t, Condition(function fj_Actions))
		call TriggerRegisterUnitEvent(t, u2, EVENT_UNIT_ISSUED_ORDER)
		call TriggerRegisterUnitEvent(t, u2, EVENT_UNIT_ISSUED_TARGET_ORDER)
		call TriggerRegisterUnitEvent(t, u2, EVENT_UNIT_ISSUED_POINT_ORDER)
	endif
	set t = null
	set u = null
	set u2 = null
endfunction

function jys_calc takes integer team returns integer
	return 700 + jys_count[team]* 135
endfunction

function jys_changeDesc takes integer team returns nothing
	local string s = "使用后直接获得%d经验。再次使用将额外增加135点经验。|n|n|cFF99CCFF商店最大储量：|r 3|n|cFF99CCFF商店刷新时间：|r 10 分钟|n|n|cFF99CCFF开局后10分钟才可购买|r"
	if (team == 0 and IsPlayerSentinel(LocalPlayer)) or(team == 1 and IsPlayerScourge(LocalPlayer)) then
		set s = StringReplace(s, "%d", I2S(jys_calc(team)))
		call YDWESetItemDataString(ItemRealId[Item_TomeOfKnowledge], 3, s)
	endif
endfunction

function jys_trigger takes nothing returns nothing
	local integer xp
	local unit u = GetTriggerUnit()
	local integer team
	local player p = GetOwningPlayer(u)
	if IsPlayerSentinel(p) then
		set team = 0
	else
		set team = 1
	endif
	set xp = jys_calc(team)
	call UnitRemoveBEimAbility(u)
	if IsUnitType(u, UNIT_TYPE_HERO) and not IsHeroDummy(u) then
		call AddHeroXPSimple(u, xp, true)
	endif
	set jys_count[team] = jys_count[team] + 1
	call jys_changeDesc(team)
	set u = null
endfunction

function fj_trigger takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local unit u2 = GetSpellTargetUnit()
	call LaunchMissileDummyById(u, u2,'h0EO', "fj_exec", 5000, true, true)
	set u = null
	set u2 = null
endfunction

function PreloadKael_Ability takes nothing returns nothing
	call PreloadAbilityById('Z601') // 阳炎冲击
	call PreloadAbilityById('Z602') // 混沌陨石
	call PreloadAbilityById('Z603') // 熔炉精灵
	call PreloadAbilityById('Z604') // 急速冷却
	call PreloadAbilityById('Z605') // 幽灵漫步
	call PreloadAbilityById('QFZZ') // 幽灵漫步-退出
	call PreloadAbilityById('Z606') // 寒冰之墙
	call PreloadAbilityById('Z607') // 灵动迅捷
	call PreloadAbilityById('Z608') // 强袭飓风
	call PreloadAbilityById('Z609') // 电磁脉冲
	call PreloadAbilityById('Z610') // 超震声波
endfunction

function GetSeGlyphCd takes integer i returns real
	if i == 1 then
		return YDWEGetUnitAbilityState(CirclesUnit[GetPlayerId(SentinelPlayers[1])], 'A141', 1)
	else
		return YDWEGetUnitAbilityState(CirclesUnit[GetPlayerId(ScourgePlayers[1])], 'A141', 1)
	endif
	return 0.
endfunction

function GetSeGlyphCdByUnit takes unit u returns real
	return YDWEGetUnitAbilityState(u, 'A141', 1)
endfunction

function Click_UI_Glyph_A takes nothing returns nothing
	local player p = DzGetTriggerKeyPlayer()
	if GetSeGlyphCdByUnit(CirclesUnit[GetPlayerId(p)]) == 0.00 then
		call DzSyncData("p", "1")
	endif
endfunction

function GetChat_times takes nothing returns boolean
	local integer i = 0
	local real time = GetGameTime()
	loop
		if Chat_times[i] == 0 then
			set Chat_times[i] = time
			return true
		elseif (time - Chat_times[i] ) > 10 then
			set Chat_times[i] = time
			return true
		endif
	exitwhen i == 5
		set i = i + 1
	endloop
	return false
endfunction

function Click_UI_Glyph takes nothing returns nothing
	local player p = DzGetTriggerKeyPlayer()
	if DzIsKeyDown(18) then
		if GetChat_times() then
			call DzSyncData("p", "0")
		endif
	else
		if GetSeGlyphCdByUnit(CirclesUnit[GetPlayerId(p)]) == 0.00 then
			call DzSyncData("p", "1")
		endif
	endif
endfunction

function Trig_SynsL takes player p, integer id returns nothing
	local unit u = PlayerHeroes[id]
	local integer i = GetHeroLevel(u)
	if IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer) then
		call EXDisplayChat(p, 1, "我还需要|c00FFFF00" + I2S(DzGetUnitNeededXP(u, i)-GetHeroXP(u)) + "|r点经验到达" + I2S(i + 1) + "级")
	endif
	set u = null
endfunction

function Click_UI_HeroBarButton takes nothing returns nothing
	if DzIsKeyDown(18) and GetChat_times() then
		call DzSyncData("p", "2")
	endif
endfunction

function Trig_SynsO takes nothing returns nothing
	local player p = DzGetTriggerSyncPlayer()
	local integer id = GetPlayerId(p)
	if IsPlayerObserverEx(LocalPlayer) then
		call EXDisplayChat(p, 2, "近卫军团防御符文冷却：" + R2S(GetSeGlyphCd(1)))
		call EXDisplayChat(p, 2, "天灾军团防御符文冷却：" + R2S(GetSeGlyphCd(2)))
	endif
endfunction


function Trig_SynsT takes nothing returns nothing
	local player p = DzGetTriggerSyncPlayer()
	if IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer) then
		call EXDisplayChat(p, 1, DzGetTriggerSyncData())
	endif
endfunction



function UnitLP takes unit u, boolean b returns string
	local integer i = R2I(GetUnitLifePercent(u))
	local string s
	if b then
		set s = "|Cff00ff00"
	else
		set s = "|CFFFF0000"
	endif
	if i == 0 then
		set i = 1
	endif
	return s + I2S(i) + "%生命|R和"
endfunction
function UnitMP takes unit u returns string
	local integer i = R2I(GetUnitManaPercent(u))
	if i == 0 then
		set i = 1
	endif
	return "|cff6495ed" + I2S(i) + "%魔法|R"
endfunction

function PingMinimapByPlayerColor takes player p, real x, real y returns nothing
	local playercolor pc = GetPlayerColor(p)
	local integer r = 0
	local integer g = 0
	local integer b = 0
	if pc == PLAYER_COLOR_RED then
		set r = 255
	elseif pc == PLAYER_COLOR_BLUE  then
		set g = 64
		set b = 255
	elseif pc == PLAYER_COLOR_CYAN  then
		set r = 27
		set g = 230
		set b = 184
	elseif pc == PLAYER_COLOR_PURPLE  then
		set r = 83
		set g = 0
		set b = 128
	elseif pc == PLAYER_COLOR_YELLOW  then
		set r = 255
		set g = 255
	elseif pc == PLAYER_COLOR_ORANGE  then
		set r = 254
		set g = 137
		set b = 13
	elseif pc == PLAYER_COLOR_GREEN  then
		set r = 31
		set g = 191
	elseif pc == PLAYER_COLOR_PINK  then
		set r = 229
		set b = 175
	elseif pc == PLAYER_COLOR_LIGHT_GRAY  then
		set r = 148
		set g = 149
		set b = 150
	elseif pc == PLAYER_COLOR_LIGHT_BLUE  then
		set r = 125
		set g = 190
		set b = 241
	elseif pc == PLAYER_COLOR_AQUA then
		set r = 15
		set g = 97
		set b = 69
	elseif pc == PLAYER_COLOR_BROWN  then
		set r = 64
	endif
	call PingMinimapEx(x, y, 6, r, g, b, true)

	set pc = null
endfunction

// 异步存取无所谓了 反正这哈希表就转一下类型
function ConvertHandleId2Unit takes integer i returns unit
	call SaveFogStateHandle(ConvertType, 0, 0, ConvertFogState(i))
	return LoadUnitHandle(ConvertType, 0, 0)
endfunction

function PromptEnemyState takes player p, string s returns nothing
	local unit u = ConvertHandleId2Unit(S2I(s))
	local player p2
	if u == null then
		return
	endif
	set p2 = GetOwningPlayer(u)
	call EXDisplayChat(p, 1, "敌人" + PlayerColorHex[GetPlayerId(p2)] + GetPlayerName(p2) + "|r拥有" + UnitLP(u, false) + UnitMP(u))
	call PingMinimapByPlayerColor(p, GetUnitX(u), GetUnitY(u))
	set u = null
	set p2 = null
endfunction

function Trig_Synsp takes nothing returns nothing
	local player p = DzGetTriggerSyncPlayer()
	local integer id = GetPlayerId(p)
	local string s = DzGetTriggerSyncData()
	if s == "1" then
		call IssueImmediateOrderById(CirclesUnit[GetPlayerId(DzGetTriggerSyncPlayer())], 852244)
	elseif s == "2" then
		call Trig_SynsL(p, id)
	elseif s == "0" then
		if IsPlayerSentinel(p) then
			if IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer) then
				if GetSeGlyphCd(1) == 0.00 then
					call EXDisplayChat(p, 1, "防御符文 > 已准备就绪")
				else
					call EXDisplayChat(p, 1, "防御符文 > 冷却中 ( " + I2S(R2I(GetSeGlyphCd(1))) + " )")
				endif
			endif
		elseif IsPlayerScourge(p) then
			if IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer) then
				if GetSeGlyphCd(2) == 0.00 then
					call EXDisplayChat(p, 1, "防御符文 > 准备就绪。")
				else
					call EXDisplayChat(p, 1, "防御符文 > 冷却中 ( " + I2S(R2I(GetSeGlyphCd(2))) + " )")
				endif
			endif
		endif
	else
		if IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer) then
			call PromptEnemyState(p, s)
		endif
	endif
endfunction

function ChangeAbilityLearnHotKey takes player whichPlayer, integer abilityId, integer newKey returns nothing
    local ability hAbility = null
    local string sNewKey
    if abilityId == 0 then
        return
    endif

    call UnitAddAbility( PreloadeHero, abilityId )

    set hAbility = EXGetUnitAbility( PreloadeHero , abilityId )
    if hAbility == null then
        //call BJDebugMsg( "error,错误的技能 " + I2S(abilityId) )
        return
    endif
    if whichPlayer == LocalPlayer then
        // 设置快捷键
        if EXGetAbilityDataInteger( hAbility, 1, ABILITY_DATA_RESEARCH_HOTKEY ) != 0 then
            call EXSetAbilityDataInteger( hAbility, 1, ABILITY_DATA_RESEARCH_HOTKEY, newKey )

            // call BJDebugMsg( "改键成功" + GetObjectName(abilityId) + " " + I2S(abilityId) + Key2Str(newKey) )

            call SaveInteger( LocalHashTable, abilityId, HotKeyStringHash, newKey )
            
            set sNewKey = Key2Str( newKey )

            // 修改文本
            if EXGetAbilityDataString( hAbility, 1, ABILITY_DATA_RESEARCH_TIP ) != "" then
                call EXSetAbilityDataString( hAbility, 1, ABILITY_DATA_RESEARCH_TIP, GetHeroSkillResearchTip(abilityId, sNewKey) )
            endif
        endif
    endif

    set hAbility = null
    call UnitRemoveAbility( PreloadeHero , abilityId )

endfunction

function SyncLeranSkillHotKeyActions takes nothing returns boolean
    local string syncData = DzGetTriggerSyncData()
    local player whichPlayer = Player(S2I(SubString(syncData, 0, 1)))
    local integer abilityId = YDWES2Id(SubString(syncData, 1, 5))
    local integer newKey = Str2Key(SubString(syncData, 5, 6))
    //call BJDebugMsg(syncData + GetObjectName(abilityId) + SubString(syncData, 1, 5) + " 为 " + SubString(syncData, 5, 6) )
    call ChangeAbilityLearnHotKey( whichPlayer, abilityId, newKey )

    return false
endfunction

function SyncFogClickData takes nothing returns nothing
	local string data = DzGetTriggerSyncData()
	local integer pid1 = S2I(SubString(data, 0, 2))
	local integer pid2 = GetPlayerId(DzGetTriggerSyncPlayer())
	local boolean b = pid1 == pid2
	local unit u = ConvertHandleId2Unit(S2I( SubString(data, StringPos(data, "/") +1, StringLength(data)) ))
	local string time = SubString(data, StringPos(data, "*") +1, StringLength(data))

	if u != null and IsReplayMode then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, "|c00ff0303可能的开图点击|r " + PlayerColorHex[pid1] + PlayersName[pid1] + "|r 点击了 " + GetUnitName(u) + "于 " + time )
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, "由于此信息可能会在极限视野点击时误报，请自己根据主视野红圈和实际行动鉴别。")
		if pid2 != 0 and not b then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, "." + I2S(pid2))
		endif
		call PingMinimapEx(GetUnitX(u), GetUnitY(u), 6, 255, 0, 0, false)
	endif
	set u = null
endfunction

function InitSyncTrigger takes nothing returns nothing
	local trigger trig
	set trig = CreateTrigger()
	call DzTriggerRegisterSyncData(trig, "p", false)
	call TriggerAddAction(trig, function Trig_Synsp)
	set trig = CreateTrigger()
	call DzTriggerRegisterSyncData(trig, "t", false)
	call TriggerAddAction(trig, function Trig_SynsT)

	//set trig = CreateTrigger()
	//call DzTriggerRegisterSyncData(trig, "FogClick", false)
    //call TriggerAddCondition(trig, Condition( function SyncFogClickData))

	// 同步学习技能快捷键
	set trig = CreateTrigger()
	call DzTriggerRegisterSyncData(trig, "SyncLeranSkillHotKey", false)
    call TriggerAddCondition(trig, Condition( function SyncLeranSkillHotKeyActions ))
	set trig = null
endfunction

function ChangeUnitAbilityHotKey takes integer iabilityId, integer newKey returns nothing
    local ability hAbility = null
    local integer iHotKey
    local integer loop_Index
    local boolean isLearnSkill = false
    local string sNewKey
    if iabilityId == 0 then
        return
	elseif iabilityId == 'AHer' then
        set newKey = LocalCommandButtonHotkey[ChangeKeyLoopIndex + 12]
        if MessageAbilityOrder == 0 or MessageAbilityOrder == 852000 or newKey == 0 then
            //call BJDebugMsg("返回 " + GetObjectName(MessageAbilityOrder))
            return
        endif
        set isLearnSkill = true
        set iabilityId = MessageAbilityOrder
	elseif newKey == 0 then
		return
    endif
    set hAbility = EXGetUnitAbility(GetPlayerSelectedUnit(), iabilityId)
    if hAbility == null then
        if isLearnSkill and LoadInteger(LocalHashTable, iabilityId, HotKeyStringHash) != newKey then
            //call BJDebugMsg("同步数据: " + GetObjectName(iabilityId) + " " + I2S(iabilityId) + Key2Str(newKey) + I2S(ChangeKeyLoopIndex))
            call DzSyncData("SyncLeranSkillHotKey", I2S(LocalPlayerId) + YDWEId2S(iabilityId) + Key2Str(newKey) )
        endif
        return
    endif
    if isLearnSkill then
        set iHotKey = EXGetAbilityDataInteger(hAbility, 1, ABILITY_DATA_RESEARCH_HOTKEY)
    else
        set iHotKey = EXGetAbilityDataInteger(hAbility, 1, ABILITY_DATA_HOTKEY)
    endif
    // 如果技能没快捷键 说明不必要改了
    if iHotKey == 0 or iHotKey == newKey then
        set hAbility = null
        return
    endif

    // 使用快捷键
    if not isLearnSkill then

		// 修改快捷键 然后将哈希表内储存的改一下 否则双击快捷键施法就失效
        if EXSetAbilityDataInteger(hAbility, 1, ABILITY_DATA_HOTKEY, newKey) then
            if LoadBoolean(LocalHashTable, iabilityId, KEY_USE_DOUBLECLICK_SPELL) then
                set KeyCanDoubleClickSpell[iHotKey] = KeyCanDoubleClickSpell[iHotKey] - 1
                set KeyCanDoubleClickSpell[newKey] = KeyCanDoubleClickSpell[newKey] + 1
                call SaveInteger(LocalHashTable, iabilityId, HotKeyStringHash, newKey)
            endif
        endif
        // 关闭快捷键
        if EXGetAbilityDataInteger(hAbility, 1, ABILITY_DATA_UNHOTKEY) != 0 then
            call EXSetAbilityDataInteger(hAbility, 1, ABILITY_DATA_UNHOTKEY, newKey)
        endif

        set sNewKey = Key2Str(newKey)
        if EXGetAbilityDataString(hAbility, 2, ABILITY_DATA_TIP) != "" then
            call EXSetAbilityDataString(hAbility, 1, ABILITY_DATA_TIP, GetHeroSkillTip(iabilityId, sNewKey, 1) )
            call EXSetAbilityDataString(hAbility, 2, ABILITY_DATA_TIP, GetHeroSkillTip(iabilityId, sNewKey, 2) )
    
            set loop_Index = 3

            loop	
                exitwhen EXGetAbilityDataString(hAbility, loop_Index, ABILITY_DATA_TIP) == ""
				call EXSetAbilityDataString(hAbility, loop_Index, ABILITY_DATA_TIP, GetHeroSkillTip(iabilityId, sNewKey, loop_Index) )
                set loop_Index = loop_Index + 1
            endloop
        else
            call EXSetAbilityDataString(hAbility, 1, ABILITY_DATA_TIP, GetUnitAbilityTip(iabilityId, sNewKey) )
        endif

    endif
    
    if isLearnSkill and EXGetAbilityDataInteger(hAbility, 1, ABILITY_DATA_RESEARCH_HOTKEY) != 0 then
        // 学习快捷键
		call EXSetAbilityDataInteger(hAbility, 1, ABILITY_DATA_RESEARCH_HOTKEY, newKey)
		// 学习提示
        call EXSetAbilityDataString(hAbility, 1, ABILITY_DATA_RESEARCH_TIP, GetHeroSkillResearchTip(iabilityId, Key2Str(newKey)) )
    endif

    set hAbility = null
endfunction

// 刷新单位的快捷键
function RefreshUnitAbilityHotKey takes unit whichUnit returns nothing
    set ChangeKeyLoopIndex = 0
    loop
        if LocalCommandButtonHotkey[ChangeKeyLoopIndex] != 0 or LocalCommandButtonHotkey[ChangeKeyLoopIndex + 12] != 0 then
            call ChangeUnitAbilityHotKey(GetLocalAbilityId(LocalCommandX[ChangeKeyLoopIndex], LocalCommandY[ChangeKeyLoopIndex]), LocalCommandButtonHotkey[ChangeKeyLoopIndex])
        endif
        exitwhen ChangeKeyLoopIndex == 11
        set ChangeKeyLoopIndex = ChangeKeyLoopIndex + 1
    endloop
endfunction

// #include "Map\\Frame\UIMain.j"

function Init_ExtraTriggers takes nothing returns nothing
	local integer i
	local integer x
	local integer y
	local trigger t
	local integer hTempFrame

	// 初始化UI
	// call UIMain_Init()
	// 初始化同步触发器
	call InitSyncTrigger()

	call DestroyTimer(GetExpiredTimer())
	//call BJDebugMsg("额外触发器初始化完毕")
endfunction


#include "Map\\GamePlay\\World\\_include"


function BlzFunction_Init takes nothing returns nothing
	local integer index
	local integer userControlledPlayers
	call ConfigureNeutralVictim()
	set filterIssueHauntOrderAtLocBJ      = Filter(function IssueHauntOrderAtLocBJFilter)
	set filterEnumDestructablesInCircleBJ = Filter(function EnumDestructablesInCircleFilter)
	set filterGetUnitsInRectOfPlayer 	  = Filter(function GetUnitsInRectOfPlayerFilter)
	set filterGetUnitsOfTypeIdAll 		  = Filter(function GetUnitsOfTypeIdAllFilter)
	set filterGetUnitsOfPlayerAndTypeId   = Filter(function GetUnitsOfPlayerAndTypeIdFilter)
	set filterMeleeTrainedUnitIsHeroBJ    = Filter(function MeleeTrainedUnitIsHeroBJFilter)
	set filterLivingPlayerUnitsOfTypeId   = Filter(function LivingPlayerUnitsOfTypeIdFilter)
	set index = 0
	loop
	exitwhen index == 16
		set bj_FORCE_PLAYER[index] = CreateForce()
		call ForceAddPlayer(bj_FORCE_PLAYER[index], Player(index))
		set index = index + 1
	endloop
	set bj_FORCE_ALL_PLAYERS = CreateForce()
	call ForceEnumPlayers(bj_FORCE_ALL_PLAYERS, null)
	set bj_cineModePriorSpeed = GetGameSpeed()
	set bj_cineModePriorFogSetting = IsFogEnabled()
	set bj_cineModePriorMaskSetting = IsFogMaskEnabled()
	set index = 0
	loop
	exitwhen index >= bj_MAX_QUEUED_TRIGGERS
		set bj_queuedExecTriggers[index] = null
		set bj_queuedExecUseConds[index] = false
		set index = index + 1
	endloop
	set bj_isSinglePlayer = false
	set userControlledPlayers = 0
	set index = 0
	loop
	exitwhen index >= 12
		if (GetPlayerController(Player(index)) == MAP_CONTROL_USER and GetPlayerSlotState(Player(index)) == PLAYER_SLOT_STATE_PLAYING) then
			set userControlledPlayers = userControlledPlayers + 1
		endif
		set index = index + 1
	endloop
	set bj_isSinglePlayer =(userControlledPlayers == 1)
	call DelayedSuspendDecayCreate()
	call InitQueuedTriggers()
	call InitRescuableBehaviorBJ()
	call InitDNCSounds()
	call InitMapRects()
	call InitSummonableCaps()
	call SetAllItemTypeSlots(11)
	call SetAllUnitTypeSlots(11)

	set bj_stockUpdateTimer = CreateTimer()
	call TimerStart(bj_stockUpdateTimer, bj_STOCK_RESTOCK_INITIAL_DELAY, false, function VLX)
	set bj_stockItemPurchased = CreateTrigger()
	call TriggerRegisterPlayerUnitEvent(bj_stockItemPurchased, Player(15), EVENT_PLAYER_UNIT_SELL_ITEM, null)
	call TriggerAddAction(bj_stockItemPurchased, function RemovePurchasedItem)
	call DetectGameStarted()
endfunction

#include "Map\\Behaviors\\_include"



//! inject main
	local weathereffect we
	local integer i
	local player p
	local unit u
	local integer hu
	local trigger t
	local real L2O
	local version v
	local integer VFX
	local integer a
	local location loc
	local region reg
	local real d
	local timer tt

	call SetCameraBounds(-7552. + GetCameraMargin(CAMERA_MARGIN_LEFT),-7936. + GetCameraMargin(CAMERA_MARGIN_BOTTOM), 7552. -GetCameraMargin(CAMERA_MARGIN_RIGHT), 7424. -GetCameraMargin(CAMERA_MARGIN_TOP),-7552. + GetCameraMargin(CAMERA_MARGIN_LEFT), 7424. -GetCameraMargin(CAMERA_MARGIN_TOP), 7552. -GetCameraMargin(CAMERA_MARGIN_RIGHT),-7936. + GetCameraMargin(CAMERA_MARGIN_BOTTOM))
	call SetDayNightModels("Environment\\DNC\\DNCFelwood\\DNCFelwoodTerrain\\DNCFelwoodTerrain.mdl", "Environment\\DNC\\DNCFelwood\\DNCFelwoodUnit\\DNCFelwoodUnit.mdl")
	call SetWaterBaseColor(0, 0, 255, 255)
	call NewSoundEnvironment("Default")
	call SetAmbientDaySound("FelwoodDay")
	call SetAmbientNightSound("FelwoodNight")
	call SetMapMusic("Music", true, 0)


	call memhack_init()
	call MHUI_DrawAttackSpeed(true)
	call MHUI_DrawMoveSpeed(true)

	call MHDebug_EnableCrashTracer(true)

	call MHTextTag_SetFont("Fonts\\arheigb_bd.ttf", 0)
	call MHTextTag_SetLimit(200)
	
	call MHConst_SetOPLimit(3000000)
	call MHConst_UnlockBlpSizeLimit(true)
	//call MHUI_EnableDrawAbilsCooldown(true)
	//call MHUI_EnableDrawItemsCooldown(true)
	call MHUI_EnableDrawAbilsHotkey(true)
	//call MHUI_SetCooldownDivide(0)
	// BUFF叠加
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BINF, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BSLO, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BBLO, true)
	call MHBuff_SetOverlay(BUFF_TEMPLATE_BFAE, true)
	call MHBuff_SetOverlay(BUFF_TEMPLATE_BBLO, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BUFA, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BCRI, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BUHF, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BROA, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BNHT, true)
	// call MHBuff_SetOverlay(BUFF_TEMPLATE_BNSO, true)
	//! dovjassinit
	
	// call ExecuteFunc("SpecialPassiveAbility_Init")
	call ExecuteFunc("UnitWindWalk_Init")

	call ExecuteFunc("ItemSystem_Init")
	call ExecuteFunc("UnitRemove_Init")
	call ExecuteFunc("UnitAbility_Init")
	call ExecuteFunc("UnitMorph_Init")

	// dz存档初始化
	call ExecuteFunc("PlayerSettingsLib_Init")

	// ui和硬件系统初始化
	call ExecuteFunc("UIManager_Init")

	set LocalPlayer   = GetLocalPlayer()
	set LocalPlayerId = GetPlayerId(LocalPlayer)

	// Definitions
	call ExecuteFunc("ItemDefinitions_Init")

	call S6E()

	call SuspendTimeOfDay(true)

	// 施法触发器
	call TriggerAddCondition(UnitEventMainTrig, Condition(function W7A))

	// 重生事件
	call TriggerAddCondition(HeroReincarnationTrigger, Condition(function HeroReincarnationEvent))
	
 	// call Cheat("exec-lua:scripts.war3map")
	// 按当前月份改世界树模型 
	//if CurrentMonth > 11 or CurrentMonth < 2 then
	//	// 模型路径
	//	call EXSetUnitString('etol', UNIT_STRING_MODEL_PATH, "war3mapImported\\TreeOfLifeNewYear.mdx")
	//	call EXSetUnitString('etol', UNIT_STRING_MODEL_PORTRAIT_PATH, "war3mapImported\\TreeOfLifeNewYear_portrait.mdx")
	//	// 模型缩放
	//	call EXSetUnitReal('etol', UNIT_REAL_MODEL_SCALE, 5.)
	//endif


	call Init_Sounds()
	call Init_RectsAndRegions()

	set p = Player(15)
	set N2 = CreateUnit(p,'u00Z', 7360.,-4416., 270.)
	set A2 = CreateUnit(p,'u00Z',-7296., 4224., 270.)
	set u = CreateUnit(p,'uC74', 3200.,-64., 270.)
	set u = CreateUnit(p,'uC74',-4544., 1152., 270.)
	set I2 = CreateUnit(p,'u010',-7296., 4416., 270.)
	set F2 = CreateUnit(p,'u010', 7360.,-4224., 270.)
	call SetUnitColor(F2, ConvertPlayerColor(12))
	call SetUnitColor(I2, ConvertPlayerColor(12))
	call SetUnitColor(A2, ConvertPlayerColor(12))
	call SetUnitColor(N2, ConvertPlayerColor(12))
	set B2 = CreateUnit(p,'n12K',-7373., 4355., 270.)
	call SetUnitColor(B2, ConvertPlayerColor(12))
	set C2 = CreateUnit(p,'n12K', 7439.,-4289., 270.)
	call SetUnitColor(C2, ConvertPlayerColor(12))
	set AttackToTopDummyUnit = CreateUnit(p,'e00D',-6005.1, 5458.6, 212.15)
	set AttackToMidDummyUnit = CreateUnit(p,'e00B',-561.7,-651.7, 325.6)
	set AttackToBotDummyUnit = CreateUnit(p,'e00A', 5613.5,-6350.9, 64.)
	set AttackToSentinelDummyUnit = CreateUnit(p,'e008',-5467.9,-5891.1, 307.304)
	set AttackToScourgeDummyUnit  = CreateUnit(p,'e001', 4901.8, 4536.6, 212.11)

	// 改过的bj初始化
	call BlzFunction_Init()

	// 创建预读马甲
	set PreloadeHero = CreateUnit(Player(15),'H00Y', 0, 0, 0)
	call ShowUnit(PreloadeHero, false)
	call PauseUnit(PreloadeHero, true)
	set tt = CreateTimer()
	call SaveTimerHandle(HY, GetHandleId(PreloadeHero), 0, tt)

	set SentinelForce  = CreateForce()
	set ScourgeForce   = CreateForce()
	set AllPlayerForce = CreateForce()

	call VMX()
	call GroupAlloc_Init()

	set t = null

	// 预读技能 还有初始化二进制属性系统
	call ExecuteFunc("Init_PreloadAbilitys")

	// 缓存数据
	call FlushGameCache(InitGameCache("dr.x"))
	set DrCache = InitGameCache("dr.x")
	call FlushGameCache(InitGameCache("d"))
	set PlayerCache = InitGameCache("d")
	call FlushGameCache(InitGameCache("meta"))
	set MetaCache = InitGameCache("meta")
	call FlushGameCache(InitGameCache("mapid"))
	set MapIdCache = InitGameCache("mapid")

	// 30 秒一次更新买活价格吧
	set PN = CreateTrigger()
	call TriggerAddCondition(PN, Condition(function KUX))

	//set CS = Rect(-7040,-7680, 7040, 7168)
	call SetFloatGameState(GAME_STATE_TIME_OF_DAY, 6.)
	call SuspendTimeOfDay(false)
	call SetSkyModel("Environment\\Sky\\FoggedSky\\FoggedSky.mdl")
	call SetCreepCampFilterState(true)
	set NY = "Normal Mode"
	set GameTimer = CreateTimer()
	call TimerStart(GameTimer, 99999., false, null)
	set WeatherRain = AddWeatherEffect(bj_mapInitialPlayableArea,'RAhr')
	set WeatherSnow = AddWeatherEffect(bj_mapInitialPlayableArea,'SNbs')
	set WeatherMoonlight = AddWeatherEffect(bj_mapInitialPlayableArea,'LRma')
	set WeatherWind = AddWeatherEffect(bj_mapInitialPlayableArea,'WOlw')
	set SentinelPlayers[0] = Player(0)
	set SentinelPlayers[1] = Player(1)
	set SentinelPlayers[2] = Player(2)
	set SentinelPlayers[3] = Player(3)
	set SentinelPlayers[4] = Player(4)
	set SentinelPlayers[5] = Player(5)
	set ScourgePlayers[0] = Player(6)
	set ScourgePlayers[1] = Player(7)
	set ScourgePlayers[2] = Player(8)
	set ScourgePlayers[3] = Player(9)
	set ScourgePlayers[4] = Player(10)
	set ScourgePlayers[5] = Player(11)
	set NeutralCreepPlayer = Player(12)
	set AttackToScourgeLocation = GetUnitLoc(AttackToScourgeDummyUnit)
	set AttackToSentinelLocation = GetUnitLoc(AttackToSentinelDummyUnit)
	set AttackToMidLocation  = GetUnitLoc(AttackToMidDummyUnit)
	set AttackToTopLocation = GetUnitLoc(AttackToTopDummyUnit)
	set AttackToBotLocation = GetUnitLoc(AttackToBotDummyUnit)
	set CreepNextWaypoint[1] = AttackToSentinelLocation
	set CreepNextWaypoint[2] = AttackToTopLocation
	set CreepNextWaypoint[3] = AttackToMidLocation
	set CreepNextWaypoint[4] = AttackToBotLocation
	set CreepNextWaypoint[5] = AttackToScourgeLocation


    call ChatCommands_Init()
    call CommandDefinitions_Init()

	set ScourgeMidMeleeSpawnLocatio   = GetRectCenter( gg_rct_ScourgeMidMeleeSpawn   )
	set ScourgeTopMeleeSpawnLocatio   = GetRectCenter( gg_rct_ScourgeTopMeleeSpawn   )
	set ScourgeBotMeleeSpawnLocatio   = GetRectCenter( gg_rct_ScourgeBotMeleeSpawn   )
	set ScourgeMidRangedSpawnLocatio  = GetRectCenter( gg_rct_ScourgeMidRangedSpawn  )
	set ScourgeTopRangedSpawnLocatio  = GetRectCenter( gg_rct_ScourgeTopRangedSpawn  )
	set ScourgeBotRangedSpawnLocatio  = GetRectCenter( gg_rct_ScourgeBotRangedSpawn  )
	set SentinelMidMeleeSpawnLocatio  = GetRectCenter( gg_rct_SentinelMidMeleeSpawn  )
	set SentinelTopMeleeSpawnLocatio  = GetRectCenter( gg_rct_SentinelTopMeleeSpawn	 )
	set SentinelBotMeleeSpawnLocatio  = GetRectCenter( gg_rct_SentinelBotMeleeSpawn  )
	set SentinelMidRangedSpawnLocatio = GetRectCenter( gg_rct_SentinelMidRangedSpawn )
	set SentinelTopRangedSpawnLocatio = GetRectCenter( gg_rct_SentinelTopRangedSpawn )
	set SentinelBotRangedSpawnLocatio = GetRectCenter( gg_rct_SentinelBotRangedSpawn )

	set LeftTopRuneLocatio     = GetRectCenter(gg_rct_LeftTopRune)
	set RightBottomRuneLocatio = GetRectCenter(gg_rct_RightBottomRune)

	set t = CreateTrigger()
	call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
	call TriggerAddCondition(t, Condition(function AnyUnitEventRegisterFilter))	//原本的全图单位受伤害捕捉
	call DamageSystem_Init()
	call AttackLaunchSystem_Init()

	call SetAltMinimapIcon("war3mapImported\\black.blp")
	call RegisterUnitAttackFunc("SetUnitMiss",-1)

	call Structures_Init()

	call BZR(CirclesUnit[1])
	call BZR(CirclesUnit[2])
	call BZR(CirclesUnit[3])
	call BZR(CirclesUnit[4])
	call BZR(CirclesUnit[5])
	call BZR(CirclesUnit[7])
	call BZR(CirclesUnit[8])
	call BZR(CirclesUnit[9])
	call BZR(CirclesUnit[10])
	call BZR(CirclesUnit[11])
	call InitObserverPlayer()
	call ExecuteFunc("SaveHerosData")
	call X_X()
	call XUX(SentinelPlayers[1])
	call XUX(SentinelPlayers[2])
	call XUX(SentinelPlayers[3])
	call XUX(SentinelPlayers[4])
	call XUX(SentinelPlayers[5])
	call XUX(ScourgePlayers[1])
	call XUX(ScourgePlayers[2])
	call XUX(ScourgePlayers[3])
	call XUX(ScourgePlayers[4])
	call XUX(ScourgePlayers[5])
	call ExecuteFunc("InitTaverns")
	call ExecuteFunc("InitBuyBack")
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .01, false)
	call TriggerAddCondition(t, Condition(function ELN))

	// 玩家离开游戏触发器
	set t = CreateTrigger()
	call TriggerRegisterPlayerEventLeave(t, SentinelPlayers[1])
	call TriggerRegisterPlayerEventLeave(t, SentinelPlayers[2])
	call TriggerRegisterPlayerEventLeave(t, SentinelPlayers[3])
	call TriggerRegisterPlayerEventLeave(t, SentinelPlayers[4])
	call TriggerRegisterPlayerEventLeave(t, SentinelPlayers[5])
	call TriggerRegisterPlayerEventLeave(t, ScourgePlayers[1])
	call TriggerRegisterPlayerEventLeave(t, ScourgePlayers[2])
	call TriggerRegisterPlayerEventLeave(t, ScourgePlayers[3])
	call TriggerRegisterPlayerEventLeave(t, ScourgePlayers[4])
	call TriggerRegisterPlayerEventLeave(t, ScourgePlayers[5])
	call TriggerAddAction(t, function L2X)
	call TriggerAddAction(t, function YWE)
	call TriggerAddAction(t, function RBR)

	if GameHasObservers then
		call LMX()
		set t = CreateTrigger()
		if IsPlayerObserver(ObserverPlayer1) then
			call TriggerRegisterPlayerEventLeave(t, ObserverPlayer1)
			set ObserverPlayersName[GetPlayerId(ObserverPlayer1)] = GetPlayerName(ObserverPlayer1)
		endif
		if IsPlayerObserver(ObserverPlayer2) then
			call TriggerRegisterPlayerEventLeave(t, ObserverPlayer2)
			set ObserverPlayersName[GetPlayerId(ObserverPlayer2)] = GetPlayerName(ObserverPlayer2)
		endif
		call TriggerAddAction(t, function LUX)
	endif
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_HERO_REVIVE_FINISH)
	call TriggerAddAction(t, function MCX)
	set hChooseHeroTrigger = CreateTrigger()
	// 选择的英雄入场
	//call YDWETriggerRegisterEnterRectSimpleNull(hChooseHeroTrigger, GetWorldBounds())
	// call TriggerAddCondition(hChooseHeroTrigger, Condition(function PlayerChooseHeroUnit))
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SELL)
	call TriggerAddAction(t, function Q9X)
	call TriggerAddCondition(t, Condition(function Q8X))

	// 按下ESC事件
	set t = CreateTrigger()
	call TriggerRegisterPlayerEvent(t, Player(1), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(2), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(3), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(4), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(5), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(7), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(8), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(9), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(10), EVENT_PLAYER_END_CINEMATIC)
	call TriggerRegisterPlayerEvent(t, Player(11), EVENT_PLAYER_END_CINEMATIC)
	call TriggerAddAction(t, function ZNA)

	set AddGoldForIntervalTrig = CreateTrigger()
	call TriggerRegisterTimerEvent(AddGoldForIntervalTrig, .6, true)
	call TriggerAddCondition(AddGoldForIntervalTrig, Condition(function AddGoldForIntervalActions))
	call DisableTrigger(AddGoldForIntervalTrig)

	set EQV = CreateTrigger()
	call TriggerRegisterTimerEvent(EQV, .5, true)
	call TriggerAddAction(EQV, function SEX)
	call SetResourceBarTime(0, 0, false)
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SELL)
	call TriggerAddCondition(t, Condition(function SRX))

	set XVV = CreateTrigger()
	call TriggerAddCondition(XVV, Condition(function YPX))
	call TimerStart(CreateTimer(), 600, true, function YGX)

	// 设置开始时的视野
	call CreateFogModifierTimedForPlayer(Player(0), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(1), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(2), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(3), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(4), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(5), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(6), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(7), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(8), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(9), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(10), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(11), 5,-6990., 6840., 750)
	call CreateFogModifierTimedForPlayer(Player(12), 5,-6990., 6840., 750)
	// FountainOfLifeRegion
	set FountainOfLifeRegion = CreateRegion()
	call RegionAddRect(FountainOfLifeRegion, Rect(-8192.,-8128.,-5120.,-5536.))
	call RegionAddRect(FountainOfLifeRegion, Rect(4608., 4352., 8192., 8192.))

	set RuneRefreshTrigger = CreateTrigger()
	call TriggerAddCondition(RuneRefreshTrigger, Condition(function RuneRefresh__CallBack))

	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SELL)
	call TriggerAddCondition(t, Condition(function XFO))

	set UnitManipulatItemTrig = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(UnitManipulatItemTrig, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerRegisterAnyUnitEvent(UnitManipulatItemTrig, EVENT_PLAYER_UNIT_DROP_ITEM)
	call TriggerRegisterAnyUnitEvent(UnitManipulatItemTrig, EVENT_PLAYER_UNIT_PAWN_ITEM)
	call TriggerAddCondition(UnitManipulatItemTrig, Condition(function OnManipulatItem))

	// 操作物品2
	set C3V = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(C3V, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerRegisterAnyUnitEvent(C3V, EVENT_PLAYER_UNIT_DROP_ITEM)
	call TriggerRegisterAnyUnitEvent(C3V, EVENT_PLAYER_UNIT_PAWN_ITEM)
	call TriggerAddCondition(C3V, Condition(function RJO))

	// 物品拆分
	set t = CreateTrigger()
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerAddCondition(t, Condition(function RPO))

	set t = CreateTrigger()
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function RTO))

	// 血精石
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerAddCondition(t, Condition(function R1O))

	// 自动选择召唤物 可能有点多余
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SUMMON)
	call TriggerAddAction(t, function R5O)
	call TriggerAddCondition(t, null)

	// // 物品打断中心计时器
 	//set t = CreateTrigger()
 	//call TriggerRegisterTimerEvent(t, .1, true)
 	//call TriggerAddCondition(t, Condition(function IHO))
	
	// 增加移动速度 - 物品
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerAddCondition(t, Condition(function I9O))
	set t = CreateTrigger()
	// 减少移动速度 - 物品
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function I7O))

	// 臂章血精石相关 拾取和丢弃
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function ARO))

	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerAddCondition(t, Condition(function ANO))

	set t = CreateTrigger()	// 添加林肯
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddCondition(t, Condition(function AHO))

	set t = CreateTrigger() // 其他的一些拾取物品
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerAddCondition(t, Condition(function NQO))

	set t = CreateTrigger() // 魔棒 -wtf 
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerAddCondition(t, Condition(function FSO))

	set t = CreateTrigger() // 常用的使用物品触发器
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_USE_ITEM)
	call TriggerAddCondition(t, Condition(function F9O))

	// 初始化肉山
	set loc = GetRectCenter(gg_rct_RoshanSpawn)
	set Roshan = CreateUnit(Player(12),'n00L', GetRectCenterX(gg_rct_RoshanSpawn), GetRectCenterY(gg_rct_RoshanSpawn), 180.)
	call SetUnitAcquireRange(Roshan, 150)
	call YTX()
	if XEV > 1 then
		call UnitRemoveAbility(Roshan,'A0K2')
		call UnitAddAbility(Roshan,'A0Q6')
		call UnitAddItem(Roshan, CreateItem(ItemRealId[Item_Cheese_Roshan], 0, 0))
	endif
	call UnitAddItem(Roshan, CreateItem(ItemRealId[Item_AegisOfTheImmortal_Roshan], 0, 0))
	call YKX()
	call PauseUnit(CreateUnit(Player(12),'o00G', GetUnitX(Roshan), GetUnitY(Roshan), 0), true)

	set t = CreateTrigger()
	call TriggerRegisterUnitInRange(t, AttackToBotDummyUnit, 300, null)
	call TriggerRegisterUnitInRange(t, AttackToMidDummyUnit  , 300, null)
	call TriggerRegisterUnitInRange(t, AttackToTopDummyUnit , 300, null)
	call TriggerAddCondition(t, Condition(function CreepAttackToBase))
	
	set C1 = CreateTrigger()
	call TriggerAddAction(C1, function GEO)
	set D1 = CreateTrigger()
	call TriggerAddAction(D1, function GXO)
	set t = CreateTrigger()

	// 中
	set reg = CreateRegion()
	call RegionAddRect(reg, gg_rct_SentinelMidMeleeSpawn)
	call RegionAddRect(reg, gg_rct_SentinelMidRangedSpawn)
	call RegionAddRect(reg, gg_rct_SentinelMidSuperCreepsSpawn)
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function SentinelAttackToMid))
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, gg_rct_ScourgeMidRangedSpawn)
	call RegionAddRect(reg, gg_rct_ScourgeMidMeleeSpawn)
	call RegionAddRect(reg, gg_rct_ScourgeMidSuperCreepsSpawn)
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function ScourgeAttackToMid))

	// 上
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, gg_rct_SentinelTopMeleeSpawn)
	call RegionAddRect(reg, gg_rct_SentinelTopRangedSpawn)
	call RegionAddRect(reg, gg_rct_SentinelTopSuperCreepsSpawn)
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function SentinelAttackToTop))
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, gg_rct_ScourgeTopRangedSpawn)
	call RegionAddRect(reg, gg_rct_ScourgeTopMeleeSpawn)
	call RegionAddRect(reg, gg_rct_ScourgeTopSuperCreepsSpawn)
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function ScourgeAttackToTop))

	// 下
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, gg_rct_SentinelBotRangedSpawn)
	call RegionAddRect(reg, gg_rct_SentinelBotMeleeSpawn)
	call RegionAddRect(reg, gg_rct_SentinelBotSuperCreepsSpawn)
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function SentinelAttackToBot))
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, gg_rct_ScourgeBotRangedSpawn)
	call RegionAddRect(reg, gg_rct_ScourgeBotMeleeSpawn)
	call RegionAddRect(reg, gg_rct_ScourgeBotSuperCreepsSpawn)
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function ScourgeAttackToBot))
	
	set SpawnAttackCreepTrigger = CreateTrigger()
	call TriggerAddAction(SpawnAttackCreepTrigger, function SpawnAttackCreepAction)

	set SentinelSuperCreepCheckTrig = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(SentinelSuperCreepCheckTrig, EVENT_PLAYER_UNIT_DEATH)
	call TriggerAddCondition(SentinelSuperCreepCheckTrig, Condition(function SentinelSuperCreepCheckAction))
	set ScourgeSuperCreepCheckTrig = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(ScourgeSuperCreepCheckTrig, EVENT_PLAYER_UNIT_DEATH)
	call TriggerAddCondition(ScourgeSuperCreepCheckTrig, Condition(function ScourgeSuperCreepCheckAction))

	set CreepUpgerTrig = CreateTrigger()
	call TriggerAddAction(CreepUpgerTrig, function CreepUpgerAction)

	// 预读野怪感觉没几把用啊
	set PreloadNeutralCreepsTrig = CreateTrigger()
	call TriggerRegisterTimerEvent(PreloadNeutralCreepsTrig, 75, false)
	call TriggerAddAction(PreloadNeutralCreepsTrig, function PreloadNeutralCreepsAction)

	set SpawnAllCreepsTrig = CreateTrigger()
	call TriggerAddCondition(SpawnAllCreepsTrig, Condition(function SpawnAllNeutralCreepsAction))

	// 超级兵(SC)
	set SpawnSuperCreepsTrig = CreateTrigger()
	call TriggerAddAction(SpawnSuperCreepsTrig, function SpawnSuperCreepsAction)

	// 多面板刷新KAD数据
	set UpdateMainMultiboardPlayerKDATrig = CreateTrigger()
	call TriggerAddAction(UpdateMainMultiboardPlayerKDATrig, function UpdateMainMultiboardPlayerKDAAction)
	// 多面板自动更新
	set UpdateMainMultiboardTrig = CreateTrigger()
	call TriggerRegisterTimerEvent(UpdateMainMultiboardTrig, 1., true)
	call TriggerAddAction(UpdateMainMultiboardTrig, function UpdateMainMultiboardLoopAction)

	//

	// idk
	call TriggerAddCondition(t, Condition(function L5O)) // 重置镜头？
	call TriggerAddCondition(t, Condition(function ResumeCreepAttackOrder))


	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 4, true)
	call TriggerAddCondition(t, Condition(function MCO))
	set FNV = AllocationGroup(502)
	//set t = CreateTrigger()
	//call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
	//call TriggerAddCondition(t, Condition(function MHO))
	call DestroyFogModifier(CreateFogModifierRect(SentinelPlayers[0], FOG_OF_WAR_VISIBLE, bj_mapInitialPlayableArea, true, true))
	call DestroyFogModifier(CreateFogModifierRect(ScourgePlayers[0], FOG_OF_WAR_VISIBLE, bj_mapInitialPlayableArea, true, true))
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
	call TriggerAddCondition(t, Condition(function OnUnitAttacked))
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerAddCondition(t, Condition(function M6O))
	set FKV = CreateTrigger()
	call TriggerAddAction(FKV, function PVO)
	set t = CreateTrigger()
	call TriggerRegisterPlayerUnitEvent(t, NeutralCreepPlayer, EVENT_PLAYER_UNIT_ATTACKED, null)
	call TriggerAddCondition(t, Condition(function RoshanAttackedTrig))
	set RoshanAllowedAttackRect = CreateRegion()
	//call RegionAddRect(RoshanAllowedAttackRect, Rect( 3456, -2016, 4448, -2624))

	call RegionAddRect(RoshanAllowedAttackRect, Rect( 3456, -2016, 4384, -2624))
	
	set ZV = Rect( 3456-64, -2016+ 64, 3456+ 128, -2016 -128)
	set Y1 = CreateTrigger()
	call YDWETriggerRegisterEnterRectSimpleNull(Y1, GetWorldBounds())
	call TriggerAddCondition(Y1, Condition(function PXO))
	//call TriggerAddAction(Y1, function POO)
	if (bj_isSinglePlayer and PGO()) then
		call ONR()
		call QXO()
	endif
	set t = CreateTrigger()
	call TriggerRegisterPlayerChatEvent(t, HostPlayer, "-wtf", true)
	call TriggerAddAction(t, function QNO)
	call TriggerAddCondition(t, Condition(function QRO))
	set t = CreateTrigger()
	call TriggerRegisterPlayerChatEvent(t, HostPlayer, "-test", true)
	call TriggerAddCondition(t, Condition(function QFO))
	set t = CreateTrigger()
	call TriggerRegisterPlayerUnitEvent(t, SentinelPlayers[1], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, SentinelPlayers[2], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, SentinelPlayers[3], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, SentinelPlayers[4], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, SentinelPlayers[5], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, ScourgePlayers[1], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, ScourgePlayers[2], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, ScourgePlayers[3], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, ScourgePlayers[4], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerRegisterPlayerUnitEvent(t, ScourgePlayers[5], EVENT_PLAYER_HERO_LEVEL, null)
	call TriggerAddCondition(t, Condition(function HeroLevelUpCondition))
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, GetWorldBounds())
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function Q0O))
	set t = CreateTrigger()
	call TriggerRegisterUnitInRange(t, AttackToBotDummyUnit, 300, null)
	call TriggerRegisterUnitInRange(t, AttackToMidDummyUnit  , 300, null)
	call TriggerRegisterUnitInRange(t, AttackToTopDummyUnit , 300, null)
	call TriggerAddCondition(t, Condition(function Q1O))
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 25, false)
	call TriggerAddAction(t, function Q4O)
	call TriggerAddAction(t, function SCO)
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 2, false)
	call TriggerAddCondition(t, Condition(function SEO))
	set ShopBuyAreaRegion = CreateRegion()
	call RegionAddRect(ShopBuyAreaRegion, gg_rct_SentinelBuyArea)
	call RegionAddRect(ShopBuyAreaRegion, gg_rct_ScourgeBuyArea)



	set i = 0
	loop
		set PlayerShowKDA[i] = true
		set F6V[i] = true
		set IsPlayerAutoSelectSummoned[i] = true
		set S3[i] = true
		// set ZR[i] = true
		set PlayerOnlineStateString[i] = "Here"
		set PS[i] = CreateTimer()
		set JN[i]=-2
		set MS[i] = CreateTimer()
		call SaveInteger(HY, GetHandleId(MS[i]), 0, i)
		set DisplayTextDuration[i] = 10.
		set i = i + 1
	exitwhen i > 16
	endloop
	set i = 0
	loop
		set F4V[GetPlayerId(SentinelPlayers[i])] = true
		set F4V[GetPlayerId(ScourgePlayers[i])] = true
		set i = i + 1
	exitwhen i > 5
	endloop
	set t = CreateTrigger()
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
	call TriggerAddCondition(t, Condition(function OnUnitOrderAttackItemDenied))
	set t = CreateTrigger()
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
	call TriggerAddCondition(t, Condition(function ZOA))
	call TriggerAddCondition(t, Condition(function ZIA))
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 5, true)
	call TriggerAddCondition(t, Condition(function EKR))
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, .01, false)
	call TriggerAddCondition(t, Condition(function ESR))
	call TriggerAddCondition(t, Condition(function N_R))
	set t = null
	set t = CreateTrigger()
	call TriggerAddAction(t, function NZR)
	call TriggerAddCondition(t, Condition(function AFR))
	set GHV = t
	if GameHasObservers then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerAddCondition(t, Condition(function BJR))
	endif
	set IO = CreateTrigger()
	call TriggerRegisterTimerEvent(IO, 10, true)
	call TriggerAddCondition(IO, Condition(function YEA))
	set t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 15, false)
	call TriggerAddCondition(t, Condition(function BPR))
	call TriggerAddCondition(t, Condition(function BMR))
	set t = CreateTrigger()
	set reg = CreateRegion()
	call RegionAddRect(reg, GetWorldBounds())
	call TriggerRegisterEnterRegion(t, reg, null)
	call TriggerAddCondition(t, Condition(function L2I))
	set t = CreateTrigger()

	call TriggerRegisterTimerEvent(t, .1, false)
	call TriggerAddAction(t, function CreateLodTrigger)
	
	call StoreMapIdCacheData("i", "d", 3)
	call StoreMetaCacheData("a", "Kills", 0)
	call StoreMetaCacheData("b", "Deaths", 0)
	call StoreMetaCacheData("c", "Assists", 0)
	call StoreMetaCacheData("d", "CreepKills", 0)
	call StoreMetaCacheData("e", "CreepDenies", 0)
	call StoreMetaCacheData("f", "Neutrals", 0)

	set FI = Rect( 3008, -2016, 4448, -2784)

	// 单位改变所属时 删除图b鉴定技能 防止选取后暴毙
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_CHANGE_OWNER)
	call TriggerAddCondition(t, Condition(function SLO))
	
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_PICKUP_ITEM)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SUMMON)
	call TriggerAddCondition(t, Condition(function YTA))

	if bj_isSinglePlayer and(PlayersName[1]== "df" or PlayersName[2]== "df" or PlayersName[3]== "df" or PlayersName[4]== "df" or PlayersName[5]== "df" or PlayersName[6]== "df" or PlayersName[8]== "df" or PlayersName[7]== "df" or PlayersName[8]== "df" or PlayersName[9]== "df" or PlayersName[10]== "df" or PlayersName[11]== "df") then
		set TEST_MODE = true
	endif

	set SentinelFountainRect = Rect(-7648,-7680,-6240,-6240)
	set ScourgeFountainRect = Rect(5856, 5472, 7712, 7296)

	// idk 意义不明
	set SentinelFountainRegion = CreateRegion()
	call RegionAddRect(SentinelFountainRegion, SentinelFountainRect)
	set ScourgeFountainRegion = CreateRegion()
	call RegionAddRect(ScourgeFountainRegion, ScourgeFountainRect)

	// 中心计时器和进出区域
	set t = CreateTrigger()
	call TriggerAddCondition(t, Condition(function Z_A))
	call TriggerRegisterTimerEvent(t, .1, true)
	// 进出泉水区域
	call TriggerRegisterLeaveRegion(t, SentinelFountainRegion, Condition(function ZZA))
	call TriggerRegisterLeaveRegion(t, ScourgeFountainRegion, Condition(function ZZA))

	// 最后施法信息
	set t = CreateTrigger()
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_CAST)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_CHANNEL)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
	call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_ENDCAST)
	call TriggerAddCondition(t, Condition(function LastSpellStateCondition))
	
	set t = null
	set reg = null

	call SetTerrainFogEx(0, 9999999., 10000000., .0, .0, .0, .0)
	call SetReservedLocalHeroButtons(1)
	call EnumDestructablesInRect(Rect( 3262, -1900, 4817,-2800), Condition(function Y5A), function Y4A)

	// 右键双击物品拆分物品
	call CreateRightDoubleClickItemTrigger()

	// 蝗虫超界补救
	set t = CreateTrigger()
	call TriggerRegisterLeaveRectSimple(t, bj_mapInitialPlayableArea)
	call TriggerAddCondition(t, Condition(function Y1A))

	// 英雄消失补救 防止英雄没了没法玩
	set KV = CreateTrigger()
	call TriggerRegisterTimerEvent(KV, 1, true)
	call TriggerAddAction(KV, function Y7A)

	// idk
	call Y3A()

	// 初始化暗影冲刺播放动画表
	call ExecuteFunc("Init_ChargeOfDarknessAnimation")
	// 初始化Prd随机数
	call ExecuteFunc("Init_PRDRandom")
	// 初始化单位rgb颜色表
	call ExecuteFunc("Init_UnitsColor")
	// 初始化单位经验表
	call ExecuteFunc("Init_UnitsTypeExpData") 
	// 初始化保存指向性物品技能和命令表 用于莲花反弹
	call ExecuteFunc("Init_ItemsAbilityAndOrder")
	// 初始化单位视野表
	call ExecuteFunc("Init_UnitsTypeSightData")
	
	// 创建了一只羊 还有1秒计时器
	call ExecuteFunc("TCX")

	call PlayerNetWorth_Init()
	
	// 一些排行榜
	call ExecuteFunc("CreateLeaderboards")
	
	// 阴间计时器和阴间马甲 idk
	call ExecuteFunc("SOX")
	// 初始化常用Buff表
	call ExecuteFunc("BuffSystem_Init")
	// 树木再生
	set TreeDestructableDeathTrig = CreateTrigger()
	call TriggerAddCondition(TreeDestructableDeathTrig, Condition(function TreeDestructableDeathAction))
	call EnumDestructablesInRect(bj_mapInitialPlayableArea, null, function RegisterEnumTreeDeath)

	set t = null
	set u = null
	set loc = null
	call SaveBoolean(V, 0, -107681000, true)
	call SaveBoolean(V, 0, -1526589116, true)

	// 抄来的信使共享
	set mu_sync_dummy_messenger = Condition(function MUSyncDummyMessenger)

	// 自己的UI
	set tt = CreateTimer()
	call TimerStart(tt, 0.00, false, function Init_ExtraTriggers)
	set tt = null
//! endinject

function main takes nothing returns nothing
endfunction
function InitCustomTeams takes nothing returns nothing
	call SetPlayerTeam(Player(1), 0)
	call SetPlayerTeam(Player(2), 0)
	call SetPlayerTeam(Player(3), 0)
	call SetPlayerTeam(Player(4), 0)
	call SetPlayerTeam(Player(5), 0)
	call SetPlayerTeam(Player(7), 1)
	call SetPlayerTeam(Player(8), 1)
	call SetPlayerTeam(Player(9), 1)
	call SetPlayerTeam(Player(10), 1)
	call SetPlayerTeam(Player(11), 1)
endfunction

function config takes nothing returns nothing
	call SetMapName("TRIGSTR_50000")
	call SetMapDescription("TRIGSTR_50001")
	call SetPlayers(10)
	call DefineStartLocation(0,-6990., 6840.)
	call DefineStartLocation(1,-6990., 6840.)
	call DefineStartLocation(2,-6990., 6840.)
	call DefineStartLocation(3,-6990., 6840.)
	call DefineStartLocation(4,-6990., 6840.)
	call DefineStartLocation(5,-6990., 6840.)
	call DefineStartLocation(6,-6990., 6840.)
	call DefineStartLocation(7,-6990., 6840.)
	call DefineStartLocation(8,-6990., 6840.)
	call DefineStartLocation(9,-6990., 6840.)
	call SetPlayerColor(Player(1), ConvertPlayerColor(1))
	call SetPlayerRacePreference(Player(1), RACE_PREF_NIGHTELF)
	call SetPlayerRaceSelectable(Player(1), false)
	call SetPlayerController(Player(1), MAP_CONTROL_USER)
	call SetPlayerColor(Player(2), ConvertPlayerColor(2))
	call SetPlayerRacePreference(Player(2), RACE_PREF_NIGHTELF)
	call SetPlayerRaceSelectable(Player(2), false)
	call SetPlayerController(Player(2), MAP_CONTROL_USER)
	call SetPlayerColor(Player(3), ConvertPlayerColor(3))
	call SetPlayerRacePreference(Player(3), RACE_PREF_NIGHTELF)
	call SetPlayerRaceSelectable(Player(3), false)
	call SetPlayerController(Player(3), MAP_CONTROL_USER)
	call SetPlayerColor(Player(4), ConvertPlayerColor(4))
	call SetPlayerRacePreference(Player(4), RACE_PREF_NIGHTELF)
	call SetPlayerRaceSelectable(Player(4), false)
	call SetPlayerController(Player(4), MAP_CONTROL_USER)
	call SetPlayerColor(Player(5), ConvertPlayerColor(5))
	call SetPlayerRacePreference(Player(5), RACE_PREF_NIGHTELF)
	call SetPlayerRaceSelectable(Player(5), false)
	call SetPlayerController(Player(5), MAP_CONTROL_USER)
	call SetPlayerColor(Player(7), ConvertPlayerColor(7))
	call SetPlayerRacePreference(Player(7), RACE_PREF_UNDEAD)
	call SetPlayerRaceSelectable(Player(7), false)
	call SetPlayerController(Player(7), MAP_CONTROL_USER)
	call SetPlayerColor(Player(8), ConvertPlayerColor(8))
	call SetPlayerRacePreference(Player(8), RACE_PREF_UNDEAD)
	call SetPlayerRaceSelectable(Player(8), false)
	call SetPlayerController(Player(8), MAP_CONTROL_USER)
	call SetPlayerColor(Player(9), ConvertPlayerColor(9))
	call SetPlayerRacePreference(Player(9), RACE_PREF_UNDEAD)
	call SetPlayerRaceSelectable(Player(9), false)
	call SetPlayerController(Player(9), MAP_CONTROL_USER)
	call SetPlayerColor(Player(10), ConvertPlayerColor(10))
	call SetPlayerRacePreference(Player(10), RACE_PREF_UNDEAD)
	call SetPlayerRaceSelectable(Player(10), false)
	call SetPlayerController(Player(10), MAP_CONTROL_USER)
	call SetPlayerColor(Player(11), ConvertPlayerColor(11))
	call SetPlayerRacePreference(Player(11), RACE_PREF_UNDEAD)
	call SetPlayerRaceSelectable(Player(11), false)
	call SetPlayerController(Player(11), MAP_CONTROL_USER)
	call InitCustomTeams()
	call SetPlayerAlliance(Player(15), Player(1), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(2), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(3), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(4), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(5), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(7), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(8), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(9), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(10), ALLIANCE_SHARED_CONTROL, true)
	call SetPlayerAlliance(Player(15), Player(11), ALLIANCE_SHARED_CONTROL, true)
endfunction
/**/
