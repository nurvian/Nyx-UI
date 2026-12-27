local Env = __require("Core/Env")

local Icons = {
	RemoteURL = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua",
	_remoteCache = nil,
	_loading = false,
	_pending = {},
}

-- Verified Core Lucide Icons (embedded for instant 0ms loading in Studio & Standalone)
Icons.Core = {
	["activity"] = "rbxassetid://94212016861936",
	["arrow-down-a-z"] = "rbxassetid://99554596207900",
	["arrow-right"] = "rbxassetid://113692007244654",
	["arrow-up-right"] = "rbxassetid://129280608535523",
	["bell"] = "rbxassetid://97392696311902",
	["bell-ring"] = "rbxassetid://94612128913941",
	["bookmark"] = "rbxassetid://121093149326239",
	["box"] = "rbxassetid://101768155599700",
	["calendar"] = "rbxassetid://114792700814035",
	["check"] = "rbxassetid://93898873302694",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-left"] = "rbxassetid://73780377692148",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-up"] = "rbxassetid://122444883127455",
	["circle-alert"] = "rbxassetid://83898160590116",
	["circle-check"] = "rbxassetid://85262178816537",
	["circle-x"] = "rbxassetid://76821953846248",
	["clock"] = "rbxassetid://121808839832144",
	["code"] = "rbxassetid://107380207681249",
	["cog"] = "rbxassetid://116544501716299",
	["command"] = "rbxassetid://93648221906330",
	["compass"] = "rbxassetid://115123411028382",
	["copy"] = "rbxassetid://78979572434545",
	["corner-down-right"] = "rbxassetid://86512767702085",
	["cpu"] = "rbxassetid://77549309870247",
	["crosshair"] = "rbxassetid://134242818164054",
	["crown"] = "rbxassetid://127843403295538",
	["database"] = "rbxassetid://126791525623846",
	["diamond"] = "rbxassetid://105846996304890",
	["download"] = "rbxassetid://134814648082393",
	["droplet"] = "rbxassetid://100597455015098",
	["ellipsis"] = "rbxassetid://140019550645825",
	["ellipsis-vertical"] = "rbxassetid://117978708573781",
	["expand"] = "rbxassetid://137492887754537",
	["external-link"] = "rbxassetid://129331830773832",
	["eye"] = "rbxassetid://100033680381365",
	["eye-off"] = "rbxassetid://135928786788378",
	["feather"] = "rbxassetid://91872927606406",
	["file"] = "rbxassetid://74748492079329",
	["file-text"] = "rbxassetid://90496405707281",
	["flame"] = "rbxassetid://98218034436456",
	["folder"] = "rbxassetid://80846616596607",
	["funnel"] = "rbxassetid://108829540827529",
	["gauge"] = "rbxassetid://110273524101447",
	["gem"] = "rbxassetid://112904952151156",
	["ghost"] = "rbxassetid://113822048130017",
	["globe"] = "rbxassetid://114238209622913",
	["grid-2x2"] = "rbxassetid://99050491897640",
	["grip-horizontal"] = "rbxassetid://136255899715930",
	["grip-vertical"] = "rbxassetid://137183678565296",
	["hash"] = "rbxassetid://82890331678520",
	["heart"] = "rbxassetid://116559368303288",
	["house"] = "rbxassetid://98755624629571",
	["info"] = "rbxassetid://124560466474914",
	["key"] = "rbxassetid://96510194465420",
	["keyboard"] = "rbxassetid://121474456068237",
	["key-round"] = "rbxassetid://83619031955390",
	["layers"] = "rbxassetid://81973586053257",
	["layout-grid"] = "rbxassetid://81344910161871",
	["leaf"] = "rbxassetid://119951075637174",
	["link"] = "rbxassetid://131607023382430",
	["list"] = "rbxassetid://113179976918783",
	["list-filter"] = "rbxassetid://103321376129527",
	["lock"] = "rbxassetid://134724289526879",
	["lock-open"] = "rbxassetid://93597915325122",
	["log-out"] = "rbxassetid://84895399304975",
	["map"] = "rbxassetid://95107167260947",
	["map-pin"] = "rbxassetid://84279202219901",
	["maximize"] = "rbxassetid://76045941763188",
	["maximize-2"] = "rbxassetid://73085922906397",
	["menu"] = "rbxassetid://77021539815611",
	["minimize"] = "rbxassetid://121304296213645",
	["minimize-2"] = "rbxassetid://116269596042539",
	["minus"] = "rbxassetid://118026365011536",
	["monitor"] = "rbxassetid://72664649203050",
	["moon"] = "rbxassetid://83380517901735",
	["mouse-pointer"] = "rbxassetid://72322454962935",
	["move"] = "rbxassetid://116138709011735",
	["package"] = "rbxassetid://97261141732706",
	["paintbrush"] = "rbxassetid://125572663700289",
	["palette"] = "rbxassetid://86350350950064",
	["panel-left"] = "rbxassetid://97419752870313",
	["panel-left-close"] = "rbxassetid://126579818823552",
	["panel-left-open"] = "rbxassetid://111075816195767",
	["panel-right"] = "rbxassetid://116365035443156",
	["pin"] = "rbxassetid://120978111007514",
	["pipette"] = "rbxassetid://133167932934404",
	["plus"] = "rbxassetid://111774323017047",
	["power"] = "rbxassetid://96479131758775",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["rocket"] = "rbxassetid://87412317685854",
	["save"] = "rbxassetid://126116963775616",
	["search"] = "rbxassetid://121018724060431",
	["settings"] = "rbxassetid://80758916183665",
	["shield"] = "rbxassetid://110987169760162",
	["shield-check"] = "rbxassetid://87354736164608",
	["shrink"] = "rbxassetid://90953687918880",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["sliders-vertical"] = "rbxassetid://101190569086853",
	["smartphone"] = "rbxassetid://96623008834511",
	["sparkles"] = "rbxassetid://138635884129147",
	["star"] = "rbxassetid://136141469398409",
	["sun"] = "rbxassetid://110150589884127",
	["sword"] = "rbxassetid://124448418211665",
	["swords"] = "rbxassetid://81872698913435",
	["tag"] = "rbxassetid://129104970103940",
	["target"] = "rbxassetid://87563802520297",
	["terminal"] = "rbxassetid://106783148545356",
	["trash"] = "rbxassetid://106723740584310",
	["trash-2"] = "rbxassetid://109843431391323",
	["triangle-alert"] = "rbxassetid://125920361880643",
	["type"] = "rbxassetid://133543553793564",
	["upload"] = "rbxassetid://138212042425501",
	["user"] = "rbxassetid://81589895647169",
	["users"] = "rbxassetid://115398113982385",
	["volume-2"] = "rbxassetid://89344380902620",
	["volume-x"] = "rbxassetid://139252359189540",
	["wand-sparkles"] = "rbxassetid://82546429942392",
	["wifi"] = "rbxassetid://104669375183960",
	["wind"] = "rbxassetid://114551690399915",
	["wrench"] = "rbxassetid://112148279212860",
	["x"] = "rbxassetid://110786993356448",
	["zap"] = "rbxassetid://130551565616516",
}

