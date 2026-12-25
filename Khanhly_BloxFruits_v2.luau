-- Khanhly Liquid Glass | LocalScript in StarterPlayerScripts
-- Lucide asset IDs sourced from Footagesus/Icons, lucide/dist/Icons.lua.
-- Mascot: upload the accompanying PNG to Roblox and set MascotAsset below.
local Players = game:GetService('Players')
local Run = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local TS = game:GetService('TweenService')
local ContentProvider = game:GetService('ContentProvider')
local CFG = {MascotAsset = '', MascotVideo = '', MascotFPS = 7, NativeBlur = true}
local player = Players.LocalPlayer
local parent
pcall(function() parent=gethui() end)
parent=parent or player:WaitForChild('PlayerGui')
local old = parent:FindFirstChild('KhanhlyLiquidGlass'); if old then old:Destroy() end
local function new(class, p, par)
 local o=Instance.new(class); for k,v in pairs(p or {}) do o[k]=v end; o.Parent=par; return o
end
local function C(r,g,b) return Color3.fromRGB(r,g,b) end
local function pos(x,y) return UDim2.fromOffset(x,y) end
local white=C(246,248,255); local muted=C(164,177,199); local accent=C(126,214,255); local violet=C(168,132,255); local pink=C(255,138,204)
local function grad(o,a,b,r) return new('UIGradient',{Color=ColorSequence.new(a,b),Rotation=r or 0},o) end
local function round(o,r) return new('UICorner',{CornerRadius=UDim.new(0,r)},o) end
local function frame(p,x,y,w,h,c,a,r)
 local o=new('Frame',{Position=pos(x,y),Size=pos(w,h),BackgroundColor3=c or white,BackgroundTransparency=a or 0,BorderSizePixel=0},p); if r then round(o,r) end; return o
end
local function text(p,s,x,y,w,h,size,color,bold)
 return new('TextLabel',{Position=pos(x,y),Size=pos(w,h),BackgroundTransparency=1,Text=s,TextColor3=color or white,TextSize=size,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},p)
end
local icons={dashboard=139929981863901,settings=80758916183665,bell=97392696311902,image=112751259236831,next=92473583511724,close=110786993356448,minus=118026365011536,expand=73085922906397,refresh=138133190015277,activity=94212016861936,play=135609604299893,sparkles=138635884129147,check=93898873302694,sliders=85538382643347,arrow=113692007244654}
local function icon(p,n,x,y,s,color)
 return new('ImageLabel',{Position=pos(x,y),Size=pos(s,s),BackgroundTransparency=1,Image='rbxassetid://'..icons[n],ImageColor3=color or white,ScaleType=Enum.ScaleType.Fit},p)
end
local connections={}; local alive=true
local function on(sig,fn) local c=sig:Connect(fn); table.insert(connections,c); return c end
local gui=new('ScreenGui',{Name='KhanhlyLiquidGlass',ResetOnSpawn=false,IgnoreGuiInset=false,DisplayOrder=999999,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},parent)
local root=new('Frame',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},gui)
-- Exact closed-form spring, preserves velocity across retargets.
local function spring(x,z,w) return {x=x,v=0,t=x,z=z or .8,w=w or 24} end
local function step(s,dt)
 local x,v,w,z=s.x-s.t,s.v,s.w,s.z
 if z>=.999 then local j=v+w*x; local e=math.exp(-w*dt); s.x=s.t+(x+j*dt)*e; s.v=(v-w*j*dt)*e
 else local d=w*math.sqrt(1-z*z); local e=math.exp(-z*w*dt); local c,b=math.cos(d*dt),math.sin(d*dt); s.x=s.t+e*(x*c+(v+z*w*x)/d*b); s.v=e*(v*c-(z*w*v+w*w*x)/d*b) end
 if math.abs(s.x-s.t)<.0005 and math.abs(s.v)<.005 then s.x=s.t;s.v=0 end
 return s.x
