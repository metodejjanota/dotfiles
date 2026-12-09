return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local treesitter = require("nvim-treesitter")
		local parsers = {
			"typescript",
			"tsx",
			"javascript",
			"lua",
			"html",
			"css",
			"json",
			"scss",
			"yaml",
			"markdown",
		}

		local function start(buf)
			local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
			if not vim.tbl_contains(parsers, lang) or not vim.treesitter.language.add(lang) then
				return
			end

			local highlighter = vim.treesitter.highlighter.active[buf]
			if not highlighter or highlighter.tree:lang() ~= lang then
				vim.treesitter.stop(buf)
				vim.treesitter.start(buf, lang)
			end
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("DotfilesTreesitter", { clear = true }),
			callback = function(event)
				start(event.buf)
			end,
		})

		treesitter.install(parsers):await(vim.schedule_wrap(function(err)
			if err then
				vim.notify(tostring(err), vim.log.levels.ERROR)
			end

			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if vim.api.nvim_buf_is_loaded(buf) then
					start(buf)
				end
			end
		end))
	end,
}