Icons.Aliases = {
	["home"] = "house",
	["alert-triangle"] = "triangle-alert",
	["alert-circle"] = "circle-alert",
	["check-circle"] = "circle-check",
	["x-circle"] = "circle-x",
	["unlock"] = "lock-open",
	["filter"] = "funnel",
	["more-horizontal"] = "ellipsis",
	["more-vertical"] = "ellipsis-vertical",
	["sliders"] = "sliders-horizontal",
	["grid"] = "grid-2x2",
	["wand-2"] = "wand-sparkles",
	["sort-asc"] = "arrow-down-a-z",
}

function Icons.SetSource(url)
	if type(url) == "string" and #url > 0 then
		Icons.RemoteURL = url
		Icons._remoteCache = nil
	end
end

function Icons.Register(name, assetOrTable)
	if type(name) == "string" then
		Icons.Core[name:lower()] = assetOrTable
	end
end

local function applyIconValue(imageLabel, data)
	if typeof(imageLabel) ~= "Instance" then
		return
	end

	if type(data) == "table" then
		imageLabel.Image = data.Image or data[1] or ""
		imageLabel.ImageRectSize = data.ImageRectSize or data[2] or Vector2.zero
		imageLabel.ImageRectOffset = data.ImageRectPosition or data.ImageRectOffset or data[3] or Vector2.zero
		imageLabel.ScaleType = Enum.ScaleType.Fit
	elseif type(data) == "string" then
		imageLabel.Image = data
		imageLabel.ImageRectSize = Vector2.zero
		imageLabel.ImageRectOffset = Vector2.zero
		imageLabel.ScaleType = Enum.ScaleType.Fit
	end
