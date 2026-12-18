rex.set("resume.trust.pi", {
	command = { "pi", "--session", rex.match.uuid },
})

rex.set("resume.trust.nvim", {
	command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/sessions") },
})

rex.bind("cmd+p", "client.palette.toggle")
rex.bind("ctrl+k", "com.superlogical.terminal.clear")
rex.bind("ctrl+b", "client.mode.enter", { name = "prefix", once = true })

rex.mode("prefix", { exclusive = true })
rex.bind("prefix/\\", "pane.split", { direction = "right" })
rex.bind("prefix/-", "pane.split", { direction = "down" })
rex.bind("prefix/o", "client.navigate.back")
rex.bind("prefix/i", "client.navigate.forward")
rex.bind("prefix/x", "client.close")
rex.action({
	name = "detach_block",
	title = "Detach Block",
	description = "Detach the pane without stopping its process",
	run = function(ctx)
		if not ctx.block_id then
			return
		end
		local _, err = rex.session.detach_block({ block_id = ctx.block_id })
		if err then
			error(err, 0)
		end
	end,
})
rex.bind("prefix/d", "detach_block")
require("menus")
rex.bind("prefix/g>g", "gpick_repos")
rex.bind("prefix/g>w", "gpick_worktrees")
rex.bind("prefix/g>m", "gpick_memos")
rex.bind("prefix/g>p", "gpick_prs")
rex.bind("prefix/f", "bpick_floating")
rex.bind("prefix/a", "bpick_detached")
rex.bind("prefix/z", "pane.zoom")
rex.bind("prefix/h", "pane.focus", { direction = "left" })
rex.bind("prefix/j", "pane.focus", { direction = "down" })
rex.bind("prefix/k", "pane.focus", { direction = "up" })
rex.bind("prefix/l", "pane.focus", { direction = "right" })
rex.bind("prefix/c", "client.tab.new")
rex.bind("prefix/n", "client.tab.next")
rex.bind("prefix/p", "client.tab.previous")
for index = 1, 9 do
	rex.bind("prefix/" .. index, "client.tab.goto", { index = index })
end
rex.bind("prefix/shift+.", "client.tab.move", { direction = "forward" })
rex.bind("prefix/shift+,", "client.tab.move", { direction = "backward" })
rex.bind("prefix//", "client.find.open")
rex.bind("prefix/[", "pane.copy_mode.enter")
rex.bind("copy/shift+y", "pane.copy_mode.copy_to_line_end")
rex.bind("copy/ctrl+e", "pane.copy_mode.move", { to = "down" })
rex.bind("copy/ctrl+y", "pane.copy_mode.move", { to = "up" })
rex.bind("copy/ctrl+c", "pane.copy_mode.exit")
rex.bind("copy/ctrl+[", "pane.copy_mode.exit")
rex.bind("prefix/r", "client.mode.enter", { name = "resize" })
rex.bind("prefix/escape", "client.mode.exit_all")

rex.mode("resize", { exclusive = true })
rex.bind("resize/h", "pane.resize", { direction = "left", amount = 2 })
rex.bind("resize/j", "pane.resize", { direction = "down", amount = 2 })
rex.bind("resize/k", "pane.resize", { direction = "up", amount = 2 })
rex.bind("resize/l", "pane.resize", { direction = "right", amount = 2 })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit_all")
rex.bind("resize/escape", "client.mode.exit_all")
