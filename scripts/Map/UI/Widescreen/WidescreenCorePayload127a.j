#pragma once

library WidescreenCorePayload127a requires WidescreenBridge127a

    globals
        constant integer WS_CORE_ALLOC_SIZE = 0x13000
        constant integer WS_CORE_MAGIC      = 0x31465755

        private integer wsCoreFailRva  = 0
        private boolean wsCoreRefOk    = false
        private integer wsCoreArgBase  = 0
        private integer wsCoreArgGame  = 0
        private integer wsCoreArgPid   = 0
    endglobals

    function WS_Core_RefW_0 takes nothing returns nothing
        local integer g = wsCoreArgGame
        if ReadRealMemory(g + 0x993DC) != -0x43B2EFF1 then
            set wsCoreFailRva = 0x993DC
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99434) != -0xCF7137D then
            set wsCoreFailRva = 0x99434
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99438) != 0x2444110F then
            set wsCoreFailRva = 0x99438
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x9943C) != 0x100FF304 then
            set wsCoreFailRva = 0x9943C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99440) != 0x110FF306 then
            set wsCoreFailRva = 0x99440
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99444) != 0x52FF2404 then
            set wsCoreFailRva = 0x99444
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99448) != -0x74F874D4 then
            set wsCoreFailRva = 0x99448
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x9944C) != 0x3050FFCF then
            set wsCoreFailRva = 0x9944C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99450) != -0x3074F875 then
            set wsCoreFailRva = 0x99450
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99454) != 0xF3450FF then
            set wsCoreFailRva = 0x99454
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x99458) != 0x10 then
            set wsCoreFailRva = 0x99458
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x99459) != 0x4D then
            set wsCoreFailRva = 0x99459
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x9945A) != 0xBC then
            set wsCoreFailRva = 0x9945A
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x995AB) != 0xCC7D83 then
            set wsCoreFailRva = 0x995AB
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x99820) != 0x500C4E8B then
            set wsCoreFailRva = 0x99820
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x99829) != 0x85 then
            set wsCoreFailRva = 0x99829
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x9982A) != 0xC0 then
            set wsCoreFailRva = 0x9982A
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x9BB50) != 0xC3 then
            set wsCoreFailRva = 0x9BB50
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA1F80) != 0x56EC8B55 then
            set wsCoreFailRva = 0xA1F80
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA1F84) != 0x468BF18B then
            set wsCoreFailRva = 0xA1F84
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA1F88) != -0x7C3774F4 then
            set wsCoreFailRva = 0xA1F88
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA1F8C) != 0x8A801E1 then
            set wsCoreFailRva = 0xA1F8C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA20F0) != -0x7C1374AB then
            set wsCoreFailRva = 0xA20F0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA20F4) != -0x74A9EF14 then
            set wsCoreFailRva = 0xA20F4
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA20F8) != 0xC468BF1 then
            set wsCoreFailRva = 0xA20F8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA20FC) != -0x1E7C3775 then
            set wsCoreFailRva = 0xA20FC
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA2100) != 0x1 then
            set wsCoreFailRva = 0xA2100
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA2101) != 0xA8 then
            set wsCoreFailRva = 0xA2101
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA2102) != 0x8 then
            set wsCoreFailRva = 0xA2102
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA36E1) != 0x8B then
            set wsCoreFailRva = 0xA36E1
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA36E2) != 0xCF then
            set wsCoreFailRva = 0xA36E2
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA36E8) != 0x8B then
            set wsCoreFailRva = 0xA36E8
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xA36E9) != 0xCF then
            set wsCoreFailRva = 0xA36E9
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA3750) != -0x3E7EFF96 then
            set wsCoreFailRva = 0xA3750
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA3754) != 0xB4 then
            set wsCoreFailRva = 0xA3754
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA3758) != 0x19ED3E8 then
            set wsCoreFailRva = 0xA3758
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xA375C) != 0x4C200 then
            set wsCoreFailRva = 0xA375C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xB3246) != 0x5100FF3 then
            set wsCoreFailRva = 0xB3246
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xB324A) != 0xBB9E04 + g then
            set wsCoreFailRva = 0xB324A
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xB3C46) != 0x5100FF3 then
            set wsCoreFailRva = 0xB3C46
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xB3C4A) != 0xBB9E04 + g then
            set wsCoreFailRva = 0xB3C4A
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xB3E66) != 0x5100FF3 then
            set wsCoreFailRva = 0xB3E66
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xB3E6A) != 0xBB9E04 + g then
            set wsCoreFailRva = 0xB3E6A
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xB9B80) != 0xC2 then
            set wsCoreFailRva = 0xB9B80
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xB9B81) != 0x4 then
            set wsCoreFailRva = 0xB9B81
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xB9B82) != 0x0 then
            set wsCoreFailRva = 0xB9B82
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBA1B0) != -0x6376D0F1 then
            set wsCoreFailRva = 0xBA1B0
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBA1B4) != 0x0 then
            set wsCoreFailRva = 0xBA1B4
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBA1B5) != 0x0 then
            set wsCoreFailRva = 0xBA1B5
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBA1B6) != 0x0 then
            set wsCoreFailRva = 0xBA1B6
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBC8E4) != 0x8D then
            set wsCoreFailRva = 0xBC8E4
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBC8E5) != 0x4E then
            set wsCoreFailRva = 0xBC8E5
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBC8E6) != 0x44 then
            set wsCoreFailRva = 0xBC8E6
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBC8EC) != 0x89 then
            set wsCoreFailRva = 0xBC8EC
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBC8ED) != 0x7E then
            set wsCoreFailRva = 0xBC8ED
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBC8EE) != 0x64 then
            set wsCoreFailRva = 0xBC8EE
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD460) != -0x7C1374AB then
            set wsCoreFailRva = 0xBD460
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD464) != 0x74005479 then
            set wsCoreFailRva = 0xBD464
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD468) != 0x8458B35 then
            set wsCoreFailRva = 0xBD468
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD46C) != 0x8100FF3 then
            set wsCoreFailRva = 0xBD46C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD470) != 0x48492F0F then
            set wsCoreFailRva = 0xBD470
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD474) != 0xFF32872 then
            set wsCoreFailRva = 0xBD474
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD478) != 0xF504110 then
            set wsCoreFailRva = 0xBD478
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD47C) != 0x1E72C12F then
            set wsCoreFailRva = 0xBD47C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD480) != 0x48100FF3 then
            set wsCoreFailRva = 0xBD480
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD484) != 0x492F0F04 then
            set wsCoreFailRva = 0xBD484
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD488) != -0xCEC8DBC then
            set wsCoreFailRva = 0xBD488
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD48C) != 0x4C41100F then
            set wsCoreFailRva = 0xBD48C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD490) != 0x72C12F0F then
            set wsCoreFailRva = 0xBD490
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD494) != 0x1B809 then
            set wsCoreFailRva = 0xBD494
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD498) != -0x3DA30000 then
            set wsCoreFailRva = 0xBD498
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD49C) != -0x3FCCFFFC then
            set wsCoreFailRva = 0xBD49C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD4A0) != 0x4C25D then
            set wsCoreFailRva = 0xBD4A0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD630) != -0x7C1374AB then
            set wsCoreFailRva = 0xBD630
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD634) != 0x5600087D then
            set wsCoreFailRva = 0xBD634
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD638) != 0x974F18B then
            set wsCoreFailRva = 0xBD638
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD63C) != 0x50FF068B then
            set wsCoreFailRva = 0xBD63C
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBD6B0) != 0x8B then
            set wsCoreFailRva = 0xBD6B0
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBD6B1) != 0xD then
            set wsCoreFailRva = 0xBD6B1
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD6B2) != 0xB66420 + g then
            set wsCoreFailRva = 0xBD6B2
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD6B6) != 0x77EC985 then
            set wsCoreFailRva = 0xBD6B6
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD6BA) != -0x43E18 then
            set wsCoreFailRva = 0xBD6BA
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBD6BE) != 0xFF then
            set wsCoreFailRva = 0xBD6BE
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBD6BF) != 0xEB then
            set wsCoreFailRva = 0xBD6BF
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD8A0) != 0x53EC8B55 then
            set wsCoreFailRva = 0xBD8A0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD8A4) != 0x56085D8B then
            set wsCoreFailRva = 0xBD8A4
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD8A8) != -0x740674A9 then
            set wsCoreFailRva = 0xBD8A8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBD8AC) != -0x7AF7608C then
            set wsCoreFailRva = 0xBD8AC
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBEF86) != -0x74F78A01 then
            set wsCoreFailRva = 0xBEF86
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBEF8A) != 0xCE then
            set wsCoreFailRva = 0xBEF8A
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xBEF90) != 0x4C25D5E then
            set wsCoreFailRva = 0xBEF90
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xBEF94) != 0x0 then
            set wsCoreFailRva = 0xBEF94
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xC150A) != -0xE74F783 then
            set wsCoreFailRva = 0xC150A
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xC150E) != 0x85 then
            set wsCoreFailRva = 0xC150E
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xC150F) != 0xFF then
            set wsCoreFailRva = 0xC150F
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xC981E) != 0xF7 then
            set wsCoreFailRva = 0xC981E
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xC981F) != 0xD8 then
            set wsCoreFailRva = 0xC981F
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xC9882) != 0x458D006A then
            set wsCoreFailRva = 0xC9882
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xC9886) != 0xF4 then
            set wsCoreFailRva = 0xC9886
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xCF410) != 0x132AE852 then
            set wsCoreFailRva = 0xCF410
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xCF414) != 0x1 then
            set wsCoreFailRva = 0xCF414
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xCF415) != 0x0 then
            set wsCoreFailRva = 0xCF415
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xCF416) != 0xC3 then
            set wsCoreFailRva = 0xCF416
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0380) != -0x7A1374AB then
            set wsCoreFailRva = 0xD0380
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0384) != -0x26F88B37 then
            set wsCoreFailRva = 0xD0384
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0388) != -0x3DA2F7BB then
            set wsCoreFailRva = 0xD0388
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD038C) != 0x4 then
            set wsCoreFailRva = 0xD038C
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD038D) != 0x0 then
            set wsCoreFailRva = 0xD038D
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD038E) != 0xA1 then
            set wsCoreFailRva = 0xD038E
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD038F) != 0xBBD354 + g then
            set wsCoreFailRva = 0xD038F
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0393) != 0x6E0F6651 then
            set wsCoreFailRva = 0xD0393
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0397) != -0x19F00C40 then
            set wsCoreFailRva = 0xD0397
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD039B) != 0x1FE8C1C0 then
            set wsCoreFailRva = 0xD039B
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD039F) != 0x4580FF2 then
            set wsCoreFailRva = 0xD039F
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD03A3) != 0xC5 then
            set wsCoreFailRva = 0xD03A3
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03A4) != 0x9517C0 + g then
            set wsCoreFailRva = 0xD03A4
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03A8) != -0x3FA5F09A then
            set wsCoreFailRva = 0xD03A8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03AC) != 0x45590FF3 then
            set wsCoreFailRva = 0xD03AC
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03B0) != 0x110FF308 then
            set wsCoreFailRva = 0xD03B0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03B4) != 0xFF30845 then
            set wsCoreFailRva = 0xD03B4
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03B8) != -0x17DBFBEF then
            set wsCoreFailRva = 0xD03B8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03BC) != 0x70 then
            set wsCoreFailRva = 0xD03BC
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD03C0) != 0xD8 then
            set wsCoreFailRva = 0xD03C0
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD03C1) != 0xD then
            set wsCoreFailRva = 0xD03C1
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03C2) != 0x950D88 + g then
            set wsCoreFailRva = 0xD03C2
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03C6) != -0x26F7BA28 then
            set wsCoreFailRva = 0xD03C6
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03CA) != 0xFF3085D then
            set wsCoreFailRva = 0xD03CA
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03CE) != -0x76F7BAD4 then
            set wsCoreFailRva = 0xD03CE
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03D2) != 0x45DB0845 then
            set wsCoreFailRva = 0xD03D2
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03D6) != 0x85DD908 then
            set wsCoreFailRva = 0xD03D6
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD03DA) != 0x5D0845D9 then
            set wsCoreFailRva = 0xD03DA
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD03DE) != 0xC2 then
            set wsCoreFailRva = 0xD03DE
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD03DF) != 0x4 then
            set wsCoreFailRva = 0xD03DF
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD03E0) != 0x0 then
            set wsCoreFailRva = 0xD03E0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0430) != 0xFEC8B55 then
            set wsCoreFailRva = 0xD0430
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0434) != 0x2F0FC057 then
            set wsCoreFailRva = 0xD0434
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0438) != 0x45C70845 then
            set wsCoreFailRva = 0xD0438
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD043C) != -0x7FFFFFF8 then
            set wsCoreFailRva = 0xD043C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0440) != -0x38F88841 then
            set wsCoreFailRva = 0xD0440
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0444) != 0x845 then
            set wsCoreFailRva = 0xD0444
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD0448) != 0x45D93F80 then
            set wsCoreFailRva = 0xD0448
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD044C) != 0x4C25D08 then
            set wsCoreFailRva = 0xD044C
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD0450) != 0x0 then
            set wsCoreFailRva = 0xD0450
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31D6) != 0x100FF351 then
            set wsCoreFailRva = 0xD31D6
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31DA) != 0xFF30C45 then
            set wsCoreFailRva = 0xD31DA
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31DE) != -0x74A93FA7 then
            set wsCoreFailRva = 0xD31DE
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31E2) != 0x580FF3F1 then
            set wsCoreFailRva = 0xD31E2
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD31E6) != 0x5 then
            set wsCoreFailRva = 0xD31E6
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31E7) != 0x950D8C + g then
            set wsCoreFailRva = 0xD31E7
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31EB) != -0x3FA5F00D then
            set wsCoreFailRva = 0xD31EB
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31EF) != 0x69ED86E8 then
            set wsCoreFailRva = 0xD31EF
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31F3) != 0x100FF300 then
            set wsCoreFailRva = 0xD31F3
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD31F7) != 0xD then
            set wsCoreFailRva = 0xD31F7
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31F8) != 0x950D8C + g then
            set wsCoreFailRva = 0xD31F8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD31FC) != -0x3FA5F00E then
            set wsCoreFailRva = 0xD31FC
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3200) != -0x37A1F00D then
            set wsCoreFailRva = 0xD3200
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3204) != 0x4D590FF3 then
            set wsCoreFailRva = 0xD3204
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3208) != 0x590FF308 then
            set wsCoreFailRva = 0xD3208
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD320C) != 0xD then
            set wsCoreFailRva = 0xD320C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD320D) != 0x950D88 + g then
            set wsCoreFailRva = 0xD320D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3211) != -0x173EA5F1 then
            set wsCoreFailRva = 0xD3211
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3215) != 0x69ED67 then
            set wsCoreFailRva = 0xD3215
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3219) != 0x5D100FF3 then
            set wsCoreFailRva = 0xD3219
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD321D) != -0x2DA8F0F0 then
            set wsCoreFailRva = 0xD321D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3221) != -0x2FA5F00E then
            set wsCoreFailRva = 0xD3221
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3225) != 0x1046C7 then
            set wsCoreFailRva = 0xD3225
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3229) != -0x39000000 then
            set wsCoreFailRva = 0xD3229
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD322D) != 0x2046 then
            set wsCoreFailRva = 0xD322D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3231) != 0x46C70000 then
            set wsCoreFailRva = 0xD3231
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3235) != 0x30 then
            set wsCoreFailRva = 0xD3235
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3239) != 0x446C700 then
            set wsCoreFailRva = 0xD3239
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD323D) != 0 then
            set wsCoreFailRva = 0xD323D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3241) != -0x383CD7F1 then
            set wsCoreFailRva = 0xD3241
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3245) != 0x2446 then
            set wsCoreFailRva = 0xD3245
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3249) != 0xFF30000 then
            set wsCoreFailRva = 0xD3249
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD324D) != 0x46C7D359 then
            set wsCoreFailRva = 0xD324D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3251) != 0x34 then
            set wsCoreFailRva = 0xD3251
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3255) != 0x846C700 then
            set wsCoreFailRva = 0xD3255
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3259) != 0 then
            set wsCoreFailRva = 0xD3259
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD325D) != 0x1846C7 then
            set wsCoreFailRva = 0xD325D
            set wsCoreRefOk = false
            return
        endif
    endfunction

    function WS_Core_RefW_1 takes nothing returns nothing
        local integer g = wsCoreArgGame
        if ReadRealMemory(g + 0xD3261) != 0xF000000 then
            set wsCoreFailRva = 0xD3261
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3265) != 0x46C7CA28 then
            set wsCoreFailRva = 0xD3265
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3269) != 0xC then
            set wsCoreFailRva = 0xD3269
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD326D) != 0x590FF300 then
            set wsCoreFailRva = 0xD326D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3271) != 0x46C70C4D then
            set wsCoreFailRva = 0xD3271
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3275) != 0x1C then
            set wsCoreFailRva = 0xD3275
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3279) != 0x2C46C700 then
            set wsCoreFailRva = 0xD3279
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD327D) != 0x3F800000 then
            set wsCoreFailRva = 0xD327D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3281) != 0x3C46C7 then
            set wsCoreFailRva = 0xD3281
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3285) != -0xD000000 then
            set wsCoreFailRva = 0xD3285
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3289) != -0xC3EA1F1 then
            set wsCoreFailRva = 0xD3289
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD328D) != 0xF06110F then
            set wsCoreFailRva = 0xD328D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3291) != 0xFF3C328 then
            set wsCoreFailRva = 0xD3291
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3295) != 0xFF3C25E then
            set wsCoreFailRva = 0xD3295
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD3299) != -0xCEBAAF0 then
            set wsCoreFailRva = 0xD3299
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD329D) != 0x1446110F then
            set wsCoreFailRva = 0xD329D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32A1) != 0xFCA280F then
            set wsCoreFailRva = 0xD32A1
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32A5) != 0xFF3C328 then
            set wsCoreFailRva = 0xD32A5
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32A9) != 0xFF3CB5C then
            set wsCoreFailRva = 0xD32A9
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32AD) != 0xFF3C258 then
            set wsCoreFailRva = 0xD32AD
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD32B1) != 0x59 then
            set wsCoreFailRva = 0xD32B1
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD32B2) != 0x15 then
            set wsCoreFailRva = 0xD32B2
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32B3) != 0x95D54C + g then
            set wsCoreFailRva = 0xD32B3
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32B7) != -0x2CA6F00D then
            set wsCoreFailRva = 0xD32B7
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32BB) != -0x3EA1F00D then
            set wsCoreFailRva = 0xD32BB
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32BF) != -0x2EA1F00D then
            set wsCoreFailRva = 0xD32BF
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32C3) != 0x46110FF3 then
            set wsCoreFailRva = 0xD32C3
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32C7) != 0x110FF328 then
            set wsCoreFailRva = 0xD32C7
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32CB) != -0x74A1C7AA then
            set wsCoreFailRva = 0xD32CB
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD32CF) != 0x10C25DE5 then
            set wsCoreFailRva = 0xD32CF
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD32D3) != 0x0 then
            set wsCoreFailRva = 0xD32D3
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD6E6E) != 0x474DE8 then
            set wsCoreFailRva = 0xD6E6E
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xD6E72) != -0xBAA7500 then
            set wsCoreFailRva = 0xD6E72
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD6E76) != 0x3B then
            set wsCoreFailRva = 0xD6E76
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD6E77) != 0xD6 then
            set wsCoreFailRva = 0xD6E77
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD8019) != 0xD9 then
            set wsCoreFailRva = 0xD8019
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD801A) != 0x5D then
            set wsCoreFailRva = 0xD801A
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xD801B) != 0xC8 then
            set wsCoreFailRva = 0xD801B
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xDB61A) != 0x45110FF3 then
            set wsCoreFailRva = 0xDB61A
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xDB61E) != 0xF4 then
            set wsCoreFailRva = 0xDB61E
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xDB8AD) != -0x3F91F09A then
            set wsCoreFailRva = 0xDB8AD
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3980) != -0xC1374AB then
            set wsCoreFailRva = 0xE3980
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3984) != 0x1C45100F then
            set wsCoreFailRva = 0xE3984
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3988) != -0x74E7137D then
            set wsCoreFailRva = 0xE3988
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE398C) != 0xD then
            set wsCoreFailRva = 0xE398C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE398D) != 0xBC5420 + g then
            set wsCoreFailRva = 0xE398D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE39CF) != 0x5D4850FF then
            set wsCoreFailRva = 0xE39CF
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE39D3) != 0xC2 then
            set wsCoreFailRva = 0xE39D3
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE39D4) != 0x18 then
            set wsCoreFailRva = 0xE39D4
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE39D5) != 0x0 then
            set wsCoreFailRva = 0xE39D5
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3AB0) != -0x1374AB then
            set wsCoreFailRva = 0xE3AB0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3AB4) != 0x75FF1475 then
            set wsCoreFailRva = 0xE3AB4
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3AB8) != 0xC75FF10 then
            set wsCoreFailRva = 0xE3AB8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3ABC) != 0x520875FF then
            set wsCoreFailRva = 0xE3ABC
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE3AC0) != 0x51 then
            set wsCoreFailRva = 0xE3AC0
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE3AC1) != 0x8B then
            set wsCoreFailRva = 0xE3AC1
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE3AC2) != 0xD then
            set wsCoreFailRva = 0xE3AC2
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3AC3) != 0xBC5420 + g then
            set wsCoreFailRva = 0xE3AC3
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3AC7) != 0x38A4E8 then
            set wsCoreFailRva = 0xE3AC7
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0xE3ACB) != 0x10C25D00 then
            set wsCoreFailRva = 0xE3ACB
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0xE3ACF) != 0x0 then
            set wsCoreFailRva = 0xE3ACF
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x17F6CE) != 0x5DE58B5E then
            set wsCoreFailRva = 0x17F6CE
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x17F6D2) != 0xC3 then
            set wsCoreFailRva = 0x17F6D2
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x19026E) != 0x4C110FF3 then
            set wsCoreFailRva = 0x19026E
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x190272) != 0x24 then
            set wsCoreFailRva = 0x190272
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x190273) != 0x4 then
            set wsCoreFailRva = 0x190273
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x2C2D4D) != 0x1909E8D then
            set wsCoreFailRva = 0x2C2D4D
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x2C2D51) != 0x0 then
            set wsCoreFailRva = 0x2C2D51
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x2C2D52) != 0x0 then
            set wsCoreFailRva = 0x2C2D52
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x2C2FC3) != 0x194BE89 then
            set wsCoreFailRva = 0x2C2FC3
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x2C2FC7) != 0x0 then
            set wsCoreFailRva = 0x2C2FC7
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x2C2FC8) != 0x0 then
            set wsCoreFailRva = 0x2C2FC8
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x2C309D) != 0x198BE89 then
            set wsCoreFailRva = 0x2C309D
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x2C30A1) != 0x0 then
            set wsCoreFailRva = 0x2C30A1
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x2C30A2) != 0x0 then
            set wsCoreFailRva = 0x2C30A2
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3469A9) != 0x6A then
            set wsCoreFailRva = 0x3469A9
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3469AA) != 0x0 then
            set wsCoreFailRva = 0x3469AA
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x3591CF) != 0x24542F0F then
            set wsCoreFailRva = 0x3591CF
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3591D3) != 0x4C then
            set wsCoreFailRva = 0x3591D3
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x374E65) != 0x68 then
            set wsCoreFailRva = 0x374E65
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x374E66) != 0x8DC3E9 + g then
            set wsCoreFailRva = 0x374E66
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x374E6A) != 0xA164 then
            set wsCoreFailRva = 0x374E6A
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x374E6E) != -0x7CB00000 then
            set wsCoreFailRva = 0x374E6E
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x374E72) != 0x565310EC then
            set wsCoreFailRva = 0x374E72
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x374E76) != 0x57 then
            set wsCoreFailRva = 0x374E76
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x374E77) != 0xA1 then
            set wsCoreFailRva = 0x374E77
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x374E78) != 0xB6A774 + g then
            set wsCoreFailRva = 0x374E78
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x374E7C) != -0x72AF3ACD then
            set wsCoreFailRva = 0x374E7C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x380D35) != -0x7CEFBE75 then
            set wsCoreFailRva = 0x380D35
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x380D39) != 0xC8 then
            set wsCoreFailRva = 0x380D39
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x380D3B) != 0x9 then
            set wsCoreFailRva = 0x380D3B
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x380D3C) != 0x41 then
            set wsCoreFailRva = 0x380D3C
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x380D3D) != 0xC then
            set wsCoreFailRva = 0x380D3D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E79) != -0x383174AF then
            set wsCoreFailRva = 0x384E79
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E7D) != 0xA3D2404 then
            set wsCoreFailRva = 0x384E7D
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E81) != -0x2717C1A9 then
            set wsCoreFailRva = 0x384E81
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E85) != 0x51FFD38A then
            set wsCoreFailRva = 0x384E85
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E89) != 0x12C8E8B then
            set wsCoreFailRva = 0x384E89
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x384E8D) != 0x0 then
            set wsCoreFailRva = 0x384E8D
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x384E8E) != 0x0 then
            set wsCoreFailRva = 0x384E8E
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E96) != -0x2C753A18 then
            set wsCoreFailRva = 0x384E96
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E9A) != -0x7174AE01 then
            set wsCoreFailRva = 0x384E9A
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384E9E) != 0x180 then
            set wsCoreFailRva = 0x384E9E
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x384EA9) != -0x2C754D18 then
            set wsCoreFailRva = 0x384EA9
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x384EAD) != 0xFF then
            set wsCoreFailRva = 0x384EAD
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3A4027) != 0x8B then
            set wsCoreFailRva = 0x3A4027
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3A4028) != 0xF1 then
            set wsCoreFailRva = 0x3A4028
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3A402E) != 0x85 then
            set wsCoreFailRva = 0x3A402E
            set wsCoreRefOk = false
            return
        endif
        if ReadByte(g + 0x3A402F) != 0xC0 then
            set wsCoreFailRva = 0x3A402F
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x3BC5C7) != 0x5100FF3 then
            set wsCoreFailRva = 0x3BC5C7
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x3BC988) != 0xD100FF3 then
            set wsCoreFailRva = 0x3BC988
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x877A41) != 0x5124468B then
            set wsCoreFailRva = 0x877A41
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x95A8D0) != 0xA3680 + g then
            set wsCoreFailRva = 0x95A8D0
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x97C41C) != 0x99210 + g then
            set wsCoreFailRva = 0x97C41C
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x97C424) != 0x2D8110 + g then
            set wsCoreFailRva = 0x97C424
            set wsCoreRefOk = false
            return
        endif
        if ReadRealMemory(g + 0x97C428) != 0x2D7E50 + g then
            set wsCoreFailRva = 0x97C428
            set wsCoreRefOk = false
            return
        endif
    endfunction

    function WS_Core_EmitW_0 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x100, 0x380D3A)
        call WriteRealMemory(b + 0x104, 0x1)
        call WriteRealMemory(b + 0x108, 0x2)
        call WriteRealMemory(b + 0x110, 0x42)
        call WriteRealMemory(b + 0x120, 0xBA1A9)
        call WriteRealMemory(b + 0x124, 0x7)
        call WriteRealMemory(b + 0x128, -0xCF7BA75)
        call WriteRealMemory(b + 0x12C, 0x8100F)
        call WriteRealMemory(b + 0x130, 0xE9)
        call WriteRealMemory(b + 0x134, 0x909000)
        call WriteRealMemory(b + 0x140, 0x99824)
        call WriteRealMemory(b + 0x144, 0x5)
        call WriteRealMemory(b + 0x148, -0x14818)
        call WriteRealMemory(b + 0x14C, 0xFF)
        call WriteRealMemory(b + 0x150, 0xE8)
        call WriteRealMemory(b + 0x160, 0xA22E8)
        call WriteRealMemory(b + 0x164, 0x5)
        call WriteRealMemory(b + 0x168, 0x1B173E8)
        call WriteRealMemory(b + 0x170, 0xE8)
        call WriteRealMemory(b + 0x180, 0xD6AE1)
        call WriteRealMemory(b + 0x184, 0x5)
        call WriteRealMemory(b + 0x188, 0x46100FF3)
        call WriteRealMemory(b + 0x18C, 0x78)
        call WriteRealMemory(b + 0x190, 0xE9)
        call WriteRealMemory(b + 0x1A0, 0xDBB48)
        call WriteRealMemory(b + 0x1A4, 0x5)
        call WriteRealMemory(b + 0x1A8, 0xA1)
        call WriteRealMemory(b + 0x1B0, 0xE8)
        call WriteRealMemory(b + 0x1C0, 0xDB615)
        call WriteRealMemory(b + 0x1C4, 0x5)
        call WriteRealMemory(b + 0x1C8, 0xA1)
        call WriteRealMemory(b + 0x1D0, 0xE8)
        call WriteRealMemory(b + 0x1E0, 0x3A2EBF)
        call WriteRealMemory(b + 0x1E4, 0x8)
        call WriteRealMemory(b + 0x1E8, -0x61EFF00D)
        call WriteRealMemory(b + 0x1EC, 0x738)
        call WriteRealMemory(b + 0x1F0, 0xE9)
        call WriteRealMemory(b + 0x1F4, -0x6F6F7000)
        call WriteRealMemory(b + 0x200, 0x3A2F0B)
        call WriteRealMemory(b + 0x204, 0x8)
        call WriteRealMemory(b + 0x208, -0x61A7F00D)
        call WriteRealMemory(b + 0x20C, 0x748)
        call WriteRealMemory(b + 0x210, 0xE9)
        call WriteRealMemory(b + 0x214, -0x6F6F7000)
        call WriteRealMemory(b + 0x220, 0x3A301B)
        call WriteRealMemory(b + 0x224, 0x8)
        call WriteRealMemory(b + 0x228, -0x79EFF00D)
        call WriteRealMemory(b + 0x22C, 0x72C)
        call WriteRealMemory(b + 0x230, 0xE9)
        call WriteRealMemory(b + 0x234, -0x6F6F7000)
        call WriteRealMemory(b + 0x240, 0x3A3073)
        call WriteRealMemory(b + 0x244, 0x8)
        call WriteRealMemory(b + 0x248, -0x61A7F00D)
        call WriteRealMemory(b + 0x24C, 0x748)
        call WriteRealMemory(b + 0x250, 0xE9)
        call WriteRealMemory(b + 0x254, -0x6F6F7000)
        call WriteRealMemory(b + 0x260, 0xBC8E7)
        call WriteRealMemory(b + 0x264, 0x5)
        call WriteRealMemory(b + 0x268, -0x64CDB18)
        call WriteRealMemory(b + 0x26C, 0xFF)
        call WriteRealMemory(b + 0x270, 0xE8)
        call WriteRealMemory(b + 0x280, 0xA36E3)
        call WriteRealMemory(b + 0x284, 0x5)
        call WriteRealMemory(b + 0x288, -0xF6718)
        call WriteRealMemory(b + 0x28C, 0xFF)
        call WriteRealMemory(b + 0x290, 0xE8)
        call WriteRealMemory(b + 0x2A0, 0x3A4029)
        call WriteRealMemory(b + 0x2A4, 0x5)
        call WriteRealMemory(b + 0x2A8, -0x3026BD18)
        call WriteRealMemory(b + 0x2AC, 0xFF)
        call WriteRealMemory(b + 0x2B0, 0xE8)
        call WriteRealMemory(b + 0x2C0, 0xBEF8B)
        call WriteRealMemory(b + 0x2C4, 0x5)
        call WriteRealMemory(b + 0x2C8, -0x1B9DF18)
        call WriteRealMemory(b + 0x2CC, 0xFF)
        call WriteRealMemory(b + 0x2D0, 0xE8)
        call WriteRealMemory(b + 0x2E0, 0x3685C5)
        call WriteRealMemory(b + 0x2E4, 0x5)
        call WriteRealMemory(b + 0x2E8, -0x21C4918)
        call WriteRealMemory(b + 0x2EC, 0xFF)
        call WriteRealMemory(b + 0x2F0, 0xE8)
        call WriteRealMemory(b + 0x300, 0x3469AB)
        call WriteRealMemory(b + 0x304, 0x5)
        call WriteRealMemory(b + 0x308, -0x1B684F18)
        call WriteRealMemory(b + 0x30C, 0xFF)
        call WriteRealMemory(b + 0x310, 0xE8)
        call WriteRealMemory(b + 0x320, 0x190266)
        call WriteRealMemory(b + 0x324, 0x8)
        call WriteRealMemory(b + 0x328, -0x79EFF00D)
        call WriteRealMemory(b + 0x32C, 0x114)
        call WriteRealMemory(b + 0x330, 0xE9)
        call WriteRealMemory(b + 0x334, -0x6F6F7000)
        call WriteRealMemory(b + 0x340, 0x3591C9)
        call WriteRealMemory(b + 0x344, 0x6)
        call WriteRealMemory(b + 0x348, 0x54100FF3)
        call WriteRealMemory(b + 0x34C, 0x3824)
        call WriteRealMemory(b + 0x350, 0xE9)
        call WriteRealMemory(b + 0x354, 0x9000)
        call WriteRealMemory(b + 0x360, 0xA1A55)
        call WriteRealMemory(b + 0x364, 0x5)
        call WriteRealMemory(b + 0x368, 0xD26E8)
        call WriteRealMemory(b + 0x370, 0xE8)
        call WriteRealMemory(b + 0x380, 0x378181)
        call WriteRealMemory(b + 0x384, 0x6)
        call WriteRealMemory(b + 0x388, 0xF0C468B)
        call WriteRealMemory(b + 0x38C, 0xC957)
        call WriteRealMemory(b + 0x390, 0xE9)
        call WriteRealMemory(b + 0x394, 0x9000)
        call WriteRealMemory(b + 0x3A0, 0x3ABC9A)
        call WriteRealMemory(b + 0x3A4, 0x7)
        call WriteRealMemory(b + 0x3A8, -0x3174F975)
        call WriteRealMemory(b + 0x3AC, 0x1C408B)
        call WriteRealMemory(b + 0x3B0, 0xE9)
        call WriteRealMemory(b + 0x3B4, 0x909000)
        call WriteRealMemory(b + 0x3C0, 0x3BC5CB)
        call WriteRealMemory(b + 0x3C4, 0x4)
        call WriteRealMemory(b + 0x3E0, 0x3BC98C)
        call WriteRealMemory(b + 0x3E4, 0x4)
        call WriteRealMemory(b + 0x400, 0x384E8F)
        call WriteRealMemory(b + 0x404, 0x7)
        call WriteRealMemory(b + 0x408, 0x3D2404C7)
        call WriteRealMemory(b + 0x40C, 0x3E570A)
        call WriteRealMemory(b + 0x410, 0x292404C7)
        call WriteRealMemory(b + 0x414, 0x3E8F5C)
        call WriteRealMemory(b + 0x420, 0x384EA2)
        call WriteRealMemory(b + 0x424, 0x7)
        call WriteRealMemory(b + 0x428, 0x3D2404C7)
        call WriteRealMemory(b + 0x42C, 0x3E570A)
        call WriteRealMemory(b + 0x430, 0x292404C7)
        call WriteRealMemory(b + 0x434, 0x3E8F5C)
        call WriteRealMemory(b + 0x440, 0x34B340)
        call WriteRealMemory(b + 0x444, 0x5)
        call WriteRealMemory(b + 0x448, -0x28DAA418)
        call WriteRealMemory(b + 0x44C, 0xFF)
        call WriteRealMemory(b + 0x450, 0xE9)
        call WriteRealMemory(b + 0x460, 0x34AD22)
        call WriteRealMemory(b + 0x464, 0x5)
        call WriteRealMemory(b + 0x468, -0x28D48618)
        call WriteRealMemory(b + 0x46C, 0xFF)
        call WriteRealMemory(b + 0x470, 0xE9)
        call WriteRealMemory(b + 0x480, 0x9BCE6)
        call WriteRealMemory(b + 0x484, 0x6)
        call WriteRealMemory(b + 0x488, -0xA9FE75)
        call WriteRealMemory(b + 0x48C, 0x3C50)
        call WriteRealMemory(b + 0x490, 0xE9)
        call WriteRealMemory(b + 0x494, 0x9000)
        call WriteRealMemory(b + 0x4A0, 0x98C4A0)
        call WriteRealMemory(b + 0x4A4, 0x4)
        call WriteRealMemory(b + 0x4C0, 0x990F0C)
        call WriteRealMemory(b + 0x4C4, 0x4)
        call WriteRealMemory(b + 0x4E0, 0xC987D)
        call WriteRealMemory(b + 0x4E4, 0x5)
        call WriteRealMemory(b + 0x4E8, -0x724B118)
        call WriteRealMemory(b + 0x4EC, 0xFF)
        call WriteRealMemory(b + 0x4F0, 0xE8)
        call WriteRealMemory(b + 0x500, 0xC9819)
        call WriteRealMemory(b + 0x504, 0x5)
        call WriteRealMemory(b + 0x508, -0x2619D18)
        call WriteRealMemory(b + 0x50C, 0xFF)
        call WriteRealMemory(b + 0x510, 0xE8)
        call WriteRealMemory(b + 0x520, 0xAB22F)
        call WriteRealMemory(b + 0x524, 0x5)
        call WriteRealMemory(b + 0x528, 0x40100FF3)
        call WriteRealMemory(b + 0x52C, 0x24)
        call WriteRealMemory(b + 0x530, 0xE8)
        call WriteRealMemory(b + 0x540, 0xAB297)
        call WriteRealMemory(b + 0x544, 0x5)
        call WriteRealMemory(b + 0x548, 0x42100FF3)
        call WriteRealMemory(b + 0x54C, 0x24)
        call WriteRealMemory(b + 0x550, 0xE8)
        call WriteRealMemory(b + 0x560, 0xBE3E6)
        call WriteRealMemory(b + 0x564, 0x5)
        call WriteRealMemory(b + 0x568, 0x42100FF3)
        call WriteRealMemory(b + 0x56C, 0x24)
        call WriteRealMemory(b + 0x570, 0xE8)
        call WriteRealMemory(b + 0x580, 0xAF365)
        call WriteRealMemory(b + 0x584, 0x5)
        call WriteRealMemory(b + 0x588, 0x1C56E8)
        call WriteRealMemory(b + 0x590, 0xE8)
        call WriteRealMemory(b + 0x5A0, 0xDB8A8)
        call WriteRealMemory(b + 0x5A4, 0x5)
        call WriteRealMemory(b + 0x5A8, 0xA1)
        call WriteRealMemory(b + 0x5B0, 0xE8)
        call WriteRealMemory(b + 0x5C0, 0xD8014)
        call WriteRealMemory(b + 0x5C4, 0x5)
        call WriteRealMemory(b + 0x5C8, -0x7C9818)
        call WriteRealMemory(b + 0x5CC, 0xFF)
        call WriteRealMemory(b + 0x5D0, 0xE8)
        call WriteRealMemory(b + 0x5E0, 0x95A9F8)
        call WriteRealMemory(b + 0x5E4, 0x4)
        call WriteRealMemory(b + 0x600, 0x993D7)
        call WriteRealMemory(b + 0x604, 0x5)
        call WriteRealMemory(b + 0x608, 0x4A5A4E8)
        call WriteRealMemory(b + 0x610, 0xE8)
        call WriteRealMemory(b + 0x620, 0x995A6)
        call WriteRealMemory(b + 0x624, 0x5)
        call WriteRealMemory(b + 0x628, 0x4A3D5E8)
        call WriteRealMemory(b + 0x630, 0xE8)
        call WriteRealMemory(b + 0x640, 0xB3CA6)
        call WriteRealMemory(b + 0x644, 0x5)
    endfunction

    function WS_Core_EmitW_1 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x648, 0x97B5E8)
        call WriteRealMemory(b + 0x650, 0xE8)
        call WriteRealMemory(b + 0x660, 0xB3D10)
        call WriteRealMemory(b + 0x664, 0x5)
        call WriteRealMemory(b + 0x668, 0x974BE8)
        call WriteRealMemory(b + 0x670, 0xE8)
        call WriteRealMemory(b + 0x680, 0xB3D2D)
        call WriteRealMemory(b + 0x684, 0x5)
        call WriteRealMemory(b + 0x688, 0x972EE8)
        call WriteRealMemory(b + 0x690, 0xE8)
        call WriteRealMemory(b + 0x6A0, 0xB3EA2)
        call WriteRealMemory(b + 0x6A4, 0x5)
        call WriteRealMemory(b + 0x6A8, 0x95B9E8)
        call WriteRealMemory(b + 0x6B0, 0xE8)
        call WriteRealMemory(b + 0x6C0, 0xB3EBB)
        call WriteRealMemory(b + 0x6C4, 0x5)
        call WriteRealMemory(b + 0x6C8, 0x95A0E8)
        call WriteRealMemory(b + 0x6D0, 0xE8)
        call WriteRealMemory(b + 0x6E0, 0xB3EDD)
        call WriteRealMemory(b + 0x6E4, 0x5)
        call WriteRealMemory(b + 0x6E8, 0x957EE8)
        call WriteRealMemory(b + 0x6F0, 0xE8)
        call WriteRealMemory(b + 0x700, 0xB3283)
        call WriteRealMemory(b + 0x704, 0x5)
        call WriteRealMemory(b + 0x708, 0xA1D8E8)
        call WriteRealMemory(b + 0x710, 0xE8)
        call WriteRealMemory(b + 0x720, 0x9942F)
        call WriteRealMemory(b + 0x724, 0x5)
        call WriteRealMemory(b + 0x728, -0x3074E875)
        call WriteRealMemory(b + 0x72C, 0x50)
        call WriteRealMemory(b + 0x730, 0xE9)
        call WriteRealMemory(b + 0x1000, 0x3FAAAAAB)
        call WriteRealMemory(b + 0x1004, 0x3FAAAAAA)
        call WriteRealMemory(b + 0x1008, 0x3ECCCCCD)
        call WriteRealMemory(b + 0x100C, 0x3F000000)
        call WriteRealMemory(b + 0x1010, 0x3F4CCCCD)
        call WriteRealMemory(b + 0x1014, 0x3F19999A)
        call WriteRealMemory(b + 0x1018, 0x3F800000)
        call WriteRealMemory(b + 0x101C, 0x3DB851EC)
        call WriteRealMemory(b + 0x1020, 0x3DAF4F0E)
        call WriteRealMemory(b + 0x1024, 0x3E547AE1)
        call WriteRealMemory(b + 0x1028, 0x3CFAE148)
        call WriteRealMemory(b + 0x102C, 0x3EA44445)
        call WriteRealMemory(b + 0x1030, 0x3E88B439)
        call WriteRealMemory(b + 0x1034, 0x3E8F5C29)
        call WriteRealMemory(b + 0x2000, -0xCF7BA75)
        call WriteRealMemory(b + 0x2004, -0xF7EFF1)
        call WriteRealMemory(b + 0x2008, 0x5)
        call WriteRealMemory(b + 0x200C, 0x110FF300)
        call WriteRealMemory(b + 0x2010, 0xD)
        call WriteRealMemory(b + 0x2014, 0x158B5200)
        call WriteRealMemory(b + 0x201C, 0x537ED285)
        call WriteRealMemory(b + 0x2020, -0x2D91F09A)
        call WriteRealMemory(b + 0x2024, -0x742DA4F1)
        call WriteRealMemory(b + 0x2028, 0x15)
        call WriteRealMemory(b + 0x202C, 0x7ED28500)
        call WriteRealMemory(b + 0x2030, 0x6E0F6642)
        call WriteRealMemory(b + 0x2034, -0x24A4F026)
        call WriteRealMemory(b + 0x2038, 0x1D590FF3)
        call WriteRealMemory(b + 0x2040, 0x76D32F0F)
        call WriteRealMemory(b + 0x2044, 0x5E0FF32E)
        call WriteRealMemory(b + 0x2048, 0x110FF3D3)
        call WriteRealMemory(b + 0x204C, 0x15)
        call WriteRealMemory(b + 0x2050, 0x5C0FF300)
        call WriteRealMemory(b + 0x2054, 0xD)
        call WriteRealMemory(b + 0x2058, 0x590FF300)
        call WriteRealMemory(b + 0x205C, 0x580FF3CA)
        call WriteRealMemory(b + 0x2060, 0xD)
        call WriteRealMemory(b + 0x2064, 0x5FF00)
        call WriteRealMemory(b + 0x2068, -0xD000000)
        call WriteRealMemory(b + 0x206C, 0xD110F)
        call WriteRealMemory(b + 0x2070, 0x5A000000)
        call WriteRealMemory(b + 0x2074, 0xE9)
        call WriteRealMemory(b + 0x2078, -0x33333400)
        call WriteRealMemory(b + 0x207C, -0x33333334)
        call WriteRealMemory(b + 0x2080, 0x3FAAAAAB)
        call WriteRealMemory(b + 0x2084, 0x3ECCCCCD)
        call WriteRealMemory(b + 0x2400, 0x3D890F8B)
        call WriteRealMemory(b + 0x2408, 0xD89)
        call WriteRealMemory(b + 0x240C, 0x518B0000)
        call WriteRealMemory(b + 0x2410, 0x15892C)
        call WriteRealMemory(b + 0x2414, -0x7F000000)
        call WriteRealMemory(b + 0x2418, 0xFA)
        call WriteRealMemory(b + 0x241C, -0x7ED48C00)
        call WriteRealMemory(b + 0x2420, 0xFA)
        call WriteRealMemory(b + 0x2424, -0x7ED48C00)
        call WriteRealMemory(b + 0x2428, 0xFA)
        call WriteRealMemory(b + 0x242C, -0x7ED48C00)
        call WriteRealMemory(b + 0x2430, 0xFA)
        call WriteRealMemory(b + 0x2434, -0x7ED48C00)
        call WriteRealMemory(b + 0x2438, 0xFA)
        call WriteRealMemory(b + 0x243C, -0x7C9A8C00)
        call WriteRealMemory(b + 0x2440, 0x140BF)
        call WriteRealMemory(b + 0x2444, 0x22750000)
        call WriteRealMemory(b + 0x2448, 0x5FF28EB)
        call WriteRealMemory(b + 0x2450, 0x5FF62EB)
        call WriteRealMemory(b + 0x2458, 0x5FF5AEB)
        call WriteRealMemory(b + 0x2460, 0x5FF52EB)
        call WriteRealMemory(b + 0x2468, 0x5FF4AEB)
        call WriteRealMemory(b + 0x2470, -0x57EBD15)
        call WriteRealMemory(b + 0x2478, -0x57EED8C)
        call WriteRealMemory(b + 0x2480, -0x57EED8C)
        call WriteRealMemory(b + 0x2488, 0x20EB1274)
        call WriteRealMemory(b + 0x248C, 0x5FF)
        call WriteRealMemory(b + 0x2490, 0x2FEB0000)
        call WriteRealMemory(b + 0x2494, 0x5FF)
        call WriteRealMemory(b + 0x2498, 0x27EB0000)
        call WriteRealMemory(b + 0x249C, 0x5FF)
        call WriteRealMemory(b + 0x24A0, 0x1FEB0000)
        call WriteRealMemory(b + 0x24A4, 0x5FF)
        call WriteRealMemory(b + 0x24A8, 0x17EB0000)
        call WriteRealMemory(b + 0x24AC, 0x5FF)
        call WriteRealMemory(b + 0x24B0, 0xFEB0000)
        call WriteRealMemory(b + 0x24B4, -0x676E875)
        call WriteRealMemory(b + 0x24B8, 0xE950)
        call WriteRealMemory(b + 0x24BC, 0x468D0000)
        call WriteRealMemory(b + 0x24C0, -0x5E0E14E8)
        call WriteRealMemory(b + 0x24C8, -0xD813F7B)
        call WriteRealMemory(b + 0x24CC, -0x2F91F09A)
        call WriteRealMemory(b + 0x24D0, -0x5E2DA4F1)
        call WriteRealMemory(b + 0x24D8, -0x1D813F7B)
        call WriteRealMemory(b + 0x24DC, -0x2791F09A)
        call WriteRealMemory(b + 0x24E0, -0xC24A4F1)
        call WriteRealMemory(b + 0x24E4, 0x1D590F)
        call WriteRealMemory(b + 0x24E8, 0xF000000)
        call WriteRealMemory(b + 0x24EC, -0x31892CD1)
        call WriteRealMemory(b + 0x24F0, -0x2CA1F00D)
        call WriteRealMemory(b + 0x24F4, 0x15110FF3)
        call WriteRealMemory(b + 0x24FC, 0xF10EC83)
        call WriteRealMemory(b + 0x2500, 0xF184E10)
        call WriteRealMemory(b + 0x2504, -0xCDBF3EF)
        call WriteRealMemory(b + 0x2508, 0x2464100F)
        call WriteRealMemory(b + 0x250C, 0x100FF304)
        call WriteRealMemory(b + 0x2510, -0xCF3DB94)
        call WriteRealMemory(b + 0x2514, 0x25110F)
        call WriteRealMemory(b + 0x2518, -0xD000000)
        call WriteRealMemory(b + 0x251C, 0x2D110F)
        call WriteRealMemory(b + 0x2520, 0xF000000)
        call WriteRealMemory(b + 0x2524, 0x6D76EC2F)
        call WriteRealMemory(b + 0x2528, -0xC33D7F1)
        call WriteRealMemory(b + 0x252C, -0xC32A7F1)
        call WriteRealMemory(b + 0x2530, 0xD590F)
        call WriteRealMemory(b + 0x2534, -0xD000000)
        call WriteRealMemory(b + 0x2538, -0xC13A3F1)
        call WriteRealMemory(b + 0x253C, 0x2D590F)
        call WriteRealMemory(b + 0x2540, -0xD000000)
        call WriteRealMemory(b + 0x2544, 0xFEA590F)
        call WriteRealMemory(b + 0x2548, 0xFF3E128)
        call WriteRealMemory(b + 0x254C, 0xFF3E55C)
        call WriteRealMemory(b + 0x2550, 0x4246411)
        call WriteRealMemory(b + 0x2554, 0x25110FF3)
        call WriteRealMemory(b + 0x255C, -0x32A7F00D)
        call WriteRealMemory(b + 0x2560, 0x4C110FF3)
        call WriteRealMemory(b + 0x2564, 0xFF30C24)
        call WriteRealMemory(b + 0x2568, 0xD11)
        call WriteRealMemory(b + 0x256C, 0x5FF0000)
        call WriteRealMemory(b + 0x2574, 0x178BE089)
        call WriteRealMemory(b + 0x2578, -0x7CAF0677)
        call WriteRealMemory(b + 0x257C, 0xFF308EC)
        call WriteRealMemory(b + 0x2580, 0x4244411)
        call WriteRealMemory(b + 0x2584, 0x6100FF3)
        call WriteRealMemory(b + 0x2588, 0x4110FF3)
        call WriteRealMemory(b + 0x258C, 0x2C52FF24)
        call WriteRealMemory(b + 0x2590, -0x14EF3B7D)
        call WriteRealMemory(b + 0x2594, 0x10C48308)
        call WriteRealMemory(b + 0x2598, -0xDE17)
        call WriteRealMemory(b + 0x259C, 0xE9FF)
        call WriteRealMemory(b + 0x25A0, -0x55550000)
        call WriteRealMemory(b + 0x25A4, 0x3FAA)
        call WriteRealMemory(b + 0x25A8, 0x3F00)
        call WriteRealMemory(b + 0x3000, 0x5FF)
        call WriteRealMemory(b + 0x3004, 0xD890000)
        call WriteRealMemory(b + 0x300C, -0x57EE875)
        call WriteRealMemory(b + 0x3014, 0xF0850F)
        call WriteRealMemory(b + 0x3018, 0x118B0000)
        call WriteRealMemory(b + 0x301C, -0x76D3AD75)
        call WriteRealMemory(b + 0x3020, 0x15)
        call WriteRealMemory(b + 0x3024, 0xFA8100)
        call WriteRealMemory(b + 0x3028, 0x74000000)
        call WriteRealMemory(b + 0x302C, 0xFA8113)
        call WriteRealMemory(b + 0x3030, 0x74000000)
        call WriteRealMemory(b + 0x3034, 0x5FF0B)
        call WriteRealMemory(b + 0x3038, -0x17000000)
        call WriteRealMemory(b + 0x303C, 0xCA)
        call WriteRealMemory(b + 0x3040, 0xFA81)
        call WriteRealMemory(b + 0x3044, 0x8740000)
        call WriteRealMemory(b + 0x3048, 0x5FF)
        call WriteRealMemory(b + 0x304C, 0x6EB0000)
        call WriteRealMemory(b + 0x3050, 0x5FF)
        call WriteRealMemory(b + 0x3054, 0x448B0000)
        call WriteRealMemory(b + 0x3058, -0x3F7AFBDC)
        call WriteRealMemory(b + 0x305C, 0xA8840F)
        call WriteRealMemory(b + 0x3060, 0x158B0000)
        call WriteRealMemory(b + 0x3068, -0x71F02D7B)
        call WriteRealMemory(b + 0x306C, 0x9A)
        call WriteRealMemory(b + 0x3070, -0x3591F09A)
        call WriteRealMemory(b + 0x3074, -0x7436A4F1)
        call WriteRealMemory(b + 0x3078, 0x15)
        call WriteRealMemory(b + 0x307C, 0xFD28500)
        call WriteRealMemory(b + 0x3080, 0x858E)
    endfunction

    function WS_Core_EmitW_2 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x3084, 0x6E0F6600)
        call WriteRealMemory(b + 0x3088, -0x2DA4F02E)
        call WriteRealMemory(b + 0x308C, 0x15590FF3)
        call WriteRealMemory(b + 0x3094, 0x76CA2F0F)
        call WriteRealMemory(b + 0x3098, 0x5E0FF371)
        call WriteRealMemory(b + 0x309C, 0x110FF3CA)
        call WriteRealMemory(b + 0x30A0, 0xD)
        call WriteRealMemory(b + 0x30A4, 0x8EC8300)
        call WriteRealMemory(b + 0x30A8, 0xC24448B)
        call WriteRealMemory(b + 0x30AC, 0x4244489)
        call WriteRealMemory(b + 0x30B0, -0x76DBAF75)
        call WriteRealMemory(b + 0x30B4, 0x15892414)
        call WriteRealMemory(b + 0x30BC, 0x40100FF3)
        call WriteRealMemory(b + 0x30C0, 0x5C0FF324)
        call WriteRealMemory(b + 0x30C4, 0x5)
        call WriteRealMemory(b + 0x30C8, 0x590FF300)
        call WriteRealMemory(b + 0x30CC, 0x580FF3C1)
        call WriteRealMemory(b + 0x30D0, 0x5)
        call WriteRealMemory(b + 0x30D4, 0x110FF300)
        call WriteRealMemory(b + 0x30D8, 0xFF32440)
        call WriteRealMemory(b + 0x30DC, 0x511)
        call WriteRealMemory(b + 0x30E0, 0x5FF0000)
        call WriteRealMemory(b + 0x30E8, 0x5FF)
        call WriteRealMemory(b + 0x30EC, -0x17B00000)
        call WriteRealMemory(b + 0x30F4, 0x424548B)
        call WriteRealMemory(b + 0x30F8, -0x76DBF375)
        call WriteRealMemory(b + 0x30FC, 0xDFF244A)
        call WriteRealMemory(b + 0x3104, -0x3DF73B7D)
        call WriteRealMemory(b + 0x3108, 0x5FF0004)
        call WriteRealMemory(b + 0x3110, 0xE9)
        call WriteRealMemory(b + 0x3114, 0x5FF00)
        call WriteRealMemory(b + 0x3118, 0x52000000)
        call WriteRealMemory(b + 0x311C, 0x824448B)
        call WriteRealMemory(b + 0x3120, -0x7BF03F7B)
        call WriteRealMemory(b + 0x3124, 0x12A)
        call WriteRealMemory(b + 0x3128, -0xB36E73)
        call WriteRealMemory(b + 0x312C, 0x1589FFFF)
        call WriteRealMemory(b + 0x3134, 0x1589128B)
        call WriteRealMemory(b + 0x313C, 0xA1)
        call WriteRealMemory(b + 0x3140, 0xA300)
        call WriteRealMemory(b + 0x3144, -0x57F0000)
        call WriteRealMemory(b + 0x314C, -0x57EDC8C)
        call WriteRealMemory(b + 0x3154, -0x57EDC8C)
        call WriteRealMemory(b + 0x315C, -0x57EDC8C)
        call WriteRealMemory(b + 0x3164, 0x3D832374)
        call WriteRealMemory(b + 0x316C, -0x14D28B00)
        call WriteRealMemory(b + 0x3170, 0x5FF36)
        call WriteRealMemory(b + 0x3174, -0x15000000)
        call WriteRealMemory(b + 0x3178, 0x5FF18)
        call WriteRealMemory(b + 0x317C, -0x15000000)
        call WriteRealMemory(b + 0x3180, 0x5FF10)
        call WriteRealMemory(b + 0x3184, -0x15000000)
        call WriteRealMemory(b + 0x3188, 0x5FF08)
        call WriteRealMemory(b + 0x318C, -0x15000000)
        call WriteRealMemory(b + 0x3190, 0x5FF00)
        call WriteRealMemory(b + 0x3194, -0x17000000)
        call WriteRealMemory(b + 0x3198, 0xB6)
        call WriteRealMemory(b + 0x319C, 0x5FF)
        call WriteRealMemory(b + 0x31A0, -0x54170000)
        call WriteRealMemory(b + 0x31A4, -0x75000000)
        call WriteRealMemory(b + 0x31A8, -0xCF7DBBC)
        call WriteRealMemory(b + 0x31AC, -0xCFFEFF1)
        call WriteRealMemory(b + 0x31B0, 0x5110F)
        call WriteRealMemory(b + 0x31B4, -0x7D000000)
        call WriteRealMemory(b + 0x31B8, 0x110F30EC)
        call WriteRealMemory(b + 0x31BC, 0x110F2404)
        call WriteRealMemory(b + 0x31C0, 0xF10244C)
        call WriteRealMemory(b + 0x31C4, 0x20245411)
        call WriteRealMemory(b + 0x31C8, 0x158B)
        call WriteRealMemory(b + 0x31CC, -0x2D7B0000)
        call WriteRealMemory(b + 0x31D0, 0xF665D7E)
        call WriteRealMemory(b + 0x31D4, 0x5B0FCA6E)
        call WriteRealMemory(b + 0x31D8, 0x158BC9)
        call WriteRealMemory(b + 0x31DC, -0x7B000000)
        call WriteRealMemory(b + 0x31E0, 0x664C7ED2)
        call WriteRealMemory(b + 0x31E4, 0xFD26E0F)
        call WriteRealMemory(b + 0x31E8, 0xFF3D25B)
        call WriteRealMemory(b + 0x31EC, 0x1559)
        call WriteRealMemory(b + 0x31F0, 0x2F0F0000)
        call WriteRealMemory(b + 0x31F4, -0xCC78936)
        call WriteRealMemory(b + 0x31F8, -0xC35A1F1)
        call WriteRealMemory(b + 0x31FC, 0xD110F)
        call WriteRealMemory(b + 0x3200, -0xD000000)
        call WriteRealMemory(b + 0x3204, -0xCFFEFF1)
        call WriteRealMemory(b + 0x3208, 0x55C0F)
        call WriteRealMemory(b + 0x320C, -0xD000000)
        call WriteRealMemory(b + 0x3210, -0xC3EA6F1)
        call WriteRealMemory(b + 0x3214, 0x5580F)
        call WriteRealMemory(b + 0x3218, -0xD000000)
        call WriteRealMemory(b + 0x321C, -0xCFFEEF1)
        call WriteRealMemory(b + 0x3220, 0x5110F)
        call WriteRealMemory(b + 0x3224, -0x1000000)
        call WriteRealMemory(b + 0x3228, 0x5)
        call WriteRealMemory(b + 0x322C, -0xED1500)
        call WriteRealMemory(b + 0x3230, 0x5)
        call WriteRealMemory(b + 0x3234, 0x100FF300)
        call WriteRealMemory(b + 0x3238, 0x110FF300)
        call WriteRealMemory(b + 0x323C, 0x5)
        call WriteRealMemory(b + 0x3240, 0x4100F00)
        call WriteRealMemory(b + 0x3244, 0x4C100F24)
        call WriteRealMemory(b + 0x3248, 0x100F1024)
        call WriteRealMemory(b + 0x324C, -0x7CDFDBAC)
        call WriteRealMemory(b + 0x3250, -0x16A5CF3C)
        call WriteRealMemory(b + 0x3258, 0x3FAAAAAB)
        call WriteRealMemory(b + 0x325C, 0x3ECCCCCD)
        call WriteRealMemory(b + 0x4000, 0x1DD9)
        call WriteRealMemory(b + 0x4004, 0x5FF0000)
        call WriteRealMemory(b + 0x400C, -0x7CADAF64)
        call WriteRealMemory(b + 0x4010, 0x110F30EC)
        call WriteRealMemory(b + 0x4014, 0x110F240C)
        call WriteRealMemory(b + 0x4018, 0xF102454)
        call WriteRealMemory(b + 0x401C, 0x20245C11)
        call WriteRealMemory(b + 0x4020, -0x5CFBBA75)
        call WriteRealMemory(b + 0x4028, 0x5C7)
        call WriteRealMemory(b + 0x4030, 0x3D0000)
        call WriteRealMemory(b + 0x4034, 0x74000000)
        call WriteRealMemory(b + 0x4038, 0x3D13)
        call WriteRealMemory(b + 0x403C, 0x17740000)
        call WriteRealMemory(b + 0x4040, 0x3D)
        call WriteRealMemory(b + 0x4044, -0x16E48C00)
        call WriteRealMemory(b + 0x4048, 0x88)
        call WriteRealMemory(b + 0x404C, 0x5FF)
        call WriteRealMemory(b + 0x4050, -0x61170000)
        call WriteRealMemory(b + 0x4054, -0x1000000)
        call WriteRealMemory(b + 0x4058, 0x5)
        call WriteRealMemory(b + 0x405C, 0x93E900)
        call WriteRealMemory(b + 0x4060, 0x5FF0000)
        call WriteRealMemory(b + 0x4068, -0x7AFFAA75)
        call WriteRealMemory(b + 0x406C, -0x74BB8B2E)
        call WriteRealMemory(b + 0x4070, 0x15890C52)
        call WriteRealMemory(b + 0x4078, 0xFA81)
        call WriteRealMemory(b + 0x407C, 0xA740000)
        call WriteRealMemory(b + 0x4080, 0xFA81)
        call WriteRealMemory(b + 0x4084, 0xA740000)
        call WriteRealMemory(b + 0x4088, 0x5FF29EB)
        call WriteRealMemory(b + 0x4090, 0x5FF63EB)
        call WriteRealMemory(b + 0x4098, 0x5FF)
        call WriteRealMemory(b + 0x409C, 0xFF30000)
        call WriteRealMemory(b + 0x40A0, 0xD10)
        call WriteRealMemory(b + 0x40A4, 0xFF30000)
        call WriteRealMemory(b + 0x40A8, 0xD11)
        call WriteRealMemory(b + 0x40AC, -0x34170000)
        call WriteRealMemory(b + 0x40B0, -0x1000000)
        call WriteRealMemory(b + 0x40B4, 0x5)
        call WriteRealMemory(b + 0x40B8, 0x5FF00)
        call WriteRealMemory(b + 0x40BC, -0xD000000)
        call WriteRealMemory(b + 0x40C0, 0xD100F)
        call WriteRealMemory(b + 0x40C4, -0xD000000)
        call WriteRealMemory(b + 0x40C8, 0xD110F)
        call WriteRealMemory(b + 0x40CC, -0x17000000)
        call WriteRealMemory(b + 0x40D0, 0xAA)
        call WriteRealMemory(b + 0x40D4, 0x5FF)
        call WriteRealMemory(b + 0x40D8, 0x5FF0000)
        call WriteRealMemory(b + 0x40E0, 0xD100FF3)
        call WriteRealMemory(b + 0x40E8, 0xD110FF3)
        call WriteRealMemory(b + 0x40F0, 0x89E9)
        call WriteRealMemory(b + 0x40F4, 0xA100)
        call WriteRealMemory(b + 0x40F8, 0xA30000)
        call WriteRealMemory(b + 0x40FC, -0x7B000000)
        call WriteRealMemory(b + 0x4100, 0x666B7EC0)
        call WriteRealMemory(b + 0x4104, 0xFD06E0F)
        call WriteRealMemory(b + 0x4108, 0x158BD25B)
        call WriteRealMemory(b + 0x4110, 0x1589)
        call WriteRealMemory(b + 0x4114, -0x2D7B0000)
        call WriteRealMemory(b + 0x4118, 0xF66547E)
        call WriteRealMemory(b + 0x411C, 0x5B0FDA6E)
        call WriteRealMemory(b + 0x4120, 0x590FF3DB)
        call WriteRealMemory(b + 0x4124, 0x1D)
        call WriteRealMemory(b + 0x4128, -0x2CD0F100)
        call WriteRealMemory(b + 0x412C, 0xFF34076)
        call WriteRealMemory(b + 0x4130, 0xFF3DA5E)
        call WriteRealMemory(b + 0x4134, 0x1D11)
        call WriteRealMemory(b + 0x4138, 0xFF30000)
        call WriteRealMemory(b + 0x413C, 0xD10)
        call WriteRealMemory(b + 0x4140, 0xFF30000)
        call WriteRealMemory(b + 0x4144, 0x1559)
        call WriteRealMemory(b + 0x4148, 0xFF30000)
        call WriteRealMemory(b + 0x414C, 0xFF3CA5C)
        call WriteRealMemory(b + 0x4150, 0xFF3CB59)
        call WriteRealMemory(b + 0x4154, 0xFF3CA58)
        call WriteRealMemory(b + 0x4158, 0xFF3C12D)
        call WriteRealMemory(b + 0x415C, 0xFF3C82A)
        call WriteRealMemory(b + 0x4160, 0xD11)
        call WriteRealMemory(b + 0x4164, 0x5FF0000)
        call WriteRealMemory(b + 0x416C, 0xFF310EB)
        call WriteRealMemory(b + 0x4170, 0xD10)
        call WriteRealMemory(b + 0x4174, 0xFF30000)
        call WriteRealMemory(b + 0x4178, 0xD11)
        call WriteRealMemory(b + 0x417C, 0xFF30000)
        call WriteRealMemory(b + 0x4180, 0xD11)
        call WriteRealMemory(b + 0x4184, 0x100F0000)
        call WriteRealMemory(b + 0x4188, 0x100F240C)
        call WriteRealMemory(b + 0x418C, 0xF102454)
        call WriteRealMemory(b + 0x4190, 0x20245C10)
        call WriteRealMemory(b + 0x4194, 0x5A30C483)
        call WriteRealMemory(b + 0x4198, 0x5D99D58)
        call WriteRealMemory(b + 0x41A0, 0x46100FF3)
        call WriteRealMemory(b + 0x41A4, 0xE978)
        call WriteRealMemory(b + 0x41A8, -0x55550000)
        call WriteRealMemory(b + 0x41AC, 0x3FAA)
    endfunction

    function WS_Core_EmitW_3 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x41B0, 0x3F00)
        call WriteRealMemory(b + 0x4C00, -0xADAE64)
        call WriteRealMemory(b + 0x4C04, 0x5)
        call WriteRealMemory(b + 0x4C08, 0xA100)
        call WriteRealMemory(b + 0x4C0C, -0x3F7B0000)
        call WriteRealMemory(b + 0x4C10, -0x1F3EDB82)
        call WriteRealMemory(b + 0x4C14, -0x2DCEBFFE)
        call WriteRealMemory(b + 0x4C18, 0x3B9)
        call WriteRealMemory(b + 0x4C1C, -0x740E0900)
        call WriteRealMemory(b + 0x4C20, 0x15)
        call WriteRealMemory(b + 0x4C24, 0x7ED28500)
        call WriteRealMemory(b + 0x4C28, 0x76D0390D)
        call WriteRealMemory(b + 0x4C2C, -0x5C2F76FE)
        call WriteRealMemory(b + 0x4C34, 0xA10AEB)
        call WriteRealMemory(b + 0x4C38, -0x5D000000)
        call WriteRealMemory(b + 0x4C40, -0x3C62A6A6)
        call WriteRealMemory(b + 0x4C44, -0x33333334)
        call WriteRealMemory(b + 0x4C48, -0x33333334)
        call WriteRealMemory(b + 0x4C4C, -0x33333334)
        call WriteRealMemory(b + 0x4E00, -0xADAE64)
        call WriteRealMemory(b + 0x4E04, 0x5)
        call WriteRealMemory(b + 0x4E08, -0x17BA7500)
        call WriteRealMemory(b + 0x4E0C, 0xA3)
        call WriteRealMemory(b + 0x4E10, 0x75C08500)
        call WriteRealMemory(b + 0x4E14, 0x158B40)
        call WriteRealMemory(b + 0x4E18, -0x77000000)
        call WriteRealMemory(b + 0x4E1C, 0x15)
        call WriteRealMemory(b + 0x4E20, 0x7ED28500)
        call WriteRealMemory(b + 0x4E24, 0xA130)
        call WriteRealMemory(b + 0x4E28, 0xA30000)
        call WriteRealMemory(b + 0x4E2C, -0x7B000000)
        call WriteRealMemory(b + 0x4E30, -0x3EDD8140)
        call WriteRealMemory(b + 0x4E34, 0x524002E0)
        call WriteRealMemory(b + 0x4E38, 0x3B9D231)
        call WriteRealMemory(b + 0x4E3C, -0x9000000)
        call WriteRealMemory(b + 0x4E40, -0x2FC6A50F)
        call WriteRealMemory(b + 0x4E44, -0x2F76FD8A)
        call WriteRealMemory(b + 0x4E48, 0xA3)
        call WriteRealMemory(b + 0x4E4C, 0x5FF00)
        call WriteRealMemory(b + 0x4E50, -0x15000000)
        call WriteRealMemory(b + 0x4E54, 0x5FF15)
        call WriteRealMemory(b + 0x4E58, -0x5F000000)
        call WriteRealMemory(b + 0x4E60, 0xA3)
        call WriteRealMemory(b + 0x4E64, 0xA300)
        call WriteRealMemory(b + 0x4E68, 0x595A0000)
        call WriteRealMemory(b + 0x4E6C, -0x33333C63)
        call WriteRealMemory(b + 0x5200, 0x5FF9C)
        call WriteRealMemory(b + 0x5204, -0x63000000)
        call WriteRealMemory(b + 0x5208, -0x17DB8801)
        call WriteRealMemory(b + 0x5210, -0x61EFF00D)
        call WriteRealMemory(b + 0x5214, 0x738)
        call WriteRealMemory(b + 0x5218, 0xE9)
        call WriteRealMemory(b + 0x521C, 0x580FF300)
        call WriteRealMemory(b + 0x5220, 0x7489E)
        call WriteRealMemory(b + 0x5224, -0x74AF6400)
        call WriteRealMemory(b + 0x5228, -0x76F7DBBC)
        call WriteRealMemory(b + 0x522C, -0x62A7DBB9)
        call WriteRealMemory(b + 0x5230, 0x424648D)
        call WriteRealMemory(b + 0x5234, 0xE9)
        call WriteRealMemory(b + 0x5238, 0x5FF9C00)
        call WriteRealMemory(b + 0x5240, 0x2477FF9D)
        call WriteRealMemory(b + 0x5244, 0xE8)
        call WriteRealMemory(b + 0x5248, 0x100FF300)
        call WriteRealMemory(b + 0x524C, 0x72C86)
        call WriteRealMemory(b + 0x5250, 0xE900)
        call WriteRealMemory(b + 0x5254, 0xFF30000)
        call WriteRealMemory(b + 0x5258, 0x7489E58)
        call WriteRealMemory(b + 0x525C, 0x509C0000)
        call WriteRealMemory(b + 0x5260, 0x824448B)
        call WriteRealMemory(b + 0x5264, 0x58244789)
        call WriteRealMemory(b + 0x5268, 0x24648D9D)
        call WriteRealMemory(b + 0x526C, 0xE904)
        call WriteRealMemory(b + 0x5270, 0x509C0000)
        call WriteRealMemory(b + 0x5274, 0x20EC8352)
        call WriteRealMemory(b + 0x5278, 0x240C110F)
        call WriteRealMemory(b + 0x527C, 0x2454110F)
        call WriteRealMemory(b + 0x5280, 0x100FF310)
        call WriteRealMemory(b + 0x5284, 0xFF32457)
        call WriteRealMemory(b + 0x5288, 0x1511)
        call WriteRealMemory(b + 0x528C, 0xA10000)
        call WriteRealMemory(b + 0x5290, -0x7B000000)
        call WriteRealMemory(b + 0x5294, -0x74A08140)
        call WriteRealMemory(b + 0x5298, 0x15)
        call WriteRealMemory(b + 0x529C, 0x7ED28500)
        call WriteRealMemory(b + 0x52A0, 0x6E0F6655)
        call WriteRealMemory(b + 0x52A4, -0x36A4F038)
        call WriteRealMemory(b + 0x52A8, -0x2D91F09A)
        call WriteRealMemory(b + 0x52AC, -0xC2DA4F1)
        call WriteRealMemory(b + 0x52B0, 0x15590F)
        call WriteRealMemory(b + 0x52B4, 0xF000000)
        call WriteRealMemory(b + 0x52B8, 0x3A76CA2F)
        call WriteRealMemory(b + 0x52BC, -0x35A1F00D)
        call WriteRealMemory(b + 0x52C0, 0xD110FF3)
        call WriteRealMemory(b + 0x52C8, 0x57100FF3)
        call WriteRealMemory(b + 0x52CC, 0x5C0FF324)
        call WriteRealMemory(b + 0x52D0, 0x15)
        call WriteRealMemory(b + 0x52D4, 0x590FF300)
        call WriteRealMemory(b + 0x52D8, 0x580FF3D1)
        call WriteRealMemory(b + 0x52DC, 0x15)
        call WriteRealMemory(b + 0x52E0, 0x110FF300)
        call WriteRealMemory(b + 0x52E4, 0xFF32457)
        call WriteRealMemory(b + 0x52E8, 0x1511)
        call WriteRealMemory(b + 0x52EC, 0x5FF0000)
        call WriteRealMemory(b + 0x52F4, 0xFF30DEB)
        call WriteRealMemory(b + 0x52F8, -0xCDBA8F0)
        call WriteRealMemory(b + 0x52FC, 0x15110F)
        call WriteRealMemory(b + 0x5300, 0xF000000)
        call WriteRealMemory(b + 0x5304, 0xF240C10)
        call WriteRealMemory(b + 0x5308, 0x10245410)
        call WriteRealMemory(b + 0x530C, 0x5A20C483)
        call WriteRealMemory(b + 0x5310, -0x543C62A8)
        call WriteRealMemory(b + 0x5314, -0x32C05556)
        call WriteRealMemory(b + 0x5318, 0x3ECCCC)
        call WriteRealMemory(b + 0x5A00, 0x5FF)
        call WriteRealMemory(b + 0x5A04, 0x3E810000)
        call WriteRealMemory(b + 0x5A0C, 0x10A850F)
        call WriteRealMemory(b + 0x5A10, -0x137D0000)
        call WriteRealMemory(b + 0x5A14, 0x44110F40)
        call WriteRealMemory(b + 0x5A18, 0x110F1024)
        call WriteRealMemory(b + 0x5A1C, 0xF20244C)
        call WriteRealMemory(b + 0x5A20, 0x30245411)
        call WriteRealMemory(b + 0x5A24, 0x4446100F)
        call WriteRealMemory(b + 0x5A28, 0x2404110F)
        call WriteRealMemory(b + 0x5A2C, 0x44100FF3)
        call WriteRealMemory(b + 0x5A30, 0xFF30424)
        call WriteRealMemory(b + 0x5A34, 0x511)
        call WriteRealMemory(b + 0x5A38, 0xFF30000)
        call WriteRealMemory(b + 0x5A3C, 0xC244410)
        call WriteRealMemory(b + 0x5A40, 0x5110FF3)
        call WriteRealMemory(b + 0x5A48, 0xA1)
        call WriteRealMemory(b + 0x5A4C, 0xFC08500)
        call WriteRealMemory(b + 0x5A50, 0xA78E)
        call WriteRealMemory(b + 0x5A54, 0x158B00)
        call WriteRealMemory(b + 0x5A58, -0x7B000000)
        call WriteRealMemory(b + 0x5A5C, -0x6671F02E)
        call WriteRealMemory(b + 0x5A60, 0x66000000)
        call WriteRealMemory(b + 0x5A64, 0xFC86E0F)
        call WriteRealMemory(b + 0x5A68, 0xF66C95B)
        call WriteRealMemory(b + 0x5A6C, 0x5B0FD26E)
        call WriteRealMemory(b + 0x5A70, 0x590FF3D2)
        call WriteRealMemory(b + 0x5A74, 0x15)
        call WriteRealMemory(b + 0x5A78, -0x35D0F100)
        call WriteRealMemory(b + 0x5A7C, 0xFF37E76)
        call WriteRealMemory(b + 0x5A80, 0xFF3D15E)
        call WriteRealMemory(b + 0x5A84, 0x1511)
        call WriteRealMemory(b + 0x5A88, 0xEB0000)
        call WriteRealMemory(b + 0x5A8C, 0x44100FF3)
        call WriteRealMemory(b + 0x5A90, 0xFF30424)
        call WriteRealMemory(b + 0x5A94, 0x55C)
        call WriteRealMemory(b + 0x5A98, 0xFF30000)
        call WriteRealMemory(b + 0x5A9C, 0xFF3C259)
        call WriteRealMemory(b + 0x5AA0, 0x558)
        call WriteRealMemory(b + 0x5AA4, 0xFF30000)
        call WriteRealMemory(b + 0x5AA8, 0x4244411)
        call WriteRealMemory(b + 0x5AAC, 0x5110FF3)
        call WriteRealMemory(b + 0x5AB4, 0x44100FF3)
        call WriteRealMemory(b + 0x5AB8, 0xFF30C24)
        call WriteRealMemory(b + 0x5ABC, 0x55C)
        call WriteRealMemory(b + 0x5AC0, 0xFF30000)
        call WriteRealMemory(b + 0x5AC4, 0xFF3C259)
        call WriteRealMemory(b + 0x5AC8, 0x558)
        call WriteRealMemory(b + 0x5ACC, 0xFF30000)
        call WriteRealMemory(b + 0x5AD0, 0xC244411)
        call WriteRealMemory(b + 0x5AD4, 0x5110FF3)
        call WriteRealMemory(b + 0x5ADC, 0x5FF)
        call WriteRealMemory(b + 0x5AE0, 0x100F0000)
        call WriteRealMemory(b + 0x5AE4, 0xF102444)
        call WriteRealMemory(b + 0x5AE8, 0x20244C10)
        call WriteRealMemory(b + 0x5AEC, 0x2454100F)
        call WriteRealMemory(b + 0x5AF0, -0x171E76D0)
        call WriteRealMemory(b + 0x5AF8, -0x3CBF3B7D)
        call WriteRealMemory(b + 0x5AFC, 0x5FF)
        call WriteRealMemory(b + 0x5B00, 0x100F0000)
        call WriteRealMemory(b + 0x5B04, 0xF102444)
        call WriteRealMemory(b + 0x5B08, 0x20244C10)
        call WriteRealMemory(b + 0x5B0C, 0x2454100F)
        call WriteRealMemory(b + 0x5B10, 0x40C48330)
        call WriteRealMemory(b + 0x5B14, -0x16BBB173)
        call WriteRealMemory(b + 0x5B1C, 0x5FF)
        call WriteRealMemory(b + 0x5B20, 0x4E8D0000)
        call WriteRealMemory(b + 0x5B24, 0xE944)
        call WriteRealMemory(b + 0x5B28, -0x55550000)
        call WriteRealMemory(b + 0x5B2C, -0x3332C056)
        call WriteRealMemory(b + 0x5B30, 0x3ECC)
        call WriteRealMemory(b + 0x6200, 0x5FF)
        call WriteRealMemory(b + 0x6204, 0xD890000)
        call WriteRealMemory(b + 0x620C, 0x3981)
        call WriteRealMemory(b + 0x6210, -0x7AF10000)
        call WriteRealMemory(b + 0x6214, 0x134)
        call WriteRealMemory(b + 0x6218, 0x140818B)
        call WriteRealMemory(b + 0x621C, -0x3F7B0000)
        call WriteRealMemory(b + 0x6220, 0x126840F)
        call WriteRealMemory(b + 0x6224, 0x158B0000)
        call WriteRealMemory(b + 0x622C, -0x71F02D7B)
        call WriteRealMemory(b + 0x6230, 0x118)
        call WriteRealMemory(b + 0x6234, 0xA1)
        call WriteRealMemory(b + 0x6238, 0xFC08500)
        call WriteRealMemory(b + 0x623C, 0x10B8E)
        call WriteRealMemory(b + 0x6240, 0x10EC8300)
        call WriteRealMemory(b + 0x6244, -0x1D91F09A)
    endfunction

    function WS_Core_EmitW_4 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x6248, 0x66E45B0F)
        call WriteRealMemory(b + 0x624C, 0xFE86E0F)
        call WriteRealMemory(b + 0x6250, 0xFF3ED5B)
        call WriteRealMemory(b + 0x6254, 0xFF3E55E)
        call WriteRealMemory(b + 0x6258, 0x2511)
        call WriteRealMemory(b + 0x625C, 0xFF30000)
        call WriteRealMemory(b + 0x6260, 0x12C8110)
        call WriteRealMemory(b + 0x6264, 0xFF30000)
        call WriteRealMemory(b + 0x6268, 0x511)
        call WriteRealMemory(b + 0x626C, 0xFF30000)
        call WriteRealMemory(b + 0x6270, 0x1308910)
        call WriteRealMemory(b + 0x6274, 0xFF30000)
        call WriteRealMemory(b + 0x6278, 0xD11)
        call WriteRealMemory(b + 0x627C, 0xFF30000)
        call WriteRealMemory(b + 0x6280, 0x1349110)
        call WriteRealMemory(b + 0x6284, 0xFF30000)
        call WriteRealMemory(b + 0x6288, 0x1511)
        call WriteRealMemory(b + 0x628C, 0xFF30000)
        call WriteRealMemory(b + 0x6290, 0x1389910)
        call WriteRealMemory(b + 0x6294, 0xFF30000)
        call WriteRealMemory(b + 0x6298, 0x1D11)
        call WriteRealMemory(b + 0x629C, 0x280F0000)
        call WriteRealMemory(b + 0x62A0, 0x5C0FF3EB)
        call WriteRealMemory(b + 0x62A4, -0xDD7F017)
        call WriteRealMemory(b + 0x62A8, -0xFA3F00D)
        call WriteRealMemory(b + 0x62AC, -0x11A1F00D)
        call WriteRealMemory(b + 0x62B0, 0x2D110FF3)
        call WriteRealMemory(b + 0x62B8, 0x55E0FF3)
        call WriteRealMemory(b + 0x62C0, 0x4110FF3)
        call WriteRealMemory(b + 0x62C4, 0x110FF324)
        call WriteRealMemory(b + 0x62C8, 0x5)
        call WriteRealMemory(b + 0x62CC, 0x5E0FF300)
        call WriteRealMemory(b + 0x62D0, 0xD)
        call WriteRealMemory(b + 0x62D4, 0x590FF300)
        call WriteRealMemory(b + 0x62D8, 0x110FF3CC)
        call WriteRealMemory(b + 0x62DC, -0xCFBDBB4)
        call WriteRealMemory(b + 0x62E0, 0xD110F)
        call WriteRealMemory(b + 0x62E4, -0xD000000)
        call WriteRealMemory(b + 0x62E8, 0x155E0F)
        call WriteRealMemory(b + 0x62EC, -0xD000000)
        call WriteRealMemory(b + 0x62F0, 0x2454110F)
        call WriteRealMemory(b + 0x62F4, 0x110FF308)
        call WriteRealMemory(b + 0x62F8, 0x15)
        call WriteRealMemory(b + 0x62FC, 0x5E0FF300)
        call WriteRealMemory(b + 0x6300, 0x1D)
        call WriteRealMemory(b + 0x6304, 0x590FF300)
        call WriteRealMemory(b + 0x6308, 0x110FF3DC)
        call WriteRealMemory(b + 0x630C, -0xCF3DBA4)
        call WriteRealMemory(b + 0x6310, 0x1D110F)
        call WriteRealMemory(b + 0x6314, 0xF000000)
        call WriteRealMemory(b + 0x6318, 0xFF3EB28)
        call WriteRealMemory(b + 0x631C, 0x280FE95C)
        call WriteRealMemory(b + 0x6320, 0x5C0FF3F2)
        call WriteRealMemory(b + 0x6324, 0x5E0FF3F0)
        call WriteRealMemory(b + 0x6328, 0x110FF3EE)
        call WriteRealMemory(b + 0x632C, 0x2D)
        call WriteRealMemory(b + 0x6330, 0x40818B00)
        call WriteRealMemory(b + 0x6334, -0x76FFFFFF)
        call WriteRealMemory(b + 0x6338, 0x6AC189E2)
        call WriteRealMemory(b + 0x633C, 0xE800)
        call WriteRealMemory(b + 0x6340, -0x3B7D0000)
        call WriteRealMemory(b + 0x6344, 0x5FF10)
        call WriteRealMemory(b + 0x6348, -0x3D000000)
        call WriteRealMemory(b + 0x634C, 0x5FF)
        call WriteRealMemory(b + 0x6350, 0xE90000)
        call WriteRealMemory(b + 0x6354, -0x33000000)
        call WriteRealMemory(b + 0x6358, -0x65C0B334)
        call WriteRealMemory(b + 0x635C, 0x3F1999)
        call WriteRealMemory(b + 0x6A00, 0x5FF)
        call WriteRealMemory(b + 0x6A04, 0x35890000)
        call WriteRealMemory(b + 0x6A0C, 0xD4868B)
        call WriteRealMemory(b + 0x6A10, 0xA30000)
        call WriteRealMemory(b + 0x6A14, -0x7B000000)
        call WriteRealMemory(b + 0x6A18, 0x34840FC0)
        call WriteRealMemory(b + 0x6A1C, -0x7CFFFFFF)
        call WriteRealMemory(b + 0x6A20, 0xF060878)
        call WriteRealMemory(b + 0x6A24, 0x12A85)
        call WriteRealMemory(b + 0x6A28, 0x4508B00)
        call WriteRealMemory(b + 0x6A2C, 0x1589)
        call WriteRealMemory(b + 0x6A30, -0x2D7B0000)
        call WriteRealMemory(b + 0x6A34, 0x18E90575)
        call WriteRealMemory(b + 0x6A38, -0x7CFFFFFF)
        call WriteRealMemory(b + 0x6A3C, 0x54890CEC)
        call WriteRealMemory(b + 0x6A40, 0xFF30824)
        call WriteRealMemory(b + 0x6A44, 0x510)
        call WriteRealMemory(b + 0x6A48, 0xFF30000)
        call WriteRealMemory(b + 0x6A4C, -0xCDBFBEF)
        call WriteRealMemory(b + 0x6A50, 0x5100F)
        call WriteRealMemory(b + 0x6A54, -0xD000000)
        call WriteRealMemory(b + 0x6A58, 0x2444110F)
        call WriteRealMemory(b + 0x6A5C, 0xA104)
        call WriteRealMemory(b + 0x6A60, -0x3F7B0000)
        call WriteRealMemory(b + 0x6A64, 0x158B767E)
        call WriteRealMemory(b + 0x6A6C, 0x6C7ED285)
        call WriteRealMemory(b + 0x6A70, -0x3F91F09A)
        call WriteRealMemory(b + 0x6A74, 0x66C05B0F)
        call WriteRealMemory(b + 0x6A78, 0xFCA6E0F)
        call WriteRealMemory(b + 0x6A7C, 0xFF3C95B)
        call WriteRealMemory(b + 0x6A80, 0xFF3C15E)
        call WriteRealMemory(b + 0x6A84, 0x511)
        call WriteRealMemory(b + 0x6A88, 0x2F0F0000)
        call WriteRealMemory(b + 0x6A8C, 0x5)
        call WriteRealMemory(b + 0x6A90, -0x14FD8A00)
        call WriteRealMemory(b + 0x6A94, -0xCBA14FE)
        call WriteRealMemory(b + 0x6A98, 0xD100F)
        call WriteRealMemory(b + 0x6A9C, -0xD000000)
        call WriteRealMemory(b + 0x6AA0, -0xC37A1F1)
        call WriteRealMemory(b + 0x6AA4, 0xD590F)
        call WriteRealMemory(b + 0x6AA8, -0xD000000)
        call WriteRealMemory(b + 0x6AAC, 0x240C110F)
        call WriteRealMemory(b + 0x6AB0, 0xD100FF3)
        call WriteRealMemory(b + 0x6AB8, -0x37A1F00D)
        call WriteRealMemory(b + 0x6ABC, 0x15100FF3)
        call WriteRealMemory(b + 0x6AC4, -0x2EA3F00D)
        call WriteRealMemory(b + 0x6AC8, 0x15590FF3)
        call WriteRealMemory(b + 0x6AD0, 0x54110FF3)
        call WriteRealMemory(b + 0x6AD4, 0x5FF0424)
        call WriteRealMemory(b + 0x6ADC, 0x4100FF3)
        call WriteRealMemory(b + 0x6AE0, 0x110FF324)
        call WriteRealMemory(b + 0x6AE4, 0x5)
        call WriteRealMemory(b + 0x6AE8, 0x100FF300)
        call WriteRealMemory(b + 0x6AEC, -0xCFBDBBC)
        call WriteRealMemory(b + 0x6AF0, 0x5110F)
        call WriteRealMemory(b + 0x6AF4, -0x1000000)
        call WriteRealMemory(b + 0x6AF8, -0x7172DBCC)
        call WriteRealMemory(b + 0x6AFC, 0xB4)
        call WriteRealMemory(b + 0x6B00, 0xE8)
        call WriteRealMemory(b + 0x6B04, 0x35FF00)
        call WriteRealMemory(b + 0x6B08, -0x73000000)
        call WriteRealMemory(b + 0x6B0C, 0xB48E)
        call WriteRealMemory(b + 0x6B10, 0xE800)
        call WriteRealMemory(b + 0x6B14, 0xFF30000)
        call WriteRealMemory(b + 0x6B18, 0x4244410)
        call WriteRealMemory(b + 0x6B1C, 0x824448B)
        call WriteRealMemory(b + 0x6B20, -0x137CFE96)
        call WriteRealMemory(b + 0x6B24, 0x2444C708)
        call WriteRealMemory(b + 0x6B28, -0x51EB7FC)
        call WriteRealMemory(b + 0x6B2C, 0x110FF33C)
        call WriteRealMemory(b + 0x6B30, 0x66A2404)
        call WriteRealMemory(b + 0x6B34, -0x72F995B0)
        call WriteRealMemory(b + 0x6B38, 0xB48E)
        call WriteRealMemory(b + 0x6B3C, 0xE800)
        call WriteRealMemory(b + 0x6B40, -0x3B7D0000)
        call WriteRealMemory(b + 0x6B44, 0x5FF0C)
        call WriteRealMemory(b + 0x6B48, -0x77000000)
        call WriteRealMemory(b + 0x6B4C, 0xE8F1)
        call WriteRealMemory(b + 0x6B50, -0x3D0000)
        call WriteRealMemory(b + 0x6B54, 0x5)
        call WriteRealMemory(b + 0x6B58, -0x170E7700)
        call WriteRealMemory(b + 0x6B60, -0x47AE133D)
        call WriteRealMemory(b + 0x6B64, -0x50B0F1C3)
        call WriteRealMemory(b + 0x6B68, 0x547AE13D)
        call WriteRealMemory(b + 0x6B6C, -0x51EB7C2)
        call WriteRealMemory(b + 0x6B70, -0x5BBBBAC4)
        call WriteRealMemory(b + 0x6B74, -0x555555C2)
        call WriteRealMemory(b + 0x6B78, 0x3F)
        call WriteRealMemory(b + 0x6B7C, 0x4CCCCD3F)
        call WriteRealMemory(b + 0x6B80, 0x3F)
        call WriteRealMemory(b + 0x7200, 0x5FF)
        call WriteRealMemory(b + 0x7204, 0x35890000)
        call WriteRealMemory(b + 0x720C, 0xA3068B)
        call WriteRealMemory(b + 0x7210, 0x3D000000)
        call WriteRealMemory(b + 0x7218, 0x81850F)
        call WriteRealMemory(b + 0x721C, 0x5FF0000)
        call WriteRealMemory(b + 0x7224, 0x424448B)
        call WriteRealMemory(b + 0x7228, 0xA3)
        call WriteRealMemory(b + 0x722C, 0xFC08500)
        call WriteRealMemory(b + 0x7230, 0x8584)
        call WriteRealMemory(b + 0x7234, 0x158B00)
        call WriteRealMemory(b + 0x7238, -0x77000000)
        call WriteRealMemory(b + 0x723C, 0x15)
        call WriteRealMemory(b + 0x7240, 0x74D28500)
        call WriteRealMemory(b + 0x7244, 0x24508B67)
        call WriteRealMemory(b + 0x7248, 0x1589)
        call WriteRealMemory(b + 0x724C, 0xD8B0000)
        call WriteRealMemory(b + 0x7254, 0xD89)
        call WriteRealMemory(b + 0x7258, 0xD8B0000)
        call WriteRealMemory(b + 0x7260, 0xD89)
        call WriteRealMemory(b + 0x7264, -0x35C70000)
        call WriteRealMemory(b + 0x7268, -0x137CB58B)
        call WriteRealMemory(b + 0x726C, 0x24148908)
        call WriteRealMemory(b + 0x7270, 0x4244489)
        call WriteRealMemory(b + 0x7274, 0x158B)
        call WriteRealMemory(b + 0x7278, 0x50890000)
        call WriteRealMemory(b + 0x727C, 0x5FF24)
        call WriteRealMemory(b + 0x7280, -0x77000000)
        call WriteRealMemory(b + 0x7284, 0x24448BF1)
        call WriteRealMemory(b + 0x7288, 0xE85004)
        call WriteRealMemory(b + 0x728C, -0x75000000)
        call WriteRealMemory(b + 0x7290, -0x74FBDBAC)
        call WriteRealMemory(b + 0x7294, 0x4A89240C)
        call WriteRealMemory(b + 0x7298, 0x8C48324)
        call WriteRealMemory(b + 0x729C, -0xFFFB3E)
        call WriteRealMemory(b + 0x72A0, 0x5)
        call WriteRealMemory(b + 0x72A4, -0x160E7700)
        call WriteRealMemory(b + 0x72AC, 0x5FF)
        call WriteRealMemory(b + 0x72B0, 0x6EB0000)
        call WriteRealMemory(b + 0x72B4, 0x5FF)
        call WriteRealMemory(b + 0x72B8, -0xE770000)
        call WriteRealMemory(b + 0x72BC, 0xE9)
    endfunction

    function WS_Core_EmitW_5 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x7800, 0x5FF)
        call WriteRealMemory(b + 0x7804, -0x137D0000)
        call WriteRealMemory(b + 0x7808, 0x44110F70)
        call WriteRealMemory(b + 0x780C, 0x110F1024)
        call WriteRealMemory(b + 0x7810, 0xF20244C)
        call WriteRealMemory(b + 0x7814, 0x30245411)
        call WriteRealMemory(b + 0x7818, 0x245C110F)
        call WriteRealMemory(b + 0x781C, 0x64110F40)
        call WriteRealMemory(b + 0x7820, 0x4C895024)
        call WriteRealMemory(b + 0x7824, 0x44896024)
        call WriteRealMemory(b + 0x7828, 0x54896424)
        call WriteRealMemory(b + 0x782C, 0x448B6824)
        call WriteRealMemory(b + 0x7830, -0x3F7A87DC)
        call WriteRealMemory(b + 0x7834, 0x1E5840F)
        call WriteRealMemory(b + 0x7838, 0x100F0000)
        call WriteRealMemory(b + 0x783C, 0x4110F00)
        call WriteRealMemory(b + 0x7840, 0x100FF324)
        call WriteRealMemory(b + 0x7844, 0xFF32404)
        call WriteRealMemory(b + 0x7848, 0x511)
        call WriteRealMemory(b + 0x784C, 0xFF30000)
        call WriteRealMemory(b + 0x7850, 0x4244410)
        call WriteRealMemory(b + 0x7854, 0x5110FF3)
        call WriteRealMemory(b + 0x785C, 0x44100FF3)
        call WriteRealMemory(b + 0x7860, 0xFF30824)
        call WriteRealMemory(b + 0x7864, 0x511)
        call WriteRealMemory(b + 0x7868, 0xFF30000)
        call WriteRealMemory(b + 0x786C, 0xC244410)
        call WriteRealMemory(b + 0x7870, 0x5110FF3)
        call WriteRealMemory(b + 0x7878, 0x44100FF3)
        call WriteRealMemory(b + 0x787C, 0xFF30C24)
        call WriteRealMemory(b + 0x7880, 0x424445C)
        call WriteRealMemory(b + 0x7884, 0x4C100FF3)
        call WriteRealMemory(b + 0x7888, 0xFF30824)
        call WriteRealMemory(b + 0x788C, 0xF240C5C)
        call WriteRealMemory(b + 0x7890, 0x2F0FD257)
        call WriteRealMemory(b + 0x7894, -0x7B79F036)
        call WriteRealMemory(b + 0x7898, -0xCFFFFFF)
        call WriteRealMemory(b + 0x789C, -0xC3EA1F1)
        call WriteRealMemory(b + 0x78A0, 0x5110F)
        call WriteRealMemory(b + 0x78A4, -0x5F000000)
        call WriteRealMemory(b + 0x78AC, 0xA3)
        call WriteRealMemory(b + 0x78B0, 0xFC08500)
        call WriteRealMemory(b + 0x78B4, 0x1668E)
        call WriteRealMemory(b + 0x78B8, 0x158B00)
        call WriteRealMemory(b + 0x78BC, -0x77000000)
        call WriteRealMemory(b + 0x78C0, 0x15)
        call WriteRealMemory(b + 0x78C4, 0xFD28500)
        call WriteRealMemory(b + 0x78C8, 0x1528E)
        call WriteRealMemory(b + 0x78CC, 0x6E0F6600)
        call WriteRealMemory(b + 0x78D0, -0x1BA4F020)
        call WriteRealMemory(b + 0x78D4, -0x2591F09A)
        call WriteRealMemory(b + 0x78D8, -0xC24A4F1)
        call WriteRealMemory(b + 0x78DC, -0xC1CA1F1)
        call WriteRealMemory(b + 0x78E0, 0x25110F)
        call WriteRealMemory(b + 0x78E4, -0xD000000)
        call WriteRealMemory(b + 0x78E8, 0x2404100F)
        call WriteRealMemory(b + 0x78EC, 0x55E0FF3)
        call WriteRealMemory(b + 0x78F4, 0x4110FF3)
        call WriteRealMemory(b + 0x78F8, 0x110FF324)
        call WriteRealMemory(b + 0x78FC, 0x5)
        call WriteRealMemory(b + 0x7900, 0x100FF300)
        call WriteRealMemory(b + 0x7904, -0xCFBDBB4)
        call WriteRealMemory(b + 0x7908, 0xD5E0F)
        call WriteRealMemory(b + 0x790C, -0xD000000)
        call WriteRealMemory(b + 0x7910, -0xC33A6F1)
        call WriteRealMemory(b + 0x7914, 0x244C110F)
        call WriteRealMemory(b + 0x7918, 0x110FF304)
        call WriteRealMemory(b + 0x791C, 0xD)
        call WriteRealMemory(b + 0x7920, 0x100FF300)
        call WriteRealMemory(b + 0x7924, -0xCF7DBAC)
        call WriteRealMemory(b + 0x7928, 0x155E0F)
        call WriteRealMemory(b + 0x792C, -0xD000000)
        call WriteRealMemory(b + 0x7930, 0x2454110F)
        call WriteRealMemory(b + 0x7934, 0x110FF308)
        call WriteRealMemory(b + 0x7938, 0x15)
        call WriteRealMemory(b + 0x793C, 0x100FF300)
        call WriteRealMemory(b + 0x7940, -0xCF3DBA4)
        call WriteRealMemory(b + 0x7944, 0x1D5E0F)
        call WriteRealMemory(b + 0x7948, -0xD000000)
        call WriteRealMemory(b + 0x794C, -0xC23A6F1)
        call WriteRealMemory(b + 0x7950, 0x245C110F)
        call WriteRealMemory(b + 0x7954, 0x110FF30C)
        call WriteRealMemory(b + 0x7958, 0x1D)
        call WriteRealMemory(b + 0x795C, 0x100FF300)
        call WriteRealMemory(b + 0x7960, -0xCF3DBBC)
        call WriteRealMemory(b + 0x7964, 0x24445C0F)
        call WriteRealMemory(b + 0x7968, 0x100FF304)
        call WriteRealMemory(b + 0x796C, -0xCF7DBB4)
        call WriteRealMemory(b + 0x7970, 0x240C5C0F)
        call WriteRealMemory(b + 0x7974, 0xFD2570F)
        call WriteRealMemory(b + 0x7978, -0x79F035D1)
        call WriteRealMemory(b + 0x797C, 0x9F)
        call WriteRealMemory(b + 0x7980, -0x3EA1F00D)
        call WriteRealMemory(b + 0x7984, 0x5110FF3)
        call WriteRealMemory(b + 0x798C, 0x5100FF3)
        call WriteRealMemory(b + 0x7994, -0x3FA6F00D)
        call WriteRealMemory(b + 0x7998, 0x5580FF3)
        call WriteRealMemory(b + 0x79A0, -0x3FAEF00D)
        call WriteRealMemory(b + 0x79A4, 0xD100FF3)
        call WriteRealMemory(b + 0x79AC, -0x36A6F00D)
        call WriteRealMemory(b + 0x79B0, 0xD580FF3)
        call WriteRealMemory(b + 0x79B8, -0x36AEF00D)
        call WriteRealMemory(b + 0x79BC, 0xFD2570F)
        call WriteRealMemory(b + 0x79C0, 0x5B76CA2F)
        call WriteRealMemory(b + 0x79C4, -0x3EA1F00D)
        call WriteRealMemory(b + 0x79C8, 0x5110FF3)
        call WriteRealMemory(b + 0x79D0, 0x5C7)
        call WriteRealMemory(b + 0x79D4, 0x10000)
        call WriteRealMemory(b + 0x79D8, 0x5FF0000)
        call WriteRealMemory(b + 0x79E0, 0x2444100F)
        call WriteRealMemory(b + 0x79E4, 0x4C100F10)
        call WriteRealMemory(b + 0x79E8, 0x100F2024)
        call WriteRealMemory(b + 0x79EC, 0xF302454)
        call WriteRealMemory(b + 0x79F0, 0x40245C10)
        call WriteRealMemory(b + 0x79F4, 0x2464100F)
        call WriteRealMemory(b + 0x79F8, 0x244C8B50)
        call WriteRealMemory(b + 0x79FC, 0x24448B60)
        call WriteRealMemory(b + 0x7A00, 0x24548B64)
        call WriteRealMemory(b + 0x7A04, 0x74FF5468)
        call WriteRealMemory(b + 0x7A08, 0xE87824)
        call WriteRealMemory(b + 0x7A0C, -0x39000000)
        call WriteRealMemory(b + 0x7A10, 0x5)
        call WriteRealMemory(b + 0x7A18, 0x70C48300)
        call WriteRealMemory(b + 0x7A1C, -0xFFF73E)
        call WriteRealMemory(b + 0x7A20, 0x5)
        call WriteRealMemory(b + 0x7A24, 0x5C700)
        call WriteRealMemory(b + 0x7A2C, -0x39000000)
        call WriteRealMemory(b + 0x7A30, 0x5)
        call WriteRealMemory(b + 0x7A38, 0x44100F00)
        call WriteRealMemory(b + 0x7A3C, 0x100F1024)
        call WriteRealMemory(b + 0x7A40, 0xF20244C)
        call WriteRealMemory(b + 0x7A44, 0x30245410)
        call WriteRealMemory(b + 0x7A48, 0x245C100F)
        call WriteRealMemory(b + 0x7A4C, 0x64100F40)
        call WriteRealMemory(b + 0x7A50, 0x4C8B5024)
        call WriteRealMemory(b + 0x7A54, 0x448B6024)
        call WriteRealMemory(b + 0x7A58, 0x548B6424)
        call WriteRealMemory(b + 0x7A5C, -0x3B7C97DC)
        call WriteRealMemory(b + 0x7A60, 0xE970)
        call WriteRealMemory(b + 0x7A64, 0x3D830000)
        call WriteRealMemory(b + 0x7A6C, -0x5EE18AFF)
        call WriteRealMemory(b + 0x7A74, 0x4244489)
        call WriteRealMemory(b + 0x7A78, 0x5C7)
        call WriteRealMemory(b + 0x7A80, 0x5FF0000)
        call WriteRealMemory(b + 0x7A88, 0xE9)
        call WriteRealMemory(b + 0x7A8C, 0x5FF00)
        call WriteRealMemory(b + 0x7A90, -0x17000000)
        call WriteRealMemory(b + 0x7A98, -0x79EFF00D)
        call WriteRealMemory(b + 0x7A9C, 0x114)
        call WriteRealMemory(b + 0x7AA0, 0x5110FF3)
        call WriteRealMemory(b + 0x7AA8, 0x458B509C)
        call WriteRealMemory(b + 0x7AAC, 0xA30C)
        call WriteRealMemory(b + 0x7AB0, -0x3F7B0000)
        call WriteRealMemory(b + 0x7AB4, 0xFF31574)
        call WriteRealMemory(b + 0x7AB8, -0xF3BAA7)
        call WriteRealMemory(b + 0x7ABC, 0x5)
        call WriteRealMemory(b + 0x7AC0, 0x110FF300)
        call WriteRealMemory(b + 0x7AC4, 0x5)
        call WriteRealMemory(b + 0x7AC8, -0xF11500)
        call WriteRealMemory(b + 0x7ACC, 0x5)
        call WriteRealMemory(b + 0x7AD0, 0x110FF300)
        call WriteRealMemory(b + 0x7AD4, 0x5)
        call WriteRealMemory(b + 0x7AD8, -0x1662A800)
        call WriteRealMemory(b + 0x7AE0, 0x3F4CCCCD)
        call WriteRealMemory(b + 0x7AE4, 0x3F19999A)
        call WriteRealMemory(b + 0x7AE8, 0x3F800000)
        call WriteRealMemory(b + 0x8800, 0x5FF)
        call WriteRealMemory(b + 0x8804, 0xFF30000)
        call WriteRealMemory(b + 0x8808, 0x38244410)
        call WriteRealMemory(b + 0x880C, 0x5110FF3)
        call WriteRealMemory(b + 0x8814, 0x44100FF3)
        call WriteRealMemory(b + 0x8818, 0xFF34C24)
        call WriteRealMemory(b + 0x881C, 0x511)
        call WriteRealMemory(b + 0x8820, 0xFF30000)
        call WriteRealMemory(b + 0x8824, 0x54244410)
        call WriteRealMemory(b + 0x8828, 0x5110FF3)
        call WriteRealMemory(b + 0x8830, 0x3D83)
        call WriteRealMemory(b + 0x8834, 0xF000000)
        call WriteRealMemory(b + 0x8838, 0xC28E)
        call WriteRealMemory(b + 0x883C, 0x3D8300)
        call WriteRealMemory(b + 0x8844, 0xB58E0F)
        call WriteRealMemory(b + 0x8848, 0xF660000)
        call WriteRealMemory(b + 0x884C, 0x56E)
        call WriteRealMemory(b + 0x8850, 0x5B0F0000)
        call WriteRealMemory(b + 0x8854, 0x6E0F66C0)
        call WriteRealMemory(b + 0x8858, 0x1D)
        call WriteRealMemory(b + 0x885C, -0x24A4F100)
        call WriteRealMemory(b + 0x8860, -0x3CA1F00D)
        call WriteRealMemory(b + 0x8864, 0x52F0F)
        call WriteRealMemory(b + 0x8868, 0xF000000)
        call WriteRealMemory(b + 0x886C, 0x8E86)
        call WriteRealMemory(b + 0x8870, 0x5E0FF300)
        call WriteRealMemory(b + 0x8874, 0x5)
        call WriteRealMemory(b + 0x8878, 0x110FF300)
        call WriteRealMemory(b + 0x887C, 0x5)
        call WriteRealMemory(b + 0x8880, 0x100FF300)
        call WriteRealMemory(b + 0x8884, -0xCC7DBA4)
        call WriteRealMemory(b + 0x8888, 0x1D5C0F)
        call WriteRealMemory(b + 0x888C, -0xD000000)
        call WriteRealMemory(b + 0x8890, -0xC27A6F1)
    endfunction

    function WS_Core_EmitW_6 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x8894, 0x1D580F)
        call WriteRealMemory(b + 0x8898, -0xD000000)
        call WriteRealMemory(b + 0x889C, 0x245C110F)
        call WriteRealMemory(b + 0x88A0, 0x110FF338)
        call WriteRealMemory(b + 0x88A4, 0x1D)
        call WriteRealMemory(b + 0x88A8, 0x100FF300)
        call WriteRealMemory(b + 0x88AC, -0xCB3DBA4)
        call WriteRealMemory(b + 0x88B0, 0x1D5C0F)
        call WriteRealMemory(b + 0x88B4, -0xD000000)
        call WriteRealMemory(b + 0x88B8, -0xC27A6F1)
        call WriteRealMemory(b + 0x88BC, 0x1D580F)
        call WriteRealMemory(b + 0x88C0, -0xD000000)
        call WriteRealMemory(b + 0x88C4, 0x245C110F)
        call WriteRealMemory(b + 0x88C8, 0x110FF34C)
        call WriteRealMemory(b + 0x88CC, 0x1D)
        call WriteRealMemory(b + 0x88D0, 0x100FF300)
        call WriteRealMemory(b + 0x88D4, -0xCABDBA4)
        call WriteRealMemory(b + 0x88D8, 0x1D5C0F)
        call WriteRealMemory(b + 0x88DC, -0xD000000)
        call WriteRealMemory(b + 0x88E0, -0xC27A6F1)
        call WriteRealMemory(b + 0x88E4, 0x1D580F)
        call WriteRealMemory(b + 0x88E8, -0xD000000)
        call WriteRealMemory(b + 0x88EC, 0x245C110F)
        call WriteRealMemory(b + 0x88F0, 0x110FF354)
        call WriteRealMemory(b + 0x88F4, 0x1D)
        call WriteRealMemory(b + 0x88F8, 0x5FF00)
        call WriteRealMemory(b + 0x88FC, -0xD000000)
        call WriteRealMemory(b + 0x8900, 0x2454100F)
        call WriteRealMemory(b + 0x8904, 0xE938)
        call WriteRealMemory(b + 0x8908, -0x33330000)
        call WriteRealMemory(b + 0x890C, -0x5554C134)
        call WriteRealMemory(b + 0x8910, 0x3FAA)
        call WriteRealMemory(b + 0x8C00, 0x5FF)
        call WriteRealMemory(b + 0x8C04, 0x158B0000)
        call WriteRealMemory(b + 0x8C0C, 0x5074D285)
        call WriteRealMemory(b + 0x8C10, 0x140818B)
        call WriteRealMemory(b + 0x8C14, -0x3F7B0000)
        call WriteRealMemory(b + 0x8C18, -0x137CB98C)
        call WriteRealMemory(b + 0x8C1C, 0x24448914)
        call WriteRealMemory(b + 0x8C20, 0xA110)
        call WriteRealMemory(b + 0x8C24, 0x4890000)
        call WriteRealMemory(b + 0x8C28, 0xA124)
        call WriteRealMemory(b + 0x8C2C, 0x44890000)
        call WriteRealMemory(b + 0x8C30, 0xA10424)
        call WriteRealMemory(b + 0x8C34, -0x77000000)
        call WriteRealMemory(b + 0x8C38, -0x5EF7DBBC)
        call WriteRealMemory(b + 0x8C40, 0xC244489)
        call WriteRealMemory(b + 0x8C44, 0x10244C8B)
        call WriteRealMemory(b + 0x8C48, -0xDBEB73)
        call WriteRealMemory(b + 0x8C4C, 0x35)
        call WriteRealMemory(b + 0x8C50, 0xE800)
        call WriteRealMemory(b + 0x8C54, -0x3B7D0000)
        call WriteRealMemory(b + 0x8C58, 0x5FF14)
        call WriteRealMemory(b + 0x8C5C, -0x3D000000)
        call WriteRealMemory(b + 0x8C60, 0x5FF)
        call WriteRealMemory(b + 0x8C64, 0xE90000)
        call WriteRealMemory(b + 0x9000, 0x5FF)
        call WriteRealMemory(b + 0x9004, -0x137D0000)
        call WriteRealMemory(b + 0x9008, 0x4110F20)
        call WriteRealMemory(b + 0x900C, 0x54110F24)
        call WriteRealMemory(b + 0x9010, 0xFF31024)
        call WriteRealMemory(b + 0x9014, -0xC37BAF0)
        call WriteRealMemory(b + 0x9018, 0x5110F)
        call WriteRealMemory(b + 0x901C, -0xD000000)
        call WriteRealMemory(b + 0x9020, -0x2FBAEFF1)
        call WriteRealMemory(b + 0x9024, 0x5110FF3)
        call WriteRealMemory(b + 0x902C, 0x3D83)
        call WriteRealMemory(b + 0x9030, 0xF000000)
        call WriteRealMemory(b + 0x9034, 0x948E)
        call WriteRealMemory(b + 0x9038, 0x3D8300)
        call WriteRealMemory(b + 0x9040, 0x878E0F)
        call WriteRealMemory(b + 0x9044, 0xF660000)
        call WriteRealMemory(b + 0x9048, 0x56E)
        call WriteRealMemory(b + 0x904C, 0x5B0F0000)
        call WriteRealMemory(b + 0x9050, 0x6E0F66C0)
        call WriteRealMemory(b + 0x9054, 0x15)
        call WriteRealMemory(b + 0x9058, -0x2DA4F100)
        call WriteRealMemory(b + 0x905C, -0x3DA1F00D)
        call WriteRealMemory(b + 0x9060, 0x52F0F)
        call WriteRealMemory(b + 0x9064, 0x76000000)
        call WriteRealMemory(b + 0x9068, 0x5E0FF36A)
        call WriteRealMemory(b + 0x906C, 0x5)
        call WriteRealMemory(b + 0x9070, 0x110FF300)
        call WriteRealMemory(b + 0x9074, 0x5)
        call WriteRealMemory(b + 0x9078, 0x100FF300)
        call WriteRealMemory(b + 0x907C, 0xFF3C855)
        call WriteRealMemory(b + 0x9080, 0x155C)
        call WriteRealMemory(b + 0x9084, 0xFF30000)
        call WriteRealMemory(b + 0x9088, 0xFF3D059)
        call WriteRealMemory(b + 0x908C, 0x1558)
        call WriteRealMemory(b + 0x9090, 0xFF30000)
        call WriteRealMemory(b + 0x9094, -0xC37AAEF)
        call WriteRealMemory(b + 0x9098, 0x15110F)
        call WriteRealMemory(b + 0x909C, -0xD000000)
        call WriteRealMemory(b + 0x90A0, -0x2FAAEFF1)
        call WriteRealMemory(b + 0x90A4, 0x155C0FF3)
        call WriteRealMemory(b + 0x90AC, -0x2FA6F00D)
        call WriteRealMemory(b + 0x90B0, 0x15580FF3)
        call WriteRealMemory(b + 0x90B8, 0x55110FF3)
        call WriteRealMemory(b + 0x90BC, 0x110FF3D0)
        call WriteRealMemory(b + 0x90C0, 0x15)
        call WriteRealMemory(b + 0x90C4, 0x5FF00)
        call WriteRealMemory(b + 0x90C8, -0x15000000)
        call WriteRealMemory(b + 0x90CC, 0x5FF06)
        call WriteRealMemory(b + 0x90D0, 0xF000000)
        call WriteRealMemory(b + 0x90D4, 0xF240410)
        call WriteRealMemory(b + 0x90D8, 0x10245410)
        call WriteRealMemory(b + 0x90DC, -0x74DF3B7D)
        call WriteRealMemory(b + 0x90E0, 0x570F0C46)
        call WriteRealMemory(b + 0x90E4, 0xE9C9)
        call WriteRealMemory(b + 0x90E8, -0x33330000)
        call WriteRealMemory(b + 0x90EC, -0x5554C134)
        call WriteRealMemory(b + 0x90F0, 0x3FAA)
        call WriteRealMemory(b + 0x9400, 0x5FF)
        call WriteRealMemory(b + 0x9404, -0x137D0000)
        call WriteRealMemory(b + 0x9408, 0x4110F20)
        call WriteRealMemory(b + 0x940C, 0x54110F24)
        call WriteRealMemory(b + 0x9410, 0xFF31024)
        call WriteRealMemory(b + 0x9414, -0xC1FBAF0)
        call WriteRealMemory(b + 0x9418, 0x5110F)
        call WriteRealMemory(b + 0x941C, -0xD000000)
        call WriteRealMemory(b + 0x9420, -0x17BAEFF1)
        call WriteRealMemory(b + 0x9424, 0x5110FF3)
        call WriteRealMemory(b + 0x942C, 0x3D83)
        call WriteRealMemory(b + 0x9430, 0xF000000)
        call WriteRealMemory(b + 0x9434, 0x948E)
        call WriteRealMemory(b + 0x9438, 0x3D8300)
        call WriteRealMemory(b + 0x9440, 0x878E0F)
        call WriteRealMemory(b + 0x9444, 0xF660000)
        call WriteRealMemory(b + 0x9448, 0x56E)
        call WriteRealMemory(b + 0x944C, 0x5B0F0000)
        call WriteRealMemory(b + 0x9450, 0x6E0F66C0)
        call WriteRealMemory(b + 0x9454, 0x15)
        call WriteRealMemory(b + 0x9458, -0x2DA4F100)
        call WriteRealMemory(b + 0x945C, -0x3DA1F00D)
        call WriteRealMemory(b + 0x9460, 0x52F0F)
        call WriteRealMemory(b + 0x9464, 0x76000000)
        call WriteRealMemory(b + 0x9468, 0x5E0FF36A)
        call WriteRealMemory(b + 0x946C, 0x5)
        call WriteRealMemory(b + 0x9470, 0x110FF300)
        call WriteRealMemory(b + 0x9474, 0x5)
        call WriteRealMemory(b + 0x9478, 0x100FF300)
        call WriteRealMemory(b + 0x947C, 0xFF3E055)
        call WriteRealMemory(b + 0x9480, 0x155C)
        call WriteRealMemory(b + 0x9484, 0xFF30000)
        call WriteRealMemory(b + 0x9488, 0xFF3D059)
        call WriteRealMemory(b + 0x948C, 0x1558)
        call WriteRealMemory(b + 0x9490, 0xFF30000)
        call WriteRealMemory(b + 0x9494, -0xC1FAAEF)
        call WriteRealMemory(b + 0x9498, 0x15110F)
        call WriteRealMemory(b + 0x949C, -0xD000000)
        call WriteRealMemory(b + 0x94A0, -0x17AAEFF1)
        call WriteRealMemory(b + 0x94A4, 0x155C0FF3)
        call WriteRealMemory(b + 0x94AC, -0x2FA6F00D)
        call WriteRealMemory(b + 0x94B0, 0x15580FF3)
        call WriteRealMemory(b + 0x94B8, 0x55110FF3)
        call WriteRealMemory(b + 0x94BC, 0x110FF3E8)
        call WriteRealMemory(b + 0x94C0, 0x15)
        call WriteRealMemory(b + 0x94C4, 0x5FF00)
        call WriteRealMemory(b + 0x94C8, -0x15000000)
        call WriteRealMemory(b + 0x94CC, 0x5FF06)
        call WriteRealMemory(b + 0x94D0, 0xF000000)
        call WriteRealMemory(b + 0x94D4, 0xF240410)
        call WriteRealMemory(b + 0x94D8, 0x10245410)
        call WriteRealMemory(b + 0x94DC, -0x74DF3B7D)
        call WriteRealMemory(b + 0x94E0, -0x740E76FA)
        call WriteRealMemory(b + 0x94E4, 0xE91C40)
        call WriteRealMemory(b + 0x94E8, -0x33000000)
        call WriteRealMemory(b + 0x94EC, -0x54C13334)
        call WriteRealMemory(b + 0x94F0, 0x3FAAAA)
        call WriteRealMemory(b + 0x9800, 0x3E88B439)
        call WriteRealMemory(b + 0x9804, 0x3E8F5C29)
        call WriteRealMemory(b + 0x9810, -0x7C1A76AB)
        call WriteRealMemory(b + 0x9814, 0x525104EC)
        call WriteRealMemory(b + 0x9818, -0x74F7BA75)
        call WriteRealMemory(b + 0x981C, 0xD)
        call WriteRealMemory(b + 0x9820, 0x158B00)
        call WriteRealMemory(b + 0x9824, -0x7B000000)
        call WriteRealMemory(b + 0x9828, -0x7AC48137)
        call WriteRealMemory(b + 0x982C, 0x6B377ED2)
        call WriteRealMemory(b + 0x9830, -0x2D94FC37)
        call WriteRealMemory(b + 0x9834, 0x7ED13904)
        call WriteRealMemory(b + 0x9838, 0x2A0FF32D)
        call WriteRealMemory(b + 0x983C, 0x2A0FF3C1)
        call WriteRealMemory(b + 0x9840, 0x5E0FF3CA)
        call WriteRealMemory(b + 0x9844, 0x100FF3C1)
        call WriteRealMemory(b + 0x9848, 0xFF3084D)
        call WriteRealMemory(b + 0x984C, 0xD5C)
        call WriteRealMemory(b + 0x9850, 0xFF30000)
        call WriteRealMemory(b + 0x9854, 0xFF3C859)
        call WriteRealMemory(b + 0x9858, 0xD58)
        call WriteRealMemory(b + 0x985C, 0xFF30000)
        call WriteRealMemory(b + 0x9860, -0x7403B2EF)
        call WriteRealMemory(b + 0x9864, 0x595AFC45)
        call WriteRealMemory(b + 0x9868, -0x3DA21377)
        call WriteRealMemory(b + 0x986C, 0xE80004)
        call WriteRealMemory(b + 0x9870, -0x17000000)
        call WriteRealMemory(b + 0x9878, -0x6F6F6F70)
        call WriteRealMemory(b + 0x987C, -0x6F6F6F70)
        call WriteRealMemory(b + 0x9880, -0x6F6F6F70)
    endfunction

    function WS_Core_EmitW_7 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x9884, -0x6F6F6F70)
        call WriteRealMemory(b + 0x9888, -0x6F6F6F70)
        call WriteRealMemory(b + 0x988C, -0x6F6F6F70)
        call WriteRealMemory(b + 0x9890, 0x24448B90)
        call WriteRealMemory(b + 0x9894, 0xE8500C)
        call WriteRealMemory(b + 0x9898, -0x77000000)
        call WriteRealMemory(b + 0x989C, -0x5CF3DBBC)
        call WriteRealMemory(b + 0x98A4, 0x5FF)
        call WriteRealMemory(b + 0x98A8, 0xE80000)
        call WriteRealMemory(b + 0x98AC, -0x17000000)
        call WriteRealMemory(b + 0x98B4, 0x53E58955)
        call WriteRealMemory(b + 0x98B8, -0x3176A8AA)
        call WriteRealMemory(b + 0x98BC, 0x5FF)
        call WriteRealMemory(b + 0x98C0, -0x71750000)
        call WriteRealMemory(b + 0x98C4, 0x3EC)
        call WriteRealMemory(b + 0x98C8, 0x2A74C985)
        call WriteRealMemory(b + 0x98CC, 0xE8006A)
        call WriteRealMemory(b + 0x98D0, -0x17000000)
        call WriteRealMemory(b + 0x98D4, 0x1E)
        call WriteRealMemory(b + 0x98D8, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98DC, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98E0, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98E4, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98E8, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98EC, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98F0, -0x6F6F6F70)
        call WriteRealMemory(b + 0x98F4, -0x61746F70)
        call WriteRealMemory(b + 0x98F8, 0x3DC)
        call WriteRealMemory(b + 0x98FC, 0x1174DB85)
        call WriteRealMemory(b + 0x9900, 0x3B81)
        call WriteRealMemory(b + 0x9904, 0x9750000)
        call WriteRealMemory(b + 0x9908, 0x6A038B)
        call WriteRealMemory(b + 0x990C, 0x50FFD989)
        call WriteRealMemory(b + 0x9910, 0x5B5E5F34)
        call WriteRealMemory(b + 0x9914, -0x3CA21377)
        call WriteRealMemory(b + 0x9918, 0x53E58955)
        call WriteRealMemory(b + 0x991C, -0x3176A8AA)
        call WriteRealMemory(b + 0x9920, 0x1D8B)
        call WriteRealMemory(b + 0x9924, -0x247B0000)
        call WriteRealMemory(b + 0x9928, -0x4CC6C48C)
        call WriteRealMemory(b + 0x992C, 0x3DC)
        call WriteRealMemory(b + 0x9930, -0x4474CC8B)
        call WriteRealMemory(b + 0x9934, 0x428)
        call WriteRealMemory(b + 0x9938, 0x2974FF85)
        call WriteRealMemory(b + 0x993C, 0x75C28F68)
        call WriteRealMemory(b + 0x9940, 0xE83B)
        call WriteRealMemory(b + 0x9944, 0xA30000)
        call WriteRealMemory(b + 0x9948, -0x1000000)
        call WriteRealMemory(b + 0x994C, 0x5)
        call WriteRealMemory(b + 0x9950, 0x68016A00)
        call WriteRealMemory(b + 0x9954, -0x4328F5C3)
        call WriteRealMemory(b + 0x9958, 0x57006A50)
        call WriteRealMemory(b + 0x995C, -0xE76FF96)
        call WriteRealMemory(b + 0x9960, 0xE8)
        call WriteRealMemory(b + 0x9964, 0x5B5E5F00)
        call WriteRealMemory(b + 0x9968, -0x3DA21377)
        call WriteRealMemory(b + 0x996C, 0x39810004)
        call WriteRealMemory(b + 0x9974, 0x5FF1175)
        call WriteRealMemory(b + 0x997C, -0xA9FE75)
        call WriteRealMemory(b + 0x9980, 0xE93450)
        call WriteRealMemory(b + 0x9984, -0x75000000)
        call WriteRealMemory(b + 0x9988, 0x50FF5601)
        call WriteRealMemory(b + 0x998C, 0xE93C)
        call WriteRealMemory(b + 0x9990, -0x33330000)
        call WriteRealMemory(b + 0x9994, 0x3ECC)
        call WriteRealMemory(b + 0xA810, 0xE8)
        call WriteRealMemory(b + 0xA814, 0x5FF00)
        call WriteRealMemory(b + 0xA818, -0xD000000)
        call WriteRealMemory(b + 0xA81C, -0xBBAEFF1)
        call WriteRealMemory(b + 0xA820, 0x5110FF3)
        call WriteRealMemory(b + 0xA828, 0x5110FF3)
        call WriteRealMemory(b + 0xA830, 0xA1)
        call WriteRealMemory(b + 0xA834, 0x7EC08500)
        call WriteRealMemory(b + 0xA838, 0x158B56)
        call WriteRealMemory(b + 0xA83C, -0x7B000000)
        call WriteRealMemory(b + 0xA840, 0x664C7ED2)
        call WriteRealMemory(b + 0xA844, 0xFC86E0F)
        call WriteRealMemory(b + 0xA848, 0xF66C95B)
        call WriteRealMemory(b + 0xA84C, 0x5B0FD26E)
        call WriteRealMemory(b + 0xA850, 0x5E0FF3D2)
        call WriteRealMemory(b + 0xA854, 0x110FF3CA)
        call WriteRealMemory(b + 0xA858, 0xD)
        call WriteRealMemory(b + 0xA85C, 0xD2F0F00)
        call WriteRealMemory(b + 0xA864, 0xFF32976)
        call WriteRealMemory(b + 0xA868, 0xD5E)
        call WriteRealMemory(b + 0xA86C, 0xFF30000)
        call WriteRealMemory(b + 0xA870, 0x55C)
        call WriteRealMemory(b + 0xA874, 0xFF30000)
        call WriteRealMemory(b + 0xA878, 0xFF3C159)
        call WriteRealMemory(b + 0xA87C, 0x558)
        call WriteRealMemory(b + 0xA880, 0xFF30000)
        call WriteRealMemory(b + 0xA884, -0xC0BBAEF)
        call WriteRealMemory(b + 0xA888, 0x5110F)
        call WriteRealMemory(b + 0xA88C, -0x3D000000)
        call WriteRealMemory(b + 0xA890, 0x5FF)
        call WriteRealMemory(b + 0xA894, -0x137D0000)
        call WriteRealMemory(b + 0xA898, 0x244C8920)
        call WriteRealMemory(b + 0xA89C, 0x24448B10)
        call WriteRealMemory(b + 0xA8A0, 0xFC0852C)
        call WriteRealMemory(b + 0xA8A4, 0xF284)
        call WriteRealMemory(b + 0xA8A8, 0x100F00)
        call WriteRealMemory(b + 0xA8AC, 0x2404110F)
        call WriteRealMemory(b + 0xA8B0, 0x44100FF3)
        call WriteRealMemory(b + 0xA8B4, 0xFF30424)
        call WriteRealMemory(b + 0xA8B8, 0x511)
        call WriteRealMemory(b + 0xA8BC, 0xFF30000)
        call WriteRealMemory(b + 0xA8C0, 0xC244410)
        call WriteRealMemory(b + 0xA8C4, 0x5110FF3)
        call WriteRealMemory(b + 0xA8CC, 0x5110FF3)
        call WriteRealMemory(b + 0xA8D4, 0x44100FF3)
        call WriteRealMemory(b + 0xA8D8, 0xFF30424)
        call WriteRealMemory(b + 0xA8DC, 0x511)
        call WriteRealMemory(b + 0xA8E0, 0xFF30000)
        call WriteRealMemory(b + 0xA8E4, 0xC244410)
        call WriteRealMemory(b + 0xA8E8, 0x5110FF3)
        call WriteRealMemory(b + 0xA8F0, 0xA1)
        call WriteRealMemory(b + 0xA8F4, 0xFC08500)
        call WriteRealMemory(b + 0xA8F8, 0x9E8E)
        call WriteRealMemory(b + 0xA8FC, 0x158B00)
        call WriteRealMemory(b + 0xA900, -0x7B000000)
        call WriteRealMemory(b + 0xA904, -0x6F71F02E)
        call WriteRealMemory(b + 0xA908, 0x66000000)
        call WriteRealMemory(b + 0xA90C, 0xFD06E0F)
        call WriteRealMemory(b + 0xA910, 0xF66D25B)
        call WriteRealMemory(b + 0xA914, 0x5B0FDA6E)
        call WriteRealMemory(b + 0xA918, 0x5E0FF3DB)
        call WriteRealMemory(b + 0xA91C, 0x110FF3D3)
        call WriteRealMemory(b + 0xA920, 0x15)
        call WriteRealMemory(b + 0xA924, 0x152F0F00)
        call WriteRealMemory(b + 0xA92C, 0xFF36D76)
        call WriteRealMemory(b + 0xA930, 0x155C)
        call WriteRealMemory(b + 0xA934, 0xFF30000)
        call WriteRealMemory(b + 0xA938, 0x8244410)
        call WriteRealMemory(b + 0xA93C, 0x445C0FF3)
        call WriteRealMemory(b + 0xA940, 0xFF30424)
        call WriteRealMemory(b + 0xA944, 0xFF3C259)
        call WriteRealMemory(b + 0xA948, 0x559)
        call WriteRealMemory(b + 0xA94C, 0xFF30000)
        call WriteRealMemory(b + 0xA950, 0x4244C10)
        call WriteRealMemory(b + 0xA954, -0x37A3F00D)
        call WriteRealMemory(b + 0xA958, 0x4C110FF3)
        call WriteRealMemory(b + 0xA95C, 0xFF30424)
        call WriteRealMemory(b + 0xA960, 0xD11)
        call WriteRealMemory(b + 0xA964, 0xFF30000)
        call WriteRealMemory(b + 0xA968, 0xC244C10)
        call WriteRealMemory(b + 0xA96C, -0x37A7F00D)
        call WriteRealMemory(b + 0xA970, 0x4C110FF3)
        call WriteRealMemory(b + 0xA974, 0xFF30C24)
        call WriteRealMemory(b + 0xA978, 0xD11)
        call WriteRealMemory(b + 0xA97C, 0x448B0000)
        call WriteRealMemory(b + 0xA980, 0x548B2424)
        call WriteRealMemory(b + 0xA984, 0xC8D2824)
        call WriteRealMemory(b + 0xA988, 0x50525124)
        call WriteRealMemory(b + 0xA98C, 0x1C244C8B)
        call WriteRealMemory(b + 0xA990, 0xE8)
        call WriteRealMemory(b + 0xA994, 0x20C48300)
        call WriteRealMemory(b + 0xA998, -0x7CFFF33E)
        call WriteRealMemory(b + 0xA99C, 0xE920C4)
        call WriteRealMemory(b + 0xA9A0, -0x56000000)
        call WriteRealMemory(b + 0xA9A4, -0x32C05556)
        call WriteRealMemory(b + 0xA9A8, 0x3ECCCC)
        call WriteRealMemory(b + 0xA9AC, 0x3F0000)
        call WriteRealMemory(b + 0xB810, 0x40100FF3)
        call WriteRealMemory(b + 0xB814, 0x110FF324)
        call WriteRealMemory(b + 0xB818, 0x5)
        call WriteRealMemory(b + 0xB81C, 0xD8900)
        call WriteRealMemory(b + 0xB820, -0x64000000)
        call WriteRealMemory(b + 0xB824, -0x137CADB0)
        call WriteRealMemory(b + 0xB828, 0xC110F20)
        call WriteRealMemory(b + 0xB82C, 0x54110F24)
        call WriteRealMemory(b + 0xB830, 0x5FF1024)
        call WriteRealMemory(b + 0xB838, 0xE8)
        call WriteRealMemory(b + 0xB83C, 0x110FF300)
        call WriteRealMemory(b + 0xB840, 0x5)
        call WriteRealMemory(b + 0xB844, 0xC100F00)
        call WriteRealMemory(b + 0xB848, 0x54100F24)
        call WriteRealMemory(b + 0xB84C, -0x3B7CEFDC)
        call WriteRealMemory(b + 0xB850, -0x62A7A5E0)
        call WriteRealMemory(b + 0xB854, 0x100FF3C3)
        call WriteRealMemory(b + 0xB858, 0xFF32442)
        call WriteRealMemory(b + 0xB85C, 0x511)
        call WriteRealMemory(b + 0xB860, 0xD890000)
        call WriteRealMemory(b + 0xB868, -0x7CADAF64)
        call WriteRealMemory(b + 0xB86C, 0x110F20EC)
        call WriteRealMemory(b + 0xB870, 0x110F240C)
        call WriteRealMemory(b + 0xB874, -0xEFDBAC)
        call WriteRealMemory(b + 0xB878, 0x5)
        call WriteRealMemory(b + 0xB87C, 0xE800)
        call WriteRealMemory(b + 0xB880, 0xFF30000)
        call WriteRealMemory(b + 0xB884, 0x511)
        call WriteRealMemory(b + 0xB888, 0x100F0000)
        call WriteRealMemory(b + 0xB88C, 0x100F240C)
        call WriteRealMemory(b + 0xB890, -0x7CEFDBAC)
        call WriteRealMemory(b + 0xB894, 0x585A20C4)
        call WriteRealMemory(b + 0xB898, 0xA1C39D)
        call WriteRealMemory(b + 0xB89C, -0x7B000000)
        call WriteRealMemory(b + 0xB8A0, 0x664B7EC0)
        call WriteRealMemory(b + 0xB8A4, 0xFC86E0F)
        call WriteRealMemory(b + 0xB8A8, 0x158BC95B)
        call WriteRealMemory(b + 0xB8B0, 0x3A7ED285)
    endfunction

    function WS_Core_EmitW_8 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0xB8B4, -0x2D91F09A)
        call WriteRealMemory(b + 0xB8B8, -0xC2DA4F1)
        call WriteRealMemory(b + 0xB8BC, 0x15590F)
        call WriteRealMemory(b + 0xB8C0, 0xF000000)
        call WriteRealMemory(b + 0xB8C4, 0x2676CA2F)
        call WriteRealMemory(b + 0xB8C8, -0x35A1F00D)
        call WriteRealMemory(b + 0xB8CC, 0xD110FF3)
        call WriteRealMemory(b + 0xB8D4, 0x55C0FF3)
        call WriteRealMemory(b + 0xB8DC, -0x3EA6F00D)
        call WriteRealMemory(b + 0xB8E0, 0x5580FF3)
        call WriteRealMemory(b + 0xB8E8, 0x5FF)
        call WriteRealMemory(b + 0xB8EC, -0x543D0000)
        call WriteRealMemory(b + 0xB8F0, -0x32C05556)
        call WriteRealMemory(b + 0xB8F4, 0x3ECCCC)
        call WriteRealMemory(b + 0xC810, 0x39819C)
        call WriteRealMemory(b + 0xC814, 0xF000000)
        call WriteRealMemory(b + 0xC818, 0xBB85)
        call WriteRealMemory(b + 0xC81C, 0x52535000)
        call WriteRealMemory(b + 0xC820, 0xF20EC83)
        call WriteRealMemory(b + 0xC824, 0xF240C11)
        call WriteRealMemory(b + 0xC828, 0x10245411)
        call WriteRealMemory(b + 0xC82C, 0x5FF)
        call WriteRealMemory(b + 0xC830, 0xD890000)
        call WriteRealMemory(b + 0xC838, 0x1589)
        call WriteRealMemory(b + 0xC83C, 0x428B0000)
        call WriteRealMemory(b + 0xC840, 0xA308)
        call WriteRealMemory(b + 0xC844, 0xFF30000)
        call WriteRealMemory(b + 0xC848, -0xCDBBDF0)
        call WriteRealMemory(b + 0xC84C, 0x5110F)
        call WriteRealMemory(b + 0xC850, -0x5F000000)
        call WriteRealMemory(b + 0xC858, 0x597EC085)
        call WriteRealMemory(b + 0xC85C, 0x4002E0C1)
        call WriteRealMemory(b + 0xC860, 0x3BBD231)
        call WriteRealMemory(b + 0xC864, -0x9000000)
        call WriteRealMemory(b + 0xC868, 0x1D8BF3)
        call WriteRealMemory(b + 0xC86C, -0x7B000000)
        call WriteRealMemory(b + 0xC870, 0x39427EDB)
        call WriteRealMemory(b + 0xC874, -0x76FD8928)
        call WriteRealMemory(b + 0xC878, 0x7EC085D8)
        call WriteRealMemory(b + 0xC87C, 0x2A0FF338)
        call WriteRealMemory(b + 0xC880, 0x2A0FF3C8)
        call WriteRealMemory(b + 0xC884, 0x5E0FF3D3)
        call WriteRealMemory(b + 0xC888, 0x5C0FF3D1)
        call WriteRealMemory(b + 0xC88C, 0x5)
        call WriteRealMemory(b + 0xC890, 0x590FF300)
        call WriteRealMemory(b + 0xC894, 0x580FF3C2)
        call WriteRealMemory(b + 0xC898, 0x5)
        call WriteRealMemory(b + 0xC89C, 0x110FF300)
        call WriteRealMemory(b + 0xC8A0, 0x5)
        call WriteRealMemory(b + 0xC8A4, 0x110FF300)
        call WriteRealMemory(b + 0xC8A8, 0x15)
        call WriteRealMemory(b + 0xC8AC, 0x5FF00)
        call WriteRealMemory(b + 0xC8B0, -0x15000000)
        call WriteRealMemory(b + 0xC8B4, 0x110FF312)
        call WriteRealMemory(b + 0xC8B8, 0x5)
        call WriteRealMemory(b + 0xC8BC, 0x5C700)
        call WriteRealMemory(b + 0xC8C4, 0xF3F8000)
        call WriteRealMemory(b + 0xC8C8, 0xF240C10)
        call WriteRealMemory(b + 0xC8CC, 0x10245410)
        call WriteRealMemory(b + 0xC8D0, 0x5A20C483)
        call WriteRealMemory(b + 0xC8D4, -0x3C62A7A5)
        call WriteRealMemory(b + 0xC8D8, 0x42100FF3)
        call WriteRealMemory(b + 0xC8DC, -0x333C62DC)
        call WriteRealMemory(b + 0xC900, 0x3ECCCCCD)
        call WriteRealMemory(b + 0xD010, 0x5FF)
        call WriteRealMemory(b + 0xD014, 0x35890000)
        call WriteRealMemory(b + 0xD01C, 0x1F8B6FF)
        call WriteRealMemory(b + 0xD020, 0xFF30000)
        call WriteRealMemory(b + 0xD024, 0x1F88610)
        call WriteRealMemory(b + 0xD028, 0xFF30000)
        call WriteRealMemory(b + 0xD02C, 0x511)
        call WriteRealMemory(b + 0xD030, 0xFF30000)
        call WriteRealMemory(b + 0xD034, 0x1FC8E10)
        call WriteRealMemory(b + 0xD038, 0xFF30000)
        call WriteRealMemory(b + 0xD03C, 0xD11)
        call WriteRealMemory(b + 0xD040, 0xA10000)
        call WriteRealMemory(b + 0xD044, -0x7B000000)
        call WriteRealMemory(b + 0xD048, -0x749A8140)
        call WriteRealMemory(b + 0xD04C, 0x15)
        call WriteRealMemory(b + 0xD050, 0x7ED28500)
        call WriteRealMemory(b + 0xD054, 0x6E0F665B)
        call WriteRealMemory(b + 0xD058, -0x36A4F038)
        call WriteRealMemory(b + 0xD05C, -0x2D91F09A)
        call WriteRealMemory(b + 0xD060, -0xC2DA4F1)
        call WriteRealMemory(b + 0xD064, 0x15590F)
        call WriteRealMemory(b + 0xD068, 0xF000000)
        call WriteRealMemory(b + 0xD06C, 0x4076CA2F)
        call WriteRealMemory(b + 0xD070, -0x35A1F00D)
        call WriteRealMemory(b + 0xD074, 0xD110FF3)
        call WriteRealMemory(b + 0xD07C, -0x79EFF00D)
        call WriteRealMemory(b + 0xD080, 0x1F8)
        call WriteRealMemory(b + 0xD084, 0x55C0FF3)
        call WriteRealMemory(b + 0xD08C, -0x3EA6F00D)
        call WriteRealMemory(b + 0xD090, 0x5580FF3)
        call WriteRealMemory(b + 0xD098, 0x5110FF3)
        call WriteRealMemory(b + 0xD0A0, -0x79EEF00D)
        call WriteRealMemory(b + 0xD0A4, 0x1F8)
        call WriteRealMemory(b + 0xD0A8, 0x5FF)
        call WriteRealMemory(b + 0xD0AC, 0x20EB0000)
        call WriteRealMemory(b + 0xD0B0, -0x79EFF00D)
        call WriteRealMemory(b + 0xD0B4, 0x1F8)
        call WriteRealMemory(b + 0xD0B8, 0x5110FF3)
        call WriteRealMemory(b + 0xD0C0, 0xD100FF3)
        call WriteRealMemory(b + 0xD0C8, 0xD110FF3)
        call WriteRealMemory(b + 0xD0D0, 0xE8F189)
        call WriteRealMemory(b + 0xD0D4, -0x64000000)
        call WriteRealMemory(b + 0xD0D8, 0x424448B)
        call WriteRealMemory(b + 0xD0DC, 0x1F88689)
        call WriteRealMemory(b + 0xD0E0, -0x72630000)
        call WriteRealMemory(b + 0xD0E4, -0x3CFBDB9C)
        call WriteRealMemory(b + 0xD0E8, 0x3FAAAAAB)
        call WriteRealMemory(b + 0xD0EC, 0x3ECCCCCD)
        call WriteRealMemory(b + 0xD0F0, 0x3F800000)
        call WriteRealMemory(b + 0xD810, 0x31554D54)
        call WriteRealMemory(b + 0xD81C, 0x1)
        call WriteRealMemory(b + 0xD910, 0x47D819C)
        call WriteRealMemory(b + 0xD918, 0x5FF0C75)
        call WriteRealMemory(b + 0xD920, 0x1EAE99D)
        call WriteRealMemory(b + 0xD924, 0x5FF0000)
        call WriteRealMemory(b + 0xD92C, 0xA1)
        call WriteRealMemory(b + 0xD930, 0xC39D00)
        call WriteRealMemory(b + 0xD990, 0x75C9859C)
        call WriteRealMemory(b + 0xD994, 0x5FF21)
        call WriteRealMemory(b + 0xD998, 0x50000000)
        call WriteRealMemory(b + 0xD99C, 0xC24448B)
        call WriteRealMemory(b + 0xD9A0, 0xA3)
        call WriteRealMemory(b + 0xD9A4, 0x559D5800)
        call WriteRealMemory(b + 0xD9A8, -0x367A1A77)
        call WriteRealMemory(b + 0xD9AC, 0xE8)
        call WriteRealMemory(b + 0xD9B0, 0xE900)
        call WriteRealMemory(b + 0xD9B4, 0x5FF0000)
        call WriteRealMemory(b + 0xD9BC, 0xE99D)
        call WriteRealMemory(b + 0xDB10, -0x74ADAE64)
        call WriteRealMemory(b + 0xDB14, 0x15)
        call WriteRealMemory(b + 0xDB18, 0x158900)
        call WriteRealMemory(b + 0xDB1C, -0x5F000000)
        call WriteRealMemory(b + 0xDB24, 0xA3)
        call WriteRealMemory(b + 0xDB28, 0x7ED28500)
        call WriteRealMemory(b + 0xDB2C, 0x7EC0852D)
        call WriteRealMemory(b + 0xDB30, -0xC2D7)
        call WriteRealMemory(b + 0xDB34, 0x22773FFF)
        call WriteRealMemory(b + 0xDB38, 0x4002E0C1)
        call WriteRealMemory(b + 0xDB3C, 0x3B9D231)
        call WriteRealMemory(b + 0xDB40, -0x9000000)
        call WriteRealMemory(b + 0xDB44, 0x158BF1)
        call WriteRealMemory(b + 0xDB48, 0x39000000)
        call WriteRealMemory(b + 0xDB4C, -0x76FD8930)
        call WriteRealMemory(b + 0xDB50, 0xA3D0)
        call WriteRealMemory(b + 0xDB54, 0x595A0000)
        call WriteRealMemory(b + 0xDB58, 0x5FFC39D)
        call WriteRealMemory(b + 0xDB60, 0xA1)
        call WriteRealMemory(b + 0xDB64, 0xEAEB00)
        call WriteRealMemory(b + 0xE810, 0x31444353)
        call WriteRealMemory(b + 0xE81C, 0x1)
        call WriteRealMemory(b + 0xE82C, 0x3F800000)
        call WriteRealMemory(b + 0xE880, 0x3FAAAAAB)
        call WriteRealMemory(b + 0xE884, 0x3F000000)
        call WriteRealMemory(b + 0xE910, -0xADAF64)
        call WriteRealMemory(b + 0xE914, 0x5)
        call WriteRealMemory(b + 0xE918, 0x3D8300)
        call WriteRealMemory(b + 0xE91C, 0x1000000)
        call WriteRealMemory(b + 0xE920, 0x123850F)
        call WriteRealMemory(b + 0xE924, 0x3D830000)
        call WriteRealMemory(b + 0xE92C, 0x10850F00)
        call WriteRealMemory(b + 0xE930, -0x8FFFFFF)
        call WriteRealMemory(b + 0xE934, 0x80C41)
        call WriteRealMemory(b + 0xE938, -0x7BF10000)
        call WriteRealMemory(b + 0xE93C, 0xFB)
        call WriteRealMemory(b + 0xE940, -0x7ADFBE75)
        call WriteRealMemory(b + 0xE944, -0xF7BF040)
        call WriteRealMemory(b + 0xE948, -0x75000000)
        call WriteRealMemory(b + 0xE94C, 0xFD28510)
        call WriteRealMemory(b + 0xE950, 0xE684)
        call WriteRealMemory(b + 0xE954, 0x8BA8100)
        call WriteRealMemory(b + 0xE958, 0x1)
        call WriteRealMemory(b + 0xE95C, 0xF000000)
        call WriteRealMemory(b + 0xE960, 0xD685)
        call WriteRealMemory(b + 0xE964, 0x50883900)
        call WriteRealMemory(b + 0xE968, 0xF000002)
        call WriteRealMemory(b + 0xE96C, 0xCA85)
        call WriteRealMemory(b + 0xE970, 0x40B98300)
        call WriteRealMemory(b + 0xE974, 0x1)
        call WriteRealMemory(b + 0xE978, 0xBD850F)
        call WriteRealMemory(b + 0xE97C, 0xA30000)
        call WriteRealMemory(b + 0xE980, -0x77000000)
        call WriteRealMemory(b + 0xE984, 0xD)
        call WriteRealMemory(b + 0xE988, 0xA100)
        call WriteRealMemory(b + 0xE98C, 0x158B0000)
        call WriteRealMemory(b + 0xE994, 0xA3)
        call WriteRealMemory(b + 0xE998, 0x158900)
        call WriteRealMemory(b + 0xE99C, -0x7B000000)
        call WriteRealMemory(b + 0xE9A0, -0x7371F040)
        call WriteRealMemory(b + 0xE9A4, -0x7B000000)
        call WriteRealMemory(b + 0xE9A8, -0x7B71F02E)
        call WriteRealMemory(b + 0xE9AC, -0x7D000000)
        call WriteRealMemory(b + 0xE9B0, 0x110F20EC)
        call WriteRealMemory(b + 0xE9B4, 0x110F2404)
        call WriteRealMemory(b + 0xE9B8, -0xCEFDBB4)
        call WriteRealMemory(b + 0xE9BC, -0xC3FD5F1)
        call WriteRealMemory(b + 0xE9C0, -0xC35D5F1)
    endfunction

    function WS_Core_EmitW_9 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0xE9C4, 0xD590F)
        call WriteRealMemory(b + 0xE9C8, 0xF000000)
        call WriteRealMemory(b + 0xE9CC, 0x5776C12F)
        call WriteRealMemory(b + 0xE9D0, -0x37A1F00D)
        call WriteRealMemory(b + 0xE9D4, 0xD110FF3)
        call WriteRealMemory(b + 0xE9DC, 0x2404100F)
        call WriteRealMemory(b + 0xE9E0, 0x244C100F)
        call WriteRealMemory(b + 0xE9E4, 0x20C48310)
        call WriteRealMemory(b + 0xE9E8, 0x1024548B)
        call WriteRealMemory(b + 0xE9EC, 0x4B74D285)
        call WriteRealMemory(b + 0xE9F0, 0xD89)
        call WriteRealMemory(b + 0xE9F4, 0x15890000)
        call WriteRealMemory(b + 0xE9FC, 0x5FF)
        call WriteRealMemory(b + 0xEA00, 0x585A0000)
        call WriteRealMemory(b + 0xEA04, 0x2474FF9D)
        call WriteRealMemory(b + 0xEA08, 0xE804)
        call WriteRealMemory(b + 0xEA0C, -0x38640000)
        call WriteRealMemory(b + 0xEA10, 0x5)
        call WriteRealMemory(b + 0xEA18, 0x5C700)
        call WriteRealMemory(b + 0xEA20, -0x63000000)
        call WriteRealMemory(b + 0xEA24, 0xF0004C2)
        call WriteRealMemory(b + 0xEA28, 0xF240410)
        call WriteRealMemory(b + 0xEA2C, 0x10244C10)
        call WriteRealMemory(b + 0xEA30, -0xDF3B7D)
        call WriteRealMemory(b + 0xEA34, 0x5)
        call WriteRealMemory(b + 0xEA38, -0xF11500)
        call WriteRealMemory(b + 0xEA3C, 0x5)
        call WriteRealMemory(b + 0xEA40, -0xF91500)
        call WriteRealMemory(b + 0xEA44, 0x5)
        call WriteRealMemory(b + 0xEA48, -0x62A7A600)
        call WriteRealMemory(b + 0xEA4C, 0xE9)
        call WriteRealMemory(b + 0xEC10, 0x3D83509C)
        call WriteRealMemory(b + 0xEC18, 0x31840F00)
        call WriteRealMemory(b + 0xEC1C, 0x39000001)
        call WriteRealMemory(b + 0xEC20, 0x35)
        call WriteRealMemory(b + 0xEC24, 0x25850F00)
        call WriteRealMemory(b + 0xEC28, -0xFFFFFF)
        call WriteRealMemory(b + 0xEC2C, 0x5)
        call WriteRealMemory(b + 0xEC30, 0x9AE900)
        call WriteRealMemory(b + 0xEC70, 0x3D83509C)
        call WriteRealMemory(b + 0xEC78, -0x2E7BF100)
        call WriteRealMemory(b + 0xEC7C, 0x39000000)
        call WriteRealMemory(b + 0xEC80, 0x35)
        call WriteRealMemory(b + 0xEC84, -0x3A7AF100)
        call WriteRealMemory(b + 0xEC88, -0x5F000000)
        call WriteRealMemory(b + 0xEC90, 0x874C739)
        call WriteRealMemory(b + 0xEC94, 0x5FF)
        call WriteRealMemory(b + 0xEC98, 0x34EB0000)
        call WriteRealMemory(b + 0xEC9C, 0x5FF)
        call WriteRealMemory(b + 0xECA0, -0x56170000)
        call WriteRealMemory(b + 0xECD0, 0xF20EC83)
        call WriteRealMemory(b + 0xECD4, 0xF240411)
        call WriteRealMemory(b + 0xECD8, 0x10244C11)
        call WriteRealMemory(b + 0xECDC, 0xD100FF3)
        call WriteRealMemory(b + 0xECE4, 0x44100FF3)
        call WriteRealMemory(b + 0xECE8, 0xFF32C24)
        call WriteRealMemory(b + 0xECEC, 0x511)
        call WriteRealMemory(b + 0xECF0, 0xFF30000)
        call WriteRealMemory(b + 0xECF4, 0x55C)
        call WriteRealMemory(b + 0xECF8, 0xFF30000)
        call WriteRealMemory(b + 0xECFC, 0xFF3C159)
        call WriteRealMemory(b + 0xED00, 0x558)
        call WriteRealMemory(b + 0xED04, 0xFF30000)
        call WriteRealMemory(b + 0xED08, 0x2C244411)
        call WriteRealMemory(b + 0xED0C, 0x5110FF3)
        call WriteRealMemory(b + 0xED14, 0x44100FF3)
        call WriteRealMemory(b + 0xED18, 0xFF33024)
        call WriteRealMemory(b + 0xED1C, 0x511)
        call WriteRealMemory(b + 0xED20, 0xFF30000)
        call WriteRealMemory(b + 0xED24, 0x55C)
        call WriteRealMemory(b + 0xED28, 0xFF30000)
        call WriteRealMemory(b + 0xED2C, 0xFF3C159)
        call WriteRealMemory(b + 0xED30, 0x558)
        call WriteRealMemory(b + 0xED34, 0xFF30000)
        call WriteRealMemory(b + 0xED38, 0x30244411)
        call WriteRealMemory(b + 0xED3C, 0x5110FF3)
        call WriteRealMemory(b + 0xED44, 0x2404100F)
        call WriteRealMemory(b + 0xED48, 0x244C100F)
        call WriteRealMemory(b + 0xED4C, 0x20C48310)
        call WriteRealMemory(b + 0xED50, 0xE99D58)
        call WriteRealMemory(b + 0xEF10, 0x3D839C)
        call WriteRealMemory(b + 0xEF18, 0x35391974)
        call WriteRealMemory(b + 0xEF20, 0x5FF1175)
        call WriteRealMemory(b + 0xEF28, -0x76E87463)
        call WriteRealMemory(b + 0xEF2C, 0xE950F9)
        call WriteRealMemory(b + 0xEF30, -0x1000000)
        call WriteRealMemory(b + 0xEF34, 0x5)
        call WriteRealMemory(b + 0xEF38, 0x25FF9D00)
        call WriteRealMemory(b + 0xF810, 0x314D4350)
        call WriteRealMemory(b + 0xF81C, 0x1)
        call WriteRealMemory(b + 0xF844, 0x3F800000)
        call WriteRealMemory(b + 0xF850, 0x3FAAAAAB)
        call WriteRealMemory(b + 0xF854, 0x3ECCCCCD)
        call WriteRealMemory(b + 0xF910, -0x631A76AB)
        call WriteRealMemory(b + 0xF914, -0x76B3137D)
        call WriteRealMemory(b + 0xF918, 0x5589F845)
        call WriteRealMemory(b + 0xF91C, 0x45110FF4)
        call WriteRealMemory(b + 0xF920, 0x4D110FD0)
        call WriteRealMemory(b + 0xF924, 0x5DAE0FC0)
        call WriteRealMemory(b + 0xF928, 0x5FFE0)
        call WriteRealMemory(b + 0xF92C, -0x75000000)
        call WriteRealMemory(b + 0xF930, 0xA30445)
        call WriteRealMemory(b + 0xF934, 0x3D000000)
        call WriteRealMemory(b + 0xF93C, 0x3D2574)
        call WriteRealMemory(b + 0xF940, 0x74000000)
        call WriteRealMemory(b + 0xF944, 0x3D16)
        call WriteRealMemory(b + 0xF948, 0xF740000)
        call WriteRealMemory(b + 0xF94C, 0x3D)
        call WriteRealMemory(b + 0xF950, -0xF78C00)
        call WriteRealMemory(b + 0xF954, 0x5)
        call WriteRealMemory(b + 0xF958, -0xF11500)
        call WriteRealMemory(b + 0xF95C, 0x5)
        call WriteRealMemory(b + 0xF960, -0xF91500)
        call WriteRealMemory(b + 0xF964, 0x5)
        call WriteRealMemory(b + 0xF968, 0x3D8300)
        call WriteRealMemory(b + 0xF96C, 0x1000000)
        call WriteRealMemory(b + 0xF970, 0xBD850F)
        call WriteRealMemory(b + 0xF974, 0x79830000)
        call WriteRealMemory(b + 0xF978, -0x7BF0FFAC)
        call WriteRealMemory(b + 0xF97C, 0xB3)
        call WriteRealMemory(b + 0xF980, -0x7AF7BA75)
        call WriteRealMemory(b + 0xF984, -0x577BF040)
        call WriteRealMemory(b + 0xF988, -0x5F000000)
        call WriteRealMemory(b + 0xF990, 0x158B)
        call WriteRealMemory(b + 0xF994, 0xA30000)
        call WriteRealMemory(b + 0xF998, -0x77000000)
        call WriteRealMemory(b + 0xF99C, 0x15)
        call WriteRealMemory(b + 0xF9A0, 0xFC08500)
        call WriteRealMemory(b + 0xF9A4, 0x8A8E)
        call WriteRealMemory(b + 0xF9A8, 0xFD28500)
        call WriteRealMemory(b + 0xF9AC, 0x828E)
        call WriteRealMemory(b + 0xF9B0, 0x2A0FF300)
        call WriteRealMemory(b + 0xF9B4, 0x2A0FF3C0)
        call WriteRealMemory(b + 0xF9B8, 0x590FF3CA)
        call WriteRealMemory(b + 0xF9BC, 0xD)
        call WriteRealMemory(b + 0xF9C0, -0x3ED0F100)
        call WriteRealMemory(b + 0xF9C4, 0xFF36D76)
        call WriteRealMemory(b + 0xF9C8, 0xFF3C15E)
        call WriteRealMemory(b + 0xF9CC, 0x511)
        call WriteRealMemory(b + 0xF9D0, 0x458B0000)
        call WriteRealMemory(b + 0xF9D4, 0x4508B08)
        call WriteRealMemory(b + 0xF9D8, -0xC13AA77)
        call WriteRealMemory(b + 0xF9DC, -0xCF7EFF1)
        call WriteRealMemory(b + 0xF9E0, 0xD110F)
        call WriteRealMemory(b + 0xF9E4, -0xD000000)
        call WriteRealMemory(b + 0xF9E8, 0xD5C0F)
        call WriteRealMemory(b + 0xF9EC, -0xD000000)
        call WriteRealMemory(b + 0xF9F0, -0xC37A6F1)
        call WriteRealMemory(b + 0xF9F4, 0xD580F)
        call WriteRealMemory(b + 0xF9F8, -0xD000000)
        call WriteRealMemory(b + 0xF9FC, -0x17B2EEF1)
        call WriteRealMemory(b + 0xFA00, 0xD110FF3)
        call WriteRealMemory(b + 0xFA08, 0x5FF)
        call WriteRealMemory(b + 0xFA0C, 0x458D0000)
        call WriteRealMemory(b + 0xFA10, -0x51F0AF18)
        call WriteRealMemory(b + 0xFA14, 0x100FE055)
        call WriteRealMemory(b + 0xFA18, 0x100FD045)
        call WriteRealMemory(b + 0xFA1C, 0x558BC04D)
        call WriteRealMemory(b + 0xFA20, -0x7BA740C)
        call WriteRealMemory(b + 0xFA24, -0x62038A01)
        call WriteRealMemory(b + 0xFA28, 0xE8)
        call WriteRealMemory(b + 0xFA2C, 0x5DEC8900)
        call WriteRealMemory(b + 0xFA30, -0xFFFB3E)
        call WriteRealMemory(b + 0xFA34, 0x5)
        call WriteRealMemory(b + 0xFA38, 0x55AE0F00)
        call WriteRealMemory(b + 0xFA3C, 0x45100FE0)
        call WriteRealMemory(b + 0xFA40, 0x4D100FD0)
        call WriteRealMemory(b + 0xFA44, -0xBAA7440)
        call WriteRealMemory(b + 0xFA48, -0x7BA75)
        call WriteRealMemory(b + 0xFA4C, -0x7662038B)
        call WriteRealMemory(b + 0xFA50, 0xE95DEC)
        call WriteRealMemory(b + 0x10810, 0x35534247)
        call WriteRealMemory(b + 0x1081C, 0x1)
        call WriteRealMemory(b + 0x10890, 0x3F800000)
        call WriteRealMemory(b + 0x108A0, 0x3FAAAAAB)
        call WriteRealMemory(b + 0x108A4, 0x3F000000)
        call WriteRealMemory(b + 0x108A8, 0x3F800000)
        call WriteRealMemory(b + 0x10910, 0x5251509C)
        call WriteRealMemory(b + 0x10914, 0x3D8353)
        call WriteRealMemory(b + 0x10918, 0x1000000)
        call WriteRealMemory(b + 0x1091C, 0x10F850F)
        call WriteRealMemory(b + 0x10920, 0x3D830000)
        call WriteRealMemory(b + 0x10928, 0x2850F01)
        call WriteRealMemory(b + 0x1092C, -0x7CFFFFFF)
        call WriteRealMemory(b + 0x10930, 0x3D)
        call WriteRealMemory(b + 0x10934, -0x7AF10000)
        call WriteRealMemory(b + 0x10938, 0xF5)
        call WriteRealMemory(b + 0x1093C, 0xFE81)
        call WriteRealMemory(b + 0x10940, -0x7AF10000)
        call WriteRealMemory(b + 0x10944, 0xE9)
        call WriteRealMemory(b + 0x10948, 0xA1)
        call WriteRealMemory(b + 0x1094C, 0xFC08500)
        call WriteRealMemory(b + 0x10950, 0xDC84)
        call WriteRealMemory(b + 0x10954, 0x388100)
        call WriteRealMemory(b + 0x10958, 0xF000000)
        call WriteRealMemory(b + 0x1095C, 0xD085)
        call WriteRealMemory(b + 0x10960, 0x74C73900)
        call WriteRealMemory(b + 0x10964, -0x6F47C4E3)
        call WriteRealMemory(b + 0x10968, 0x74000001)
        call WriteRealMemory(b + 0x1096C, -0x6B47C4E7)
    endfunction

    function WS_Core_EmitW_10 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x10970, 0x74000001)
        call WriteRealMemory(b + 0x10974, -0x6747C4E8)
        call WriteRealMemory(b + 0x10978, 0x74000001)
        call WriteRealMemory(b + 0x1097C, 0x1A8EE917)
        call WriteRealMemory(b + 0x10980, -0x2DCF0000)
        call WriteRealMemory(b + 0x10984, 0x1BA28EB)
        call WriteRealMemory(b + 0x10988, -0x15000000)
        call WriteRealMemory(b + 0x1098C, 0x2BA0C)
        call WriteRealMemory(b + 0x10990, 0x5EB0000)
        call WriteRealMemory(b + 0x10994, 0x3BA)
        call WriteRealMemory(b + 0x10998, 0x3F8100)
        call WriteRealMemory(b + 0x1099C, 0xF000000)
        call WriteRealMemory(b + 0x109A0, 0x8C85)
        call WriteRealMemory(b + 0x109A4, 0x20473900)
        call WriteRealMemory(b + 0x109A8, 0x83850F)
        call WriteRealMemory(b + 0x109AC, 0x3D830000)
        call WriteRealMemory(b + 0x109B4, -0x74858C00)
        call WriteRealMemory(b + 0x109B8, 0x1D)
        call WriteRealMemory(b + 0x109BC, 0xD8B00)
        call WriteRealMemory(b + 0x109C0, -0x7B000000)
        call WriteRealMemory(b + 0x109C4, -0x7A9B8125)
        call WriteRealMemory(b + 0x109C8, -0x7E9F8137)
        call WriteRealMemory(b + 0x109CC, 0x10000FB)
        call WriteRealMemory(b + 0x109D0, -0x7EA78900)
        call WriteRealMemory(b + 0x109D4, 0x10000F9)
        call WriteRealMemory(b + 0x109D8, 0x6B507700)
        call WriteRealMemory(b + 0x109DC, -0x1E3EFC25)
        call WriteRealMemory(b + 0x109E0, 0x76CB3902)
        call WriteRealMemory(b + 0x109E4, -0x763C76BA)
        call WriteRealMemory(b + 0x109E8, -0x453FCE2F)
        call WriteRealMemory(b + 0x109EC, 0x1)
        call WriteRealMemory(b + 0x109F0, 0x15B10FF0)
        call WriteRealMemory(b + 0x109F8, 0x5FF2975)
        call WriteRealMemory(b + 0x10A00, 0x1B1BE8)
        call WriteRealMemory(b + 0x10A04, -0x766F7000)
        call WriteRealMemory(b + 0x10A08, 0x1D)
        call WriteRealMemory(b + 0x10A0C, 0x3D8900)
        call WriteRealMemory(b + 0x10A10, -0x77000000)
        call WriteRealMemory(b + 0x10A14, 0xD)
        call WriteRealMemory(b + 0x10A18, 0x595A5B00)
        call WriteRealMemory(b + 0x10A1C, -0x121662A8)
        call WriteRealMemory(b + 0x10A20, -0x1000000)
        call WriteRealMemory(b + 0x10A24, 0x5)
        call WriteRealMemory(b + 0x10A28, -0xF91500)
        call WriteRealMemory(b + 0x10A2C, 0x5)
        call WriteRealMemory(b + 0x10A30, 0x595A5B00)
        call WriteRealMemory(b + 0x10A34, 0x5D6E958)
        call WriteRealMemory(b + 0x10B10, -0x631A76AB)
        call WriteRealMemory(b + 0x10B14, 0x27CEC81)
        call WriteRealMemory(b + 0x10B18, 0x45890000)
        call WriteRealMemory(b + 0x10B1C, 0x110FF3F8)
        call WriteRealMemory(b + 0x10B20, 0x68BF445)
        call WriteRealMemory(b + 0x10B24, 0x60F04589)
        call WriteRealMemory(b + 0x10B28, -0x26F7A73)
        call WriteRealMemory(b + 0x10B2C, -0x1F7C0001)
        call WriteRealMemory(b + 0x10B30, -0x23BA7610)
        call WriteRealMemory(b + 0x10B34, -0x5EFF51F1)
        call WriteRealMemory(b + 0x10B3C, -0x7227BA77)
        call WriteRealMemory(b + 0x10B40, -0x72AF2BBB)
        call WriteRealMemory(b + 0x10B44, -0x72AF2FBB)
        call WriteRealMemory(b + 0x10B48, -0x72AF33BB)
        call WriteRealMemory(b + 0x10B4C, -0x72AF37BB)
        call WriteRealMemory(b + 0x10B50, 0x4D8DC455)
        call WriteRealMemory(b + 0x10B54, 0xE8C0)
        call WriteRealMemory(b + 0x10B58, 0x5FF0000)
        call WriteRealMemory(b + 0x10B60, -0x463FAA73)
        call WriteRealMemory(b + 0x10B64, 0x6)
        call WriteRealMemory(b + 0x10B68, -0xDAFD75)
        call WriteRealMemory(b + 0x10B6C, 0x3D7FFFFF)
        call WriteRealMemory(b + 0x10B70, 0x7F800000)
        call WriteRealMemory(b + 0x10B74, 0x166830F)
        call WriteRealMemory(b + 0x10B78, -0x3D7D0000)
        call WriteRealMemory(b + 0x10B7C, -0x178AB6FC)
        call WriteRealMemory(b + 0x10B80, 0x45100FF3)
        call WriteRealMemory(b + 0x10B84, 0x452F0FC4)
        call WriteRealMemory(b + 0x10B88, 0x51860FC0)
        call WriteRealMemory(b + 0x10B8C, -0xCFFFFFF)
        call WriteRealMemory(b + 0x10B90, -0x33BAEFF1)
        call WriteRealMemory(b + 0x10B94, -0x37BAD0F1)
        call WriteRealMemory(b + 0x10B98, 0x142860F)
        call WriteRealMemory(b + 0x10B9C, -0x42170000)
        call WriteRealMemory(b + 0x10BA0, -0x74FFFFE7)
        call WriteRealMemory(b + 0x10BA4, 0x15)
        call WriteRealMemory(b + 0x10BA8, 0xA300)
        call WriteRealMemory(b + 0x10BAC, 0x15890000)
        call WriteRealMemory(b + 0x10BB4, -0x71F03F7B)
        call WriteRealMemory(b + 0x10BB8, 0x124)
        call WriteRealMemory(b + 0x10BBC, -0x71F02D7B)
        call WriteRealMemory(b + 0x10BC0, 0x11C)
        call WriteRealMemory(b + 0x10BC4, -0x3FD5F00D)
        call WriteRealMemory(b + 0x10BC8, -0x35D5F00D)
        call WriteRealMemory(b + 0x10BCC, 0xD590FF3)
        call WriteRealMemory(b + 0x10BD4, 0xFC12F0F)
        call WriteRealMemory(b + 0x10BD8, 0x10386)
        call WriteRealMemory(b + 0x10BDC, 0x5E0FF300)
        call WriteRealMemory(b + 0x10BE0, 0x110FF3C8)
        call WriteRealMemory(b + 0x10BE4, 0xD)
        call WriteRealMemory(b + 0x10BE8, 0x100FF300)
        call WriteRealMemory(b + 0x10BEC, 0x5)
        call WriteRealMemory(b + 0x10BF0, 0x5C0FF300)
        call WriteRealMemory(b + 0x10BF4, 0x590FF3C1)
        call WriteRealMemory(b + 0x10BF8, 0x5)
        call WriteRealMemory(b + 0x10BFC, 0x110FF300)
        call WriteRealMemory(b + 0x10C00, 0xFF3E045)
        call WriteRealMemory(b + 0x10C04, 0x511)
        call WriteRealMemory(b + 0x10C08, 0xFF30000)
        call WriteRealMemory(b + 0x10C0C, 0xFF3C158)
        call WriteRealMemory(b + 0x10C10, -0xC1BBAEF)
        call WriteRealMemory(b + 0x10C14, 0x5110F)
        call WriteRealMemory(b + 0x10C18, 0xF000000)
        call WriteRealMemory(b + 0x10C1C, 0xFC04510)
        call WriteRealMemory(b + 0x10C20, 0x511)
        call WriteRealMemory(b + 0x10C24, 0xFF30000)
        call WriteRealMemory(b + 0x10C28, 0x66D0457E)
        call WriteRealMemory(b + 0x10C2C, 0x5D60F)
        call WriteRealMemory(b + 0x10C30, -0x1000000)
        call WriteRealMemory(b + 0x10C34, 0x75FFD475)
        call WriteRealMemory(b + 0x10C38, -0x338A0030)
        call WriteRealMemory(b + 0x10C3C, -0x378A01)
        call WriteRealMemory(b + 0x10C40, 0x75FFE475)
        call WriteRealMemory(b + 0x10C44, 0xE8E0)
        call WriteRealMemory(b + 0x10C48, 0x458B0000)
        call WriteRealMemory(b + 0x10C4C, 0x8AE0FDC)
        call WriteRealMemory(b + 0x10C50, -0x38A009F)
        call WriteRealMemory(b + 0x10C54, -0x76E87463)
        call WriteRealMemory(b + 0x10C58, -0x78A0007)
        call WriteRealMemory(b + 0x10C5C, -0xCF7137D)
        call WriteRealMemory(b + 0x10C60, -0xBBAEFF1)
        call WriteRealMemory(b + 0x10C64, 0x44110FF3)
        call WriteRealMemory(b + 0x10C68, 0xFF30424)
        call WriteRealMemory(b + 0x10C6C, -0xC0FBAF0)
        call WriteRealMemory(b + 0x10C70, 0x2404110F)
        call WriteRealMemory(b + 0x10C74, -0x74D3AD01)
        call WriteRealMemory(b + 0x10C78, -0x676F9)
        call WriteRealMemory(b + 0x10C7C, 0x78B3050)
        call WriteRealMemory(b + 0x10C80, 0x50FFF989)
        call WriteRealMemory(b + 0x10C84, -0x749F63CC)
        call WriteRealMemory(b + 0x10C88, -0x51F023BB)
        call WriteRealMemory(b + 0x10C8C, 0xA100)
        call WriteRealMemory(b + 0x10C90, 0x453B0000)
        call WriteRealMemory(b + 0x10C94, -0xE08A28)
        call WriteRealMemory(b + 0x10C98, 0x75FFD475)
        call WriteRealMemory(b + 0x10C9C, -0x338A0030)
        call WriteRealMemory(b + 0x10CA0, -0x378A01)
        call WriteRealMemory(b + 0x10CA4, 0x75FFC475)
        call WriteRealMemory(b + 0x10CA8, 0xE8C0)
        call WriteRealMemory(b + 0x10CAC, 0x5FF0000)
        call WriteRealMemory(b + 0x10CB4, 0x5FF10EB)
        call WriteRealMemory(b + 0x10CBC, -0x6F6F6F70)
        call WriteRealMemory(b + 0x10CC0, -0x6F6F6F70)
        call WriteRealMemory(b + 0x10CC4, 0x5C79090)
        call WriteRealMemory(b + 0x10CD0, 0xFDC458B)
        call WriteRealMemory(b + 0x10CD4, -0x629EF752)
        call WriteRealMemory(b + 0x10CD8, -0x16A21377)
        call WriteRealMemory(b + 0x10CE0, 0x5FF)
        call WriteRealMemory(b + 0x10CE4, 0x5C70000)
        call WriteRealMemory(b + 0x10CF0, 0xFDC458B)
        call WriteRealMemory(b + 0x10CF4, -0x749EF752)
        call WriteRealMemory(b + 0x10CF8, 0x75FFF845)
        call WriteRealMemory(b + 0x10CFC, -0x13766204)
        call WriteRealMemory(b + 0x10D00, 0x25FF5D)
        call WriteRealMemory(b + 0x11010, 0x3D83)
        call WriteRealMemory(b + 0x11014, 0x74000000)
        call WriteRealMemory(b + 0x11018, 0x353919)
        call WriteRealMemory(b + 0x1101C, 0x75000000)
        call WriteRealMemory(b + 0x11020, 0x5FF11)
        call WriteRealMemory(b + 0x11024, -0x63000000)
        call WriteRealMemory(b + 0x11028, -0x676E875)
        call WriteRealMemory(b + 0x1102C, 0xE950)
        call WriteRealMemory(b + 0x11030, 0x5FF0000)
        call WriteRealMemory(b + 0x11038, 0x25FF9D)
        call WriteRealMemory(b + 0x12000, 0x53E58955)
        call WriteRealMemory(b + 0x12004, -0x7E63A8AA)
        call WriteRealMemory(b + 0x12008, 0x220EC)
        call WriteRealMemory(b + 0x1200C, -0xF1B7D00)
        call WriteRealMemory(b + 0x12010, -0x51F01877)
        call WriteRealMemory(b + 0x12014, 0x5D8BFC07)
        call WriteRealMemory(b + 0x12018, 0x18758B14)
        call WriteRealMemory(b + 0x1201C, 0x874DB85)
        call WriteRealMemory(b + 0x12020, -0x61CB00B5)
        call WriteRealMemory(b + 0x12024, -0x78A247B)
        call WriteRealMemory(b + 0x12028, -0x74F3B275)
        call WriteRealMemory(b + 0x1202C, 0x458B1055)
        call WriteRealMemory(b + 0x12030, -0x762F00F8)
        call WriteRealMemory(b + 0x12034, 0xFAE0FFC)
        call WriteRealMemory(b + 0x12038, -0x620F9A73)
        call WriteRealMemory(b + 0x1203C, 0x5D5B5E5F)
        call WriteRealMemory(b + 0x12040, 0x31C889C3)
        call WriteRealMemory(b + 0x12044, 0x244403D0)
        call WriteRealMemory(b + 0x12048, 0x24442B04)
        call WriteRealMemory(b + 0x1204C, 0x8C208)
        call WriteRealMemory(b + 0x12050, 0x579BDFB8)
        call WriteRealMemory(b + 0x12054, -0x76AA3CED)
        call WriteRealMemory(b + 0x12058, 0x348D56E5)
        call WriteRealMemory(b + 0x1205C, -0xFC6ACF8)
        call WriteRealMemory(b + 0x12060, 0x88A0E74)
        call WriteRealMemory(b + 0x12064, 0x42401A8A)
        call WriteRealMemory(b + 0x12068, -0xD8B26C8)
        call WriteRealMemory(b + 0x1206C, 0x5EBC031)
        call WriteRealMemory(b + 0x12070, 0x1B8)
    endfunction

    function WS_Core_EmitW_11 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x12074, 0x5D5E5B00)
        call WriteRealMemory(b + 0x12078, -0x1A76AA3D)
        call WriteRealMemory(b + 0x1207C, -0x7CACA9A9)
        call WriteRealMemory(b + 0x12080, 0x5D8B4CEC)
        call WriteRealMemory(b + 0x12084, 0x60438B08)
        call WriteRealMemory(b + 0x12088, -0x742BBA77)
        call WriteRealMemory(b + 0x1208C, 0x45896443)
        call WriteRealMemory(b + 0x12090, 0x3D038BC8)
        call WriteRealMemory(b + 0x12094, 0x31465755)
        call WriteRealMemory(b + 0x12098, 0x438B7875)
        call WriteRealMemory(b + 0x1209C, 0x9163D04)
        call WriteRealMemory(b + 0x120A0, 0x6E752026)
        call WriteRealMemory(b + 0x120A4, 0x3D08438B)
        call WriteRealMemory(b + 0x120A8, 0x13000)
        call WriteRealMemory(b + 0x120AC, 0x438B6475)
        call WriteRealMemory(b + 0x120B0, 0x32F88320)
        call WriteRealMemory(b + 0x120B4, 0x438B5C75)
        call WriteRealMemory(b + 0x120B8, 0x56754824)
        call WriteRealMemory(b + 0x120BC, -0x76D7BC73)
        call WriteRealMemory(b + 0x120C0, 0x438BB445)
        call WriteRealMemory(b + 0x120C4, -0x33BA76D8)
        call WriteRealMemory(b + 0x120C8, 0x4675C085)
        call WriteRealMemory(b + 0x120CC, 0xD47D83)
        call WriteRealMemory(b + 0x120D0, 0x7D834074)
        call WriteRealMemory(b + 0x120D4, 0x3A7400C8)
        call WriteRealMemory(b + 0x120D8, 0x100838D)
        call WriteRealMemory(b + 0x120DC, -0x44730000)
        call WriteRealMemory(b + 0x120E0, 0x740)
        call WriteRealMemory(b + 0x120E4, -0x763FBA77)
        call WriteRealMemory(b + 0x120E8, 0x44E8BC6)
        call WriteRealMemory(b + 0x120EC, -0x76F3BC73)
        call WriteRealMemory(b + 0x120F0, 0x438BB845)
        call WriteRealMemory(b + 0x120F4, -0xAE72F4)
        call WriteRealMemory(b + 0x120F8, -0x57CF9FD)
        call WriteRealMemory(b + 0x120FC, -0x38E289F9)
        call WriteRealMemory(b + 0x12100, 0xC94043)
        call WriteRealMemory(b + 0x12104, 0x68B0000)
        call WriteRealMemory(b + 0x12108, -0x38BBBC77)
        call WriteRealMemory(b + 0x1210C, 0x32443)
        call WriteRealMemory(b + 0x12110, -0x36CF0000)
        call WriteRealMemory(b + 0x12114, -0x1643B277)
        call WriteRealMemory(b + 0x12118, 0x253)
        call WriteRealMemory(b + 0x1211C, -0x17F7A973)
        call WriteRealMemory(b + 0x12120, -0xCE)
        call WriteRealMemory(b + 0x12124, -0x7A2FBA77)
        call WriteRealMemory(b + 0x12128, -0x7C2B8B40)
        call WriteRealMemory(b + 0x1212C, -0x1C6DF3A)
        call WriteRealMemory(b + 0x12130, 0x758BB775)
        call WriteRealMemory(b + 0x12134, -0x47BA7440)
        call WriteRealMemory(b + 0x12138, 0x68B108B)
        call WriteRealMemory(b + 0x1213C, -0x72BBBC77)
        call WriteRealMemory(b + 0x12140, 0x4E8B023C)
        call WriteRealMemory(b + 0x12144, 0x8568D04)
        call WriteRealMemory(b + 0x12148, 0x4D89F889)
        call WriteRealMemory(b + 0x1214C, -0xFB173C)
        call WriteRealMemory(b + 0x12150, 0x4D8BFFFF)
        call WriteRealMemory(b + 0x12154, 0x75C085C4)
        call WriteRealMemory(b + 0x12158, 0x4043C70C)
        call WriteRealMemory(b + 0x1215C, 0xC9)
        call WriteRealMemory(b + 0x12160, 0xFAE9)
        call WriteRealMemory(b + 0x12164, -0x1FBA7300)
        call WriteRealMemory(b + 0x12168, -0x2BBA74B0)
        call WriteRealMemory(b + 0x1216C, 0x5751406A)
        call WriteRealMemory(b + 0x12170, -0x3F7A2F01)
        call WriteRealMemory(b + 0x12174, 0x43C70C75)
        call WriteRealMemory(b + 0x12178, 0xCA40)
        call WriteRealMemory(b + 0x1217C, 0xDDE900)
        call WriteRealMemory(b + 0x12180, 0x458B0000)
        call WriteRealMemory(b + 0x12184, 0x1C46C7E0)
        call WriteRealMemory(b + 0x12188, 0x1)
        call WriteRealMemory(b + 0x1218C, -0x76EFA973)
        call WriteRealMemory(b + 0x12190, 0x4689C455)
        call WriteRealMemory(b + 0x12194, -0x4BBA74E8)
        call WriteRealMemory(b + 0x12198, 0x100C7)
        call WriteRealMemory(b + 0x1219C, 0x468B0000)
        call WriteRealMemory(b + 0x121A0, 0x1F88304)
        call WriteRealMemory(b + 0x121A4, 0x468A0775)
        call WriteRealMemory(b + 0x121A8, -0x14F877F0)
        call WriteRealMemory(b + 0x121AC, 0x4F88316)
        call WriteRealMemory(b + 0x121B0, -0x75B7F38A)
        call WriteRealMemory(b + 0x121B4, -0x72EFCFAC)
        call WriteRealMemory(b + 0x121B8, 0x1188070C)
        call WriteRealMemory(b + 0x121BC, 0x468BEFEB)
        call WriteRealMemory(b + 0x121C0, -0x74F876F0)
        call WriteRealMemory(b + 0x121C4, 0x558B044E)
        call WriteRealMemory(b + 0x121C8, 0x1C46C7C4)
        call WriteRealMemory(b + 0x121CC, 0x2)
        call WriteRealMemory(b + 0x121D0, 0x4D89F889)
        call WriteRealMemory(b + 0x121D4, -0x1831750)
        call WriteRealMemory(b + 0x121D8, 0x4D8BFFFF)
        call WriteRealMemory(b + 0x121DC, -0x43BA7650)
        call WriteRealMemory(b + 0x121E0, 0x40CC458B)
        call WriteRealMemory(b + 0x121E4, 0xBC7D83)
        call WriteRealMemory(b + 0x121E8, 0x75C44589)
        call WriteRealMemory(b + 0x121EC, 0x4043C709)
        call WriteRealMemory(b + 0x121F0, 0xCB)
        call WriteRealMemory(b + 0x121F4, 0x458D69EB)
        call WriteRealMemory(b + 0x121F8, 0x458B50E4)
        call WriteRealMemory(b + 0x121FC, -0x1F8A002C)
        call WriteRealMemory(b + 0x12200, -0x2F00A8AF)
        call WriteRealMemory(b + 0x12204, 0x975C085)
        call WriteRealMemory(b + 0x12208, -0x33BFBC39)
        call WriteRealMemory(b + 0x1220C, -0x15000000)
        call WriteRealMemory(b + 0x12210, 0x458B504E)
        call WriteRealMemory(b + 0x12214, 0x476FFC8)
        call WriteRealMemory(b + 0x12218, -0x95A9)
        call WriteRealMemory(b + 0x1221C, -0x3F7AA530)
        call WriteRealMemory(b + 0x12220, 0x43C70975)
        call WriteRealMemory(b + 0x12224, 0xCD40)
        call WriteRealMemory(b + 0x12228, -0x74CB1500)
        call WriteRealMemory(b + 0x1222C, 0x46C7C445)
        call WriteRealMemory(b + 0x12230, 0x31C)
        call WriteRealMemory(b + 0x12234, 0x20C68300)
        call WriteRealMemory(b + 0x12238, -0x7CD3BC77)
        call WriteRealMemory(b + 0x1223C, 0xB7432F8)
        call WriteRealMemory(b + 0x12240, -0x763BBA75)
        call WriteRealMemory(b + 0x12244, -0x151633BB)
        call WriteRealMemory(b + 0x12248, 0x31FFFFFE)
        call WriteRealMemory(b + 0x1224C, 0x2443C7C0)
        call WriteRealMemory(b + 0x12250, 0x2)
        call WriteRealMemory(b + 0x12254, -0x76BFBC77)
        call WriteRealMemory(b + 0x12258, 0x10E94443)
        call WriteRealMemory(b + 0x1225C, -0x74FFFFFF)
        call WriteRealMemory(b + 0x12260, 0x458BCC75)
        call WriteRealMemory(b + 0x12264, 0x5E6C1C0)
        call WriteRealMemory(b + 0x12268, -0x7C7239FF)
        call WriteRealMemory(b + 0x1226C, 0xE0)
        call WriteRealMemory(b + 0x12270, -0x743FBA77)
        call WriteRealMemory(b + 0x12274, 0x7E83B845)
        call WriteRealMemory(b + 0x12278, 0x8B001C)
        call WriteRealMemory(b + 0x1227C, 0xCA840F)
        call WriteRealMemory(b + 0x12280, 0x6030000)
        call WriteRealMemory(b + 0x12284, -0x76EFA973)
        call WriteRealMemory(b + 0x12288, 0x4468BC7)
        call WriteRealMemory(b + 0x1228C, -0x7633BA77)
        call WriteRealMemory(b + 0x12290, -0x1707763F)
        call WriteRealMemory(b + 0x12294, -0x242)
        call WriteRealMemory(b + 0x12298, 0x3A74C085)
        call WriteRealMemory(b + 0x1229C, 0x50E4458D)
        call WriteRealMemory(b + 0x122A0, 0x6AD4458B)
        call WriteRealMemory(b + 0x122A4, -0x338A00C0)
        call WriteRealMemory(b + 0x122A8, -0x7A2F00A9)
        call WriteRealMemory(b + 0x122AC, -0x74B78B40)
        call WriteRealMemory(b + 0x122B0, -0x77CFBBA)
        call WriteRealMemory(b + 0x122B4, -0x75F88AFF)
        call WriteRealMemory(b + 0x122B8, 0x7880846)
        call WriteRealMemory(b + 0x122BC, -0x77CBF15)
        call WriteRealMemory(b + 0x122C0, 0x480C7604)
        call WriteRealMemory(b + 0x122C4, 0x8304C8A)
        call WriteRealMemory(b + 0x122C8, -0x77F8EB73)
        call WriteRealMemory(b + 0x122CC, -0x741014F6)
        call WriteRealMemory(b + 0x122D0, 0x7890846)
        call WriteRealMemory(b + 0x122D4, 0x4D8B28EB)
        call WriteRealMemory(b + 0x122D8, 0x8568DCC)
        call WriteRealMemory(b + 0x122DC, 0x73E8F889)
        call WriteRealMemory(b + 0x122E0, -0x7A000003)
        call WriteRealMemory(b + 0x122E4, -0x72E88A40)
        call WriteRealMemory(b + 0x122E8, -0x74AF1BBB)
        call WriteRealMemory(b + 0x122EC, 0x76FFD445)
        call WriteRealMemory(b + 0x122F0, -0x338A00E8)
        call WriteRealMemory(b + 0x122F4, 0x31D0FF57)
        call WriteRealMemory(b + 0x122F8, -0x2FBA7640)
        call WriteRealMemory(b + 0x122FC, 0x458D4EEB)
        call WriteRealMemory(b + 0x12300, 0x458B50E4)
        call WriteRealMemory(b + 0x12304, 0x1876FFD4)
        call WriteRealMemory(b + 0x12308, 0x570476FF)
        call WriteRealMemory(b + 0x1230C, 0x4589D0FF)
        call WriteRealMemory(b + 0x12310, 0x458B52CC)
        call WriteRealMemory(b + 0x12314, 0x476FFC8)
        call WriteRealMemory(b + 0x12318, -0x95A9)
        call WriteRealMemory(b + 0x1231C, 0x44E8BD0)
        call WriteRealMemory(b + 0x12320, -0x76F7A973)
        call WriteRealMemory(b + 0x12324, -0x76A73BBB)
        call WriteRealMemory(b + 0x12328, -0x2D71708)
        call WriteRealMemory(b + 0x1232C, -0x3F7A0001)
        call WriteRealMemory(b + 0x12330, 0x7D83C574)
        call WriteRealMemory(b + 0x12334, -0x6AF0FF34)
        call WriteRealMemory(b + 0x12338, -0x7C3FCE3E)
        call WriteRealMemory(b + 0x1233C, 0xF00C47D)
        call WriteRealMemory(b + 0x12340, -0x2FDE3F6B)
        call WriteRealMemory(b + 0x12344, 0x31D04521)
        call WriteRealMemory(b + 0x12348, 0x1C4689C0)
        call WriteRealMemory(b + 0x1234C, -0x7C3FBA75)
        call WriteRealMemory(b + 0x12350, -0x39C6DF12)
        call WriteRealMemory(b + 0x12354, -0xE67AF1)
        call WriteRealMemory(b + 0x12358, 0x4D8BFFFF)
        call WriteRealMemory(b + 0x1235C, 0x4B8D0)
        call WriteRealMemory(b + 0x12360, -0x37D70000)
        call WriteRealMemory(b + 0x12364, -0x76DBBC77)
        call WriteRealMemory(b + 0x12368, -0x5C16B7B5)
        call WriteRealMemory(b + 0x1236C, -0x74000003)
        call WriteRealMemory(b + 0x12370, 0x658DBC45)
        call WriteRealMemory(b + 0x12374, 0x5F5E5BF4)
        call WriteRealMemory(b + 0x12378, 0xC35D)
        call WriteRealMemory(b + 0x12410, 0x3F819C)
        call WriteRealMemory(b + 0x12414, 0xF000000)
        call WriteRealMemory(b + 0x12418, 0x5385)
        call WriteRealMemory(b + 0x1241C, -0x1C76A000)
        call WriteRealMemory(b + 0x12420, 0x210EC81)
        call WriteRealMemory(b + 0x12424, -0x1B7D0000)
    endfunction

    function WS_Core_EmitW_12 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x12428, 0x4AE0FF0)
        call WriteRealMemory(b + 0x1242C, -0x31876DC)
        call WriteRealMemory(b + 0x12430, 0xA1)
        call WriteRealMemory(b + 0x12434, 0xFC08500)
        call WriteRealMemory(b + 0x12438, 0x1584)
        call WriteRealMemory(b + 0x1243C, 0x1C73FF00)
        call WriteRealMemory(b + 0x12440, -0xFB8C01)
        call WriteRealMemory(b + 0x12444, 0x35FF33)
        call WriteRealMemory(b + 0x12448, -0x1000000)
        call WriteRealMemory(b + 0x1244C, 0x10C483D0)
        call WriteRealMemory(b + 0x12450, -0x3FCEFD15)
        call WriteRealMemory(b + 0x12454, 0xF144389)
        call WriteRealMemory(b + 0x12458, -0x2376F052)
        call WriteRealMemory(b + 0x1245C, -0x2D7A629F)
        call WriteRealMemory(b + 0x12460, 0xB840F)
        call WriteRealMemory(b + 0x12464, 0x4BA0000)
        call WriteRealMemory(b + 0x12468, -0x17000000)
        call WriteRealMemory(b + 0x1246C, -0x1AC2)
        call WriteRealMemory(b + 0x12470, 0x5FF9D)
        call WriteRealMemory(b + 0x12474, -0x17000000)
        call WriteRealMemory(b + 0x12478, -0x1A4B)
        call WriteRealMemory(b + 0x12520, 0xF04F983)
        call WriteRealMemory(b + 0x12524, 0x785)
        call WriteRealMemory(b + 0x12528, 0x5FF00)
        call WriteRealMemory(b + 0x1252C, -0x3D000000)
        call WriteRealMemory(b + 0x12530, 0x8D04FF)
        call WriteRealMemory(b + 0x12534, -0x3D000000)
        call WriteRealMemory(b + 0x12560, 0x3D83)
        call WriteRealMemory(b + 0x12564, 0xF040000)
        call WriteRealMemory(b + 0x12568, 0x1785)
        call WriteRealMemory(b + 0x1256C, -0x3F827D00)
        call WriteRealMemory(b + 0x12570, 0x17850F00)
        call WriteRealMemory(b + 0x12574, -0x7F000000)
        call WriteRealMemory(b + 0x12578, 0xC47D)
        call WriteRealMemory(b + 0x1257C, -0x7AF0C080)
        call WriteRealMemory(b + 0x12580, 0xA)
        call WriteRealMemory(b + 0x12584, 0xA1)
        call WriteRealMemory(b + 0x12588, -0x19EA1700)
        call WriteRealMemory(b + 0x1258C, 0x4DE9FFFF)
        call WriteRealMemory(b + 0x12590, 0xFFFFE7)
        call WriteRealMemory(b + 0x12800, 0x57E58955)
        call WriteRealMemory(b + 0x12804, -0x137CACAA)
        call WriteRealMemory(b + 0x12808, 0x87D8B4C)
        call WriteRealMemory(b + 0x1280C, -0x769FB875)
        call WriteRealMemory(b + 0x12810, 0x478BD045)
        call WriteRealMemory(b + 0x12814, -0x2F827C9C)
        call WriteRealMemory(b + 0x12818, -0x47BA7700)
        call WriteRealMemory(b + 0x1281C, 0x3A1840F)
        call WriteRealMemory(b + 0x12820, -0x3F7B0000)
        call WriteRealMemory(b + 0x12824, 0x399840F)
        call WriteRealMemory(b + 0x12828, 0x478B0000)
        call WriteRealMemory(b + 0x1282C, -0x3BBA76F4)
        call WriteRealMemory(b + 0x12830, 0x553D078B)
        call WriteRealMemory(b + 0x12834, 0xF314657)
        call WriteRealMemory(b + 0x12838, 0x38685)
        call WriteRealMemory(b + 0x1283C, 0x4478B00)
        call WriteRealMemory(b + 0x12840, 0x2609163D)
        call WriteRealMemory(b + 0x12844, 0x78850F20)
        call WriteRealMemory(b + 0x12848, -0x74FFFFFD)
        call WriteRealMemory(b + 0x1284C, 0x3D0847)
        call WriteRealMemory(b + 0x12850, 0xF000130)
        call WriteRealMemory(b + 0x12854, 0x36A85)
        call WriteRealMemory(b + 0x12858, 0x20478B00)
        call WriteRealMemory(b + 0x1285C, 0xF32F883)
        call WriteRealMemory(b + 0x12860, 0x35E85)
        call WriteRealMemory(b + 0x12864, 0x24478B00)
        call WriteRealMemory(b + 0x12868, 0x54850F48)
        call WriteRealMemory(b + 0x1286C, -0x74FFFFFD)
        call WriteRealMemory(b + 0x12870, 0x478D2877)
        call WriteRealMemory(b + 0x12874, -0x53BA76D8)
        call WriteRealMemory(b + 0x12878, -0x7AF0097B)
        call WriteRealMemory(b + 0x1287C, 0x343)
        call WriteRealMemory(b + 0x12880, 0x3D70478B)
        call WriteRealMemory(b + 0x12884, 0x34584B54)
        call WriteRealMemory(b + 0x12888, 0x335850F)
        call WriteRealMemory(b + 0x1288C, 0x478B0000)
        call WriteRealMemory(b + 0x12890, -0x7AF0B78C)
        call WriteRealMemory(b + 0x12894, 0x32B)
        call WriteRealMemory(b + 0x12898, -0x7C87B875)
        call WriteRealMemory(b + 0x1289C, -0x7AF0CB08)
        call WriteRealMemory(b + 0x128A0, 0x31F)
        call WriteRealMemory(b + 0x128A4, 0x800878D)
        call WriteRealMemory(b + 0x128A8, 0x45890000)
        call WriteRealMemory(b + 0x128AC, -0x743C7640)
        call WriteRealMemory(b + 0x128B0, -0x3BAA74FD)
        call WriteRealMemory(b + 0x128B4, 0x1D44589)
        call WriteRealMemory(b + 0x128B8, -0x43BA7630)
        call WriteRealMemory(b + 0x128BC, -0x76E3BC75)
        call WriteRealMemory(b + 0x128C0, -0x3F7A33BB)
        call WriteRealMemory(b + 0x128C4, 0x2E8850F)
        call WriteRealMemory(b + 0x128C8, 0x4B8B0000)
        call WriteRealMemory(b + 0x128CC, -0xBE72FC)
        call WriteRealMemory(b + 0x128D0, 0xF07F883)
        call WriteRealMemory(b + 0x128D4, 0x2D987)
        call WriteRealMemory(b + 0x128D8, -0x2B827F00)
        call WriteRealMemory(b + 0x128DC, 0xCD7FFF)
        call WriteRealMemory(b + 0x128E0, 0x2CC870F)
        call WriteRealMemory(b + 0x128E4, 0x558B0000)
        call WriteRealMemory(b + 0x128E8, -0x7FFF472C)
        call WriteRealMemory(b + 0x128EC, -0x2FD6FF33)
        call WriteRealMemory(b + 0x128F0, -0x7DF037C7)
        call WriteRealMemory(b + 0x128F4, 0x2BA)
        call WriteRealMemory(b + 0x128F8, 0x25BC458B)
        call WriteRealMemory(b + 0x128FC, 0xFFF)
        call WriteRealMemory(b + 0x12900, 0x3DC801)
        call WriteRealMemory(b + 0x12904, 0xF000010)
        call WriteRealMemory(b + 0x12908, 0x2A587)
        call WriteRealMemory(b + 0x1290C, 0x75F68500)
        call WriteRealMemory(b + 0x12910, 0x60FA8131)
        call WriteRealMemory(b + 0x12914, 0xF00374E)
        call WriteRealMemory(b + 0x12918, 0x29585)
        call WriteRealMemory(b + 0x1291C, 0x5F98300)
        call WriteRealMemory(b + 0x12920, 0x28C850F)
        call WriteRealMemory(b + 0x12924, 0x7B810000)
        call WriteRealMemory(b + 0x12928, -0x1374AAF0)
        call WriteRealMemory(b + 0x1292C, 0x7F850F6A)
        call WriteRealMemory(b + 0x12930, -0x7FFFFFFE)
        call WriteRealMemory(b + 0x12934, 0xFFF147B)
        call WriteRealMemory(b + 0x12938, 0xB984)
        call WriteRealMemory(b + 0x1293C, 0x270E900)
        call WriteRealMemory(b + 0x12940, -0x17D0000)
        call WriteRealMemory(b + 0x12944, -0x7EB38AFF)
        call WriteRealMemory(b + 0x12948, 0x31D0D47D)
        call WriteRealMemory(b + 0x1294C, -0x7AF0FFF3)
        call WriteRealMemory(b + 0x12950, 0x25E)
        call WriteRealMemory(b + 0x12954, 0xF06F983)
        call WriteRealMemory(b + 0x12958, 0x25585)
        call WriteRealMemory(b + 0x1295C, 0x107B8100)
        call WriteRealMemory(b + 0x12960, -0x7C1374AB)
        call WriteRealMemory(b + 0x12964, 0x248850F)
        call WriteRealMemory(b + 0x12968, 0x7B800000)
        call WriteRealMemory(b + 0x1296C, -0x7AF01BEC)
        call WriteRealMemory(b + 0x12970, 0x23E)
        call WriteRealMemory(b + 0x12974, -0x7EA8480)
        call WriteRealMemory(b + 0x12978, 0x234850F)
        call WriteRealMemory(b + 0x1297C, 0x458B0000)
        call WriteRealMemory(b + 0x12980, -0x2BAA7440)
        call WriteRealMemory(b + 0x12984, 0x1C84589)
        call WriteRealMemory(b + 0x12988, -0x763FCE36)
        call WriteRealMemory(b + 0x1298C, 0x5589B045)
        call WriteRealMemory(b + 0x12990, -0x74B01458)
        call WriteRealMemory(b + 0x12994, -0x6CC42BAB)
        call WriteRealMemory(b + 0x12998, -0x740)
        call WriteRealMemory(b + 0x1299C, 0x210850F)
        call WriteRealMemory(b + 0x129A0, -0x74C50000)
        call WriteRealMemory(b + 0x129A4, -0x73C)
        call WriteRealMemory(b + 0x129A8, 0x204850F)
        call WriteRealMemory(b + 0x129AC, -0x6C730000)
        call WriteRealMemory(b + 0x129B0, -0x730)
        call WriteRealMemory(b + 0x129B4, -0x76EFBC73)
        call WriteRealMemory(b + 0x129B8, 0xFE8C84D)
        call WriteRealMemory(b + 0x129BC, -0x74FFFFFD)
        call WriteRealMemory(b + 0x129C0, -0x3F7A37B3)
        call WriteRealMemory(b + 0x129C4, -0x1816478B)
        call WriteRealMemory(b + 0x129C8, -0x74FFFFFF)
        call WriteRealMemory(b + 0x129CC, 0x108BC845)
        call WriteRealMemory(b + 0x129D0, 0x3B45589)
        call WriteRealMemory(b + 0x129D4, 0x55390450)
        call WriteRealMemory(b + 0x129D8, -0xF18D2C)
        call WriteRealMemory(b + 0x129DC, 0x4583B045)
        call WriteRealMemory(b + 0x129E0, 0x753920C8)
        call WriteRealMemory(b + 0x129E4, -0x141B8A50)
        call WriteRealMemory(b + 0x129E8, -0x57AA74F3)
        call WriteRealMemory(b + 0x129EC, 0x73B45539)
        call WriteRealMemory(b + 0x129F0, 0x1BCE9EA)
        call WriteRealMemory(b + 0x129F4, 0x458B0000)
        call WriteRealMemory(b + 0x129F8, 0x8538DBC)
        call WriteRealMemory(b + 0x129FC, 0x2CDE8)
        call WriteRealMemory(b + 0x12A00, -0x37BA7700)
        call WriteRealMemory(b + 0x12A04, 0x1175C085)
        call WriteRealMemory(b + 0x12A08, -0xABFB839)
        call WriteRealMemory(b + 0x12A0C, -0x74FFFFFF)
        call WriteRealMemory(b + 0x12A10, 0x44478903)
        call WriteRealMemory(b + 0x12A14, 0x1A3E9)
        call WriteRealMemory(b + 0x12A18, -0x3C7CBA00)
        call WriteRealMemory(b + 0x12A1C, 0x34FE8320)
        call WriteRealMemory(b + 0x12A20, -0x1767AF1)
        call WriteRealMemory(b + 0x12A24, 0x5D8BFFFF)
        call WriteRealMemory(b + 0x12A28, -0x3FBA7434)
        call WriteRealMemory(b + 0x12A2C, -0x3E3B8A75)
        call WriteRealMemory(b + 0x12A30, -0x3CFEFA1D)
        call WriteRealMemory(b + 0x12A34, 0x538D038B)
        call WriteRealMemory(b + 0x12A38, -0x7639FEF8)
        call WriteRealMemory(b + 0x12A3C, 0x75894447)
        call WriteRealMemory(b + 0x12A40, 0x4738BD4)
        call WriteRealMemory(b + 0x12A44, -0x762BBA75)
        call WriteRealMemory(b + 0x12A48, 0x280E8F1)
        call WriteRealMemory(b + 0x12A4C, -0x3F7B0000)
        call WriteRealMemory(b + 0x12A50, 0x47C70C75)
        call WriteRealMemory(b + 0x12A54, 0x1F540)
        call WriteRealMemory(b + 0x12A58, 0x16CE900)
        call WriteRealMemory(b + 0x12A5C, 0x438D0000)
        call WriteRealMemory(b + 0x12A60, -0x760E76F0)
        call WriteRealMemory(b + 0x12A64, -0x3D7643BB)
        call WriteRealMemory(b + 0x12A68, -0x172BBA75)
        call WriteRealMemory(b + 0x12A6C, 0x25E)
        call WriteRealMemory(b + 0x12A70, -0x7AF03F7B)
        call WriteRealMemory(b + 0x12A74, 0xB0)
        call WriteRealMemory(b + 0x12A78, 0x50E0458D)
        call WriteRealMemory(b + 0x12A7C, 0x6AD0458B)
    endfunction

    function WS_Core_EmitW_13 takes nothing returns nothing
        local integer b = wsCoreArgBase
        call WriteRealMemory(b + 0x12A80, 0x75FF5640)
        call WriteRealMemory(b + 0x12A84, -0x7A2F002C)
        call WriteRealMemory(b + 0x12A88, -0x38F38A40)
        call WriteRealMemory(b + 0x12A8C, 0x1F64047)
        call WriteRealMemory(b + 0x12A90, 0x33E90000)
        call WriteRealMemory(b + 0x12A94, -0x74FFFFFF)
        call WriteRealMemory(b + 0x12A98, 0x558BE045)
        call WriteRealMemory(b + 0x12A9C, 0x1C43C7BC)
        call WriteRealMemory(b + 0x12AA0, 0x1)
        call WriteRealMemory(b + 0x12AA4, -0x74E7BC77)
        call WriteRealMemory(b + 0x12AA8, 0xC7AC45)
        call WriteRealMemory(b + 0x12AAC, 0x1)
        call WriteRealMemory(b + 0x12AB0, -0x742BBA75)
        call WriteRealMemory(b + 0x12AB4, 0x36E8044B)
        call WriteRealMemory(b + 0x12AB8, -0x74FFFFFE)
        call WriteRealMemory(b + 0x12ABC, 0x43C70473)
        call WriteRealMemory(b + 0x12AC0, 0x21C)
        call WriteRealMemory(b + 0x12AC4, -0x43AA7500)
        call WriteRealMemory(b + 0x12AC8, -0x762BBA75)
        call WriteRealMemory(b + 0x12ACC, 0x1FCE8F1)
        call WriteRealMemory(b + 0x12AD0, -0x3F7B0000)
        call WriteRealMemory(b + 0x12AD4, 0x47C70C75)
        call WriteRealMemory(b + 0x12AD8, 0x1F740)
        call WriteRealMemory(b + 0x12ADC, 0xE8E900)
        call WriteRealMemory(b + 0x12AE0, 0x458D0000)
        call WriteRealMemory(b + 0x12AE4, 0x458B50E4)
        call WriteRealMemory(b + 0x12AE8, -0x1F8A0030)
        call WriteRealMemory(b + 0x12AEC, -0x2B8A00AA)
        call WriteRealMemory(b + 0x12AF0, -0x3F7A2F01)
        call WriteRealMemory(b + 0x12AF4, 0x47C70C75)
        call WriteRealMemory(b + 0x12AF8, 0x1F840)
        call WriteRealMemory(b + 0x12AFC, 0xC8E900)
        call WriteRealMemory(b + 0x12B00, -0x74AF0000)
        call WriteRealMemory(b + 0x12B04, 0x73FFB845)
        call WriteRealMemory(b + 0x12B08, -0x2B8A00FC)
        call WriteRealMemory(b + 0x12B0C, -0x2F000096)
        call WriteRealMemory(b + 0x12B10, 0x75C0855E)
        call WriteRealMemory(b + 0x12B14, 0x4047C70C)
        call WriteRealMemory(b + 0x12B18, 0x1F9)
        call WriteRealMemory(b + 0x12B1C, 0xA9E9)
        call WriteRealMemory(b + 0x12B20, 0x1C43C700)
        call WriteRealMemory(b + 0x12B24, 0x3)
        call WriteRealMemory(b + 0x12B28, -0x7C33BA01)
        call WriteRealMemory(b + 0x12B2C, 0xF34CC7D)
        call WriteRealMemory(b + 0x12B30, -0x10E7B)
        call WriteRealMemory(b + 0x12B34, -0x3FA27401)
        call WriteRealMemory(b + 0x12B38, 0xE80B78D)
        call WriteRealMemory(b + 0x12B3C, 0x4B8B0000)
        call WriteRealMemory(b + 0x12B40, -0x3BBA74FC)
        call WriteRealMemory(b + 0x12B44, 0x310538D)
        call WriteRealMemory(b + 0x12B48, 0x180E803)
        call WriteRealMemory(b + 0x12B4C, -0x3F7B0000)
        call WriteRealMemory(b + 0x12B50, 0x47C71575)
        call WriteRealMemory(b + 0x12B54, 0x1FA40)
        call WriteRealMemory(b + 0x12B58, -0x38FC7500)
        call WriteRealMemory(b + 0x12B5C, 0x33CC45)
        call WriteRealMemory(b + 0x12B60, 0x47890000)
        call WriteRealMemory(b + 0x12B64, -0x7C9C14BC)
        call WriteRealMemory(b + 0x12B68, -0xCC6DF3D)
        call WriteRealMemory(b + 0x12B6C, -0x70722F8B)
        call WriteRealMemory(b + 0x12B70, 0x840)
        call WriteRealMemory(b + 0x12B74, 0x100978D)
        call WriteRealMemory(b + 0x12B78, -0x60730000)
        call WriteRealMemory(b + 0x12B7C, 0x740)
        call WriteRealMemory(b + 0x12B80, -0x7CE78E75)
        call WriteRealMemory(b + 0x12B84, 0x42C720C2)
        call WriteRealMemory(b + 0x12B88, 0x3FC)
        call WriteRealMemory(b + 0x12B8C, 0x20C18300)
        call WriteRealMemory(b + 0x12B90, 0x39F87289)
        call WriteRealMemory(b + 0x12B94, 0x31E975D3)
        call WriteRealMemory(b + 0x12B98, 0x2C47C7D2)
        call WriteRealMemory(b + 0x12B9C, 0x32)
        call WriteRealMemory(b + 0x12BA0, 0x22447C7)
        call WriteRealMemory(b + 0x12BA4, -0x77000000)
        call WriteRealMemory(b + 0x12BA8, 0x57894057)
        call WriteRealMemory(b + 0x12BAC, 0x114E944)
        call WriteRealMemory(b + 0x12BB0, 0x47C70000)
        call WriteRealMemory(b + 0x12BB4, 0x1F440)
        call WriteRealMemory(b + 0x12BB8, 0x44778900)
        call WriteRealMemory(b + 0x12BBC, 0x32447C7)
        call WriteRealMemory(b + 0x12BC0, 0x31000000)
        call WriteRealMemory(b + 0x12BC4, 0xFCE9C0)
        call WriteRealMemory(b + 0x12BC8, 0x458B0000)
        call WriteRealMemory(b + 0x12BCC, 0x458940CC)
        call WriteRealMemory(b + 0x12BD0, -0x33B20034)
        call WriteRealMemory(b + 0x12BD4, -0x7433A275)
        call WriteRealMemory(b + 0x12BD8, -0x1C3E3FBB)
        call WriteRealMemory(b + 0x12BDC, -0x7C3CFEFB)
        call WriteRealMemory(b + 0x12BE0, 0xF001C7B)
        call WriteRealMemory(b + 0x12BE4, 0xBE84)
        call WriteRealMemory(b + 0x12BE8, 0x4738B00)
        call WriteRealMemory(b + 0x12BEC, -0x723BBA75)
        call WriteRealMemory(b + 0x12BF0, 0x3031053)
        call WriteRealMemory(b + 0x12BF4, 0x4589F189)
        call WriteRealMemory(b + 0x12BF8, 0xD0E8D4)
        call WriteRealMemory(b + 0x12BFC, -0x3F7B0000)
        call WriteRealMemory(b + 0x12C00, 0x458D2874)
        call WriteRealMemory(b + 0x12C04, 0x458B50E4)
        call WriteRealMemory(b + 0x12C08, 0x56406AD0)
        call WriteRealMemory(b + 0x12C0C, -0x2B8A01)
        call WriteRealMemory(b + 0x12C10, 0x74C085D0)
        call WriteRealMemory(b + 0x12C14, 0x8438D3B)
        call WriteRealMemory(b + 0x12C18, -0x76FBB475)
        call WriteRealMemory(b + 0x12C1C, -0x3D7643BB)
        call WriteRealMemory(b + 0x12C20, -0x172BBA75)
        call WriteRealMemory(b + 0x12C24, 0xC9)
        call WriteRealMemory(b + 0x12C28, 0x438D2DEB)
        call WriteRealMemory(b + 0x12C2C, -0x760E76F8)
        call WriteRealMemory(b + 0x12C30, -0x3D7643BB)
        call WriteRealMemory(b + 0x12C34, -0x172BBA75)
        call WriteRealMemory(b + 0x12C38, 0x92)
        call WriteRealMemory(b + 0x12C3C, 0x1775C085)
        call WriteRealMemory(b + 0x12C40, 0x50E4458D)
        call WriteRealMemory(b + 0x12C44, -0x2FBA75)
        call WriteRealMemory(b + 0x12C48, -0xA9E78D)
        call WriteRealMemory(b + 0x12C4C, -0x2F002B8B)
        call WriteRealMemory(b + 0x12C50, 0x4589C031)
        call WriteRealMemory(b + 0x12C54, -0x72AF1438)
        call WriteRealMemory(b + 0x12C58, -0x74AF1BBB)
        call WriteRealMemory(b + 0x12C5C, 0x73FFD045)
        call WriteRealMemory(b + 0x12C60, 0x473FF18)
        call WriteRealMemory(b + 0x12C64, -0x2B8A01)
        call WriteRealMemory(b + 0x12C68, -0x4BBA7630)
        call WriteRealMemory(b + 0x12C6C, -0x47BA74AE)
        call WriteRealMemory(b + 0x12C70, -0xFB8C01)
        call WriteRealMemory(b + 0x12C74, -0x952B8B)
        call WriteRealMemory(b + 0x12C78, 0x4B8BD0FF)
        call WriteRealMemory(b + 0x12C7C, -0x43AA74FC)
        call WriteRealMemory(b + 0x12C80, -0x74A73977)
        call WriteRealMemory(b + 0x12C84, 0x43E8D445)
        call WriteRealMemory(b + 0x12C88, -0x7B000000)
        call WriteRealMemory(b + 0x12C8C, -0x7C3E8B40)
        call WriteRealMemory(b + 0x12C90, 0xF00B47D)
        call WriteRealMemory(b + 0x12C94, -0x3FCE3D6B)
        call WriteRealMemory(b + 0x12C98, -0x6AF0097B)
        call WriteRealMemory(b + 0x12C9C, 0x21D021C0)
        call WriteRealMemory(b + 0x12CA0, -0x3FCE37BB)
        call WriteRealMemory(b + 0x12CA4, -0x7CE3BC77)
        call WriteRealMemory(b + 0x12CA8, 0xF00CC7D)
        call WriteRealMemory(b + 0x12CAC, -0xDF7B)
        call WriteRealMemory(b + 0x12CB0, -0x378A7401)
        call WriteRealMemory(b + 0x12CB4, 0x4B8)
        call WriteRealMemory(b + 0x12CB8, -0x760FD700)
        call WriteRealMemory(b + 0x12CBC, 0x77892447)
        call WriteRealMemory(b + 0x12CC0, -0x10216B8)
        call WriteRealMemory(b + 0x12CC4, 0x658DFFFF)
        call WriteRealMemory(b + 0x12CC8, 0x5F5E5BF4)
        call WriteRealMemory(b + 0x12CCC, -0x76AA3CA3)
        call WriteRealMemory(b + 0x12CD0, 0x348D56E5)
        call WriteRealMemory(b + 0x12CD4, -0xFC6ACF8)
        call WriteRealMemory(b + 0x12CD8, 0x88A0E74)
        call WriteRealMemory(b + 0x12CDC, 0x42401A8A)
        call WriteRealMemory(b + 0x12CE0, -0xD8B26C8)
        call WriteRealMemory(b + 0x12CE4, 0x5EBC031)
        call WriteRealMemory(b + 0x12CE8, 0x1B8)
        call WriteRealMemory(b + 0x12CEC, 0x5D5E5B00)
        call WriteRealMemory(b + 0x12CF0, -0x1A76AA3D)
        call WriteRealMemory(b + 0x12CF4, -0x3C76ACAA)
        call WriteRealMemory(b + 0x12CF8, -0x35762F77)
        call WriteRealMemory(b + 0x12CFC, 0x7703F983)
        call WriteRealMemory(b + 0x12D00, 0x39C2010F)
        call WriteRealMemory(b + 0x12D04, -0x75E28B30)
        call WriteRealMemory(b + 0x12D08, -0x77BFBCF8)
        call WriteRealMemory(b + 0x12D0C, -0xC1400B5)
        call WriteRealMemory(b + 0x12D10, 0x7404FA83)
        call WriteRealMemory(b + 0x12D14, 0xC8A4A0B)
        call WriteRealMemory(b + 0x12D18, 0x13348D10)
        call WriteRealMemory(b + 0x12D1C, -0xF14F178)
        call WriteRealMemory(b + 0x12D20, 0x389008B)
        call WriteRealMemory(b + 0x12D24, -0x3CA2A1A5)
    endfunction

    function WS_Core_FixW_0 takes nothing returns nothing
        local integer c = wsCoreArgBase
        local integer g = wsCoreArgGame
        local integer p = wsCoreArgPid
        call WriteRealMemory(c + 0x131, -0xB81AE - g + c)
        call WriteRealMemory(c + 0x151, -0x96829 - g + c)
        call WriteRealMemory(c + 0x171, -0x9F1D8 - g + c)
        call WriteRealMemory(c + 0x191, -0xD2AE6 - g + c)
        call WriteRealMemory(c + 0x1A9, 0xBBD354 + g)
        call WriteRealMemory(c + 0x1B1, -0xD6F4D - g + c)
        call WriteRealMemory(c + 0x1C9, 0xBBD354 + g)
        call WriteRealMemory(c + 0x1D1, -0xD681A - g + c)
        call WriteRealMemory(c + 0x1F1, -0x39DCC4 - g + c)
        call WriteRealMemory(c + 0x211, -0x39DCF3 - g + c)
        call WriteRealMemory(c + 0x231, -0x39DDE7 - g + c)
        call WriteRealMemory(c + 0x251, -0x39DE22 - g + c)
        call WriteRealMemory(c + 0x271, -0xB6EEC - g + c)
        call WriteRealMemory(c + 0x291, -0x9D4E8 - g + c)
        call WriteRealMemory(c + 0x2B1, -0x39D62E - g + c)
        call WriteRealMemory(c + 0x2D1, -0xB7D90 - g + c)
        call WriteRealMemory(c + 0x2F1, -0x360DCA - g + c)
        call WriteRealMemory(c + 0x311, -0x33EF4A - g + c)
        call WriteRealMemory(c + 0x331, -0x1887D3 - g + c)
        call WriteRealMemory(c + 0x351, -0x3509CE - g + c)
        call WriteRealMemory(c + 0x371, -0x98E5A - g + c)
        call WriteRealMemory(c + 0x391, -0x36F186 - g + c)
        call WriteRealMemory(c + 0x3B1, -0x3A289F - g + c)
        call WriteRealMemory(c + 0x3C8, 0x95179C + g)
        call WriteRealMemory(c + 0x3D0, 0x9800 + c)
        call WriteRealMemory(c + 0x3E8, 0x994EC4 + g)
        call WriteRealMemory(c + 0x3F0, 0x9804 + c)
        call WriteRealMemory(c + 0x451, -0x341AD7 - g + c)
        call WriteRealMemory(c + 0x471, -0x341496 - g + c)
        call WriteRealMemory(c + 0x491, -0x9237D - g + c)
        call WriteRealMemory(c + 0x4A8, 0x9BB50 + g)
        call WriteRealMemory(c + 0x4B0, 0x98B4 + c)
        call WriteRealMemory(c + 0x4C8, 0xB9B80 + g)
        call WriteRealMemory(c + 0x4D0, 0x9918 + c)
        call WriteRealMemory(c + 0x4F1, -0xBF072 - g + c)
        call WriteRealMemory(c + 0x511, -0xBEF8E - g + c)
        call WriteRealMemory(c + 0x531, -0x9FA24 - g + c)
        call WriteRealMemory(c + 0x551, -0x9FA47 - g + c)
        call WriteRealMemory(c + 0x571, -0xB1BDB - g + c)
        call WriteRealMemory(c + 0x591, -0xA235A - g + c)
        call WriteRealMemory(c + 0x5A9, 0xBBD354 + g)
        call WriteRealMemory(c + 0x5B1, -0xCDF9D - g + c)
        call WriteRealMemory(c + 0x5D1, -0xCA689 - g + c)
        call WriteRealMemory(c + 0x5E8, 0x99210 + g)
        call WriteRealMemory(c + 0x5F0, 0xE910 + c)
        call WriteRealMemory(c + 0x611, -0x8A7CC - g + c)
        call WriteRealMemory(c + 0x631, -0x8A93B - g + c)
        call WriteRealMemory(c + 0x651, -0xA439B - g + c)
        call WriteRealMemory(c + 0x671, -0xA4405 - g + c)
        call WriteRealMemory(c + 0x691, -0xA4422 - g + c)
        call WriteRealMemory(c + 0x6B1, -0xA4597 - g + c)
        call WriteRealMemory(c + 0x6D1, -0xA45B0 - g + c)
        call WriteRealMemory(c + 0x6F1, -0xA45D2 - g + c)
        call WriteRealMemory(c + 0x711, -0xA3978 - g + c)
        call WriteRealMemory(c + 0x731, -0x88B24 - g + c)
        call WriteRealMemory(c + 0x2009, 0x2088 + c)
        call WriteRealMemory(c + 0x2011, 0x2090 + c)
        call WriteRealMemory(c + 0x2018, 0x1084 + c)
        call WriteRealMemory(c + 0x2029, 0x1088 + c)
        call WriteRealMemory(c + 0x203C, 0x2080 + c)
        call WriteRealMemory(c + 0x204D, 0x2098 + c)
        call WriteRealMemory(c + 0x2055, 0x2084 + c)
        call WriteRealMemory(c + 0x2061, 0x2084 + c)
        call WriteRealMemory(c + 0x2067, 0x208C + c)
        call WriteRealMemory(c + 0x206F, 0x2094 + c)
        call WriteRealMemory(c + 0x2075, 0xB8137 + g - c)
        call WriteRealMemory(c + 0x2404, 0x25D6 + c)
        call WriteRealMemory(c + 0x240A, 0x25DA + c)
        call WriteRealMemory(c + 0x2413, 0x25DE + c)
        call WriteRealMemory(c + 0x2419, 0xC97D0 + g)
        call WriteRealMemory(c + 0x2421, 0x368480 + g)
        call WriteRealMemory(c + 0x2429, 0x3A4900 + g)
        call WriteRealMemory(c + 0x2431, 0x352BF0 + g)
        call WriteRealMemory(c + 0x2439, 0x3A45A0 + g)
        call WriteRealMemory(c + 0x244C, 0x25C2 + c)
        call WriteRealMemory(c + 0x2454, 0x25C6 + c)
        call WriteRealMemory(c + 0x245C, 0x25CA + c)
        call WriteRealMemory(c + 0x2464, 0x25CE + c)
        call WriteRealMemory(c + 0x246C, 0x25D2 + c)
        call WriteRealMemory(c + 0x2474, 0xA2300 + g)
        call WriteRealMemory(c + 0x247C, 0xB7E50 + g)
        call WriteRealMemory(c + 0x2484, 0xA3680 + g)
        call WriteRealMemory(c + 0x248E, 0x25AE + c)
        call WriteRealMemory(c + 0x2496, 0x25B2 + c)
        call WriteRealMemory(c + 0x249E, 0x25B6 + c)
        call WriteRealMemory(c + 0x24A6, 0x25BA + c)
        call WriteRealMemory(c + 0x24AE, 0x25BE + c)
        call WriteRealMemory(c + 0x24BA, 0x96F76 + g - c)
        call WriteRealMemory(c + 0x24C4, 0x1084 + c)
        call WriteRealMemory(c + 0x24D4, 0x1088 + c)
        call WriteRealMemory(c + 0x24E7, 0x25A2 + c)
        call WriteRealMemory(c + 0x24F8, 0x25E2 + c)
        call WriteRealMemory(c + 0x2517, 0x25E6 + c)
        call WriteRealMemory(c + 0x251F, 0x25EA + c)
        call WriteRealMemory(c + 0x2533, 0x25A6 + c)
        call WriteRealMemory(c + 0x253F, 0x25A6 + c)
        call WriteRealMemory(c + 0x2558, 0x25EE + c)
        call WriteRealMemory(c + 0x256A, 0x25F2 + c)
        call WriteRealMemory(c + 0x2570, 0x25AA + c)
        call WriteRealMemory(c + 0x259E, 0x96EA7 + g - c)
        call WriteRealMemory(c + 0x3002, 0x3260 + c)
        call WriteRealMemory(c + 0x3008, 0x3278 + c)
        call WriteRealMemory(c + 0x3010, 0x98C3EC + g)
        call WriteRealMemory(c + 0x3021, 0x327C + c)
        call WriteRealMemory(c + 0x3027, 0xA2300 + g)
        call WriteRealMemory(c + 0x302F, 0x3A45A0 + g)
        call WriteRealMemory(c + 0x3037, 0x3274 + c)
        call WriteRealMemory(c + 0x3042, 0x3A45A0 + g)
        call WriteRealMemory(c + 0x304A, 0x326C + c)
        call WriteRealMemory(c + 0x3052, 0x3270 + c)
        call WriteRealMemory(c + 0x3064, 0x1084 + c)
        call WriteRealMemory(c + 0x3079, 0x1088 + c)
        call WriteRealMemory(c + 0x3090, 0x3258 + c)
        call WriteRealMemory(c + 0x30A1, 0x3280 + c)
        call WriteRealMemory(c + 0x30B8, 0x3284 + c)
        call WriteRealMemory(c + 0x30C5, 0x325C + c)
        call WriteRealMemory(c + 0x30D1, 0x325C + c)
        call WriteRealMemory(c + 0x30DE, 0x3288 + c)
        call WriteRealMemory(c + 0x30E4, 0x3264 + c)
        call WriteRealMemory(c + 0x30EA, 0x328C + c)
        call WriteRealMemory(c + 0x30F0, 0x965EC + g - c)
        call WriteRealMemory(c + 0x3100, 0x328C + c)
        call WriteRealMemory(c + 0x310C, 0x3268 + c)
        call WriteRealMemory(c + 0x3111, 0x965CB + g - c)
        call WriteRealMemory(c + 0x3117, 0x3290 + c)
        call WriteRealMemory(c + 0x3130, 0x32B4 + c)
        call WriteRealMemory(c + 0x3138, 0x32B8 + c)
        call WriteRealMemory(c + 0x313D, 0x328C + c)
        call WriteRealMemory(c + 0x3142, 0x32BC + c)
        call WriteRealMemory(c + 0x3148, 0x9922FC + g)
        call WriteRealMemory(c + 0x3150, 0x98DCD0 + g)
        call WriteRealMemory(c + 0x3158, 0x98C3EC + g)
        call WriteRealMemory(c + 0x3160, 0x97C3F8 + g)
        call WriteRealMemory(c + 0x3168, 0x328C + c)
        call WriteRealMemory(c + 0x3173, 0x32A4 + c)
        call WriteRealMemory(c + 0x317B, 0x32A8 + c)
        call WriteRealMemory(c + 0x3183, 0x32AC + c)
        call WriteRealMemory(c + 0x318B, 0x32B0 + c)
        call WriteRealMemory(c + 0x3193, 0x329C + c)
        call WriteRealMemory(c + 0x319E, 0x3298 + c)
        call WriteRealMemory(c + 0x31B3, 0x32C0 + c)
        call WriteRealMemory(c + 0x31CA, 0x1084 + c)
        call WriteRealMemory(c + 0x31DB, 0x1088 + c)
        call WriteRealMemory(c + 0x31EE, 0x3258 + c)
        call WriteRealMemory(c + 0x31FF, 0x32C8 + c)
        call WriteRealMemory(c + 0x320B, 0x325C + c)
        call WriteRealMemory(c + 0x3217, 0x325C + c)
        call WriteRealMemory(c + 0x3223, 0x32C4 + c)
        call WriteRealMemory(c + 0x3229, 0x3294 + c)
        call WriteRealMemory(c + 0x3231, 0x32A0 + c)
        call WriteRealMemory(c + 0x323D, 0x32C4 + c)
        call WriteRealMemory(c + 0x3254, 0xBA208 + g - c)
        call WriteRealMemory(c + 0x4002, 0x41E2 + c)
        call WriteRealMemory(c + 0x4008, 0x41B2 + c)
        call WriteRealMemory(c + 0x4024, 0x41DA + c)
        call WriteRealMemory(c + 0x402A, 0x41DE + c)
        call WriteRealMemory(c + 0x4033, 0xDF009 + g)
        call WriteRealMemory(c + 0x403A, 0xDF27A + g)
        call WriteRealMemory(c + 0x4041, 0xE087B + g)
        call WriteRealMemory(c + 0x404E, 0x41BE + c)
        call WriteRealMemory(c + 0x4059, 0x41C2 + c)
        call WriteRealMemory(c + 0x4064, 0x41C6 + c)
        call WriteRealMemory(c + 0x4074, 0x41DE + c)
        call WriteRealMemory(c + 0x407A, 0x17F6CE + g)
        call WriteRealMemory(c + 0x4082, 0x877A41 + g)
        call WriteRealMemory(c + 0x408C, 0x41CA + c)
        call WriteRealMemory(c + 0x4094, 0x41CE + c)
        call WriteRealMemory(c + 0x409A, 0x41BA + c)
        call WriteRealMemory(c + 0x40A2, 0x41E2 + c)
        call WriteRealMemory(c + 0x40AA, 0x41E6 + c)
        call WriteRealMemory(c + 0x40B5, 0x41D2 + c)
        call WriteRealMemory(c + 0x40BB, 0x41BA + c)
        call WriteRealMemory(c + 0x40C3, 0x41E2 + c)
        call WriteRealMemory(c + 0x40CB, 0x41E6 + c)
        call WriteRealMemory(c + 0x40D6, 0x41D6 + c)
        call WriteRealMemory(c + 0x40DC, 0x41BA + c)
        call WriteRealMemory(c + 0x40E4, 0x41E2 + c)
        call WriteRealMemory(c + 0x40EC, 0x41E6 + c)
        call WriteRealMemory(c + 0x40F6, 0x1084 + c)
        call WriteRealMemory(c + 0x40FB, 0x41EE + c)
    endfunction

    function WS_Core_FixW_1 takes nothing returns nothing
        local integer c = wsCoreArgBase
        local integer g = wsCoreArgGame
        local integer p = wsCoreArgPid
        call WriteRealMemory(c + 0x410C, 0x1088 + c)
        call WriteRealMemory(c + 0x4112, 0x41F2 + c)
        call WriteRealMemory(c + 0x4125, 0x41AA + c)
        call WriteRealMemory(c + 0x4136, 0x41EA + c)
        call WriteRealMemory(c + 0x413E, 0x41E2 + c)
        call WriteRealMemory(c + 0x4146, 0x41AE + c)
        call WriteRealMemory(c + 0x4162, 0x41E6 + c)
        call WriteRealMemory(c + 0x4168, 0x41B6 + c)
        call WriteRealMemory(c + 0x4172, 0x41E2 + c)
        call WriteRealMemory(c + 0x417A, 0x41E6 + c)
        call WriteRealMemory(c + 0x4182, 0x41F6 + c)
        call WriteRealMemory(c + 0x419C, 0x41F6 + c)
        call WriteRealMemory(c + 0x41A6, 0xD293C + g - c)
        call WriteRealMemory(c + 0x4C05, 0x4C50 + c)
        call WriteRealMemory(c + 0x4C0A, 0x1088 + c)
        call WriteRealMemory(c + 0x4C21, 0x1084 + c)
        call WriteRealMemory(c + 0x4C30, 0x4C54 + c)
        call WriteRealMemory(c + 0x4C37, 0x1084 + c)
        call WriteRealMemory(c + 0x4C3C, 0x4C54 + c)
        call WriteRealMemory(c + 0x4E05, 0x4E70 + c)
        call WriteRealMemory(c + 0x4E0D, 0x4E7C + c)
        call WriteRealMemory(c + 0x4E17, 0x1084 + c)
        call WriteRealMemory(c + 0x4E1D, 0x4E80 + c)
        call WriteRealMemory(c + 0x4E26, 0x1088 + c)
        call WriteRealMemory(c + 0x4E2B, 0x4E84 + c)
        call WriteRealMemory(c + 0x4E49, 0x4E88 + c)
        call WriteRealMemory(c + 0x4E4F, 0x4E74 + c)
        call WriteRealMemory(c + 0x4E57, 0x4E78 + c)
        call WriteRealMemory(c + 0x4E5C, 0x1084 + c)
        call WriteRealMemory(c + 0x4E61, 0x4E80 + c)
        call WriteRealMemory(c + 0x4E66, 0x4E88 + c)
        call WriteRealMemory(c + 0x5203, 0x531B + c)
        call WriteRealMemory(c + 0x520C, 0x62)
        call WriteRealMemory(c + 0x5219, 0x39DCAA + g - c)
        call WriteRealMemory(c + 0x5235, 0x39DCDA + g - c)
        call WriteRealMemory(c + 0x523C, 0x531F + c)
        call WriteRealMemory(c + 0x5245, 0x29)
        call WriteRealMemory(c + 0x5252, 0x39DDCD + g - c)
        call WriteRealMemory(c + 0x526E, 0x39DE09 + g - c)
        call WriteRealMemory(c + 0x528A, 0x5327 + c)
        call WriteRealMemory(c + 0x528F, 0x1084 + c)
        call WriteRealMemory(c + 0x5299, 0x1088 + c)
        call WriteRealMemory(c + 0x52B3, 0x5313 + c)
        call WriteRealMemory(c + 0x52C4, 0x532F + c)
        call WriteRealMemory(c + 0x52D1, 0x5317 + c)
        call WriteRealMemory(c + 0x52DD, 0x5317 + c)
        call WriteRealMemory(c + 0x52EA, 0x532B + c)
        call WriteRealMemory(c + 0x52F0, 0x5323 + c)
        call WriteRealMemory(c + 0x52FF, 0x532B + c)
        call WriteRealMemory(c + 0x5A02, 0x5B32 + c)
        call WriteRealMemory(c + 0x5A08, 0x992538 + g)
        call WriteRealMemory(c + 0x5A36, 0x5B42 + c)
        call WriteRealMemory(c + 0x5A44, 0x5B46 + c)
        call WriteRealMemory(c + 0x5A49, 0x1084 + c)
        call WriteRealMemory(c + 0x5A57, 0x1088 + c)
        call WriteRealMemory(c + 0x5A75, 0x5B2A + c)
        call WriteRealMemory(c + 0x5A86, 0x5B3E + c)
        call WriteRealMemory(c + 0x5A96, 0x5B2E + c)
        call WriteRealMemory(c + 0x5AA2, 0x5B2E + c)
        call WriteRealMemory(c + 0x5AB0, 0x5B4A + c)
        call WriteRealMemory(c + 0x5ABE, 0x5B2E + c)
        call WriteRealMemory(c + 0x5ACA, 0x5B2E + c)
        call WriteRealMemory(c + 0x5AD8, 0x5B4E + c)
        call WriteRealMemory(c + 0x5ADE, 0x5B36 + c)
        call WriteRealMemory(c + 0x5AF4, 0x52118 + g - c)
        call WriteRealMemory(c + 0x5AFE, 0x5B3A + c)
        call WriteRealMemory(c + 0x5B18, 0x520F4 + g - c)
        call WriteRealMemory(c + 0x5B1E, 0x5B3A + c)
        call WriteRealMemory(c + 0x5B26, 0x520E6 + g - c)
        call WriteRealMemory(c + 0x6202, 0x635F + c)
        call WriteRealMemory(c + 0x6208, 0x636B + c)
        call WriteRealMemory(c + 0x620E, 0x9922FC + g)
        call WriteRealMemory(c + 0x6228, 0x1084 + c)
        call WriteRealMemory(c + 0x6235, 0x1088 + c)
        call WriteRealMemory(c + 0x625A, 0x636F + c)
        call WriteRealMemory(c + 0x626A, 0x6373 + c)
        call WriteRealMemory(c + 0x627A, 0x6377 + c)
        call WriteRealMemory(c + 0x628A, 0x637B + c)
        call WriteRealMemory(c + 0x629A, 0x637F + c)
        call WriteRealMemory(c + 0x62B4, 0x6393 + c)
        call WriteRealMemory(c + 0x62BC, 0x635B + c)
        call WriteRealMemory(c + 0x62C9, 0x6383 + c)
        call WriteRealMemory(c + 0x62D1, 0x6357 + c)
        call WriteRealMemory(c + 0x62E3, 0x6387 + c)
        call WriteRealMemory(c + 0x62EB, 0x635B + c)
        call WriteRealMemory(c + 0x62F9, 0x638B + c)
        call WriteRealMemory(c + 0x6301, 0x6357 + c)
        call WriteRealMemory(c + 0x6313, 0x638F + c)
        call WriteRealMemory(c + 0x632D, 0x6397 + c)
        call WriteRealMemory(c + 0x633E, 0x189E1E + g - c)
        call WriteRealMemory(c + 0x6347, 0x6363 + c)
        call WriteRealMemory(c + 0x634E, 0x6367 + c)
        call WriteRealMemory(c + 0x6353, 0x9C429 + g - c)
        call WriteRealMemory(c + 0x6A02, 0x6B81 + c)
        call WriteRealMemory(c + 0x6A08, 0x6B91 + c)
        call WriteRealMemory(c + 0x6A13, 0x6B95 + c)
        call WriteRealMemory(c + 0x6A2E, 0x6B99 + c)
        call WriteRealMemory(c + 0x6A46, 0x6B61 + c)
        call WriteRealMemory(c + 0x6A53, 0x6B69 + c)
        call WriteRealMemory(c + 0x6A5E, 0x1084 + c)
        call WriteRealMemory(c + 0x6A68, 0x1088 + c)
        call WriteRealMemory(c + 0x6A86, 0x6B9D + c)
        call WriteRealMemory(c + 0x6A8D, 0x6B75 + c)
        call WriteRealMemory(c + 0x6A9B, 0x6B75 + c)
        call WriteRealMemory(c + 0x6AA7, 0x6B61 + c)
        call WriteRealMemory(c + 0x6AB4, 0x6B71 + c)
        call WriteRealMemory(c + 0x6AC0, 0x6B79 + c)
        call WriteRealMemory(c + 0x6ACC, 0x6B7D + c)
        call WriteRealMemory(c + 0x6AD8, 0x6B89 + c)
        call WriteRealMemory(c + 0x6AE5, 0x6BA1 + c)
        call WriteRealMemory(c + 0x6AF3, 0x6BA5 + c)
        call WriteRealMemory(c + 0x6B01, 0xB6E5B + g - c)
        call WriteRealMemory(c + 0x6B07, 0x6B65 + c)
        call WriteRealMemory(c + 0x6B12, 0xB6CAA + g - c)
        call WriteRealMemory(c + 0x6B3E, 0xB6D5E + g - c)
        call WriteRealMemory(c + 0x6B47, 0x6B85 + c)
        call WriteRealMemory(c + 0x6B4E, 0x9AE1E + g - c)
        call WriteRealMemory(c + 0x6B55, 0x6B8D + c)
        call WriteRealMemory(c + 0x6B5C, 0x9AE10 + g - c)
        call WriteRealMemory(c + 0x7202, 0x72C1 + c)
        call WriteRealMemory(c + 0x7208, 0x72D9 + c)
        call WriteRealMemory(c + 0x720F, 0x72DD + c)
        call WriteRealMemory(c + 0x7214, 0x9922FC + g)
        call WriteRealMemory(c + 0x7220, 0x72C5 + c)
        call WriteRealMemory(c + 0x7229, 0x72E1 + c)
        call WriteRealMemory(c + 0x7237, 0x328C + c)
        call WriteRealMemory(c + 0x723D, 0x72E5 + c)
        call WriteRealMemory(c + 0x724A, 0x72E9 + c)
        call WriteRealMemory(c + 0x7250, 0x3284 + c)
        call WriteRealMemory(c + 0x7256, 0x72ED + c)
        call WriteRealMemory(c + 0x725C, 0x3288 + c)
        call WriteRealMemory(c + 0x7262, 0x72F1 + c)
        call WriteRealMemory(c + 0x7276, 0x3284 + c)
        call WriteRealMemory(c + 0x727F, 0x72D1 + c)
        call WriteRealMemory(c + 0x728B, 0x9C321 + g - c)
        call WriteRealMemory(c + 0x72A1, 0x72C9 + c)
        call WriteRealMemory(c + 0x72A8, 0x9C304 + g - c)
        call WriteRealMemory(c + 0x72AE, 0x72CD + c)
        call WriteRealMemory(c + 0x72B6, 0x72D5 + c)
        call WriteRealMemory(c + 0x72BD, 0x9C2EF + g - c)
        call WriteRealMemory(c + 0x7802, 0x7AF4 + c)
        call WriteRealMemory(c + 0x784A, 0x7B1C + c)
        call WriteRealMemory(c + 0x7858, 0x7B20 + c)
        call WriteRealMemory(c + 0x7866, 0x7B24 + c)
        call WriteRealMemory(c + 0x7874, 0x7B28 + c)
        call WriteRealMemory(c + 0x78A3, 0x7B3C + c)
        call WriteRealMemory(c + 0x78A8, 0x1084 + c)
        call WriteRealMemory(c + 0x78AD, 0x7B10 + c)
        call WriteRealMemory(c + 0x78BB, 0x1088 + c)
        call WriteRealMemory(c + 0x78C1, 0x7B14 + c)
        call WriteRealMemory(c + 0x78E3, 0x7B18 + c)
        call WriteRealMemory(c + 0x78F0, 0x7AE4 + c)
        call WriteRealMemory(c + 0x78FD, 0x7B2C + c)
        call WriteRealMemory(c + 0x790B, 0x7AE0 + c)
        call WriteRealMemory(c + 0x791D, 0x7B30 + c)
        call WriteRealMemory(c + 0x792B, 0x7AE4 + c)
        call WriteRealMemory(c + 0x7939, 0x7B34 + c)
        call WriteRealMemory(c + 0x7947, 0x7AE0 + c)
        call WriteRealMemory(c + 0x7959, 0x7B38 + c)
        call WriteRealMemory(c + 0x7988, 0x7B40 + c)
        call WriteRealMemory(c + 0x7990, 0x7B40 + c)
        call WriteRealMemory(c + 0x799C, 0x7AE8 + c)
        call WriteRealMemory(c + 0x79A8, 0x7B3C + c)
        call WriteRealMemory(c + 0x79B4, 0x7AE8 + c)
        call WriteRealMemory(c + 0x79CC, 0x7AF0 + c)
        call WriteRealMemory(c + 0x79D2, 0x7AEC + c)
        call WriteRealMemory(c + 0x79DC, 0x7AF8 + c)
        call WriteRealMemory(c + 0x7A0B, 0x33EF71 + g - c)
        call WriteRealMemory(c + 0x7A11, 0x7AEC + c)
        call WriteRealMemory(c + 0x7A21, 0x7AFC + c)
        call WriteRealMemory(c + 0x7A27, 0x7AEC + c)
        call WriteRealMemory(c + 0x7A31, 0x7AF0 + c)
        call WriteRealMemory(c + 0x7A62, 0x33EF1A + g - c)
        call WriteRealMemory(c + 0x7A68, 0x7AEC + c)
        call WriteRealMemory(c + 0x7A70, 0x7AF0 + c)
        call WriteRealMemory(c + 0x7A7A, 0x7AEC + c)
        call WriteRealMemory(c + 0x7A84, 0x7B00 + c)
        call WriteRealMemory(c + 0x7A89, 0x1886D3 + g - c)
        call WriteRealMemory(c + 0x7A8F, 0x7B04 + c)
        call WriteRealMemory(c + 0x7A94, 0x1886C8 + g - c)
    endfunction

    function WS_Core_FixW_2 takes nothing returns nothing
        local integer c = wsCoreArgBase
        local integer g = wsCoreArgGame
        local integer p = wsCoreArgPid
        call WriteRealMemory(c + 0x7AA4, 0x7B48 + c)
        call WriteRealMemory(c + 0x7AAE, 0x7B44 + c)
        call WriteRealMemory(c + 0x7ABD, 0x7B08 + c)
        call WriteRealMemory(c + 0x7AC5, 0x7B4C + c)
        call WriteRealMemory(c + 0x7ACD, 0x7B0C + c)
        call WriteRealMemory(c + 0x7AD5, 0x7B4C + c)
        call WriteRealMemory(c + 0x7ADC, 0x18878E + g - c)
        call WriteRealMemory(c + 0x8802, 0x8912 + c)
        call WriteRealMemory(c + 0x8810, 0x891E + c)
        call WriteRealMemory(c + 0x881E, 0x8926 + c)
        call WriteRealMemory(c + 0x882C, 0x892E + c)
        call WriteRealMemory(c + 0x8832, 0x1084 + c)
        call WriteRealMemory(c + 0x883F, 0x1088 + c)
        call WriteRealMemory(c + 0x884E, 0x1084 + c)
        call WriteRealMemory(c + 0x8859, 0x1088 + c)
        call WriteRealMemory(c + 0x8867, 0x890E + c)
        call WriteRealMemory(c + 0x8875, 0x890E + c)
        call WriteRealMemory(c + 0x887D, 0x891A + c)
        call WriteRealMemory(c + 0x888B, 0x890A + c)
        call WriteRealMemory(c + 0x8897, 0x890A + c)
        call WriteRealMemory(c + 0x88A5, 0x8922 + c)
        call WriteRealMemory(c + 0x88B3, 0x890A + c)
        call WriteRealMemory(c + 0x88BF, 0x890A + c)
        call WriteRealMemory(c + 0x88CD, 0x892A + c)
        call WriteRealMemory(c + 0x88DB, 0x890A + c)
        call WriteRealMemory(c + 0x88E7, 0x890A + c)
        call WriteRealMemory(c + 0x88F5, 0x8932 + c)
        call WriteRealMemory(c + 0x88FB, 0x8916 + c)
        call WriteRealMemory(c + 0x8906, 0x3508C5 + g - c)
        call WriteRealMemory(c + 0x8C02, 0x8C6B + c)
        call WriteRealMemory(c + 0x8C08, 0x7AF0 + c)
        call WriteRealMemory(c + 0x8C22, 0x7B2C + c)
        call WriteRealMemory(c + 0x8C2A, 0x7B30 + c)
        call WriteRealMemory(c + 0x8C33, 0x7B34 + c)
        call WriteRealMemory(c + 0x8C3C, 0x7B38 + c)
        call WriteRealMemory(c + 0x8C4D, 0x7AF0 + c)
        call WriteRealMemory(c + 0x8C52, 0x18750A + g - c)
        call WriteRealMemory(c + 0x8C5B, 0x8C6F + c)
        call WriteRealMemory(c + 0x8C62, 0x8C73 + c)
        call WriteRealMemory(c + 0x8C67, 0x99B15 + g - c)
        call WriteRealMemory(c + 0x9002, 0x90F2 + c)
        call WriteRealMemory(c + 0x901B, 0x9102 + c)
        call WriteRealMemory(c + 0x9028, 0x910A + c)
        call WriteRealMemory(c + 0x902E, 0x1084 + c)
        call WriteRealMemory(c + 0x903B, 0x1088 + c)
        call WriteRealMemory(c + 0x904A, 0x1084 + c)
        call WriteRealMemory(c + 0x9055, 0x1088 + c)
        call WriteRealMemory(c + 0x9063, 0x90EE + c)
        call WriteRealMemory(c + 0x906D, 0x90EE + c)
        call WriteRealMemory(c + 0x9075, 0x90FE + c)
        call WriteRealMemory(c + 0x9082, 0x90EA + c)
        call WriteRealMemory(c + 0x908E, 0x90EA + c)
        call WriteRealMemory(c + 0x909B, 0x9106 + c)
        call WriteRealMemory(c + 0x90A8, 0x90EA + c)
        call WriteRealMemory(c + 0x90B4, 0x90EA + c)
        call WriteRealMemory(c + 0x90C1, 0x910E + c)
        call WriteRealMemory(c + 0x90C7, 0x90F6 + c)
        call WriteRealMemory(c + 0x90CF, 0x90FA + c)
        call WriteRealMemory(c + 0x90E6, 0x36F09D + g - c)
        call WriteRealMemory(c + 0x9402, 0x94F3 + c)
        call WriteRealMemory(c + 0x941B, 0x9503 + c)
        call WriteRealMemory(c + 0x9428, 0x950B + c)
        call WriteRealMemory(c + 0x942E, 0x1084 + c)
        call WriteRealMemory(c + 0x943B, 0x1088 + c)
        call WriteRealMemory(c + 0x944A, 0x1084 + c)
        call WriteRealMemory(c + 0x9455, 0x1088 + c)
        call WriteRealMemory(c + 0x9463, 0x94EF + c)
        call WriteRealMemory(c + 0x946D, 0x94EF + c)
        call WriteRealMemory(c + 0x9475, 0x94FF + c)
        call WriteRealMemory(c + 0x9482, 0x94EB + c)
        call WriteRealMemory(c + 0x948E, 0x94EB + c)
        call WriteRealMemory(c + 0x949B, 0x9507 + c)
        call WriteRealMemory(c + 0x94A8, 0x94EB + c)
        call WriteRealMemory(c + 0x94B4, 0x94EB + c)
        call WriteRealMemory(c + 0x94C1, 0x950F + c)
        call WriteRealMemory(c + 0x94C7, 0x94F7 + c)
        call WriteRealMemory(c + 0x94CF, 0x94FB + c)
        call WriteRealMemory(c + 0x94E7, 0x3A27B6 + g - c)
        call WriteRealMemory(c + 0x981D, 0x1084 + c)
        call WriteRealMemory(c + 0x9823, 0x1088 + c)
        call WriteRealMemory(c + 0x984E, 0x9992 + c)
        call WriteRealMemory(c + 0x985A, 0x9992 + c)
        call WriteRealMemory(c + 0x9897, -0x8B)
        call WriteRealMemory(c + 0x98A0, 0x99AE + c)
        call WriteRealMemory(c + 0x98A6, 0x999E + c)
        call WriteRealMemory(c + 0x98AB, 0xB3FF1 + g - c)
        call WriteRealMemory(c + 0x98B0, 0x341473 + g - c)
        call WriteRealMemory(c + 0x98BE, 0x999A + c)
        call WriteRealMemory(c + 0x9902, 0x990ED8 + g)
        call WriteRealMemory(c + 0x9922, 0xBE6350 + g)
        call WriteRealMemory(c + 0x9942, -0x136)
        call WriteRealMemory(c + 0x9947, 0x99AE + c)
        call WriteRealMemory(c + 0x994D, 0x99A2 + c)
        call WriteRealMemory(c + 0x9961, 0xB3F3B + g - c)
        call WriteRealMemory(c + 0x9970, 0x990ED8 + g)
        call WriteRealMemory(c + 0x9978, 0x99A6 + c)
        call WriteRealMemory(c + 0x9983, 0x92365 + g - c)
        call WriteRealMemory(c + 0x998E, 0x9235A + g - c)
        call WriteRealMemory(c + 0xA811, 0x4CBBB + g - c)
        call WriteRealMemory(c + 0xA817, 0xA9AF + c)
        call WriteRealMemory(c + 0xA824, 0xA9BB + c)
        call WriteRealMemory(c + 0xA82C, 0xA9BF + c)
        call WriteRealMemory(c + 0xA831, 0x1084 + c)
        call WriteRealMemory(c + 0xA83B, 0x1088 + c)
        call WriteRealMemory(c + 0xA859, 0xA9B7 + c)
        call WriteRealMemory(c + 0xA860, 0xA9A3 + c)
        call WriteRealMemory(c + 0xA86A, 0xA9A3 + c)
        call WriteRealMemory(c + 0xA872, 0xA9A7 + c)
        call WriteRealMemory(c + 0xA87E, 0xA9A7 + c)
        call WriteRealMemory(c + 0xA88B, 0xA9BF + c)
        call WriteRealMemory(c + 0xA892, 0xA9B3 + c)
        call WriteRealMemory(c + 0xA8BA, 0xA9C3 + c)
        call WriteRealMemory(c + 0xA8C8, 0xA9C7 + c)
        call WriteRealMemory(c + 0xA8D0, 0xA9CB + c)
        call WriteRealMemory(c + 0xA8DE, 0xA9CB + c)
        call WriteRealMemory(c + 0xA8EC, 0xA9CF + c)
        call WriteRealMemory(c + 0xA8F1, 0x1084 + c)
        call WriteRealMemory(c + 0xA8FF, 0x1088 + c)
        call WriteRealMemory(c + 0xA921, 0xA9B7 + c)
        call WriteRealMemory(c + 0xA928, 0xA9A3 + c)
        call WriteRealMemory(c + 0xA932, 0xA9A3 + c)
        call WriteRealMemory(c + 0xA94A, 0xA9AB + c)
        call WriteRealMemory(c + 0xA962, 0xA9CB + c)
        call WriteRealMemory(c + 0xA97A, 0xA9CF + c)
        call WriteRealMemory(c + 0xA991, 0x98CEB + g - c)
        call WriteRealMemory(c + 0xA99F, 0x98CDD + g - c)
        call WriteRealMemory(c + 0xB819, 0xB90B + c)
        call WriteRealMemory(c + 0xB81F, 0xB903 + c)
        call WriteRealMemory(c + 0xB834, 0xB8F7 + c)
        call WriteRealMemory(c + 0xB839, 0x5D)
        call WriteRealMemory(c + 0xB841, 0xB90F + c)
        call WriteRealMemory(c + 0xB85E, 0xB913 + c)
        call WriteRealMemory(c + 0xB864, 0xB907 + c)
        call WriteRealMemory(c + 0xB879, 0xB8FB + c)
        call WriteRealMemory(c + 0xB87E, 0x18)
        call WriteRealMemory(c + 0xB886, 0xB917 + c)
        call WriteRealMemory(c + 0xB89B, 0x1084 + c)
        call WriteRealMemory(c + 0xB8AC, 0x1088 + c)
        call WriteRealMemory(c + 0xB8BF, 0xB8EF + c)
        call WriteRealMemory(c + 0xB8D0, 0xB91B + c)
        call WriteRealMemory(c + 0xB8D8, 0xB8F3 + c)
        call WriteRealMemory(c + 0xB8E4, 0xB8F3 + c)
        call WriteRealMemory(c + 0xB8EA, 0xB8FF + c)
        call WriteRealMemory(c + 0xC813, 0x95BCBC + g)
        call WriteRealMemory(c + 0xC82E, 0xC8E0 + c)
        call WriteRealMemory(c + 0xC834, 0xC8E8 + c)
        call WriteRealMemory(c + 0xC83A, 0xC8EC + c)
        call WriteRealMemory(c + 0xC842, 0xC8F0 + c)
        call WriteRealMemory(c + 0xC84F, 0xC8F4 + c)
        call WriteRealMemory(c + 0xC854, 0x1088 + c)
        call WriteRealMemory(c + 0xC86B, 0x1084 + c)
        call WriteRealMemory(c + 0xC88D, 0xC900 + c)
        call WriteRealMemory(c + 0xC899, 0xC900 + c)
        call WriteRealMemory(c + 0xC8A1, 0xC8F8 + c)
        call WriteRealMemory(c + 0xC8A9, 0xC8FC + c)
        call WriteRealMemory(c + 0xC8AF, 0xC8E4 + c)
        call WriteRealMemory(c + 0xC8B9, 0xC8F8 + c)
        call WriteRealMemory(c + 0xC8BF, 0xC8FC + c)
        call WriteRealMemory(c + 0xD012, 0xD0F4 + c)
        call WriteRealMemory(c + 0xD018, 0xD0FC + c)
        call WriteRealMemory(c + 0xD02E, 0xD100 + c)
        call WriteRealMemory(c + 0xD03E, 0xD108 + c)
        call WriteRealMemory(c + 0xD043, 0x1084 + c)
        call WriteRealMemory(c + 0xD04D, 0x1088 + c)
        call WriteRealMemory(c + 0xD067, 0xD0E8 + c)
        call WriteRealMemory(c + 0xD078, 0xD10C + c)
        call WriteRealMemory(c + 0xD088, 0xD0EC + c)
        call WriteRealMemory(c + 0xD094, 0xD0EC + c)
        call WriteRealMemory(c + 0xD09C, 0xD104 + c)
        call WriteRealMemory(c + 0xD0AA, 0xD0F8 + c)
        call WriteRealMemory(c + 0xD0BC, 0xD104 + c)
        call WriteRealMemory(c + 0xD0C4, 0xD0F0 + c)
        call WriteRealMemory(c + 0xD0CC, 0xD10C + c)
        call WriteRealMemory(c + 0xD0D3, 0xA3EE9 + g - c)
        call WriteRealMemory(c + 0xD814, 0 + p)
        call WriteRealMemory(c + 0xD818, 0 + g)
        call WriteRealMemory(c + 0xD914, 0xD6E73 + g)
        call WriteRealMemory(c + 0xD91C, 0xD820 + c)
        call WriteRealMemory(c + 0xD928, 0xD824 + c)
        call WriteRealMemory(c + 0xD92D, 0x1084 + c)
    endfunction

    function WS_Core_FixW_3 takes nothing returns nothing
        local integer c = wsCoreArgBase
        local integer g = wsCoreArgGame
        local integer p = wsCoreArgPid
        call WriteRealMemory(c + 0xD997, 0xD828 + c)
        call WriteRealMemory(c + 0xD9A1, 0xD83C + c)
        call WriteRealMemory(c + 0xD9AD, 0x15F)
        call WriteRealMemory(c + 0xD9B2, 0xC29DD + g - c)
        call WriteRealMemory(c + 0xD9B8, 0xD82C + c)
        call WriteRealMemory(c + 0xD9BE, 0xC29BE + g - c)
        call WriteRealMemory(c + 0xDB15, 0x1084 + c)
        call WriteRealMemory(c + 0xDB1B, 0xD830 + c)
        call WriteRealMemory(c + 0xDB20, 0x1088 + c)
        call WriteRealMemory(c + 0xDB25, 0xD834 + c)
        call WriteRealMemory(c + 0xDB47, 0x1084 + c)
        call WriteRealMemory(c + 0xDB52, 0xD838 + c)
        call WriteRealMemory(c + 0xDB5C, 0xD840 + c)
        call WriteRealMemory(c + 0xDB61, 0x1084 + c)
        call WriteRealMemory(c + 0xE814, 0 + p)
        call WriteRealMemory(c + 0xE818, 0 + g)
        call WriteRealMemory(c + 0xE820, 0x2400 + c)
        call WriteRealMemory(c + 0xE915, 0xE830 + c)
        call WriteRealMemory(c + 0xE91B, 0xE81C + c)
        call WriteRealMemory(c + 0xE928, 0xE828 + c)
        call WriteRealMemory(c + 0xE95B, 0xB0A70 + g)
        call WriteRealMemory(c + 0xE97F, 0xE858 + c)
        call WriteRealMemory(c + 0xE985, 0xE85C + c)
        call WriteRealMemory(c + 0xE98A, 0x1084 + c)
        call WriteRealMemory(c + 0xE990, 0x1088 + c)
        call WriteRealMemory(c + 0xE995, 0xE870 + c)
        call WriteRealMemory(c + 0xE99B, 0xE874 + c)
        call WriteRealMemory(c + 0xE9C7, 0xE880 + c)
        call WriteRealMemory(c + 0xE9D8, 0xE82C + c)
        call WriteRealMemory(c + 0xE9F2, 0xE824 + c)
        call WriteRealMemory(c + 0xE9F8, 0xE828 + c)
        call WriteRealMemory(c + 0xE9FE, 0xE834 + c)
        call WriteRealMemory(c + 0xEA0A, 0x8A802 + g - c)
        call WriteRealMemory(c + 0xEA11, 0xE828 + c)
        call WriteRealMemory(c + 0xEA1B, 0xE824 + c)
        call WriteRealMemory(c + 0xEA35, 0xE854 + c)
        call WriteRealMemory(c + 0xEA3D, 0xE838 + c)
        call WriteRealMemory(c + 0xEA45, 0xE83C + c)
        call WriteRealMemory(c + 0xEA4D, 0x8A7BF + g - c)
        call WriteRealMemory(c + 0xEC14, 0xE828 + c)
        call WriteRealMemory(c + 0xEC21, 0xE828 + c)
        call WriteRealMemory(c + 0xEC2D, 0xE840 + c)
        call WriteRealMemory(c + 0xEC74, 0xE828 + c)
        call WriteRealMemory(c + 0xEC81, 0xE828 + c)
        call WriteRealMemory(c + 0xEC8C, 0xE824 + c)
        call WriteRealMemory(c + 0xEC96, 0xE844 + c)
        call WriteRealMemory(c + 0xEC9E, 0xE848 + c)
        call WriteRealMemory(c + 0xECE0, 0xE82C + c)
        call WriteRealMemory(c + 0xECEE, 0xE860 + c)
        call WriteRealMemory(c + 0xECF6, 0xE884 + c)
        call WriteRealMemory(c + 0xED02, 0xE884 + c)
        call WriteRealMemory(c + 0xED10, 0xE868 + c)
        call WriteRealMemory(c + 0xED1E, 0xE864 + c)
        call WriteRealMemory(c + 0xED26, 0xE884 + c)
        call WriteRealMemory(c + 0xED32, 0xE884 + c)
        call WriteRealMemory(c + 0xED40, 0xE86C + c)
        call WriteRealMemory(c + 0xED53, 0xD4C29 + g - c)
        call WriteRealMemory(c + 0xEF13, 0xE828 + c)
        call WriteRealMemory(c + 0xEF1C, 0xE828 + c)
        call WriteRealMemory(c + 0xEF24, 0xE84C + c)
        call WriteRealMemory(c + 0xEF2F, 0x8A501 + g - c)
        call WriteRealMemory(c + 0xEF35, 0xE850 + c)
        call WriteRealMemory(c + 0xEF3C, 0xE820 + c)
        call WriteRealMemory(c + 0xF814, 0 + p)
        call WriteRealMemory(c + 0xF818, 0 + g)
        call WriteRealMemory(c + 0xF92B, 0xF820 + c)
        call WriteRealMemory(c + 0xF933, 0xF838 + c)
        call WriteRealMemory(c + 0xF938, 0xB3288 + g)
        call WriteRealMemory(c + 0xF93F, 0xB3EA7 + g)
        call WriteRealMemory(c + 0xF946, 0xB3EC0 + g)
        call WriteRealMemory(c + 0xF94D, 0xB3EE2 + g)
        call WriteRealMemory(c + 0xF955, 0xF82C + c)
        call WriteRealMemory(c + 0xF95D, 0xF830 + c)
        call WriteRealMemory(c + 0xF965, 0xF834 + c)
        call WriteRealMemory(c + 0xF96B, 0xF81C + c)
        call WriteRealMemory(c + 0xF98C, 0x1084 + c)
        call WriteRealMemory(c + 0xF992, 0x1088 + c)
        call WriteRealMemory(c + 0xF997, 0xF848 + c)
        call WriteRealMemory(c + 0xF99D, 0xF84C + c)
        call WriteRealMemory(c + 0xF9BD, 0xF850 + c)
        call WriteRealMemory(c + 0xF9CE, 0xF844 + c)
        call WriteRealMemory(c + 0xF9E3, 0xF83C + c)
        call WriteRealMemory(c + 0xF9EB, 0xF854 + c)
        call WriteRealMemory(c + 0xF9F7, 0xF854 + c)
        call WriteRealMemory(c + 0xFA04, 0xF840 + c)
        call WriteRealMemory(c + 0xFA0A, 0xF824 + c)
        call WriteRealMemory(c + 0xFA29, 0xADA33 + g - c)
        call WriteRealMemory(c + 0xFA35, 0xF828 + c)
        call WriteRealMemory(c + 0xFA53, 0xADA09 + g - c)
        call WriteRealMemory(c + 0x10814, 0 + p)
        call WriteRealMemory(c + 0x10818, 0 + g)
        call WriteRealMemory(c + 0x10820, 0xE810 + c)
        call WriteRealMemory(c + 0x10824, 0xEF10 + c)
        call WriteRealMemory(c + 0x10917, 0x1081C + c)
        call WriteRealMemory(c + 0x10924, 0xE81C + c)
        call WriteRealMemory(c + 0x10931, 0xE828 + c)
        call WriteRealMemory(c + 0x1093E, 0xBB9DCC + g)
        call WriteRealMemory(c + 0x10949, 0xBB9D88 + g)
        call WriteRealMemory(c + 0x10957, 0x97C3F8 + g)
        call WriteRealMemory(c + 0x1099B, 0x95A8A4 + g)
        call WriteRealMemory(c + 0x109B0, 0xBC5420 + g)
        call WriteRealMemory(c + 0x109B9, 0x1084 + c)
        call WriteRealMemory(c + 0x109BF, 0x1088 + c)
        call WriteRealMemory(c + 0x109F4, 0x10828 + c)
        call WriteRealMemory(c + 0x109FC, 0x10830 + c)
        call WriteRealMemory(c + 0x10A09, 0x10860 + c)
        call WriteRealMemory(c + 0x10A0F, 0x10864 + c)
        call WriteRealMemory(c + 0x10A15, 0x10868 + c)
        call WriteRealMemory(c + 0x10A25, 0x10850 + c)
        call WriteRealMemory(c + 0x10A2D, 0x10848 + c)
        call WriteRealMemory(c + 0x10B38, 0xBC5420 + g)
        call WriteRealMemory(c + 0x10B56, 0xD2F56 + g - c)
        call WriteRealMemory(c + 0x10B5C, 0x1086C + c)
        call WriteRealMemory(c + 0x10BA5, 0x1088 + c)
        call WriteRealMemory(c + 0x10BAA, 0x10858 + c)
        call WriteRealMemory(c + 0x10BB0, 0x1085C + c)
        call WriteRealMemory(c + 0x10BD0, 0x108A0 + c)
        call WriteRealMemory(c + 0x10BE5, 0x10890 + c)
        call WriteRealMemory(c + 0x10BED, 0x108A8 + c)
        call WriteRealMemory(c + 0x10BF9, 0x108A4 + c)
        call WriteRealMemory(c + 0x10C06, 0x10888 + c)
        call WriteRealMemory(c + 0x10C17, 0x1088C + c)
        call WriteRealMemory(c + 0x10C22, 0x10870 + c)
        call WriteRealMemory(c + 0x10C2F, 0x10880 + c)
        call WriteRealMemory(c + 0x10C46, 0xD2D36 + g - c)
        call WriteRealMemory(c + 0x10C8E, 0xBC5420 + g)
        call WriteRealMemory(c + 0x10CAA, 0xD2CD2 + g - c)
        call WriteRealMemory(c + 0x10CB0, 0x10844 + c)
        call WriteRealMemory(c + 0x10CB8, 0x10854 + c)
        call WriteRealMemory(c + 0x10CC8, 0x10828 + c)
        call WriteRealMemory(c + 0x10CDC, 0x88777 + g - c)
        call WriteRealMemory(c + 0x10CE2, 0x1084C + c)
        call WriteRealMemory(c + 0x10CE8, 0x10828 + c)
        call WriteRealMemory(c + 0x10D03, 0x10824 + c)
        call WriteRealMemory(c + 0x11012, 0xE828 + c)
        call WriteRealMemory(c + 0x1101B, 0xE828 + c)
        call WriteRealMemory(c + 0x11023, 0xE84C + c)
        call WriteRealMemory(c + 0x1102E, 0x88402 + g - c)
        call WriteRealMemory(c + 0x11034, 0xE850 + c)
        call WriteRealMemory(c + 0x1103B, 0xE820 + c)
        call WriteRealMemory(c + 0x12413, 0x95A8A4 + g)
        call WriteRealMemory(c + 0x12431, 0x12400 + c)
        call WriteRealMemory(c + 0x12447, 0x12404 + c)
        call WriteRealMemory(c + 0x12473, 0x108B0 + c)
        call WriteRealMemory(c + 0x1252B, 0x108AC + c)
        call WriteRealMemory(c + 0x12533, 0x10834 + c)
        call WriteRealMemory(c + 0x12562, 0x10868 + c)
        call WriteRealMemory(c + 0x12585, 0x1084 + c)
        call WriteRealMemory(c + 0x986F, 0xB402D + g - c)
        call WriteRealMemory(c + 0x9874, 0x341ACD + g - c)
        call WriteRealMemory(c + 0x98CF, 0xB3D5D + g - c)
    endfunction

    function WS_CorePayload_BindExtHooks takes integer coreAddr, integer extAddr returns nothing
        local integer g
        local integer helperAddr = extAddr + 0xAE7D
        if coreAddr == 0 or extAddr == 0 then
            return
        endif
        set g = ReadRealMemory(coreAddr + 0x0C)
        // 1. M5 MenuPolicy HelperSlot (0x12400) & ExtSlot (0x12404)
        call WriteRealMemory(coreAddr + 0x12400, extAddr + 0xAC78)
        call WriteRealMemory(coreAddr + 0x12404, extAddr)
        // S1 LocalViewport mode 0 at core + 0x12600 (88B)
        call WriteRealMemory(coreAddr + 0x12600, 0x3F819C)
        call WriteRealMemory(coreAddr + 0x12604, 0xF000000)
        call WriteRealMemory(coreAddr + 0x12608, 0x3885)
        call WriteRealMemory(coreAddr + 0x1260C, -0x1C76A000)
        call WriteRealMemory(coreAddr + 0x12610, 0x210EC81)
        call WriteRealMemory(coreAddr + 0x12614, -0x1B7D0000)
        call WriteRealMemory(coreAddr + 0x12618, 0x4AE0FF0)
        call WriteRealMemory(coreAddr + 0x1261C, 0x6AFC24)
        call WriteRealMemory(coreAddr + 0x12620, 0x5028438D)
        call WriteRealMemory(coreAddr + 0x12624, -0xFB8C01)
        call WriteRealMemory(coreAddr + 0x12628, 0x6833)
        call WriteRealMemory(coreAddr + 0x1262C, 0xE80000)
        call WriteRealMemory(coreAddr + 0x12630, -0x7D000000)
        call WriteRealMemory(coreAddr + 0x12634, -0x3F7AEB3C)
        call WriteRealMemory(coreAddr + 0x12638, 0xD850F)
        call WriteRealMemory(coreAddr + 0x1263C, -0x51F10000)
        call WriteRealMemory(coreAddr + 0x12640, -0x2376DBF4)
        call WriteRealMemory(coreAddr + 0x12644, 0xE99D61)
        call WriteRealMemory(coreAddr + 0x12648, 0xF000000)
        call WriteRealMemory(coreAddr + 0x1264C, -0x76DBF352)
        call WriteRealMemory(coreAddr + 0x12650, -0x16629E24)
        call WriteRealMemory(coreAddr + 0x12654, 0)
        call WriteRealMemory(coreAddr + 0x12603, g + 0x95A760)
        call WriteRealMemory(coreAddr + 0x1262A, extAddr)
        call WriteRealMemory(coreAddr + 0x1262F, helperAddr - (coreAddr + 0x12633))
        call WriteRealMemory(coreAddr + 0x12647, (coreAddr + 0xEC10) - (coreAddr + 0x1264B))
        call WriteRealMemory(coreAddr + 0x12654, (g + 0xE3980) - (coreAddr + 0x12658))
        // S1 LocalViewport mode 1 at core + 0x12680 (92B)
        call WriteRealMemory(coreAddr + 0x12680, 0x3D839C)
        call WriteRealMemory(coreAddr + 0x12684, 0)
        call WriteRealMemory(coreAddr + 0x12688, 0x38840F)
        call WriteRealMemory(coreAddr + 0x1268C, -0x76A00000)
        call WriteRealMemory(coreAddr + 0x12690, 0x10EC81E3)
        call WriteRealMemory(coreAddr + 0x12694, -0x7CFFFFFE)
        call WriteRealMemory(coreAddr + 0x12698, -0x51F00F1C)
        call WriteRealMemory(coreAddr + 0x1269C, 0x6AFC2404)
        call WriteRealMemory(coreAddr + 0x126A0, 0x28438D01)
        call WriteRealMemory(coreAddr + 0x126A4, 0x473FF50)
        call WriteRealMemory(coreAddr + 0x126A8, 0x6833FF)
        call WriteRealMemory(coreAddr + 0x126AC, -0x18000000)
        call WriteRealMemory(coreAddr + 0x126B0, 0)
        call WriteRealMemory(coreAddr + 0x126B4, -0x7AEB3B7D)
        call WriteRealMemory(coreAddr + 0x126B8, 0xD850FC0)
        call WriteRealMemory(coreAddr + 0x126BC, 0xF000000)
        call WriteRealMemory(coreAddr + 0x126C0, -0x76DBF352)
        call WriteRealMemory(coreAddr + 0x126C4, -0x16629E24)
        call WriteRealMemory(coreAddr + 0x126C8, 0)
        call WriteRealMemory(coreAddr + 0x126CC, 0x240CAE0F)
        call WriteRealMemory(coreAddr + 0x126D0, -0x629E2377)
        call WriteRealMemory(coreAddr + 0x126D4, 0xE9)
        call WriteRealMemory(coreAddr + 0x126D8, -0x6F6F7000)
        call WriteRealMemory(coreAddr + 0x12683, extAddr + 0xFC88)
        call WriteRealMemory(coreAddr + 0x126AB, extAddr)
        call WriteRealMemory(coreAddr + 0x126B0, helperAddr - (coreAddr + 0x126B4))
        call WriteRealMemory(coreAddr + 0x126C8, (coreAddr + 0xEC70) - (coreAddr + 0x126CC))
        call WriteRealMemory(coreAddr + 0x126D5, (g + 0xE3980) - (coreAddr + 0x126D9))
        // S1 LocalViewport mode 2 at core + 0x12700 (120B)
        call WriteRealMemory(coreAddr + 0x12700, 0x3D839C)
        call WriteRealMemory(coreAddr + 0x12704, 0)
        call WriteRealMemory(coreAddr + 0x12708, 0x4F840F)
        call WriteRealMemory(coreAddr + 0x1270C, 0x7E830000)
        call WriteRealMemory(coreAddr + 0x12710, -0x7AF0FFF4)
        call WriteRealMemory(coreAddr + 0x12714, 0xD)
        call WriteRealMemory(coreAddr + 0x12718, -0x32EB817F)
        call WriteRealMemory(coreAddr + 0x1271C, 0xF3F4CCC)
        call WriteRealMemory(coreAddr + 0x12720, 0x3884)
        call WriteRealMemory(coreAddr + 0x12724, -0x1C76A000)
        call WriteRealMemory(coreAddr + 0x12728, 0x210EC81)
        call WriteRealMemory(coreAddr + 0x1272C, -0x1B7D0000)
        call WriteRealMemory(coreAddr + 0x12730, 0x4AE0FF0)
        call WriteRealMemory(coreAddr + 0x12734, 0x26AFC24)
        call WriteRealMemory(coreAddr + 0x12738, 0x5028438D)
        call WriteRealMemory(coreAddr + 0x1273C, -0xFB8C01)
        call WriteRealMemory(coreAddr + 0x12740, 0x6833)
        call WriteRealMemory(coreAddr + 0x12744, 0xE80000)
        call WriteRealMemory(coreAddr + 0x12748, -0x7D000000)
        call WriteRealMemory(coreAddr + 0x1274C, -0x3F7AEB3C)
        call WriteRealMemory(coreAddr + 0x12750, 0x15850F)
        call WriteRealMemory(coreAddr + 0x12754, -0x51F10000)
        call WriteRealMemory(coreAddr + 0x12758, -0x2376DBF4)
        call WriteRealMemory(coreAddr + 0x1275C, 0xF8B9D61)
        call WriteRealMemory(coreAddr + 0x12760, 0x3D89)
        call WriteRealMemory(coreAddr + 0x12764, 0xE90000)
        call WriteRealMemory(coreAddr + 0x12768, 0xF000000)
        call WriteRealMemory(coreAddr + 0x1276C, -0x76DBF352)
        call WriteRealMemory(coreAddr + 0x12770, -0x16629E24)
        call WriteRealMemory(coreAddr + 0x12774, 0)
        call WriteRealMemory(coreAddr + 0x12703, extAddr + 0xFC88)
        call WriteRealMemory(coreAddr + 0x12742, extAddr)
        call WriteRealMemory(coreAddr + 0x12747, helperAddr - (coreAddr + 0x1274B))
        call WriteRealMemory(coreAddr + 0x12762, coreAddr + 0x25D6)
        call WriteRealMemory(coreAddr + 0x12767, (coreAddr + 0x2408) - (coreAddr + 0x1276B))
        call WriteRealMemory(coreAddr + 0x12774, (coreAddr + 0x24BE) - (coreAddr + 0x12778))
        // Redirect core + 0x2400 (8B) -> core + 0x12700 (DrawStub)
        call WriteByte(coreAddr + 0x2400, 0xE9)
        call WriteRealMemory(coreAddr + 0x2401, 0x12700 - 0x2405)
        call WriteByte(coreAddr + 0x2405, 0x90)
        call WriteByte(coreAddr + 0x2406, 0x90)
        call WriteByte(coreAddr + 0x2407, 0x90)
        // Redirect region #40 (0x0993D7, core+0x0610) -> core+0x12600 & region #41 (0x0995A6, core+0x0630) -> core+0x12680
        call WriteByte(coreAddr + 0x0610, 0xE8)
        call WriteRealMemory(coreAddr + 0x0611, (coreAddr + 0x12600) - (g + 0x0993DC))
        call WriteByte(coreAddr + 0x0630, 0xE8)
        call WriteRealMemory(coreAddr + 0x0631, (coreAddr + 0x12680) - (g + 0x0995AB))
        // 3. ChatLayout::PatchCore resize bridge at core + 0x98CF -> ext + 0x1A00 (TimerResizeStub)
        call WriteRealMemory(coreAddr + 0x98CF, (extAddr + 0x1A00) - (coreAddr + 0x98D3))
        // 4. CinematicPortrait P2C redirect on region #12 (0x0A36E3, core+0x0290) -> ext + 0x1C00
        call WriteByte(coreAddr + 0x0290, 0xE8)
        call WriteRealMemory(coreAddr + 0x0291, (extAddr + 0x1C00) - (g + 0x0A36E8))
    endfunction

    function WS_CorePayload_CheckReferences takes integer gameBase returns boolean
        if gameBase == 0 or not IsReadableRange127a(gameBase, 0xCD8000) then
            set wsCoreFailRva = 0
            return false
        endif
        set wsCoreArgGame = gameBase
        set wsCoreFailRva = 0
        set wsCoreRefOk = true
        call ExecuteFunc("WS_Core_RefW_0")
        if not wsCoreRefOk then
            return false
        endif
        call ExecuteFunc("WS_Core_RefW_1")
        if not wsCoreRefOk then
            return false
        endif
        return true
    endfunction

    function WS_CorePayload_GetFailRVA takes nothing returns integer
        return wsCoreFailRva
    endfunction

    function WS_CorePayload_Build takes integer coreAddr, integer gameBase, integer pid returns boolean
        local integer realW
        local integer realH
        if coreAddr == 0 or gameBase == 0 or pid == 0 then
            return false
        endif
        if (coreAddr / 65536) * 65536 != coreAddr then
            return false
        endif
        set wsCoreArgBase = coreAddr
        set wsCoreArgGame = gameBase
        set wsCoreArgPid  = pid
        call ExecuteFunc("WS_Core_EmitW_0")
        call ExecuteFunc("WS_Core_EmitW_1")
        call ExecuteFunc("WS_Core_EmitW_2")
        call ExecuteFunc("WS_Core_EmitW_3")
        call ExecuteFunc("WS_Core_EmitW_4")
        call ExecuteFunc("WS_Core_EmitW_5")
        call ExecuteFunc("WS_Core_EmitW_6")
        call ExecuteFunc("WS_Core_EmitW_7")
        call ExecuteFunc("WS_Core_EmitW_8")
        call ExecuteFunc("WS_Core_EmitW_9")
        call ExecuteFunc("WS_Core_EmitW_10")
        call ExecuteFunc("WS_Core_EmitW_11")
        call ExecuteFunc("WS_Core_EmitW_12")
        call ExecuteFunc("WS_Core_EmitW_13")
        call ExecuteFunc("WS_Core_FixW_0")
        call ExecuteFunc("WS_Core_FixW_1")
        call ExecuteFunc("WS_Core_FixW_2")
        call ExecuteFunc("WS_Core_FixW_3")
        // Initialize live toggle cells (core + 0x1080..0x1088)
        set realW = ReadRealMemory(gameBase + 0xBBD354)
        set realH = ReadRealMemory(gameBase + 0xBBD358)
        if realW <= 0 or realW > 65536 then
            set realW = 1024
        endif
        if realH <= 0 or realH > 65536 then
            set realH = 768
        endif
        call WriteRealMemory(coreAddr + 0x1080, 1)
        call WriteRealMemory(coreAddr + 0x1084, realW)
        call WriteRealMemory(coreAddr + 0x1088, realH)
        // Initialize UWF1 header
        call WriteRealMemory(coreAddr + 0x00, 0x31465755)
        call WriteRealMemory(coreAddr + 0x04, 0x20260916)
        call WriteRealMemory(coreAddr + 0x08, WS_CORE_ALLOC_SIZE)
        call WriteRealMemory(coreAddr + 0x0C, gameBase)
        call WriteRealMemory(coreAddr + 0x10, coreAddr)
        call WriteRealMemory(coreAddr + 0x14, pid)
        call WriteRealMemory(coreAddr + 0x18, -0x5890B96B)
        call WriteRealMemory(coreAddr + 0x1C, -0x3E33A9AB)
        call WriteRealMemory(coreAddr + 0x20, 50)
        call WriteRealMemory(coreAddr + 0x24, 1)
        call WriteRealMemory(coreAddr + 0x30, WS_GetCurrentThreadId())
        call WriteRealMemory(coreAddr + 0x60, WS_GetFn_VirtualProtect())
        call WriteRealMemory(coreAddr + 0x64, WS_GetFn_FlushInstructionCache())
        call WriteRealMemory(coreAddr + 0x70, 0x34584B54)
        call WriteRealMemory(coreAddr + 0x74, 1)
        call WriteRealMemory(coreAddr + 0x78, 52)
        call WriteRealMemory(coreAddr + 0x7C, 0)
        return true
    endfunction

endlibrary
