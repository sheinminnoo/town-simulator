-- ServerScriptService > Config > EconomyConfig  |  ModuleScript
-- Only Studio reads StudioMode. Published servers always use LiveStore.
return table.freeze({
	StudioMode = "Preview",
	StudioStore = "TownProfiles_Studio_v1",
    LiveStore = "TownProfiles_Live_v1",
    StartingMoney = 2000,
    MaximumMoney = 999999999,
    AutosaveSeconds = 60,
    LeaseSeconds = 180,
    SafetySeconds = 25,
    MaxAttempts = 4,
    StudioTestStations = true,
    TestCredit = 100,
    TestDebit = 40,
})
