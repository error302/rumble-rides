-- Run the returned function in Studio Client after the named user action.
-- Checks observable UI/character state, without calling private handlers.
return function(stage)
    local player=game.Players.LocalPlayer
    local gui=player.PlayerGui
    local menu=assert(gui:FindFirstChild("RumbleMainMenu"),"menu missing")
    if stage=="loading" then
        local loading=assert(gui:FindFirstChild("RumbleLoading"),"loading missing")
        assert(loading:GetAttribute("State")=="ready","boot did not become ready")
        assert(player:GetAttribute("BootLoading")==true,"loading handoff released early")
        assert(not menu.Canvas.PlayButton.Interactable,"hidden menu accepts input")
        assert(loading.Backdrop.Canvas.ContinueButton.Visible,"continue unavailable")
    elseif stage=="menu" then
        assert(not gui:FindFirstChild("RumbleLoading"),"loading overlay leaked")
        assert(menu.Enabled and menu.Canvas.PlayButton.Interactable,"menu not interactive")
        assert(player:GetAttribute("FrontendOpen")==true,"driving unlocked before join")
        assert(player:GetAttribute("BootLoading")==false,"boot handoff incomplete")
    elseif stage=="settings" then
        assert(menu.ModalCanvas.Dialog.Visible,"settings did not open")
        assert(not menu.Canvas.PlayButton.Interactable,"modal allows a background join")
        assert(player:GetAttribute("ReducedMotion")==true,"motion toggle did not apply")
        assert(player:GetAttribute("ImpactFlash")==false,"flash toggle did not apply")
    elseif stage=="joined" then
        assert(not menu.Enabled,"menu did not close after server acknowledgement")
        assert(player:GetAttribute("FrontendOpen")==false,"controls remain locked")
        assert(player:GetAttribute("RaceReady")==true,"server did not accept join")
        local humanoid=assert(player.Character:FindFirstChildOfClass("Humanoid"))
        assert(humanoid.SeatPart,"player was not seated")
        assert(gui:FindFirstChild("RumbleRidesHUD"),"race HUD missing")
    elseif stage=="layout" then
        for _,root in ipairs({menu,gui:FindFirstChild("RumbleLoading")}) do
            if root and root.Enabled then
                for _,object in ipairs(root:GetDescendants()) do
                    if object:IsA("TextLabel") or object:IsA("TextButton") then
                        local visible=object.Visible
                        local ancestor=object.Parent
                        while ancestor and ancestor~=root do
                            if ancestor:IsA("GuiObject") and not ancestor.Visible then visible=false end
                            ancestor=ancestor.Parent
                        end
                        if visible then
                            assert(object.TextFits,object:GetFullName().." text clipped")
                            if object:IsA("TextButton") and object.Selectable and object.Text~="" then
                                assert(object.AbsoluteSize.Y>=44,object:GetFullName().." target below 44 pixels")
                            end
                        end
                    end
                end
            end
        end
    else error("unknown smoke-test stage: "..stage) end
    return stage.." passed"
end
