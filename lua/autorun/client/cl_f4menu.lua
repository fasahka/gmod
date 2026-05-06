local function s(y)
    local scrW, scrH = ScrW(), ScrH()
    return math.Round(y * math.min(scrW, scrH) / 1080)
end

local function AddIcon(material, x, y, w, h, color)
    surface.SetDrawColor(color)
    surface.SetMaterial(material)
    surface.DrawTexturedRect(x, y, w, h)
end

local function NewClose(pnl)
    if IsValid(pnl) then pnl:Remove() end
end

function width(x) return x / 1920 * ScrW() end
function height(y) return y / 1080 * ScrH() end

local function LerpColor(fr, cstart, cend)
    return Color(Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a or 255, cend.a or 255))
end

function GetJobModel(index)
    local job = rp.teams[index]
    if isstring(job.model) then return job.model end
    local idx = cvar.GetValue('TeamModel' .. job.name)
    if isnumber(idx) and util.IsValidModel(job.model[idx]) then return job.model[idx] end
    return job.model[1]
end

function SetJobModel(index, modelIndex)
    local job = rp.teams[index]
    cvar.SetValue('TeamModel' .. job.name, modelIndex)
end

local col = {
    white = Color(255, 255, 255),
    fon = Color(30, 30, 30, 230),
    sidebar = Color(18, 18, 18),
    black = Color(12, 12, 12),
    black2 = Color(24, 24, 24),
    black3 = Color(30, 30, 30),
    gray = Color(140, 140, 140),
    green = Color(50, 200, 80),
    blue = Color(1, 89, 224),
    rose = Color(1, 89, 224),
    catbg = Color(35, 35, 40),
    catactive = Color(1, 89, 224),
    itembg = Color(28, 30, 35),
    adminbg = Color(30, 32, 38),
    discord_purple = Color(88, 101, 242),
}

local col_scroll = Color(26, 27, 27)
local col_scrollbtn = Color(1, 89, 224)
local col_rules = Color(22, 22, 22)
local col_frsetting = Color(19, 19, 19, 127)

local mats = {
    home = Material('f4/task.png'),
    shop = Material('f4/items.png'),
    jobs = Material('f4/jobs.png'),
    cards = Material('f4/cards.png'),
    wardrobe = Material('f4/wardrobe.png'),
    settings = Material('f4/settings.png'),
    deposit = Material('f4/plus.png'),
    dmoney = Material('f4/az.png', 'smooth mips'),
    discord = Material('f4/discord.png', 'smooth mips'),
}

local navbar = {
    items = {
        { name = 'ГЛАВНОЕ',    icon = mats.home },
        { name = 'МАГАЗИН',    icon = mats.shop },
        { name = 'РАБОТА',     icon = mats.jobs },
        { name = 'КАРТЫ',      icon = mats.cards },
        { name = 'МОДЕЛИ',     icon = mats.wardrobe },
        { name = 'НАСТРОЙКИ',  icon = mats.settings },
    },
    buttons = {},
}

local categoriess = {
    ['Гражданские'] = true,
    ['Разное'] = true,
    ['Поликлиника'] = true,
    ['Военные'] = true,
    ['ФСИН'] = true,
    ['Криминал'] = true,
    ['Правительство'] = true,
    ['Полиция'] = true,
    ['Личные профессии'] = true,
}

local categorySettings = {
    ['ГЛАВНОЕ'] = {'f4_set',{'Other','Другое','Третье лицо','Худ'}},
    ['ЗВУКИ'] = {'f4_set','Медиа Плеер'},
    ['ИГРОВОЙ ЧАТ'] = {'f4_set','Чат'},
    ['БИНД КЛАВИШ'] = {'f4_bind','bind'},
    ['ПРИЦЕЛ'] = {'f4_crosshair','crosshair'},
    ['ЦВЕТА'] = {'f4_colors','colors'},
}

local orderedCategoriesSettings = {
    'ГЛАВНОЕ', 'ЗВУКИ', 'ИГРОВОЙ ЧАТ', 'БИНД КЛАВИШ', 'ПРИЦЕЛ', 'ЦВЕТА',
}

local backgr_main, backgr_jobs, backgr_right, backgr_items, backgr_settings, backgr_models, topp, fr

local function cleanPanels()
    if IsValid(backgr_main) then backgr_main:Remove() end
    if IsValid(backgr_jobs) then backgr_jobs:Remove() end
    if IsValid(topp) then topp:Remove() end
    if IsValid(backgr_items) then backgr_items:Remove() end
    if IsValid(backgr_settings) then backgr_settings:Remove() end
    if IsValid(backgr_models) then backgr_models:Remove() end
    if IsValid(backgr_right) then backgr_right:Remove() end
end

