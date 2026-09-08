local dap = require('dap')
local dapui = require('dapui')

dap.listeners.before.attach.dapui_config = function()
  dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
  dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
  dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
  dapui.close()
end

dap.adapters.coreclr = {
  type = 'executable',
  command = vim.fn.stdpath('data') .. '/mason/bin/netcoredbg',
  args = { '--interpreter=vscode' }
}

dap.adapters.dncdbg = {
  type = 'executable',
  command = os.getenv("DNCDbgPath"),
  args = { '--interpreter=vscode' }
}

dap.adapters.cppdbg = {
  id = 'cppdbg',
  type = 'executable',
  command = vim.fn.stdpath('data') .. '/mason/bin/OpenDebugAD7',
}

dap.adapters.gdb = {
  type = "executable",
  command = "$GDB_MULTIARCH_DIR/gdb",
  args = { "--interpreter=dap", "--data-directory=$GDB_MULTIARCH_DIR/data-directory", "--eval-command=set print pretty on" },
}

dap.configurations.cs = {
  -- NetCoreDbg
  {
    type = "coreclr",
    name = "Launch - NetCoreDbg",
    request = "launch",
    justMyCode = false,
    stopAtEntry = false,
    program = function()
      return vim.fn.input('Path to DLL: ', vim.fn.getcwd() .. '/bin/Debug/', 'file')
    end,
    cwd = vim.fn.getcwd()
  },
  {
    type = "coreclr",
    name = "Attach - NetCoreDbg",
    request = "attach",
    processId = require("dap.utils").pick_process,
  },
  -- DNCDbg
  {
    type = "dncdbg",
    name = "Launch - DNCDbg",
    request = "launch",
    justMyCode = false,
    stopAtEntry = false,
    program = function()
      return vim.fn.input('Path to DLL: ', vim.fn.getcwd() .. '/bin/Debug/', 'file')
    end,
    cwd = vim.fn.getcwd()
  },
  {
    type = "dncdbg",
    name = "Attach - DNCDbg",
    request = "attach",
    processId = require("dap.utils").pick_process,
  },
}

dap.configurations.cpp = {
  {
    name = "Launch file",
    type = "cppdbg",
    request = "launch",
    program = function()
      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
    end,
    cwd = '${workspaceFolder}',
    stopAtEntry = true,
  },
  {
    type = "cppdbg",
    name = "Attach - cppdbg",
    request = "attach",
    program = function()
      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
    end,
    processId = require("dap.utils").pick_process,
  },
  {
    name = 'Attach to gdbserver :1234',
    type = 'cppdbg',
    request = 'launch',
    MIMode = 'gdb',
    miDebuggerServerAddress = 'localhost:1234',
    miDebuggerPath = '/usr/bin/gdb',
    cwd = '${workspaceFolder}',
    program = function()
      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
    end,
  },
}

dap.set_log_level("TRACE")