end
local function smooth(t) t=math.clamp(t,0,1);return t*t*(3-2*t) end
local function mix(a,b,t) return a+(b-a)*t end
local glassLayers={}; local blurs={}
local function glass(p,x,y,w,h,r,alpha,blur)
 local o=frame(p,x,y,w,h,C(20,26,39),alpha,r)
 table.insert(glassLayers,{o=o,a=alpha})
 new('UIStroke',{Color=C(198,221,255),Transparency=.76,Thickness=1},o)
 new('UIGradient',{Rotation=125,Color=ColorSequence.new(C(132,153,184),C(29,38,56))},o)
 -- WindUI 9-slice optical texture; no opaque mask over the native blur.
 local shine=new('ImageLabel',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Image='rbxassetid://131126436897551',ImageColor3=white,ImageTransparency=.85,ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(512,512,512,512),SliceScale=r/310},o)
 if blur and CFG.NativeBlur then
  local b; local ok=pcall(function() b=Instance.new('UIBlur');b.Strength=Enum.UIBlurStrength.Medium;b.Color=C(255,255,255);b.Transparency=.3;b.Parent=o end)
  if ok then table.insert(blurs,b) else if b then b:Destroy() end; o.BackgroundTransparency=math.min(alpha,.18) end
 end
 return o
end
local anims={}
local function button(p,label,n,x,y,w,h,fn,primary)
 local b=new('TextButton',{Position=pos(x,y),Size=pos(w,h),Text='',AutoButtonColor=false,BackgroundColor3=primary and C(205,225,255) or C(99,123,155),BackgroundTransparency=primary and .05 or .73,BorderSizePixel=0},p);round(b,11)
 if primary then b.BackgroundColor3=white;grad(b,C(170,232,255),C(205,180,255),15) end
 local sc=new('UIScale',{Scale=1},b);local sp=spring(1,.72,30);table.insert(anims,{scale=sc,s=sp})
 local col=primary and C(20,35,55) or white
 if n then icon(b,n,10,(h-16)/2,16,col) end
 if label~='' then text(b,label,n and 33 or 10,0,w-(n and 37 or 15),h,12,col,true) end
 on(b.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then sp.t=.94 end end)
 on(b.InputEnded,function() sp.t=1 end);on(b.MouseLeave,function() sp.t=1 end)
 on(b.Activated,function() sp.t=1;fn() end);return b
end
local holder=new('Frame',{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.55),Size=pos(620,330),BackgroundTransparency=1},root)
local fit=new('UIScale',{Scale=1},holder)
local motion=new('Frame',{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),BackgroundTransparency=1},holder)
local zoom=new('UIScale',{Scale=.8},motion);local openSpring=spring(.8,.76,19);openSpring.t=1
local mascot=new('ImageLabel',{Name='Mascot',AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-24,0,7),Size=pos(126,140),BackgroundTransparency=1,Image=CFG.MascotAsset,ScaleType=Enum.ScaleType.Stretch,ZIndex=1},motion)
local function validAsset(s) return type(s)=='string' and s:match('^rbxassetid://%d+$')~=nil end
local sprite=validAsset(CFG.MascotAsset)
if sprite then mascot.ImageRectSize=Vector2.new(192,214) else mascot.Image='rbxthumb://type=AvatarBust&id='..player.UserId..'&w=150&h=150';mascot.ScaleType=Enum.ScaleType.Fit end
local video
if validAsset(CFG.MascotVideo) then
 video=new('VideoFrame',{AnchorPoint=Vector2.new(1,1),Position=mascot.Position,Size=mascot.Size,BackgroundTransparency=1,Video=CFG.MascotVideo,Looped=true,Volume=0,Visible=false},motion)
 task.spawn(function() local deadline=os.clock()+5;while alive and not video.IsLoaded and os.clock()<deadline do task.wait(.1) end;if alive and video.IsLoaded then video.Visible=true;mascot.Visible=false;if holder.Visible then video:Play() end end end)
