local pullingOver = false

RegisterCommand('pullover', function()
    local playerPed = PlayerPedId()
    
    -- 1. Get the vehicle the player is looking at
    local vehicle = GetVehicleInFront()

    if vehicle ~= 0 then
        local driver = GetPedInVehicleSeat(vehicle, -1)

        if DoesEntityExist(driver) and not IsPedAPlayer(driver) then
            pullingOver = true
            
            -- 2. Notify the player
            TriggerEvent('chat:addMessage', { args = { '^3Police', 'Ordering vehicle to pull over...' } })

            -- 3. Task the AI to pull over
            -- TaskVehicleTempAction: 27 is "Slow to stop", 6 is "Brake"
            -- We use TaskPullOver for a more natural AI reaction
            TaskPullOver(driver)

            -- 4. Monitor the vehicle speed
            Citizen.CreateThread(function()
                while pullingOver do
                    Citizen.Wait(500)
                    local speed = GetEntitySpeed(vehicle) * 2.236936 -- Convert to MPH
                    
                    if speed < 1.0 then
                        TriggerEvent('chat:addMessage', { args = { '^2Police', 'Vehicle has stopped.' } })
                        pullingOver = false
                    end
                end
            end)
        else
            print("No AI driver found.")
        end
    else
        print("No vehicle detected in range.")
    end
end)

-- Helper function to find the vehicle in front of the player
function GetVehicleInFront()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local offset = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 10.0, 0.0)
    local rayHandle = StartShapeTestCapsule(coords.x, coords.y, coords.z, offset.x, offset.y, offset.z, 2.0, 10, playerPed, 7)
    local _, _, _, _, vehicle = GetShapeTestResult(rayHandle)
    return vehicle
end