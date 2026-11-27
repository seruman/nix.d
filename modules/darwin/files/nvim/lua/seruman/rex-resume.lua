local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil
if
	not token
	or token == ""
	or vim.fn.has("ttyin") == 0
	or vim.fn.has("ttyout") == 0
	or #vim.api.nvim_list_uis() == 0
then
	return
end

local directory = vim.fn.stdpath("state") .. "/sessions"
vim.fn.mkdir(directory, "p", 448)
directory = assert(vim.uv.fs_realpath(directory))
local group = vim.api.nvim_create_augroup("RexResume", { clear = true })
local timer = assert(vim.uv.new_timer())
local session
local stopping = false

local function report(clear)
	local payload = "clear=1"
	if not clear then
		local argv = { "nvim", "-S", session }
		for i, arg in ipairs(argv) do
			argv[i] = vim.base64.encode(arg)
		end
		payload = "argv=" .. table.concat(argv, ",")
	end
	local body = ("pid=%d:time=%d:%s"):format(vim.uv.os_getppid(), os.time(), payload)
	local mac = vim.fn.sha256(body .. ":" .. token)
	io.stderr:write("\27]7577;", body, ":mac=", mac, "\27\\")
	io.stderr:flush()
end

local function save()
	if stopping or not session then
		return
	end
	local temporary = session .. ".tmp"
	local options, previous = vim.o.sessionoptions, vim.v.this_session
	local ok, err = pcall(function()
		vim.opt.sessionoptions:remove("terminal")
		vim.cmd.mksession({ args = { temporary }, bang = true, mods = { silent = true, noautocmd = true } })
		assert(vim.uv.fs_chmod(temporary, 384))
		assert(vim.uv.fs_rename(temporary, session))
	end)
	vim.o.sessionoptions = options
	vim.v.this_session = ok and session or previous
	if ok then
		report(false)
	else
		vim.fn.delete(temporary)
		vim.notify("Rex session save failed: " .. tostring(err), vim.log.levels.WARN)
	end
end

vim.api.nvim_create_autocmd("VimEnter", {
	group = group,
	once = true,
	callback = function()
		local loaded = vim.uv.fs_realpath(vim.v.this_session)
		if
			loaded
			and vim.fs.dirname(loaded) == directory
			and vim.fs.basename(loaded):match("^auto%-%d+%-%d+%.vim$")
		then
			session = loaded
		else
			session = ("%s/auto-%d-%d.vim"):format(directory, vim.uv.os_getpid(), vim.uv.hrtime())
		end
		vim.schedule(save)
	end,
})

vim.api.nvim_create_autocmd({
	"FocusLost",
	"BufWritePost",
	"BufEnter",
	"BufDelete",
	"WinEnter",
	"WinNew",
	"WinClosed",
	"TabNew",
	"TabClosed",
	"WinResized",
	"VimResized",
	"DirChanged",
	"SessionLoadPost",
}, {
	group = group,
	callback = function()
		if session and not stopping then
			timer:start(1000, 0, vim.schedule_wrap(save))
		end
	end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = group,
	callback = function()
		stopping = true
		timer:stop()
		timer:close()
		if session and vim.v.dying == 0 and vim.v.exitreason == "quit" and #vim.api.nvim_list_uis() > 0 then
			report(true)
			vim.fn.delete(session)
			vim.fn.delete(session .. ".tmp")
		end
	end,
})
