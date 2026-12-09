# Build the cast (assets/cast/*.json) as real R6 rigs in ServerStorage.Cast inside the open Studio place.
# Run this once per place file; the rigs are saved with the place.
# usage: python tools/cast.py [name ...]        (no names = all of them)
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import env  # noqa: E402
import studio  # noqa: E402


def specs(only=None):
    out = []
    for f in sorted(glob.glob(os.path.join(env.cast_dir(), "*.json"))):
        d = json.load(open(f, encoding="utf-8"))
        if "body_colors" in d and "shirt" in d and (not only or d["name"] in only):
            out.append(d)
    return out


def lua(d):
    bc = d["body_colors"]
    acc = ",".join(str(a) for a in d.get("accessories", []))
    return ('{n="%s",h=%s,s=%d,p=%d,acc={%s},c={"%s","%s","%s","%s","%s","%s"}}'
            % (d["name"], d.get("height", 1.0), d["shirt"], d["pants"], acc,
               bc["head"], bc["torso"], bc["left_arm"], bc["right_arm"], bc["left_leg"], bc["right_leg"]))


CODE = r'''
local P, IS = game:GetService("Players"), game:GetService("InsertService")
local SS = game:GetService("ServerStorage")
local folder = SS:FindFirstChild("Cast") or Instance.new("Folder", SS); folder.Name = "Cast"
local log = {}
for _, c in SPECS do
  local old = folder:FindFirstChild(c.n); if old then old:Destroy() end
  local d = Instance.new("HumanoidDescription")
  d.Shirt, d.Pants = c.s, c.p
  local col = function(i) return Color3.fromHex(c.c[i]) end
  d.HeadColor, d.TorsoColor, d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = col(1), col(2), col(3), col(4), col(5), col(6)
  local ok, m = pcall(function() return P:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R6) end)
  if not ok then table.insert(log, c.n .. " RIG ERR " .. tostring(m)) continue end
  m.Name = c.n
  local hum = m:FindFirstChildOfClass("Humanoid")
  local an = m:FindFirstChild("Animate"); if an then an:Destroy() end
  local miss = {}
  for _, id in c.acc do
    local ok2, a = pcall(function() return IS:LoadAsset(id) end)
    local acc = ok2 and a:FindFirstChildWhichIsA("Accessory")
    if acc then hum:AddAccessory(acc) else table.insert(miss, id) end
    if ok2 then a:Destroy() end
  end
  if c.h ~= 1 then m:ScaleTo(c.h) end
  m.Parent = folder
  table.insert(log, c.n .. (#miss > 0 and (" missing " .. table.concat(miss, ",")) or " ok"))
end
return table.concat(log, "\n")
'''

if __name__ == "__main__":
    cast = specs(sys.argv[1:] or None)
    if not cast:
        sys.exit("no cast members matched %s. Available: %s"
                 % (sys.argv[1:], [d["name"] for d in specs()]))
    s = studio.Studio()
    for i in range(0, len(cast), 6):  # small batches: LoadAsset is slow
        print(s.luau("local SPECS={" + ",".join(lua(d) for d in cast[i:i + 6]) + "}\n" + CODE), flush=True)
    print("\nSave the place in Studio now (File > Save) so the rigs stay.")
    s.close()
