return {
    diamond_store = function(cutscene)
        Game.world:shopTransition("diamond_store")
    end,
    bin_codes = function(cutscene)
        cutscene:text("* There appears to be some advertisements for codes here.")

        cutscene:text("* (yo whaddup. go to \"[color:red]DESSHERE[color:reset]\".)")

        cutscene:text("* (Want to fight bosses you've previously fought?[wait:10]\nGo to \"[color:yellow]BOSSRUSH[color:reset]\"!)")

        cutscene:text("* (Hello! Go to \"[color:red]SLIDER[color:reset]\" for lotsa fun!)")

        cutscene:text("* (Do you have horrible internet? Visit \"[color:black]WIFIDOWN[color:reset]\" now to resolve all of your network troubles!)")

        cutscene:text("* (Do you like videogames? Visit \"[color:19FF85]GAMETIME[color:reset]\" to play the best game you've ever seen!)")

        cutscene:text("* It looks like until someone posts another ad,[wait:10] that's all there is here.")
        if Game:getFlag("missingvesselreport_unlock", false) then
            cutscene:text("* There is a blank page with a fold you never noticed before.")
            cutscene:text("* You turn the page around and it in a sloppy handwriting reads...")
            cutscene:text("* (P-Please help I don't have much time)")
            cutscene:text("* You can't make out the rest... but what you can says [color:yellow]VESSELPLACE[color:reset]")
        else
        end
    end,
}