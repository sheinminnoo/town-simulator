-- ServerScriptService / Config / CareerConfig
-- Part-time values stay in JobConfig and CustomerConfig.
return table.freeze({
    UnlockShifts = 10,
    StockPay = 60,
    CustomerPay = 55,
    ShiftSeconds = 300,
    StockRoute = table.freeze({"Food","Drinks","Clothes","Food","Drinks"}),
    Requests = table.freeze({"Food","Spill","Drinks","Clothes","Spill"}),
})
