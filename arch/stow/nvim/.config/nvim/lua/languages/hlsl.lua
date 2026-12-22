return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- https://github.com/antaalt/shader-sense — Rust crate, not in Mason:
        -- `cargo install shader_language_server`. HLSL validation needs DXC
        -- next to the binary; symlink the system libs (directx-shader-compiler):
        --   ln -s /usr/lib/libdxcompiler.so /usr/lib/libdxil.so ~/.cargo/bin/
        -- Otherwise the server silently falls back to glslang.
        shader_language_server = {
          mason = false,
          cmd = { "shader-language-server", "--stdio", "--hlsl" },
          filetypes = { "hlsl" },
          root_markers = { ".git" },
          -- Pulled by the server via workspace/configuration.
          settings = {
            ["shader-validator"] = vim.empty_dict(),
          },
        },
      },
    },
  },
}
