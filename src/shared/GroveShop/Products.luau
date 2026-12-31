local stock={
 {"apple","Red apple",10,"Fruit","D94D42"},{"orange","Orange",12,"Fruit","F28B2A"},{"pear","Pear",14,"Fruit","87AA42"},{"melon","Melon",28,"Fruit","208769"},
 {"steak","Steak",55,"Meat","B93A4C"},{"chicken","Chicken",38,"Meat","EC9C76"},{"salmon","Salmon",48,"Meat","EC7158"},{"chops","Pork chops",42,"Meat","D95D71"},
 {"water","Spring water",15,"Drinks","489BCB"},{"cola","Cola",22,"Drinks","B63739"},{"lemon","Lemon soda",24,"Drinks","D69D19"},{"berry","Berry fizz",26,"Drinks","934590"},
 {"bread","Milk bread",25,"Bakery","C58142"},
 {"chips","Chips",14,"Pantry","DC5428"},{"noodles","Noodles",16,"Pantry","EFA72B"},{"cookies","Cookies",21,"Pantry","884331"},{"beans","Canned beans",18,"Pantry","B72B33"},
 {"redbull","Red Bull",35,"Fridge","3152AB"},{"monster","Monster",38,"Fridge","192522"},{"pudding","Pudding",17,"Chilled","EFBF64"},{"milk","Fresh milk",20,"Fridge","75BCE7"},
 {"cleaner","Cleaner",39,"Home","10A695"},{"soap","Soap",13,"Home","DF86A1"},{"detergent","Detergent",52,"Home","5C71B6"}

}
local list,by={},{}
for _,v in ipairs(stock) do
 local item={Id=v[1],Name=v[2],Price=v[3],Section=v[4],Tint=v[5],Group=v[4]=="Fridge" and "Drinks" or v[4]=="Home" and "Home" or v[4]=="Drinks" and "Drinks" or "Food",Art=v[4]=="Drinks" and "Bottle" or v[4]}
 by[item.Id]=item
 table.insert(list,item)
end
local function position(p)
 if math.abs(p.X)>=29.7 or p.Z>0 or p.Z< -41.7 or p.Y< -1 or p.Y>12 then return "Outside" end
 local x,y=p.X,-p.Z
 if y<11.8 and (math.abs(x-7.9)<5.8 or math.abs(x-19.2)<5.8) then return "Checkout" end
 if x< -18 and y<11 then return "Carts" end
 if y>=32 and x< -9 then return "Bakery" end
 if y>=11.8 then return x< -7.5 and "Fruit" or x<7.5 and "Meat" or "Drinks" end
 return "Shop"
end
return {Wall={-6.69,-2.23,2.23,6.69,10.375,13.125,15.875,18.625,21.17,23.5,25.83},Items=list,ById=by,Zone=position}

