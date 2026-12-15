return {
	{
		"mfussenegger/nvim-dap",
		config = function()
			local dap = require("dap")
			-- Find lldb-dap on PATH so the same config works on Linux and Windows
			local lldb_cmd = vim.fn.exepath("lldb-dap")
			if lldb_cmd == "" then
				lldb_cmd = vim.fn.exepath("lldb-vscode") -- name used by older LLVM releases
			end
			if lldb_cmd == "" then
				lldb_cmd = "lldb-dap"
			end
			local is_windows = vim.fn.has("win32") == 1
			dap.adapters.lldb = {
				type = "executable",
				command = lldb_cmd,
				name = "lldb",
				-- nvim-dap needs detached = false to spawn adapters on Windows
				options = { detached = not is_windows },
			}
			dap.configurations.cpp = {
				{
					name = "Launch file",
					type = "lldb",
					request = "launch",
					program = function()
						return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
					args = {},
				},
			}
			dap.configurations.c = dap.configurations.cpp
		end,
	},
	{
		"rcarriga/nvim-dap-ui",
		dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
		config = function()
			local dapui = require("dapui")
			dapui.setup()

			local dap = require("dap")

			vim.keymap.set("n", "<F5>", dap.continue)
			vim.keymap.set("n", "<F10>", dap.step_over)
			vim.keymap.set("n", "<F11>", dap.step_into)
			vim.keymap.set("n", "<F12>", dap.step_out)
			vim.keymap.set("n", "<Leader>f", dap.toggle_breakpoint)
			vim.keymap.set("n", "<Leader>F", function()
				dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
			end)
			vim.keymap.set("n", "<Leader>lp", function()
				dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
			end)
			vim.keymap.set("n", "<Leader>dr", dap.repl.open)
			vim.keymap.set("n", "<Leader>dl", dap.run_last)
			dap.listeners.after.event_initialized["dapui_config"] = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated["dapui_config"] = function()
				dapui.close()
			end
			dap.listeners.before.event_exited["dapui_config"] = function()
				dapui.close()
			end
		end,
	},
}
