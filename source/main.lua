import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"

import "player"
import "contexts/world"
import "contexts/reload"
import "contexts/door"
import "contexts/battle"
import "contexts/menu"
import "ui/ui_stack"


local pd <const> = playdate
local gfx <const> = playdate.graphics
ZOOM = 2

TAGS = {
    Player = 1,
    Enemy = 2,
    Wall = 3,
    Key = 4,
    Door = 5,
    Interactable = 6,
    NPC = 7,
    Item = 8
}

ITEM = {
    key
}

player = Player()
enemiesList = {}

local contexts = {
    ['World'] = World(),
    ['Reload'] = Reload(),
    ['Door'] = Door(),
    ['Battle'] = Battle(),
    ['Menu'] = Menu(),
}

currentContext = contexts['Battle']
currentContext:setup()
GLOBAL_UISTACK = UIStack()

function playdate.update()
    currentContext:update()
    pd.timer.updateTimers()
end

function setContext(newContext, ...)
    local args = {...}
    print("Switching context to " .. newContext)
    local context = contexts[newContext]
    if context then
        currentContext:tearDown()
        gfx.clear()
        currentContext = context
        if #args > 0 then
            currentContext:setup(args[1])
        else
            currentContext:setup()
        end
    end
end

storedContext = nil
function pd.gameWillPause()
    storedContext = currentContext
    setContext('Menu')
end

function pd.gameWillResume()
    currentContext:tearDown();
    currentContext = storedContext
    currentContext:setup()
    storedContext = nil
end

function getContextName()

end