local function makeScrollbar(scrl)
    scrl.Paint = nil
    scrl.VBar:SetWide(s(4))
    local bar = scrl.VBar
    bar:SetHideButtons(true)
    bar.Paint = function(this, w, h) DrawRoundedBox(2, 0, 0, w, h, col_scroll) end
    bar.btnGrip.Paint = function(this, w, h) DrawRoundedBox(2, 0, 0, w, h, col_scrollbtn) end
end

local function setActiveTab(idx)
    for i = 1, #navbar.buttons do
        if navbar.buttons[i] then navbar.buttons[i].active = (i == idx) end
    end
end

local bannedNames = {
    ['забаненный'] = true,
    ['забанен'] = true,
    ['banned'] = true,
}

local hiddenJobs = {
    ['Курьер'] = true,
    ['Грузчик'] = true,
}

local purchases = {
    ['Бульдозер'] = { uid = 'bulldozer_job' },
    ['Агент Эльза'] = { uid = 'elza_job' },
    ['Muffler'] = { uid = 'muffler_job' },
    ['Агент Хаку'] = { uid = 'haku_job' },
    ['Roxy'] = { uid = 'roxy_job' },
    ['Sans'] = { uid = 'sans_job' },
    ['Синон'] = { uid = 'sinon_job' },
    ['Сёгун'] = { uid = 'segun_job' },
    ['Хранитель'] = { uid = 'hranitel_job' },
    ['Jiangyu'] = { uid = 'jiangyu_job' },
    ['Тень'] = { uid = 'shadow_job' },
    ['SOPMOD'] = { uid = 'sopmod_job' },
    ['Kaine'] = { uid = 'kaine_job' },
    ['Штирлиц'] = { uid = 'shtirlec_job' },
    ['Каннибал'] = { uid = 'cannibal_job' },
    ['YoRHa 2B'] = { uid = 'nier_job' },
    ['Берсерк'] = { uid = 'berserk_job' },
    ['Toji Zenin'] = { uid = 'toji_job' },
    ['Тоби'] = { uid = 'tobi_job' },
    ['Участник Рати'] = { uid = 'rati_job' },
    ['Гитлер'] = { uid = 'gitlerpizdec_job' },
    ['Ryomen Sukuna'] = { uid = 'sukuna_job' },
    ['Хололив'] = { uid = 'hololiv_job' },
    ['Сатору Годжо'] = { uid = 'satoru_job' },
    ['Аколит'] = { uid = 'mag_akolit' },
    ['Колдун'] = { uid = 'mag_koldun' },
    ['Чародей'] = { uid = 'mag_charodei' },
    ['Чернокнижник'] = { uid = 'mag_chernoknizhnik' },
    ['Архимаг'] = { uid = 'mag_archimag' },
}

local purchaseOverrides = {}

net.Receive('f4_purchase_update', function()
    local uid = net.ReadString()
    local granted = net.ReadBool()
    purchaseOverrides[uid] = granted
end)

local function hasPlayerPurchase(ply, uid)
    if purchaseOverrides[uid] ~= nil then
        return purchaseOverrides[uid]
    end
    if not ply.HasPurchase then return false end
    return ply:HasPurchase(uid)
end

local function isJobBanned(job)
    if not job or not job.name then return true end
    local lower = string.lower(job.name)
    for banned, _ in pairs(bannedNames) do
        if string.find(lower, banned) then return true end
    end
    return false
end

local function isJobHidden(job, ply)
    if not job or not job.name then return true end
    if hiddenJobs[job.name] then return true end
    if job.name == 'Администратор' and not ply:IsAdmin() then return true end
    if purchases[job.name] then
        if not hasPlayerPurchase(ply, purchases[job.name].uid) then return true end
    end
    return false
end

