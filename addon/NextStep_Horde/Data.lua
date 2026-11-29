-- Fin du chargement des données de la faction Horde : les guides sont dans
-- Data\Guides.lua, généré par le script d'import.

-- Chargé par le client au démarrage ; ne compte que pour un personnage de la faction.
if NextStep.Factions:Wants("Horde") then
    NextStep.Factions:Register("Horde")
end
