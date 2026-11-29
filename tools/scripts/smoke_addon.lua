-- Smoke-Test fuer ForeverDungeonGuide gegen den WoW-Mock: lua5.1 tools/scripts/smoke_addon.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
local state = { quests = { [1048] = true } }
mock.install(state)
mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
mock.fire("PLAYER_ENTERING_WORLD")

local main = ForeverDungeonGuideFrame
assert(main and main:IsShown(), "Fenster sollte in der Instanz aufgehen")
local function body() return main.body:GetText() end
local function status() return main.status:GetText() end
print("Route:", main.routeBtn.label:GetText())
print("Fortschritt:", main.progress:GetText())
assert(main.routeBtn.label:GetText():find("Friedhof"), "erste SM-Route (Friedhof) erwartet")
assert(main.ambig:GetText():find("Flügel"), "Mehrdeutigkeits-Hinweis erwartet")
-- Waffenkammer manuell waehlen
main.routeBtn:Click()
for _, f in ipairs(mock.frames) do if rawget(f, "route") and f.route.id == "SM_ARMORY" then f:Click() end end
assert(main.routeBtn.label:GetText():find("Waffenkammer"))
print("1:", status(), "|", body())

-- Weiter / Zurueck
main.next:Click(); print("2:", status(), "|", body())
main.prev:Click(); assert(status():find("Schritt 1 von"))

-- Quest-Filter: 1053 (Allianz) nicht im Log -> ausgeblendet, 1048 sichtbar.
-- Horde-Charakter: die Allianz-Quest erscheint erst mit "andere Fraktion anzeigen".
local function visibleCount() return tonumber(status():match("von (%d+)")) end
local n1 = visibleCount()
main.optBtn:Click(); local opt = ForeverDungeonGuideOptions
opt.cbQuests:SetChecked(true); opt.cbQuests:GetScript("OnClick")(opt.cbQuests)
local n2 = visibleCount()
opt.cbFaction:SetChecked(true); opt.cbFaction:GetScript("OnClick")(opt.cbFaction)
local n3 = visibleCount()
print("sichtbar ohne/mit allen Quests/mit anderer Fraktion:", n1, n2, n3)
assert(n2 == n1 and n3 == n1 + 1)
opt.cbFaction:SetChecked(false); opt.cbFaction:GetScript("OnClick")(opt.cbFaction)
opt.cbQuests:SetChecked(false); opt.cbQuests:GetScript("OnClick")(opt.cbQuests)

-- Stimmt -> geprueft + weiter
main.ok:Click()
local steps = ForeverDungeonGuideDB.edits.SM_ARMORY.steps
assert(steps[1].verified == true and steps[1].seenSubzone == "Waffenkammer")
assert(status():find("Schritt 2 von"))

-- Aendern
main.edit:Click()
local ed = ForeverDungeonGuideEditor
assert(ed:IsShown())
ed.textBox.edit:SetText("  Treppe hoch, oben links durch die Tür  ")
ed.hintBox.edit:SetText("")
-- Speichern-Button ist der erste Button mit Text "Speichern"
for _, f in ipairs(mock.frames) do if rawget(f, "text") == "Speichern" then f:Click() end end
assert(steps[2].text == "Treppe hoch, oben links durch die Tür", steps[2].text)
assert(not ed:IsShown())

-- Neu einfuegen (Quest ohne ID -> Fehler, dann mit ID)
main.add:Click()
ed.textBox.edit:SetText("Neuer Weg-Schritt")
for _, f in ipairs(mock.frames) do local t = rawget(f, "text"); if type(t) == "string" and t:find("^Typ:") then f:Click(); f:Click() end end -- -> quest
for _, f in ipairs(mock.frames) do if rawget(f, "text") == "Speichern" then f:Click() end end
assert(ed:IsShown() and ed.error:GetText():find("Quest%-ID"))
ed.questBox:SetText("1048")
for _, f in ipairs(mock.frames) do if rawget(f, "text") == "Speichern" then f:Click() end end
assert(steps[3].type == "quest" and steps[3].questID == 1048 and steps[3].verified == true)
print("nach Einfuegen:", status(), "|", body())

-- Loeschen (Popup abfangen und bestaetigen)
local popup
StaticPopup_Show = function(which, a1, a2, data) popup = { which = which, data = data } end
local before = #steps
main.del:Click()
assert(popup and popup.which == "FDG_DELETE_STEP", "Loeschen-Popup erwartet")
StaticPopupDialogs["FDG_DELETE_STEP"].OnAccept(nil, popup.data)
print("nach Loeschen:", #steps, "vorher", before)
assert(#steps == before - 1)

-- Route wechseln
main.routeBtn:Click()
for _, f in ipairs(mock.frames) do if rawget(f, "route") and f.route.id == "RFD" then f:Click() end end
assert(main.routeBtn.label:GetText():find("Klingenhauer"))
print("RFD:", status(), "|", body())

-- Export: muss ein gueltiger Lua-Datensatz sein
main.exportBtn:Click()
local exp = ForeverDungeonGuideExport.edit:GetText()
assert(exp:find("SM_ARMORY = {") and exp:find("Treppe hoch") and exp:find("Diagnose"), exp:sub(1, 300))
local chunk, err = loadstring(exp)
assert(chunk, "Export muss gueltiges Lua sein: " .. tostring(err))
local data = chunk()
assert(data.format == 2 and data.edits.SM_ARMORY.steps[2].text:find("Treppe hoch"))
print(exp:sub(1, 400))

-- Pruefmodus aus -> Buttons weg
opt.cbCheck:SetChecked(false); opt.cbCheck:GetScript("OnClick")(opt.cbCheck)
assert(not main.ok:IsShown())

-- Zuruecksetzen
StaticPopupDialogs["FDG_RESET_ROUTE"].OnAccept()

for _, l in ipairs(ForeverDungeonGuideDB.diag) do assert(not l:find("FEHLER"), l) end
print("SMOKE OK")
