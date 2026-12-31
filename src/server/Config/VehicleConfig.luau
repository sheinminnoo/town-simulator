-- ServerScriptService / Config / VehicleConfig
return table.freeze({
    Car=table.freeze({Price=100,Top=30,Color=Color3.fromRGB(40,156,211)}),
    Taxi=table.freeze({Price=150,Top=29,Color=Color3.fromRGB(255,183,45)}),
    Reverse=11,Acceleration=14,Coast=10,Brake=44,DirectionDelay=0.22,
    TurnRadius=11,FastRadius=20,MaxYaw=1.5,SteerRate=4,ReturnRate=7.5,
    Timeout=0.5,Reach=9,Step=1/30,OfferSeconds=30,
})