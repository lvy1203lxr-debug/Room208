extends RefCounted
# Provisional day-one balancing: finite inventories, no regenerated snacks.
# No relationship values are exposed to the HUD and no rule knowledge is granted here.
var npc_stock=[[1,1,0],[4,3,6],[2,1,2],[1,0,1],[1,1,2]]
var relation=[0,0,0,0,0]
var talk_count=[0,0,0,0,0]
var last_talk=[-1000.0,-1000.0,-1000.0,-1000.0,-1000.0]
var request_after=[0.0,0.0,0.0,0.0,0.0]
var gift_after=[0.0,0.0,0.0,0.0,0.0]
var offered_today=false
const SMALL_TALK=[
 ["这道题还有个更快的解法，等我找找。","别跟我提英语，卷子还没改呢。","等会儿再说，我把这题写完。"],
 ["这小游戏又卡关了。","你看我刚才差一点就过了！","我先把这把打完啊。"],
 ["我那箱东西放床边了。","你们刚刚在聊什么？","没什么，我自己待会儿。"],
 ["嗯，听见了。","我耳机没开，懒得摘而已。","你先忙，我看会儿手机。"],
 ["明天踢球你来不来？","我了，今天那道题太离谱了。","先等等，我去洗把脸。"]]
const ACCEPT=["行，拿去。","给你，拿一份吧！","行，只给你一份。","嗯，给你。","拿吧，别客气。"]
const REFUSE=["我这点还打算留着呢。","我现在不太想给，等会儿吧。","我的先留着，别动。","先不分了。","这份我先留着。"]

func change(i,amount):
 relation[i]=clampi(relation[i]+amount,-3,3)

func greet(i,now,activity,default_line):
 var recent=now-float(last_talk[i])<8.0
 last_talk[i]=now
 if recent:
  return "等一下，我还在忙呢。"
 match activity:
  "math": return "等我把这题最后一步写完。"
  "phone","phone_seated": return SMALL_TALK[i][0]
  "snack": return "怎么了？你也想吃东西？"
  "wash": return "等一下，刚准备洗漱。"
 return default_line

func chat(i):
 var count=talk_count[i]
 talk_count[i]+=1
 if count>=3:
  return "一会儿再聊吧。"
 return SMALL_TALK[i][count]

func reset_chat(i):
 talk_count[i]=0

func give(i,item,now,available):
 if not available: return {"ok":false,"line":"你没有这一种零食了。"}
 if now<gift_after[i]: return {"ok":false,"line":"刚刚已经给过了，先留着吧。"}
 npc_stock[i][item]+=1
 gift_after[i]=now+18.0
 change(i,1)
 var lines=["谢了啊。","哇，谢谢！","谢了。那我收着了。","嗯，谢了。","我了，谢谢啊。"]
 return {"ok":true,"line":lines[i]}

func ask(i,item,now,activity):
 if now<request_after[i]: return {"ok":false,"line":"刚刚不是问过了嘛，等会儿吧。"}
 request_after[i]=now+25.0
 if npc_stock[i][item]<=0: return {"ok":false,"line":"这个我没有了。"}
 # The most generous roommate is 子睿. Riceton is reluctant to give away
 # his own supplies; a friendly exchange can soften but never reveal rules.
 var busy=activity in ["math","wash"]
 var willing=relation[i]>=0 and (i==1 or not busy)
 if i==2: willing=relation[i]>=2
 if not willing: return {"ok":false,"line":REFUSE[i]}
 npc_stock[i][item]-=1
 return {"ok":true,"line":ACCEPT[i]}

func accept_offer(i,item):
 if npc_stock[i][item]<=0: return false
 npc_stock[i][item]-=1
 return true