local function createMainTab(parent, p)
    cleanPanels()
    backgr_main = parent:Add('Panel')
    backgr_main:Dock(FILL)

    local scrl = backgr_main:Add('DScrollPanel')
    scrl:Dock(FILL)
    scrl:DockMargin(s(15), s(10), s(5), s(10))
    makeScrollbar(scrl)

    local discord_grid = scrl:Add('DIconLayout')
    discord_grid:Dock(TOP)
    discord_grid:SetSpaceX(s(12))
    discord_grid:SetSpaceY(s(12))
    discord_grid:DockMargin(0, 0, 0, s(15))

    local discord_data = {
        { title = 'Discord', link = 'discord.gg/arizonaroleplay', url = 'https://discord.gg/arizonaroleplay' },
        { title = 'Правила', link = 'https://docs.google.com', url = 'https://docs.google.com/document/d/1zyht-meuvia7VClHJEc-g_AmlxskMTVK/edit' },
        { title = 'Контент', link = 'https://steamcommunity.com', url = 'https://steamcommunity.com/workshop/filedetails/?id=2907866695' },
        { title = 'Telegram', link = 't.me/arizonarpgpromo', url = 'https://t.me/arizonarpgpromo' },
        { title = 'Наш IP', link = '45.11.16.76:7088' },
        { title = 'Vk', link = 'vk.com/arizonarpgmodrp', url = 'https://vk.com/arizonarpgmodrp' },
    }

    for i = 1, 6 do
    local data = discord_data[i]
    if not data then break end

    local dp = discord_grid:Add('Panel')
    dp:SetSize(s(250), s(110))
    dp.Paint = function(self, w, h)
        DrawRoundedBox(8, 0, 0, w, h, col.black2)
    end

    local dtitle = dp:Add('DLabel')
    dtitle:SetFont('MKfont.20')
    dtitle:SetTextColor(col.white)
    dtitle:SetText(data.title)
    dtitle:SetContentAlignment(5)
    dtitle:Dock(TOP)
    dtitle:SetTall(s(32))
    dtitle:DockMargin(0, s(10), 0, 0)

    local dlink = dp:Add('DLabel')
    dlink:SetFont('BKfont.18')
    dlink:SetTextColor(col.gray)
    dlink:SetText(data.link)
    dlink:SetContentAlignment(5)
    dlink:Dock(TOP)
    dlink:SetTall(s(18))
    dlink:SetMouseInputEnabled(true)
    dlink:SetCursor('hand')

    if data.title == 'Наш IP' then
        dlink.DoClick = function()
            SetClipboardText(data.link)
            chat.AddText(Color(255, 255, 255), 'IP скопирован в буфер обмена!')
        end
    end

    if data.url then
        local dbtn = dp:Add('DButton')
        dbtn:SetText('')
        dbtn:Dock(BOTTOM)
        dbtn:SetTall(s(32))
        dbtn:DockMargin(s(50), 0, s(50), s(10))
        dbtn.Paint = function(self, w, h)
            DrawRoundedBox(4, 0, 0, w, h, self.Hovered and Color(80, 200, 120) or col.green)
            draw.SimpleText('ПЕРЕЙТИ', 'MKfont.14', w * 0.5, h * 0.5, col.white, 1, 1)
        end
        dbtn.DoClick = function()
            gui.OpenURL(data.url)
        end
    end
end

    local actions_label = scrl:Add('DLabel')
    actions_label:Dock(TOP)
    actions_label:SetFont('MKfont.23')
    actions_label:SetTextColor(col.white)
    actions_label:SetText('Действия')
    actions_label:SetTall(s(35))
    actions_label:DockMargin(0, 0, 0, s(5))

    if F4Menu and F4Menu.Commands then
        for _, cat in ipairs(F4Menu.Commands) do
            local catpnl = scrl:Add('DCollapsibleCategory')
            catpnl:Dock(TOP)
            catpnl:SetLabel('')
            catpnl:DockMargin(0, 0, s(20), s(8))
            catpnl.Header:SetTall(s(42))
            catpnl.Paint = nil
            catpnl.Header.Paint = function(self, w, h)
                DrawRoundedBox(6, 0, 0, w, h, col.black3)
                draw.SimpleText(cat.category, 'MKfont.18', s(15), h * 0.5, col.white, 0, 1)
            end

            local grid = vgui.Create('DIconLayout', catpnl)
            grid:Dock(TOP)
            grid:SetSpaceX(s(8))
            grid:SetSpaceY(s(8))
            grid:DockMargin(0, s(5), 0, 0)

            for _, cmd_data in ipairs(cat.content) do
                local btn = grid:Add('DButton')
                btn:SetSize(s(200), s(42))
                btn:SetText('')
                btn.Paint = function(self, w, h)
                    DrawRoundedBox(4, 0, 0, w, h, self.Hovered and col.blue or col.black2)
                    draw.SimpleText(cmd_data.name, 'MKfont.14', w * 0.5, h * 0.5, col.white, 1, 1)
                end
                btn.DoClick = function()
                    if cmd_data.click then cmd_data.click() end
                end
            end
        end
    end

    local admin_panel = backgr_main:Add('Panel')
    admin_panel:Dock(RIGHT)
    admin_panel:SetWide(s(220))
    admin_panel:DockMargin(0, s(50), s(15), s(10))

    local admin_title = admin_panel:Add('DLabel')
    admin_title:Dock(TOP)
    admin_title:SetFont('MKfont.16')
    admin_title:SetTextColor(col.white)
    admin_title:SetText('Администрация Онлайн')
    admin_title:SetContentAlignment(5)
    admin_title:SetTall(s(30))
    admin_title:DockMargin(0, 0, 0, s(5))

    local admin_scrl = admin_panel:Add('DScrollPanel')
    admin_scrl:Dock(FILL)
    makeScrollbar(admin_scrl)

    for _, ply in ipairs(player.GetAll()) do
        if ply:IsAdmin() or ply:IsSuperAdmin() then
            local ap = admin_scrl:Add('Panel')
            ap:Dock(TOP)
            ap:SetTall(s(55))
            ap:DockMargin(0, 0, 0, s(5))
            ap.Paint = function(self, w, h)
                DrawRoundedBox(6, 0, 0, w, h, col.adminbg)
            end

            local ava = ap:Add('sinc.Avatar')
            ava:SetSize(s(36), s(36))
            ava:SetPlayer(ply, 64)

            ap.PerformLayout = function(self, w, h)
                ava:SetPos(s(8), h * 0.5 - s(18))
            end

            local name_lbl = ap:Add('DLabel')
            name_lbl:SetFont('MKfont.16')
            name_lbl:SetTextColor(col.white)
            name_lbl:SetText(ply:Name())
            name_lbl:Dock(FILL)
            name_lbl:DockMargin(s(52), s(5), s(5), 0)
            name_lbl:SetContentAlignment(1)

            local rank_lbl = ap:Add('DLabel')
            rank_lbl:SetFont('BKfont.12')
            rank_lbl:SetTextColor(col.green)
            rank_lbl:SetText(ply:GetUserGroup() or 'admin')
            rank_lbl:Dock(BOTTOM)
            rank_lbl:DockMargin(s(52), 0, s(5), s(8))
            rank_lbl:SetTall(s(14))
        end
    end
