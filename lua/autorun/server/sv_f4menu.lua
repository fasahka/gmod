local hook_Add, net_Send, net_Start, util_AddNetworkString = hook.Add, net.Send, net.Start, util.AddNetworkString

util_AddNetworkString('F4Menu:VGUI')
util_AddNetworkString('f4_purchase_update')

hook_Add('ShowSpare2', 'F4Menu:Open', function(p)
    if not p:Alive() then return end

    net_Start('F4Menu:VGUI')
    net_Send(p)
end)

function resource.AddFolder(dir, recurse, pattern)
    local files, folders = file.Find(dir .. (pattern and ("/".. pattern) or "/*"), "GAME")

    for i, fname in ipairs(files) do
        resource.AddSingleFile(dir .."/".. fname)
    end

    if recurse then
        for i, subdir in ipairs(folders) do
            resource.AddFolder(dir .."/".. subdir, recurse, pattern)
        end
    end
end

resource.AddFolder('materials/sincopa/f4menu', false)
resource.AddFolder('resource/fonts/inter-*.ttf', false)

local bannedIPs = {}

local bannedIPsFile = "banned_ips.txt"

local function LoadBannedIPs()
    if file.Exists(bannedIPsFile, "DATA") then
        local data = file.Read(bannedIPsFile, "DATA")
        bannedIPs = util.JSONToTable(data) or {}
    else
        bannedIPs = {}
    end
end

local function SaveBannedIPs()
    local data = util.TableToJSON(bannedIPs, true)
    file.Write(bannedIPsFile, data)
end

local function BanIP(ip, reason)
    bannedIPs[ip] = reason or "No reason specified"
    SaveBannedIPs()
end

local function UnbanIP(ip)
    bannedIPs[ip] = nil
    SaveBannedIPs()
end

local function IsIPBanned(ip)
    return bannedIPs[ip] ~= nil
end

hook.Add("CheckPassword", "BlockBannedIPs", function(steamID64, ipAddress)
    local ip = string.match(ipAddress, "^([^:]+)")
    if IsIPBanned(ip) then
        return false, "Ваш IP-адрес заблокирован: " .. bannedIPs[ip]
    end
end)

concommand.Add("banip", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:ChatPrint("У вас нет прав для использования этой команды.")
        return
    end

    local ip = args[1]
    local reason = table.concat(args, " ", 2)

    if not ip then
        print("Использование: banip <IP> [причина]")
        return
    end

    BanIP(ip, reason)
    print("IP " .. ip .. " был забанен. Причина: " .. (reason or "Не указана"))
end)

concommand.Add("unbanip", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:ChatPrint("У вас нет прав для использования этой команды.")
        return
    end

    local ip = args[1]

    if not ip then
        print("Использование: unbanip <IP>")
        return
    end

    UnbanIP(ip)
    print("IP " .. ip .. " был разбанен.")
end)

LoadBannedIPs()
