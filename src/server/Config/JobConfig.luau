-- ServerScriptService / Config / JobConfig
return table.freeze({
    PayPerShelf = 40,
    ShiftSeconds = 180,
    OfferSeconds = 30,
    Range = 6,
    PickupHold = 0.35,
    StockHold = 0.65,
    Route = table.freeze({"Food", "Drinks", "Clothes"}),
})