end

local function createShopTab(parent, p, categories)
    cleanPanels()
    backgr_items = parent:Add('Panel')
    backgr_items:Dock(FILL)

    topp = parent:Add('DHorizontalScroller')
    topp:Dock(TOP)
    topp:SetTall(s(50))
    topp:DockMargin(s(15), s(5), s(15), 0)
    topp:SetOverlap(-s(8))

    local cat_keys = {}
    for k, _ in pairs(categories) do
        table.insert(cat_keys, k)
    end
    table.sort(cat_keys)

    local cat_buttons = {}
    local active_cat = cat_keys[1]

    local content_scrl

    local function showCategory(catname)
        if IsValid(content_scrl) then content_scrl:Remove() end
        content_scrl = backgr_items:Add('DScrollPanel')
        content_scrl:Dock(FILL)
        content_scrl:DockMargin(s(15), s(10), s(10), s(10))
        makeScrollbar(content_scrl)

        local cat_label = content_scrl:Add('DLabel')
        cat_label:Dock(TOP)
        cat_label:SetFont('MKfont.23')
        cat_label:SetTextColor(col.white)
        cat_label:SetText(catname)
        cat_label:SetTall(s(35))
        cat_label:DockMargin(s(10), 0, 0, s(10))

        local grid = content_scrl:Add('DIconLayout')
        grid:Dock(TOP)
        grid:SetSpaceX(s(12))
        grid:SetSpaceY(s(12))
        grid:DockMargin(s(10), 0, 0, 0)

        local items = categories[catname]
        if items then
            for _, ent in pairs(items) do
                local item = grid:Add('DButton')
                item:SetSize(s(220), s(185))
                item:SetText('')
                item.Paint = function(self, w, h)
                    DrawRoundedBox(6, 0, 0, w, h, col.itembg)
                end

                local mdl = ent.model
                if mdl then
                    local model_panel = item:Add('DModelPanel')
                    model_panel:Dock(FILL)
                    model_panel:SetModel(mdl)
                    model_panel:SetMouseInputEnabled(false)
                    model_panel:SetCursor('arrow')

                    local tempEnt = ClientsideModel('models/error.mdl')
                    tempEnt:SetModel(mdl)
                    tempEnt:SetNoDraw(true)
                    local center = tempEnt:OBBCenter()
                    local dist = tempEnt:BoundingRadius() * 1.5
                    model_panel:SetLookAt(center)
                    model_panel:SetCamPos(center + Vector(dist, dist, 0))
                    model_panel.LayoutEntity = function() end
                    tempEnt:Remove()

                    local tax = 0
                    if mayor_system and mayor_system.calculate_tax then
                        tax = mayor_system:calculate_tax(1, ent.price)
                    end
                    model_panel.PaintOver = function(self, w, h)
                        draw.SimpleText(rp.FormatMoney(ent.price + tax), 'MKfont.14', s(5), h - s(38), col.green, 0, 0)
                        draw.SimpleText(ent.name or '', 'MKfont.14', s(5), h - s(18), col.white, 0, 0)
                    end
                end

                item.DoClick = function()
                    if ent.ammoType then
                        cmd.Run('buyammo', ent.ammoType)
                    elseif ent.shipmodel then
                        cmd.Run('buyshipment', ent.name)
                    else
                        LocalPlayer():ConCommand(ent.cmd)
                    end
                    NewClose(fr)
                end
            end
        end
    end

    for i, catname in ipairs(cat_keys) do
        local btn = vgui.Create('DButton')
        btn:SetSize(s(140), s(40))
        btn:SetText('')
        btn.catname = catname
        btn.Paint = function(self, w, h)
            local is_active = (active_cat == self.catname)
            DrawRoundedBox(6, 0, 0, w, h, is_active and col.catactive or col.black3)
            draw.SimpleText(self.catname, 'MKfont.14', w * 0.5, h * 0.5, col.white, 1, 1)
        end
        btn.DoClick = function(self)
            active_cat = self.catname
            showCategory(active_cat)
        end
        cat_buttons[i] = btn
        topp:AddPanel(btn)
    end

    if active_cat then showCategory(active_cat) end