end

function Icons.IsAsset(iconInput)
	if type(iconInput) == "number" then
		return true
	end
	if type(iconInput) ~= "string" or iconInput == "" then
		return false
	end
	return iconInput:match("^rbxassetid://") ~= nil
		or iconInput:match("^rbxthumb://") ~= nil
		or iconInput:match("^https?://") ~= nil
		or iconInput:match("^%d+$") ~= nil
end

function Icons.Resolve(iconInput)
	if iconInput == nil or iconInput == "" then
		return nil
	end
	if type(iconInput) == "table" then
		return iconInput
	end
	if type(iconInput) == "number" then
		return "rbxassetid://" .. tostring(iconInput)
	end
	if type(iconInput) ~= "string" then
		return nil
	end

	if iconInput:match("^rbxassetid://") or iconInput:match("^rbxthumb://") or iconInput:match("^https?://") then
		return iconInput
	end
	if iconInput:match("^%d+$") then
		return "rbxassetid://" .. iconInput
	end

	local key = iconInput:lower():gsub("^lucide:", "")
	local resolvedKey = Icons.Aliases[key] or key

	if Icons.Core[resolvedKey] then
		return Icons.Core[resolvedKey]
	end
	if Icons.Core[key] then
		return Icons.Core[key]
	end

	if Icons._remoteCache then
		return Icons._remoteCache[resolvedKey] or Icons._remoteCache[key]
	end

	return nil
end

local function loadRemotePack()
	if Icons._loading or Icons._remoteCache ~= nil then
		return
	end
	Icons._loading = true
	task.spawn(function()
		local body = Env.HttpGet(Icons.RemoteURL)
		if type(body) == "string" and #body > 0 then
			local fn = Env.LoadLuaString(body)
			if fn then
				local ok, data = pcall(fn)
				if ok and type(data) == "table" then
					Icons._remoteCache = data
					for _, item in ipairs(Icons._pending) do
						local found = Icons.Resolve(item.Key)
						if found then
							pcall(applyIconValue, item.Label, found)
						end
					end
					table.clear(Icons._pending)
					Icons._loading = false
					return
				end
			end
		end
		Icons._remoteCache = {}
		table.clear(Icons._pending)
		Icons._loading = false
	end)
end

function Icons.Apply(imageLabel, iconInput)
	if typeof(imageLabel) ~= "Instance" then
		return false
	end
	local resolved = Icons.Resolve(iconInput)
	if resolved then
		applyIconValue(imageLabel, resolved)
		return true
	end

	if type(iconInput) == "string" and #iconInput > 0 then
		if not Icons._remoteCache then
			table.insert(Icons._pending, {
				Label = imageLabel,
				Key = iconInput,
			})
			loadRemotePack()
		end
	end
	imageLabel.Image = ""
	return false
end

return Icons
