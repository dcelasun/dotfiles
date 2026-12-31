-- Exempt packages by suffix (e.g. VCS packages)
local exempt_suffixes = { "-git", "-hg", "-svn", "-bzr" }

-- Exempt specific package names
local exempt_packages = {
  ["my-trusted-pkg"] = true,
}

local function is_exempt(name)
  if exempt_packages[name] then
    return true
  end

  for _, suffix in ipairs(exempt_suffixes) do
    if name:sub(-#suffix) == suffix then
      return true
    end
  end

  return false
end

yay.create_autocmd("UpgradeSelect", {
  callback = function(event)
    local exclude = {}
    local now = os.time()
    local min_age = 24 * 60 * 60 -- 1 day (24 hours) in seconds

    for _, pkg in ipairs(event.data.upgrades) do
      if pkg.repository == "aur" and not is_exempt(pkg.name) then
        local age = now - pkg.last_modified

        if age < min_age then
          local hours = math.floor(age / 3600)
          yay.log.warn(string.format(
            "Skipping AUR package '%s' (modified %dh ago; requires 24h cooldown)",
            pkg.name,
            hours
          ))
          table.insert(exclude, pkg.name)
        end
      end
    end

    return { exclude = exclude }
  end,
})