end

local function createJobsTab(parent, p)
    cleanPanels()
    backgr_jobs = parent:Add('Panel')
    backgr_jobs:Dock(FILL)

    local job_cats = {}
    local job_cats_order = {}
    local seen_names = {}

    for k, v in pairs(rp.teams) do
        if not isJobBanned(v) and not isJobHidden(v, p) then
            local tc = v.category or 'Другое'
            if categoriess[tc] then
                local lower_name = string.lower(v.name or '')
                if not seen_names[lower_name] then
                    seen_names[lower_name] = true
                    if not job_cats[tc] then
                        job_cats[tc] = {}
                        table.insert(job_cats_order, tc)
                    end
                    job_cats[tc][k] = v
                end
            end
        end
    end
    table.sort(job_cats_order)

    topp = parent:Add('DHorizontalScroller')
    topp:Dock(TOP)
    topp:SetTall(s(50))
    topp:DockMargin(s(15), s(5), s(15), 0)
    topp:SetOverlap(-s(8))

    local active_jobcat = job_cats_order[1]
    local content_scrl
    local job_right_panel

    local function showJobCategory(catname)
        if IsValid(content_scrl) then content_scrl:Remove() end
        if IsValid(job_right_panel) then job_right_panel:Remove() end

        local left_pnl = backgr_jobs:Add('Panel')
        content_scrl = left_pnl
        left_pnl:Dock(LEFT)
        left_pnl:SetWide(s(600))

        local scrl = left_pnl:Add('DScrollPanel')
        scrl:Dock(FILL)
        scrl:DockMargin(s(15), s(10), s(10), s(10))
        makeScrollbar(scrl)

        local cat_label = scrl:Add('DLabel')
        cat_label:Dock(TOP)
        cat_label:SetFont('MKfont.23')
        cat_label:SetTextColor(col.white)
        cat_label:SetText(catname)
        cat_label:SetTall(s(35))
        cat_label:DockMargin(s(10), 0, 0, s(10))

        local grid = scrl:Add('DIconLayout')
        grid:Dock(TOP)
        grid:SetSpaceX(s(12))
        grid:SetSpaceY(s(12))
        grid:DockMargin(s(10), 0, 0, 0)

        local jobs = job_cats[catname]
        if not jobs then return end

        for inx, v in pairs(jobs) do
            local jmodel = GetJobModel(inx)
            local name = v.name or ''
            local salary = v.salary or 0

            local item = grid:Add('DButton')
            item:SetSize(s(200), s(180))
            item:SetText('')
            item.Paint = function(self, w, h)
                DrawRoundedBox(6, 0, 0, w, h, col.itembg)
            end

            local mdl = item:Add('DModelPanel')
            mdl:SetSize(s(200), s(120))
            mdl:SetModel(jmodel)
            mdl:SetFOV(6.4)
            mdl:SetCamPos(Vector(310, 50, 45))
            mdl:SetLookAt(Vector(0, 0, 60))
            mdl:SetCursor('arrow')
            mdl:SetMouseInputEnabled(false)
            mdl.LayoutEntity = function() end

            item.PaintOver = function(self, w, h)
                draw.SimpleText(rp.FormatMoney(salary) .. '/час', 'MKfont.14', s(8), h - s(32), col.green, 0, 0)
                draw.SimpleText(name, 'MKfont.16', s(8), h - s(14), col.white, 0, 0)
            end

            item.DoClick = function()
                if IsValid(job_right_panel) then job_right_panel:Remove() end

                job_right_panel = backgr_jobs:Add('Panel')
                job_right_panel:Dock(FILL)
                job_right_panel:DockMargin(s(10), s(10), s(15), s(10))

                local title = job_right_panel:Add('Panel')
                title:Dock(TOP)
                title:SetTall(s(48))
                local jcol = v.color or col.blue
                title.Paint = function(self, w, h)
                    DrawRoundedBox(4, 0, 0, w, h, jcol)
                    draw.SimpleText(name, 'MKfont.20', w * 0.5, h * 0.5, col.white, 1, 1)
                end

                if v.description then
                    local desc = job_right_panel:Add('DLabel')
                    desc:SetFont('BKfont.16')
                    desc:SetTextColor(col.white)
                    desc:SetText(v.description)
                    desc:SetPos(0, s(65))
                    desc:SetWrap(true)
                    desc:SetContentAlignment(7)
                    job_right_panel.PerformLayout = function(self, w, h)
                        desc:SetSize(w, s(250))
                    end
                end

                local totalskins = 1
                if istable(v.model) then
                    for mi, mm in ipairs(v.model) do
                        if mm == jmodel then totalskins = mi break end
                    end
                end

                local jobmodel2 = job_right_panel:Add('DModelPanel')
                jobmodel2:Dock(FILL)
                jobmodel2:SetFOV(6.4)
                jobmodel2:SetCamPos(Vector(310, 50, 45))
                jobmodel2:SetLookAt(Vector(0, 0, 60))
                jobmodel2:SetModel(jmodel)
                jobmodel2:SetCursor('arrow')
                jobmodel2.LayoutEntity = function() end

                local down_pnl = job_right_panel:Add('Panel')
                down_pnl:Dock(BOTTOM)
                down_pnl:SetTall(s(50))
                down_pnl:DockMargin(0, s(10), 0, 0)

                local click_left = down_pnl:Add('DButton')
                click_left:Dock(LEFT)
                click_left:SetWide(s(70))
                click_left:SetText('')
                click_left.Paint = function(self, w, h)
                    DrawRoundedBox(4, 0, 0, w, h, self.Hovered and col.white or col.black)
                    draw.SimpleText('<', 'MKfont.20', w * 0.5, h * 0.5, self.Hovered and col.black or col.white, 1, 1)
                end
                click_left.DoClick = function(self)
                    if istable(v.model) then
                        if CurTime() < (self.delay or 0) then return end
                        if totalskins <= 1 then return end
                        totalskins = totalskins - 1
                        jobmodel2:SetModel(v.model[totalskins])
                        cmd.Run('model', v.model[totalskins])
                        SetJobModel(inx, totalskins)
                        self.delay = CurTime() + 1
                    end
                end

                local click_right = down_pnl:Add('DButton')
                click_right:Dock(RIGHT)
                click_right:SetWide(s(70))
                click_right:SetText('')
                click_right.Paint = function(self, w, h)
                    DrawRoundedBox(4, 0, 0, w, h, self.Hovered and col.white or col.black)
                    draw.SimpleText('>', 'MKfont.20', w * 0.5, h * 0.5, self.Hovered and col.black or col.white, 1, 1)
                end
                click_right.DoClick = function(self)
                    if istable(v.model) then
                        if CurTime() < (self.delay or 0) then return end
                        local totalcount = table.Count(v.model)
                        if totalskins >= totalcount then return end
                        totalskins = totalskins + 1
                        jobmodel2:SetModel(v.model[totalskins])
                        cmd.Run('model', v.model[totalskins])
                        SetJobModel(inx, totalskins)
                        self.delay = CurTime() + 1
                    end
                end

                local pick = down_pnl:Add('DButton')
                pick:Dock(FILL)
                pick:SetText('')
                pick:DockMargin(s(10), 0, s(10), 0)
                pick.Paint = function(self, w, h)
                    DrawRoundedBox(4, 0, 0, w, h, self.Hovered and col.white or col.black)
                    draw.SimpleText('Выбрать', 'MKfont.20', w * 0.5, h * 0.5, self.Hovered and col.black or col.white, 1, 1)
                end
                pick.DoClick = function()
                    if v.vote then
                        LocalPlayer():ConCommand('say /vote' .. v.command)
                    else
                        LocalPlayer():ConCommand('say /' .. v.command)
                    end
                    NewClose(fr)
                end
            end

            if inx == 1 or (not IsValid(job_right_panel)) then
                item:DoClick()
            end
        end
    end

    for i, catname in ipairs(job_cats_order) do
        local btn = vgui.Create('DButton')
        btn:SetSize(s(140), s(40))
        btn:SetText('')
        btn.catname = catname
        btn.Paint = function(self, w, h)
            local is_active = (active_jobcat == self.catname)
            DrawRoundedBox(6, 0, 0, w, h, is_active and col.catactive or col.black3)
            draw.SimpleText(self.catname, 'MKfont.14', w * 0.5, h * 0.5, col.white, 1, 1)
        end
        btn.DoClick = function(self)
            active_jobcat = self.catname
            if IsValid(content_scrl) then content_scrl:Remove() end
            if IsValid(job_right_panel) then job_right_panel:Remove() end
            showJobCategory(active_jobcat)
        end
        topp:AddPanel(btn)
    end

    if active_jobcat then showJobCategory(active_jobcat) end
