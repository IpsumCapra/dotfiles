require("neotest").setup({
  adapters = {
    require("neotest-jest")({
      jest_test_discovery = true,
    }),
    require("neotest-dotnet")({
      dap = {
        adapter_name = os.getenv("NEOTEST_CS_ADAPTER_NAME")
      }
    })
  }
})