end
local win=glass(motion,0,0,620,330,24,.25,true);win.ZIndex=2
for i=1,5 do local s=frame(motion,-i*3,-i*3+5,620+i*6,330+i*6,C(4,6,16),.82+i*.028,24+i*3);s.ZIndex=1 end
local border=win:FindFirstChildOfClass('UIStroke');border.Color=white;border.Transparency=.1;border.Thickness=1.6
local aurora=new('UIGradient',{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,accent),ColorSequenceKeypoint.new(.35,violet),ColorSequenceKeypoint.new(.65,pink),ColorSequenceKeypoint.new(1,accent)})},border)
local badge=frame(win,18,12,38,38,white,0,12);grad(badge,accent,violet,45);icon(badge,'sparkles',9,9,20,C(16,20,42))
local title=text(win,'KHANHLY / BLOX',66,10,180,28,16,white,true)
text(win,'BLOX FRUITS MENU',66,37,220,16,10,muted,false)
local status=frame(win,250,14,100,25,C(91,190,165),.81,13);frame(status,9,9,7,7,C(113,242,178),0,4);text(status,'UI ONLY',22,0,74,25,10,white,true)
local notify
local visible=true
local reopen
local function setOpen(v) visible=v;openSpring.t=v and 1 or .78;if v then holder.Visible=true;reopen.Visible=false;if video and video.Visible then video:Play() end else if video then video:Pause() end end end
button(win,'','bell',474,13,38,34,function() if notify then notify('Notification','Menu chỉ có giao diện, chưa có tính năng.') end end)
button(win,'','minus',516,13,38,34,function() setOpen(false) end)
button(win,'','close',558,13,38,34,function() setOpen(false) end)
local nav=glass(win,14,64,144,250,18,.60,false)
local pane=frame(win,171,64,435,250,white,1);pane.ClipsDescendants=true
local pages={};local tabs={};local active=1;local pageSpring=spring(0,.82,25);local oldPage=nil;local direction=1
local highlight=frame(nav,7,9,130,36,white,.68,10);grad(highlight,accent,violet,0)
local mark=frame(highlight,0,9,3,18,white,0,2)
local highlightSpring=spring(9,.77,25)
local function selectPage(i)
 if i==active then return end
 if oldPage then oldPage.Visible=false end
 oldPage=pages[active];direction=i>active and 1 or -1;active=i;highlightSpring.t=9+(i-1)*44
 pageSpring.x=0;pageSpring.v=0;pageSpring.t=1;pages[i].Position=pos(direction*435,0);pages[i].Visible=true
end
for i,v in ipairs({{'Farm','play'},{'Trái ác quỷ','sparkles'},{'Dịch chuyển','arrow'},{'Cài đặt','settings'}}) do
 local idx=i;tabs[i]=button(nav,v[1],v[2],7,9+(i-1)*44,130,36,function() selectPage(idx) end)
 tabs[i].BackgroundTransparency=1
 local page=frame(pane,0,0,435,250,white,1);page.Visible=i==1;pages[i]=page
end
local start=os.clock()
local elapsed=text(nav,'00:00',13,220,125,20,11,muted,true)
local blurOn=true;local transparency=.25;local mascotEnabled=true
local function glassAlpha() return blurOn and (#blurs>0 and transparency or .18) or .12 end
local function toggle(p,y,label,initial,callback,ic,hint)
 local card=glass(p,0,y,435,56,14,.65,false);local chip=frame(card,11,11,34,34,white,.05,10);grad(chip,accent,violet,45);icon(chip,ic,8,8,18,C(16,20,42))
 text(card,label,56,9,300,20,14,white,true);text(card,hint,56,30,300,16,11,muted)
 local track=new('TextButton',{Text='',AutoButtonColor=false,Position=pos(368,13),Size=pos(52,30),BackgroundColor3=C(70,84,104),BorderSizePixel=0},card);round(track,15)
 local knob=frame(track,3,3,24,24,white,0,12);local gs=new('ImageLabel',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Image='rbxassetid://77297718671545',ImageRectSize=Vector2.new(102,128),ImageTransparency=1},knob);round(gs,12)
 local state=initial;local sp=spring(state and 1 or 0,.72,25);local press=spring(0,.75,28);local input
 on(track.InputBegan,function(i) if not input and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then input=i;press.t=1 end end)
 on(UIS.InputEnded,function(i) if i==input then input=nil;press.t=0 end end)
 on(track.Activated,function() state=not state;sp.t=state and 1 or 0;callback(state) end)
 table.insert(anims,{update=function(dt) local t=math.clamp(step(sp,dt),0,1);local p=math.clamp(step(press,dt),0,1);local w=24+9*p;knob.Size=pos(w,24);knob.Position=pos(3+(46-w)*t,3);track.BackgroundColor3=C(70,84,104):Lerp(C(130,112,255),t);knob.BackgroundTransparency=p*.7;gs.ImageTransparency=1-p;local f=t<=.4 and math.floor(t/.4*79) or t<.6 and 79 or 79-math.floor((t-.6)/.4*79);gs.Image=t>=.6 and 'rbxassetid://92258969882244' or 'rbxassetid://77297718671545';gs.ImageRectOffset=Vector2.new(f%10*102,math.floor(f/10)*128) end})