end

local function createModelsTab(parent, p)
    cleanPanels()
    backgr_models = parent:Add('Panel')
    backgr_models:Dock(FILL)
    backgr_models:DockMargin(s(15), s(10), s(15), s(10))

    local scrl = backgr_models:Add('DScrollPanel')
    scrl:Dock(FILL)
    makeScrollbar(scrl)

    local job = rp.teams[p:Team()]
    if not job or not istable(job.model) then
        local lbl = scrl:Add('DLabel')
        lbl:Dock(TOP)
        lbl:SetFont('MKfont.20')
        lbl:SetTextColor(col.white)
        lbl:SetText('У текущей профессии нет дополнительных моделей')
        lbl:SetTall(s(50))
        lbl:SetContentAlignment(5)
        return
    end

    local grid = scrl:Add('DIconLayout')
    grid:Dock(TOP)
    grid:SetSpaceX(s(12))
    grid:SetSpaceY(s(12))
    grid:DockMargin(s(10), s(10), 0, 0)

    for i, mdl_path in ipairs(job.model) do
        local item = grid:Add('DButton')
        item:SetSize(s(200), s(180))
        item:SetText('')
        item.Paint = function(self, w, h)
            DrawRoundedBox(6, 0, 0, w, h, col.itembg)
        end

        local mdl = item:Add('DModelPanel')
        mdl:SetSize(s(200), s(140))
        mdl:SetModel(mdl_path)
        mdl:SetFOV(6.4)
        mdl:SetCamPos(Vector(310, 50, 45))
        mdl:SetLookAt(Vector(0, 0, 60))
        mdl:SetCursor('arrow')
        mdl:SetMouseInputEnabled(false)
        mdl.LayoutEntity = function() end

        item.PaintOver = function(self, w, h)
            draw.SimpleText('Модель #' .. i, 'MKfont.16', s(8), h - s(15), col.white, 0, 0)
        end

        item.DoClick = function()
            cmd.Run('model', mdl_path)
            SetJobModel(p:Team(), i)
            NewClose(fr)
        end
    end
