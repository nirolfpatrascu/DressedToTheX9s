-- Saved variables. This is the only file that touches the two globals, and only
-- inside ADDON_LOADED. Every other file uses ns.db and ns.charDB, which are nil
-- until then.

local addonName, ns = ...

local SCHEMA = 1

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end

    DressedToTheX9sDB = DressedToTheX9sDB or {}
    DressedToTheX9sDB.schema = DressedToTheX9sDB.schema or SCHEMA

    DressedToTheX9sCharDB = DressedToTheX9sCharDB or {}
    DressedToTheX9sCharDB.schema = DressedToTheX9sCharDB.schema or SCHEMA

    ns.db = DressedToTheX9sDB
    ns.charDB = DressedToTheX9sCharDB
end)
