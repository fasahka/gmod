-- Override VC.PrivilagesCan to support custom ranks (team, moderator, owner, etc.)
-- Loads after VCMod initializes via a timer to ensure VC table exists

hook.Add("Initialize", "VC_PrivilagesFix", function()
    timer.Simple(0, function()
        if not VC then return end

        function VC.PrivilagesCan(ply)
            if not VC.PrivilagesLevel then
                return true
            end

            local userGroup = ply.GetUserGroup and ply:GetUserGroup() or nil

            local adminRanks = {
                ["team"] = true,
                ["admin"] = true,
                ["moderator"] = true,
                ["owner"] = true,
                ["superadmin"] = true,
            }

            local superAdminRanks = {
                ["team"] = true,
                ["owner"] = true,
                ["superadmin"] = true,
                ["founder"] = true,
            }

            local isAdmin = ply:IsAdmin() or (userGroup and adminRanks[userGroup] or false)
            local isSuperAdmin = ply:IsSuperAdmin() or (userGroup and superAdminRanks[userGroup] or false)

            if VC.PrivilagesLevel == 1 then
                return isSuperAdmin
            elseif VC.PrivilagesLevel == 2 then
                return isAdmin
            elseif VC.PrivilagesLevel == 3 then
                return true
            end

            return false
        end
    end)
end)