end

local function createSettingsTab(parent, p)
    cleanPanels()
    backgr_settings = parent:Add('Panel')
    backgr_settings:Dock(FILL)

    local backgr_cat = backgr_settings:Add('Panel')
    backgr_cat:Dock(LEFT)
    backgr_cat:SetWide(s(350))

    local desc_cats = backgr_cat:Add('Panel')
    desc_cats:Dock(TOP)
    desc_cats:SetTall(s(54))
    desc_cats.Paint = function(self, w, h)
        DrawRoundedBox(0, 0, 0, w, h, col_rules)
        draw.SimpleText('ВЫБОР КАТЕГОРИИ', 'fFont', 30, h / 2, color_white, 0, 1)
    end

    local categories_panel = backgr_cat:Add('Panel')
    categories_panel:Dock(FILL)
    categories_panel:DockMargin(s(20), s(20), s(20), s(20))

    local selected = orderedCategoriesSettings[1]
    local backgr_setting

    local function refresh_page(cat, catname)
        if IsValid(backgr_setting) then backgr_setting:Remove() end

        backgr_setting = backgr_settings:Add('Panel')
        backgr_setting:Dock(FILL)

        local desc_setting = backgr_setting:Add('Panel')
        desc_setting:Dock(TOP)
        desc_setting:SetTall(s(54))
        desc_setting.Paint = function(self, w, h)
            DrawRoundedBox(0, 0, 0, w, h, col_rules)
            draw.SimpleText(cat, 'fFont', 30, h / 2, color_white, 0, 1)
        end

        local fr_setting = backgr_setting:Add('DScrollPanel')
        fr_setting:Dock(FILL)
        makeScrollbar(fr_setting)

        local setting = fr_setting:Add(catname[1])
        setting:Dock(TOP)
        setting:SetTall(s(800))
        if cat ~= 'БИНД КЛАВИШ' and cat ~= 'ПРИЦЕЛ' and cat ~= 'ЦВЕТА' then
            setting:SetSetting(catname[2])
        end
        setting:DockMargin(s(30), s(20), s(30), 0)
    end

    for _, catname in pairs(orderedCategoriesSettings) do
        local catbuts = categories_panel:Add('DButton')
        catbuts:Dock(TOP)
        catbuts:DockMargin(0, 0, 0, s(5))
        catbuts:SetTall(s(50))
        catbuts:SetText('')
        catbuts.Paint = function(self, w, h)
            local color = col_rules
            local tcolor = col.white
            if self:IsHovered() then
                color = col.white
                tcolor = col.black
            elseif selected == catname then
                color = col.rose
            end
            DrawRoundedBox(5, 0, 0, w, h, color)
            draw.SimpleText(catname, 'fFont3', 18, h / 2, tcolor, 0, 1)
        end
        catbuts.DoClick = function()
            selected = catname
            refresh_page(catname, categorySettings[catname])
        end
    end

    refresh_page('ГЛАВНОЕ', {'f4_set', {'Other', 'Другое', 'Третье лицо', 'Худ'}})
end

