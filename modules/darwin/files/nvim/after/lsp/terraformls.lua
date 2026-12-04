return {
	-- terraform-ls has no log levels and traces every job to stderr, which Neovim copies into lsp.log.
	cmd = { "terraform-ls", "serve", "-log-file=/dev/null" },
}
