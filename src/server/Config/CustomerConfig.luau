-- Config / CustomerConfig. Offsets are in studs from the centre of Checkout.
-- Positive Z points to the entrance. X is mirrored for the two service lanes.
return table.freeze({
    Pay=35, QuickBonus=15, QuickSeconds=20, Patience=45,
    ShiftSeconds=180, Reach=5.8, WalkSpeed=7,
    Requests={"Food","Spill","Drinks"},
    Names={"Mina","Theo","June","Kai","Ava","Oli"},
    Lanes={1,-1},
    Inside={HalfWidth=17.5, Front=8.8, Back=-12.6, Low=-1.6, High=9.8},
    Walk={{2.3,14},{2.3,5.3},{6.3,3.8},{6.4,-1.9}},
    Spill={11,-5.6},
})
