-- ReplicatedStorage > ItemConfig (ModuleScript)
-- IDs are permanent save keys. Change Name for display, never reuse an ID.
local items = {
    {Id="sunlatte",Name="Oat latte",Group="Drinks",Shop="Cafe",Price=34,Art="Mug",Tint="C58A56"},
    {Id="sunmocha",Name="Dark mocha",Group="Drinks",Shop="Cafe",Price=38,Art="Mug",Tint="744032"},
    {Id="suntart",Name="Berry tart",Group="Food",Shop="Cafe",Price=28,Art="Loaf",Tint="C95449"},
    {Id="coffee",Name="House coffee",Group="Drinks",Shop="Cafe",Price=25,Art="Mug",Tint="178565"},
    {Id="bun",Name="Honey bread",Group="Food",Shop="Cafe",Price=20,Art="Loaf",Tint="EEA748"},
    {Id="toastie",Name="Cheese melt",Group="Food",Shop="Cafe",Price=45,Art="Sub",Tint="FFB650"},
    {Id="apple", Name="Red apple", Group="Food", Price=10, Art="Apple", Tint="E5534D"},
    {Id="bread", Name="Milk bread", Group="Food", Price=25, Art="Loaf", Tint="D88B3F"},
    {Id="sandwich", Name="Veggie sub", Group="Food", Price=45, Art="Sub", Tint="F5AB4E"},
    {Id="water", Name="Spring water", Group="Drinks", Price=15, Art="Bottle", Tint="549CDB"},
    {Id="juice", Name="Orange juice", Group="Drinks", Price=30, Art="Bottle", Tint="FF9C35"},
    {Id="milk", Name="Fresh milk", Group="Drinks", Price=20, Art="Bottle", Tint="81BED3"},
    {Id="tee", Name="Coral tee", Group="Clothes", Price=120, Art="Shirt", Tint="E96E55"},
    {Id="hoodie", Name="Sky hoodie", Group="Clothes", Price=240, Art="Hoodie", Tint="6084CF"},
    {Id="cap", Name="Sun cap", Group="Clothes", Price=80, Art="Cap", Tint="EDA926"},
}
local extra=require(game:GetService("ReplicatedStorage"):WaitForChild("GroveShop"):WaitForChild("Products"))
for _,product in ipairs(extra.Items) do
 local seen=false
 for _,i in ipairs(items) do
  if i.Id==product.Id then
   assert(i.Price==product.Price,"Grove price mismatch for "..i.Id)
   seen=true
  end
 end
 if not seen then table.insert(items,table.clone(product)) end
end
local byId = {}

for _, item in ipairs(items) do
    assert(type(item.Id) == "string" and #item.Id <= 32 and not byId[item.Id])
    assert(type(item.Price) == "number" and item.Price > 0 and item.Price <= 999999 and item.Price % 1 == 0)
    byId[item.Id] = table.freeze(item)
end
return table.freeze({
    Items = table.freeze(items), ById = table.freeze(byId),
    Groups = table.freeze({"Food","Drinks","Clothes","Home"}),
    StackLimit = 99,
})