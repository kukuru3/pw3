-- this file is intended to work with a custom nvim plugin that we are maintaining
-- it is an odin launch provider that looks specifically for odinconfiog.lua and runs it

local build = require("odin_build")
local dap = require("dap")

local root = vim.fn.fnamemodify(vim.fn.expand("<sfile>:p"), ":h")

-- vim.print('cwd ' .. vim.fn.getcwd())

return {
  {
    name = "Debug game (odinconfig.lua)",
    type = "codelldb",
    request = "launch",
    cwd = root,
    program = function()
      local exe = build.build({
        dir = "src/run",
        out = ".crunched/bin/pw3-dbg.bin",
        collections = {
          krog = "lib/krog",
          game = "src"
        },
        -- extra = { "-o:minimal", "-microarch:native" }, --implicit with debugs
      })
      return exe or dap.ABORT
    end
  }
}
