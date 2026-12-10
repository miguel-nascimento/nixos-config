return {
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      input = { enabled = true },
      picker = {
        enabled = true,
        ui_select = true,
        layout = {
          preset = 'telescope',
        },
        exclude = {
          'node_modules',
          'yarn.lock',
          'flake.lock',
          'Cargo.lock',
          '.git',
          '.next',
          '.target',
        },
        sources = {
          buffers = {
            win = {
              list = {
                keys = {
                  ['<c-x>'] = 'bufdelete',
                },
              },
            },
          },
        },
      },
    },
  },
}
