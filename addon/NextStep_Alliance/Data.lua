-- Fin du chargement des données de la faction Alliance : les guides sont dans
-- Data\Guides.lua, généré par le script d'import, et les guides sur mesure dans
-- Data\Custom.lua, générés par Tools/custom/compose.lua.

-- Chargé par le client au démarrage ; ne compte que pour un personnage de la faction.
if NextStep.Factions:Wants("Alliance") then
    NextStep.Factions:Register("Alliance")
end