net.Receive('F4Menu:VGUI', function()
    if IsValid(fr) then fr:Remove() end
    local p = LocalPlayer()
    navbar.buttons = {}

    local categories = {}
    local ammos = table.Copy(rp.ammoTypes)
    table.SortByMember(ammos, 'price', true)
    for i, data in pairs(ammos) do
        local tc = data.category or 'Патроны'
        categories[tc] = categories[tc] or {}
        categories[tc][i] = data
    end

    local shipments = table.Copy(rp.shipments)
    table.SortByMember(shipments, 'price', true)
    for i, data in pairs(shipments) do
        local tc = data.category or 'Оружия'
        if (data.allowed[p:Team()] == true) and ((not data.customCheck) or data.customCheck(p)) then
            categories[tc] = categories[tc] or {}
            categories[tc][i] = data
        end
    end

    local entsSorted = table.Copy(rp.entities)
    table.SortByMember(entsSorted, 'price', true)
    for i, data in pairs(entsSorted) do
        if (data.allowed[p:Team()] == true) and ((not data.customCheck) or data.customCheck(p)) then
            categories[data.catagory] = categories[data.catagory] or {}
            table.insert(categories[data.catagory], data)
        end
    end

    local scrw, scrh = ScrW(), ScrH()
    local fw = math.floor(scrw * 0.75)
    local fh = math.floor(scrh * 0.75)

    fr = vgui.Create('EditablePanel')
    fr:SetSize(fw, fh)
    fr:Center()
    fr:MakePopup()

    fr.OnKeyCodePressed = function(self, key)
        if key == KEY_ESCAPE then
            NewClose(fr)
            return true
        end
    end

    fr.OnKeyCodeReleased = function(self, key)
        if key == KEY_F4 then NewClose(fr) end
    end

    fr.Paint = function(self, w, h)
        DrawRoundedBox(12, 0, 0, w, h, col.fon)
        DrawBlur(self, 5)
    end

    local left = fr:Add('Panel')
    left:Dock(LEFT)
    left:SetWide(s(220))
    left.Paint = function(self, w, h)
        DrawRoundedBox(0, 0, 0, w, h, col.sidebar)
    end

    local a_pnl = left:Add('DPanel')
    a_pnl:Dock(TOP)
    a_pnl:SetTall(s(78))

    local ava = a_pnl:Add('sinc.Avatar')
    ava:SetSize(s(44), s(44))
    ava:SetPlayer(p, 128)

    a_pnl.PerformLayout = function(self, w, h)
        ava:SetPos(s(18), h * 0.5 - ava:GetTall() * 0.5)
    end

    a_pnl.Paint = function(self, w, h)
        DrawRoundedBox(0, 0, 0, w, h, col.sidebar)
        draw.SimpleText(p:Name(), 'MKfont.18', s(72), s(20), col.white, 0, 0)
        local jobName = ''
        if p.GetJobName then jobName = p:GetJobName() elseif rp.teams[p:Team()] then jobName = rp.teams[p:Team()].name or '' end
        draw.SimpleText(jobName, 'BKfont.14', s(72), s(44), col.green, 0, 0)
    end

    local esc_btn = fr:Add('DButton')
    esc_btn:SetText('')
    esc_btn:SetSize(s(50), s(30))
    esc_btn:SetPos(fw - s(65), s(12))
    esc_btn.Paint = function(self, w, h)
        draw.SimpleText('ESC', 'MKfont.16', w * 0.5, h * 0.5, col.white, 1, 1)
    end
    esc_btn.DoClick = function() NewClose(fr) end

    local content = fr

    for i = 1, #navbar.items do
        local v = navbar.items[i]

        local item = left:Add('DButton')
        item:Dock(TOP)
        item:SetTall(s(50))
        item:DockMargin(s(12), i == 1 and s(10) or s(4), s(12), 0)
        item:SetText('')
        item.active = false

        item.Paint = function(self, w, h)
            if self.active then
                DrawRoundedBox(8, 0, 0, w, h, col.blue)
            elseif self.Hovered then
                DrawRoundedBox(8, 0, 0, w, h, Color(40, 40, 45))
            end
            AddIcon(v.icon, s(20), h * 0.5 - s(10), s(20), s(20), self.active and col.white or col.gray)
            draw.SimpleText(v.name, 'MKfont.18', s(52), h * 0.5, self.active and col.white or col.gray, 0, 1)
        end

        navbar.buttons[i] = item
    end

    navbar.buttons[1].DoClick = function() setActiveTab(1); createMainTab(content, p) end
    navbar.buttons[2].DoClick = function() setActiveTab(2); createShopTab(content, p, categories) end
    navbar.buttons[3].DoClick = function() setActiveTab(3); createJobsTab(content, p) end
    navbar.buttons[4].DoClick = function()
        setActiveTab(4); cleanPanels()
        RunConsoleCommand('say', '/luck')
        NewClose(fr)
    end
    navbar.buttons[5].DoClick = function() setActiveTab(5); createModelsTab(content, p) end
    navbar.buttons[6].DoClick = function() setActiveTab(6); createSettingsTab(content, p) end

    navbar.buttons[1]:DoClick()
end)
