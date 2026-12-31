local data=require(script.Parent.Products)
local items=data.Items
local positions={}
local function add(i,x,z,side)
 local t={id=items[i].Id,x=x,z=z,side=side}
 table.insert(positions,t)
end
for j=0,2 do
 local x=15*j-15
 for k=0,3 do
  local i=1+j*4+k
  for _,s in ipairs({-1,1}) do add(i,x+2.81*s,-18.2-3.6*k,s) end
  if k==0 then add(i,x,-16.17,2) end
  if k==3 then add(i,x,-31.05,-2) end
 end
end
for _,x in ipairs({-24,-20,-16,-12}) do add(13,x,-38,2) end
for i,x in ipairs(data.Wall) do add(i+13,x,-37.65,2) end
local function locate(p)
 if not p or p.Y<.6 or p.Y>7.3 then return end
 local best,dist=nil,4.65^2
 for _,v in ipairs(positions) do
  local a,b=p.X-v.x,p.Z-v.z
  local forward=math.abs(v.side)==1 and a*v.side or b*v.side/2
  local d=a*a+b*b
  if forward>=-.1 and d<dist then best,dist=v,d end
 end
 return best
end
local function desk(p)
 return p and p.Y>.6 and p.Y<7 and p.Z< -5.95 and ((p.X+2)^2+(p.Z+6.3)^2<=5.6^2)
end
local function nearest(p) local b=locate(p) return b and b.id end
return {locate=locate,nearest=nearest,desk=desk}

