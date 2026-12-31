-- ServerScriptService > Config > CafeConfig
local cycle={"Brew","Serve","Clear","Wash"}
local function plan(rounds,seconds,pay)
    local route={}
    for i=1,rounds do
        for _,k in ipairs(cycle) do table.insert(route,k) end
    end
    table.insert(route,"Kitchen")
    table.insert(route,"Mop")
    return table.freeze({route=table.freeze(route),rounds=rounds,seconds=seconds,pay=pay})
end
return table.freeze({
    Offset=44, Range=6, OfferSeconds=30, QuickSeconds=20, Bonus=15,
    Part=plan(1,180,22), Full=plan(2,300,32),
    Tasks={
        Brew={"Brew coffee","Brew","COFFEE",1.5},
        Serve={"Serve coffee","Serve","TABLE",0.55},
        Clear={"Clear cup & plate","Clear","TABLE",1.0},
        Wash={"Wash up","Wash","SINK",1.25},
        Kitchen={"Clean the kitchen","Wipe","KITCHEN",1.1},
        Mop={"Mop the floor","Mop","SPILL",1.25},
    },
})
