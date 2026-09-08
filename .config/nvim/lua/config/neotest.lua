require("neotest").setup({
  adapters = {
    require("neotest-jest")({
      jest_test_discovery = true,
    }),
    require("neotest-vstest")({
      dap = {
        type = os.getenv("NEOTEST_CS_ADAPTER_NAME")
      }
    })
  }
})
