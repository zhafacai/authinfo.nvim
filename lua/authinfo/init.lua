local M = { _cache = {}, _path = vim.fn.expand("$HOME") .. "/.authinfo.gpg" }

function M.setup(opts)
	M._path = opts and opts.path or M._path
end

local function decrypt_authinfo()
	local gpg_file = M._path
	if vim.fn.filereadable(gpg_file) == 0 then
		vim.notify((("[authinfo] .authinfo.gpg not found in %s"):format(gpg_file)), vim.log.levels.ERROR)
		return {}
	end

	local lines = vim.fn.system({
		"gpg",
		"--batch",
		"--quiet",
		"--decrypt",
		gpg_file,
	})

	if vim.v.shell_error ~= 0 then
		vim.notify("[authinfo] failed to decrypt .authinfo.gpg", vim.log.levels.ERROR)
		return {}
	end

	local secrets = {}
	for line in lines:gmatch("[^\r\n]+") do
		local machine, login, password = line:match("^machine%s+(%S+)%s+login%s+(%S+)%s+password%s+(%S+)")
		if machine and login and password then
			secrets[machine] = { login = login, password = password }
		else
			local key, value = line:match("^([^%s]+)%s*=%s*(.+)$")
			if key and value then
				secrets[key] = value
			end
		end
	end

	return secrets
end

local _decrypted = false

-- https://github.com/neovim/neovim/issues/12544
_G.AUTHINFO = setmetatable({}, {
	__index = function(_, key)
		if not _decrypted then
			M._cache = decrypt_authinfo()
			_decrypted = true
		end
		return M._cache[key]
	end,
})

return M
