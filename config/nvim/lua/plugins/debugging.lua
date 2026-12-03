return {
  "mfussenegger/nvim-dap",
  config = function()
    local dap = require("dap")
    dap.adapters.python = {
      type = "executable",
      command = "/Library/Frameworks/Python.framework/Versions/3.11/bin/python3", -- Replace with your Python path
      args = { "-m", "debugpy.adapter" },
    }
  end,
}
