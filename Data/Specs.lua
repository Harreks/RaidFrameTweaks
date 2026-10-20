local _, NS = ...
local Data = NS.Data
local Ui = NS.Ui
local Util = NS.Util
local Core = NS.Core
local Debug = NS.Debug
local SavedIndicators = HARFDB.savedIndicators
local Options = HARFDB.options

--All the data about spec buffs we could possibly need
--Most of this isn't needed as of the great Midnight de-secreting but i still keep it just in case
--Added extra parameters to parse only some of the auras so i can keep tracking some secret stuff
Data.specInfo = {
    PreservationEvoker = {
        display = 'Preservation Evoker',
        class = 'EVOKER',
        auras = {
            [364343] = { name = 'Echo', Retail = true },
            [366155] = { name = 'Reversion', Retail = true },
            [367364] = { name = 'EchoReversion', Retail = true },
            [355941] = { name = 'DreamBreath', Retail = true },
            [376788] = { name = 'EchoDreamBreath', Retail = true },
            [357170] = { name = 'TimeDilation', Retail = true },
            [363534] = { name = 'Rewind', Retail = true },
            [363502] = { name = 'DreamFlight', Retail = true },
            [373267] = { name = 'Lifebind', Retail = true },
            [409895] = { name = 'VerdantEmbrace', Retail = true },
        },
        Retail = true,
        Forever = false
    },
    AugmentationEvoker = {
        display = 'Augmentation Evoker',
        class = 'EVOKER',
        auras = {
            [410089] = { name = 'Prescience', Retail = true },
            [413984] = { name = 'ShiftingSands', Retail = true },
            [360827] = { name = 'BlisteringScales', Retail = true },
            [410263] = { name = 'InfernosBlessing', Retail = true },
            [410686] = { name = 'SymbioticBloom', Retail = true },
            [395152] = { name = 'EbonMight', Retail = true },
            [395296] = { name = 'EbonMight', Retail = true, hide = true},
            [361022] = { name = 'SensePower', Retail = true },
        },
        Retail = true,
        Forever = false
    },
    RestorationDruid = {
        display = 'Restoration Druid',
        class = 'DRUID',
        auras = {
            [33763] = { name = 'Lifebloom', Retail = true },
            [774] = { name = 'Rejuvenation', Retail = true, Forever = true },
            [8936] = { name = 'Regrowth', Retail = true, Forever = true },
            [155777] = { name = 'Germination', Retail = true },
            [48438] = { name = 'WildGrowth', Retail = true },
            [408120] = { name = 'WildGrowth', Forever = true },
            [102342] = { name = 'IronBark', Retail = true },
        },
        Retail = true,
        Forever = true
    },
    DisciplinePriest = {
        display = 'Discipline Priest',
        class = 'PRIEST',
        auras = {
            [17] = { name = 'PowerWordShield', Retail = true },
            [194384] = { name = 'Atonement', Retail = true },
            [33206] = { name = 'PainSuppression', Retail = true },
            [1253593] = { name = 'VoidShield', Retail = true },
            [41635] = { name = 'PrayerOfMending', Retail = true },
            [10060] = { name = 'PowerInfusion', Retail = true },
            [21562] = { name = 'PowerWordFortitude', Retail = true }
        },
        Retail = true,
        Forever = false
    },
    HolyPriest = {
        display = 'Holy Priest',
        class = 'PRIEST',
        auras = {
            [139] = { name = 'Renew', Retail = true },
            [77489] = { name = 'EchoOfLight', Retail = true },
            [47788] = { name = 'GuardianSpirit', Retail = true },
            [41635] = { name = 'PrayerOfMending', Retail = true },
            [10060] = { name = 'PowerInfusion', Retail = true },
            [21562] = { name = 'PowerWordFortitude', Retail = true }
        },
        Retail = true,
        Forever = false
    },
    Priest = {
        display = 'Healer Priest',
        class = 'PRIEST',
        auras = {
            [139] = { name = 'Renew', Forever = true }
        },
        Retail = false,
        Forever = true
    },
    MistweaverMonk = {
        display = 'Mistweaver Monk',
        class = 'MONK',
        auras = {
            [119611] = { name = 'RenewingMist', Retail = true },
            [124682] = { name = 'EnvelopingMist', Retail = true },
            [115175] = { name = 'SoothingMist', Retail = true },
            [116849] = { name = 'LifeCocoon', Retail = true },
            [450769] = { name = 'AspectOfHarmony', Retail = true },
            [443113] = { name = 'StrengthOfTheBlackOx', Retail = true },
            [406139] = { name = 'ChiCocoon', Retail = true }
        },
        Retail = true,
        Forever = false
    },
    RestorationShaman = {
        display = 'Restoration Shaman',
        class = 'SHAMAN',
        auras = {
            [61295] = { name = 'Riptide', Retail = true },
            [974] = { name = 'EarthShield', Retail = true },
            [383648] = { name = 'EarthShield', Retail = true, hide = true },
            [382024] = { name = 'EarthlivingWeapon', Retail = true }
        },
        Retail = true,
        Forever = true
    },
    HolyPaladin = {
        display = 'Holy Paladin',
        class = 'PALADIN',
        auras = {
            [156910] = { name = 'BeaconOfFaith', Retail = true },
            [156322] = { name = 'EternalFlame', Retail = true },
            [53563] = { name = 'BeaconOfLight', Retail = true },
            [1022] = { name = 'BlessingOfProtection', Retail = true, Forever = true },
            [432496] = { name = 'HolyBulwark', Retail = true },
            [432502] = { name = 'SacredWeapon', Retail = true },
            [6940] = { name = 'BlessingOfSacrifice', Retail = true, Forever = true },
            [1044] = { name = 'BlessingOfFreedom', Retail = true, Forever = true },
            [200025] = { name = 'BeaconOfVirtue', Retail = true },
            [1244893] = { name = 'BeaconOfTheSavior', Retail = true },
            [431381] = { name = 'Dawnlight', Retail = true },
            [19834] = { name = 'BlessingOfMight', Forever = true },
            [19742] = { name = 'BlessingOfWisdom', Forever = true }
        },
        Retail = true,
        Forever = true
    },
}

--Each spec has a specific id, combined with the class token we can know what spec we're using without worrying about language
if Data.gameVersion == 'Retail' then
    Data.specMap = {
        DRUID_4 = 'RestorationDruid',
        SHAMAN_3 = 'RestorationShaman',
        PRIEST_1 = 'DisciplinePriest',
        PRIEST_2 = 'HolyPriest',
        PALADIN_1 = 'HolyPaladin',
        EVOKER_2 = 'PreservationEvoker',
        EVOKER_3 = 'AugmentationEvoker',
        MONK_2 = 'MistweaverMonk'
    }
elseif Data.gameVersion == 'Forever' then
    Data.specMap = {
        DRUID = 'RestorationDruid',
        SHAMAN = 'RestorationShaman',
        PRIEST = 'HealerPriest',
        PALADIN = 'HolyPaladin'
    }
end