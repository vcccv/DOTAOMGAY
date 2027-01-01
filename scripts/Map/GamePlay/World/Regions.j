// 初始化矩形区域
function Init_RectsAndRegions takes nothing returns nothing
	globals
		rect gg_rct_SentinelBotRangedSpawn = null
		rect gg_rct_SentinelTopRangedSpawn = null
		rect gg_rct_SentinelMidRangedSpawn = null
		rect gg_rct_SentinelBotMeleeSpawn  = null
		rect gg_rct_SentinelTopMeleeSpawn  = null
		rect gg_rct_SentinelMidMeleeSpawn  = null

		rect gg_rct_ScourgeTopMeleeSpawn   = null
		rect gg_rct_ScourgeMidMeleeSpawn   = null
		rect gg_rct_ScourgeBotMeleeSpawn   = null
		rect gg_rct_ScourgeBotRangedSpawn  = null
		rect gg_rct_ScourgeMidRangedSpawn  = null
		rect gg_rct_ScourgeTopRangedSpawn  = null

		rect gg_rct_SentinelBotSuperCreepsSpawn = null
		rect gg_rct_SentinelMidSuperCreepsSpawn = null
		rect gg_rct_SentinelTopSuperCreepsSpawn = null

		rect gg_rct_ScourgeMidSuperCreepsSpawn  = null
		rect gg_rct_ScourgeTopSuperCreepsSpawn  = null
		rect gg_rct_ScourgeBotSuperCreepsSpawn  = null
	endglobals
	// 近卫上路
	set gg_rct_SentinelTopMeleeSpawn 	   = Rect( -6336., -4224., -5984., -3904. )
	set gg_rct_SentinelTopRangedSpawn 	   = Rect( -6304., -4384., -6080., -4224. )
	set gg_rct_SentinelTopSuperCreepsSpawn = Rect( -6432., -3840., -6176., -3552. )
	// 近卫中路
	set gg_rct_SentinelMidMeleeSpawn       = Rect( -4896., -5504., -4608., -5184. )
	set gg_rct_SentinelMidRangedSpawn      = Rect( -4928., -5760., -4736., -5536. )
	set gg_rct_SentinelMidSuperCreepsSpawn = Rect( -4384., -4800., -4128., -4512. )
	// 近卫下路
	set gg_rct_SentinelBotMeleeSpawn       = Rect( -3648., -6880., -3424., -6688. )
	set gg_rct_SentinelBotRangedSpawn      = Rect( -4224., -6848., -3968., -6592. )
	set gg_rct_SentinelBotSuperCreepsSpawn = Rect( -3328., -6912., -3072., -6624. )
	// 天灾上路
	set gg_rct_ScourgeTopMeleeSpawn        = Rect(  2304.,  5280.,  2752.,  5728. )
	set gg_rct_ScourgeTopRangedSpawn       = Rect(  2752.,  5408.,  3040.,  5632. )
	set gg_rct_ScourgeTopSuperCreepsSpawn  = Rect(  2336.,  5952.,  2592.,  6240. )
	// 天灾中路
	set gg_rct_ScourgeMidMeleeSpawn        = Rect(  3616.,  3584.,  3872.,  3872. )
	set gg_rct_ScourgeMidRangedSpawn       = Rect(  4128.,  3776.,  4352.,  4032. )
	set gg_rct_ScourgeMidSuperCreepsSpawn  = Rect(  3904.,  2976.,  4160.,  3264. )
	// 天灾下路
	set gg_rct_ScourgeBotMeleeSpawn        = Rect(  6176.,  3136.,  6400.,  3392. )
	set gg_rct_ScourgeBotRangedSpawn       = Rect(  6048.,  3424.,  6304.,  3776. )
	set gg_rct_ScourgeBotSuperCreepsSpawn  = Rect(  6304.,  1984.,  6560.,  2272. )
	// 复活点
	set gg_rct_SentinelRevivalPoint = Rect( -7040., -6912., -6688., -6656. )
	set gg_rct_ScourgeRevivalPoint  = Rect(  6176.,  5952.,  6624.,  6240. )
	// 其他
	set gg_rct_LeftTopRune 	   = Rect( -2464.,  1536., -2240.,  1760. )
	set gg_rct_RightBottomRune = Rect(  2912., -2944.,  3104., -2720. )
	set gg_rct_RoshanSpawn     = Rect(  4192., -2272.,  4224., -2304. )
	set gg_rct_DummyBirthPoint = Rect(  -480.,  -800.,  -256.,  -512. )
	// 购物区域
	set gg_rct_ScourgeBuyArea  = Rect(  5696.,  5504.,  7296.,  7392. )
	set gg_rct_SentinelBuyArea = Rect( -7680., -8032., -6176., -6240. )
	// 泉水区域
	set gg_rct_SentinelFountainOfLifeRange = Rect( -7936., -7776., -5920., -5760. )
	set gg_rct_ScourgeFountainOfLifeRange  = Rect(  5504.,  5184.,  7744.,  7136. )
	// 酒馆镜头区域
	set gg_rct_SentinelTavernCamera = Rect( -7104.,  6656., -6848.,  6912. )
	set gg_rct_ScourgeTavernCamera  = Rect( -7104.,  6656., -6880.,  6880. )
	// 远古野
	set gg_rct_ScourgeAncientCenter  = Rect(  4480., -1184.,  4512., -1216. )
	set gg_rct_SentinelAncientCenter = Rect( -3328.,  -416., -3104.,   -96. )
	set gg_rct_ScourgeAncientRange   = Rect(  4000., -1568.,  4768.,  -736. )
	set gg_rct_SentinelAncientRange  = Rect( -3552.,  -768., -2528.,   320. )
	// 近卫野区
	set gg_rct_SentinelNeutralCreepRange1  = Rect( -1728., -4992.,  -768., -3840. )
	set gg_rct_SentinelNeutralCreepCenter1 = Rect( -1152., -4704.,  -960., -4480. )
	set gg_rct_SentinelNeutralCreepRange2  = Rect( -1024., -3808.,   192., -2752. )
	set gg_rct_SentinelNeutralCreepCenter2 = Rect(  -512., -3648.,  -320., -3520. )
	set gg_rct_SentinelNeutralCreepRange3  = Rect(  1056., -5216.,  2368., -3744. )
	set gg_rct_SentinelNeutralCreepCenter3 = Rect(  1440., -4096.,  1728., -3872. )
	set gg_rct_SentinelNeutralCreepRange4  = Rect(  2272., -6080.,  3776., -4928. )
	set gg_rct_SentinelNeutralCreepCenter4 = Rect(  2848., -5088.,  3072., -4928. )
	set gg_rct_SentinelNeutralCreepRange5  = Rect(  2592., -4800.,  3744., -3328. )
	set gg_rct_SentinelNeutralCreepCenter5 = Rect(  3008., -3776.,  3136., -3648. )
	// 天灾野区
	set gg_rct_ScourgeNeutralCreepRange1   = Rect(  416. ,  2624.,  1632.,  3648. )
	set gg_rct_ScourgeNeutralCreepCenter1  = Rect(  1184.,  2976.,  1280.,  3104. )
	set gg_rct_ScourgeNeutralCreepRange2   = Rect(  -800.,  3072.,    64.,  4032. )
	set gg_rct_ScourgeNeutralCreepCenter2  = Rect(  -384.,  3392.,  -192.,  3520. )
	set gg_rct_ScourgeNeutralCreepRange3   = Rect( -1888.,  2208.,  -992.,  3040. )
	set gg_rct_ScourgeNeutralCreepCenter3  = Rect( -1824.,  2240., -1472.,  2464. )
	set gg_rct_ScourgeNeutralCreepRange4   = Rect( -3456.,  3808., -2656.,  4864. )
	set gg_rct_ScourgeNeutralCreepCenter4  = Rect( -3264.,  4192., -2912.,  4320. )
	set gg_rct_ScourgeNeutralCreepRange5   = Rect( -5120.,  3008., -3648.,  4320. )
	set gg_rct_ScourgeNeutralCreepCenter5  = Rect( -4576.,  3328., -4448.,  3488. )
	// 刷怪矩形区域
	call CreateNeutralSpawnbox(gg_rct_ScourgeAncientRange 		 , true ) 
	call CreateNeutralSpawnbox(gg_rct_SentinelAncientRange		 , true ) 
	call CreateNeutralSpawnbox(gg_rct_ScourgeNeutralCreepRange1  , true ) 
	call CreateNeutralSpawnbox(gg_rct_ScourgeNeutralCreepRange2  , true ) 
	call CreateNeutralSpawnbox(gg_rct_ScourgeNeutralCreepRange3  , false)
	call CreateNeutralSpawnbox(gg_rct_ScourgeNeutralCreepRange4  , true ) 
	call CreateNeutralSpawnbox(gg_rct_ScourgeNeutralCreepRange5  , true ) 
	call CreateNeutralSpawnbox(gg_rct_SentinelNeutralCreepRange1 , false)
	call CreateNeutralSpawnbox(gg_rct_SentinelNeutralCreepRange2 , false)
	call CreateNeutralSpawnbox(gg_rct_SentinelNeutralCreepRange3 , true ) 
	call CreateNeutralSpawnbox(gg_rct_SentinelNeutralCreepRange4 , true ) 
	call CreateNeutralSpawnbox(gg_rct_SentinelNeutralCreepRange5 , true )

	// 黑洞特殊区域
	globals
		rect gg_rct_SentinelSpecialTerrain1 = null
		rect gg_rct_SentinelSpecialTerrain2 = null
		rect gg_rct_SentinelSpecialTerrain3 = null
		rect gg_rct_SentinelSpecialTerrain4 = null
		rect gg_rct_ScourgeSpecialTerrain1  = null
		rect gg_rct_ScourgeSpecialTerrain2  = null
	endglobals
	set gg_rct_ScourgeSpecialTerrain1  = Rect( -8192.,  2016., -6816.,  2880. ) // ScourgeSpecialTerrain1
	set gg_rct_ScourgeSpecialTerrain2  = Rect(  6880., -3328.,  8000., -2624. ) // ScourgeSpecialTerrain2
	set gg_rct_SentinelSpecialTerrain1 = Rect( -8192., -3712., -7008., -2144. ) // SentinelSpecialTerrain1
	set gg_rct_SentinelSpecialTerrain2 = Rect( -3360., -8192., -1472., -7648. ) // SentinelSpecialTerrain2
	set gg_rct_SentinelSpecialTerrain3 = Rect( -2528., -7840., -1696., -7488. ) // SentinelSpecialTerrain3
	set gg_rct_SentinelSpecialTerrain4 = Rect( -2336., -7584., -1600., -7456. ) // SentinelSpecialTerrain4
	globals
		region TerrainCliffRegion = null
	endglobals
	// 和谐区域
	set TerrainCliffRegion = CreateRegion()
	call RegionAddRect(TerrainCliffRegion, Rect(-7968., 5216., -7456., 5920.))
	call RegionAddRect(TerrainCliffRegion, Rect(-8064., 2880., -7648., 4512.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3296., 3712., -2688., 3968.))
	call RegionAddRect(TerrainCliffRegion, Rect(-2144., 2528., -1888., 2944.))
	call RegionAddRect(TerrainCliffRegion, Rect(-576., .0, -352., 256.))
	call RegionAddRect(TerrainCliffRegion, Rect(4960., -3104., 5632., -2816.))
	call RegionAddRect(TerrainCliffRegion, Rect(4896., -3744., 5280., -3456.))
	call RegionAddRect(TerrainCliffRegion, Rect(7488., -3520., 8192., -2336.))
	call RegionAddRect(TerrainCliffRegion, Rect(6656., -3328., 7808., -2656.))
	call RegionAddRect(TerrainCliffRegion, Rect(-5856., 2944., -5600., 3200.))
	call RegionAddRect(TerrainCliffRegion, Rect(-8128., -8192., 5536., -7744.))
	call RegionAddRect(TerrainCliffRegion, Rect(2368., -7904., 2688., -7584.))
	call RegionAddRect(TerrainCliffRegion, Rect(-1664., -7808., -1344., -7552.))
	call RegionAddRect(TerrainCliffRegion, Rect(-2944., -8192., -1664., -7680.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3296., 3744., -3104., 3872.))
	call RegionAddRect(TerrainCliffRegion, Rect(-8192., -8128., -7904., 8160.))
	call RegionAddRect(TerrainCliffRegion, Rect(-7744., 3936., -7328., 5600.))
	call RegionAddRect(TerrainCliffRegion, Rect(-7680., 1984., -6560., 2816.))
	call RegionAddRect(TerrainCliffRegion, Rect(-7776., 1696. +  128, -6944., 2176.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3168., -1952., -2912., -1696.))
	call RegionAddRect(TerrainCliffRegion, Rect(-4128., -1632., -3776., -1152.))
	call RegionAddRect(TerrainCliffRegion, Rect(-4992., -1792., -3968., -1440.))
	call RegionAddRect(TerrainCliffRegion, Rect(-5536., -1664., -4832., -1280.))
	call RegionAddRect(TerrainCliffRegion, Rect(-2304., 3872., -2048., 4096.))
	call RegionAddRect(TerrainCliffRegion, Rect(-5664., -1440., -5344. - 64., .0))
	call RegionAddRect(TerrainCliffRegion, Rect(-5856., 2200., -5248., 2592.))
	call RegionAddRect(TerrainCliffRegion, Rect(-5408., 1888., -4928., 2368.))
	call RegionAddRect(TerrainCliffRegion, Rect(-5056., 1664., -4064., 2144.))
	call RegionAddRect(TerrainCliffRegion, Rect(-4320., 1344., -3808., 1952.))
	call RegionAddRect(TerrainCliffRegion, Rect(-2112., 3424., -1856., 3744.))
	call RegionAddRect(TerrainCliffRegion, Rect(-2400., 640., -2208., 896.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3392., 640., -3200., 896.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3744., -1024., -3232., -500.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3744., .0, -3232., 368.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3744., -500., -3408., 90.))
	call RegionAddRect(TerrainCliffRegion, Rect(896., -3328., 1088., -3072.))
	call RegionAddRect(TerrainCliffRegion, Rect(2368., -3808., 2688., -3360.))
	call RegionAddRect(TerrainCliffRegion, Rect(1952., -3744., 2208., -3456.))
	call RegionAddRect(TerrainCliffRegion, Rect(-768., -1344., -480., -1024.))
	call RegionAddRect(TerrainCliffRegion, Rect(-1376. - 200, -6784., -1184. - 200, -6528.))
	call RegionAddRect(TerrainCliffRegion, Rect(7616., -6528., 8192., 8160.))
	call RegionAddRect(TerrainCliffRegion, Rect(-7872., 7872., 8192., 8192.))
	call RegionAddRect(TerrainCliffRegion, Rect(-2656., .0, -2496., 256.))
	call RegionAddRect(TerrainCliffRegion, Rect(-768., 7232., -416., 7424.))
	call RegionAddRect(TerrainCliffRegion, Rect(-7968., 5472., -7648., 5792.))
	call RegionAddRect(TerrainCliffRegion, Rect(736., 4480., 1120., 4800.))
	call RegionAddRect(TerrainCliffRegion, Rect(576., 4384., 1120., 4928.))
	call RegionAddRect(TerrainCliffRegion, Rect(2560., 4160., 2784., 4576.))
	call RegionAddRect(TerrainCliffRegion, Rect(-5984. + 64, -3776. + 64, -5504. + 64, -  3232 + 64.))
	call RegionAddRect(TerrainCliffRegion, Rect(576., 4256., 1024., 4672.))
	call RegionAddRect(TerrainCliffRegion, Rect(544., 4352., 992., 4768.))
	call RegionAddRect(TerrainCliffRegion, Rect(704., 2496., 1376., 2784.))
	call RegionAddRect(TerrainCliffRegion, Rect(-1888., 416. - 64, -1696., 576. - 64))
	call RegionAddRect(TerrainCliffRegion, Rect(7776., 2720., 8192., 3648.))
	call RegionAddRect(TerrainCliffRegion, Rect(-3104., 2720., -2624., 3232.))
endfunction