end
local function none() end
local farm=pages[1]
for i,v in ipairs({{'Auto farm level','play','Đánh quái theo cấp hiện tại'},{'Auto farm mastery','activity','Luyện độ thành thạo'},{'Auto nhận nhiệm vụ','check','Chọn nhiệm vụ phù hợp'},{'Auto đánh boss','sparkles','Tìm boss đang xuất hiện'}}) do toggle(farm,(i-1)*62,v[1],false,none,v[2],v[3]) end
local fruit=pages[2]
toggle(fruit,0,'ESP trái ác quỷ',false,none,'image','Đánh dấu trái trên bản đồ');toggle(fruit,62,'Tự cất trái',false,none,'check','Đưa trái vào kho')
button(fruit,'Random trái','sparkles',0,128,435,46,function() notify('Random trái','Chưa có tính năng.') end,true)
local travel=pages[3]
for i=1,3 do button(travel,'Đến Sea '..i,'arrow',0,(i-1)*56,435,46,function() notify('Sea '..i,'Chưa có tính năng.') end,i==1) end
local settings=pages[4]
toggle(settings,0,'Làm mờ nền',true,function(v) blurOn=v;for _,b in ipairs(blurs) do b.Enabled=v end;win.BackgroundTransparency=glassAlpha() end,'sparkles','Kính mờ phía sau cửa sổ')
toggle(settings,62,'Mascot chuyển động',true,function(v) mascotEnabled=v end,'image','Nhân vật trên góc menu')
button(settings,'Đổi độ trong suốt','sliders',0,128,435,46,function() transparency=transparency==.25 and .48 or .25;win.BackgroundTransparency=glassAlpha() end)
text(settings,'RightCtrl để ẩn/hiện menu',4,190,420,25,12,muted)
reopen=button(root,'Khanhly','sparkles',0,0,130,42,function() setOpen(true) end,true);reopen.AnchorPoint=Vector2.new(.5,1);reopen.Position=UDim2.new(.5,0,1,-15);reopen.Visible=false
-- Notification: single continuous silhouette, no replacement flash.
local ns=new('Frame',{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,-40),Size=pos(28,28),BackgroundColor3=C(19,24,35),BackgroundTransparency=.08,BorderSizePixel=0,Visible=false,ZIndex=30,ClipsDescendants=true},root);round(ns,999)
new('UIStroke',{Color=C(194,218,255),Transparency=.6,Thickness=1},ns)
local ni=icon(ns,'bell',18,16,22,accent);local nt=text(ns,'',52,9,252,23,14,white,true);local nd=text(ns,'',52,33,252,20,11,muted)
local trail={};for i=1,12 do local o=frame(root,0,0,1,1,C(19,24,35),.12,999);o.AnchorPoint=Vector2.new(.5,.5);o.ZIndex=29;o.Visible=false;trail[i]={o=o,y=-40} end
local ny,nw,nh=spring(-45,.78,18),spring(28,.72,22),spring(28,.78,22)
local state='idle';local clock=0;local queue={};local lastY=-45
local function begin(msg) ns.Visible=true;nt.Text=msg[1];nd.Text=msg[2];ny.x=-45;ny.v=0;ny.t=root.AbsoluteSize.Y*.40;nw.x=28;nw.v=0;nw.t=28;nh.x=28;nh.v=0;nh.t=28;lastY=-45;for _,t in ipairs(trail) do t.y=-45 end;state='fall';clock=0 end
notify=function(a,b) if #queue<5 then table.insert(queue,{tostring(a),tostring(b)}) end;if state=='idle' and #queue>0 then begin(table.remove(queue,1)) end end
-- Safe drag: only the title strip, one pointer, clamp to viewport.
local drag=new('TextButton',{Text='',BackgroundTransparency=1,AutoButtonColor=false,Position=pos(13,5),Size=pos(230,49)},win)
local pointer,origin,base;local offset=Vector2.zero
on(drag.InputBegan,function(i) if not pointer and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then pointer=i;origin=Vector2.new(i.Position.X,i.Position.Y);base=offset end end)
on(UIS.InputChanged,function(i) if pointer and (i==pointer or (pointer.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then offset=base+Vector2.new(i.Position.X,i.Position.Y)-origin end end)
on(UIS.InputEnded,function(i) if i==pointer then pointer=nil end end)
on(UIS.WindowFocusReleased,function() pointer=nil end)
on(UIS.InputBegan,function(i,processed) if not processed and i.KeyCode==Enum.KeyCode.RightControl then setOpen(not visible) end end)
local time=0;local lastFrame=-1;local lastSecond=-1
on(Run.RenderStepped,function(dt)
 time+=dt;aurora.Rotation=(time*45)%360;local d=math.min(dt,.1);local vp=root.AbsoluteSize;if vp.X<1 or vp.Y<1 then return end
 fit.Scale=math.max(.1,math.min(1,(vp.X-24)/620,(vp.Y-32)/460));local sx,sy=620*fit.Scale/2,330*fit.Scale/2;local cy=vp.Y*.55
 offset=Vector2.new(math.clamp(offset.X,-math.max(0,vp.X/2-sx-4),math.max(0,vp.X/2-sx-4)),math.clamp(offset.Y,math.min(0,sy+4-cy),math.max(0,vp.Y-sy-4-cy)))
 holder.Position=UDim2.new(.5,offset.X,.55,offset.Y);zoom.Scale=step(openSpring,d)
 if not visible and openSpring.x==openSpring.t then holder.Visible=false;reopen.Visible=true end
 if holder.Visible then
  local sec=math.floor(os.clock()-start);if sec~=lastSecond then lastSecond=sec;elapsed.Text=string.format('%02d:%02d',math.floor(sec/60),sec%60) end
  local bob=mascotEnabled and math.sin(time*2.5)*3 or 0;mascot.Position=UDim2.new(1,-24,0,7+bob);mascot.Rotation=mascotEnabled and math.sin(time*1.6)*1.3 or 0
  if sprite then local f=mascotEnabled and math.floor(time*CFG.MascotFPS)%12 or 0;if f~=lastFrame then lastFrame=f;mascot.ImageRectOffset=Vector2.new(f%4*192,math.floor(f/4)*214) end end
  if video then video.Position=mascot.Position;if video.Visible then if mascotEnabled and not video.Playing then video:Play() elseif not mascotEnabled and video.Playing then video:Pause() end end end
  highlight.Position=pos(7,step(highlightSpring,d));if oldPage then local t=math.clamp(step(pageSpring,d),0,1);pages[active].Position=pos(direction*435*(1-t),0);oldPage.Position=pos(-direction*435*t,0);if pageSpring.x==1 then oldPage.Visible=false;oldPage=nil end end
  for _,a in ipairs(anims) do if a.update then a.update(d) else a.scale.Scale=step(a.s,d) end end
 end
 if state~='idle' then
  clock+=dt;local center=vp.Y*.40;local width=math.min(330,vp.X-20)
  if state=='fall' then ny.t=center;if clock>.40 then state='expand';clock=0;nw.t=width;nh.t=68 end
  elseif state=='expand' then ny.t=center;if clock>.42 then state='hold';clock=0 end
  elseif state=='hold' then ny.t=center;if clock>2.4 then state='collapse';clock=0;nw.t=28;nh.t=28 end
  elseif state=='collapse' then ny.t=center;if clock>.36 then state='shoot';clock=0;ny.t=-65 end
  elseif state=='shoot' and clock>.65 then state='idle';ns.Visible=false;for _,t in ipairs(trail) do t.o.Visible=false end;if #queue>0 then begin(table.remove(queue,1)) end;return end
  if state=='expand' or state=='hold' then nw.t=width end
  local y=step(ny,d);local w=math.max(1,step(nw,d));local h=math.max(1,step(nh,d));local speed=(y-lastY)/math.max(d,.001);lastY=y
  local moving=state=='fall' or state=='shoot';local stretch=moving and math.min(math.abs(speed)/1700,.35) or 0
  ns.Position=UDim2.new(.5,0,0,y);ns.Size=pos(w*(1-stretch*.25),h*(1+stretch));local opacity=smooth((w-100)/170);ni.ImageTransparency=1-opacity;nt.TextTransparency=1-opacity;nd.TextTransparency=1-opacity
  local prev=y;for i,t in ipairs(trail) do t.y=mix(t.y,prev,1-math.exp(-(35-i*.8)*d));prev=t.y;local r=math.max(1,12*(1-i/13)*math.min(math.abs(speed)/350,1));t.o.Visible=moving and r>1.5 and math.abs(t.y-y)>4;t.o.Position=UDim2.new(.5,0,0,t.y);t.o.Size=pos(r*2,r*2) end
 end
end)
on(gui.Destroying,function() alive=false;for _,c in ipairs(connections) do c:Disconnect() end;table.clear(connections);if video then pcall(function() video:Pause() end) end end)
task.defer(function() if alive then notify('Blox Fruits','Menu đã sẵn sàng') end end)
