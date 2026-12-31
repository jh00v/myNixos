{ self, inputs, ... }:

{
  flake.nixosModules.nvim =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.myNvim
      ];

      environment.variables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };
    };

  perSystem =
    { pkgs, ... }:
    {
      packages.myNvim = inputs.wrapper-modules.wrappers.neovim.wrap {
        inherit pkgs;

        # Tools available to Neovim/LSPs/formatters without installing
        # them separately in the system profile.
        runtimePkgs = with pkgs; [
          # Nix
          nixd
          nixfmt

          # Telescope / clipboard / general development
          ripgrep
          fd
          git
          wl-clipboard
        ];

        # All plugins are provided by Nix. No Mason or lazy.nvim downloads.
        specs.general = with pkgs.vimPlugins; [
          nvim-treesitter.withAllGrammars

          # Completion
          nvim-cmp
          cmp-nvim-lsp
          cmp-buffer
          cmp-path
          luasnip
          cmp_luasnip
          friendly-snippets

          # Formatting
          conform-nvim

          # Navigation / UI
          telescope-nvim
          plenary-nvim
          gitsigns-nvim
          which-key-nvim
          lualine-nvim
        ];

        settings = import ./_nvim-settings.nix // {
          config_directory = pkgs.writeTextDir "init.lua" ''
            local settings = require("nix-info").settings
            vim.g.mapleader = " "
            vim.g.maplocalleader = " "
            for key, value in pairs(settings.editor) do
              vim.opt[key] = value
            end

            vim.cmd.colorscheme("habamax")
            for _, group in ipairs(settings.transparentGroups) do
              vim.api.nvim_set_hl(0, group, { bg = "NONE" })
            end

            vim.api.nvim_create_autocmd("FileType", {
              callback = function(args)
                local width = settings.indent[args.match]
                if width then
                  local opts = vim.bo[args.buf]
                  opts.tabstop = width
                  opts.shiftwidth = width
                  opts.softtabstop = width
                  opts.expandtab = true
                end
                pcall(vim.treesitter.start, args.buf)
              end,
            })

            for key, map in pairs(settings.keys.normal) do
              vim.keymap.set("n", key, map.action, { desc = map.desc })
            end
            local telescope = require("telescope.builtin")
            for key, map in pairs(settings.keys.telescope) do
              vim.keymap.set("n", key, telescope[map.action], { desc = map.desc })
            end

            require("gitsigns").setup(settings.gitsigns)
            require("which-key").setup({})
            require("lualine").setup(settings.lualine)

            -- Completion
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            require("luasnip.loaders.from_vscode").lazy_load()

            cmp.setup({
              snippet = {
                expand = function(args)
                  luasnip.lsp_expand(args.body)
                end,
              },

              mapping = cmp.mapping.preset.insert({
                ["<C-n>"] = cmp.mapping.select_next_item(),
                ["<C-p>"] = cmp.mapping.select_prev_item(),
                ["<C-d>"] = cmp.mapping.scroll_docs(-4),
                ["<C-f>"] = cmp.mapping.scroll_docs(4),
                ["<C-Space>"] = cmp.mapping.complete(),
                ["<CR>"] = cmp.mapping.confirm({ select = true }),
                ["<Tab>"] = cmp.mapping(function(fallback)
                  if cmp.visible() then
                    cmp.select_next_item()
                  elseif luasnip.expand_or_jumpable() then
                    luasnip.expand_or_jump()
                  else
                    fallback()
                  end
                end, { "i", "s" }),
                ["<S-Tab>"] = cmp.mapping(function(fallback)
                  if cmp.visible() then
                    cmp.select_prev_item()
                  elseif luasnip.jumpable(-1) then
                    luasnip.jump(-1)
                  else
                    fallback()
                  end
                end, { "i", "s" }),
              }),

              sources = cmp.config.sources({
                { name = "nvim_lsp" },
                { name = "luasnip" },
              }, {
                { name = "path" },
                { name = "buffer" },
              }),
            })

            local capabilities = require("cmp_nvim_lsp").default_capabilities()
            for name, server in pairs(settings.servers) do
              vim.lsp.config(name, vim.tbl_extend("force", server, { capabilities = capabilities }))
            end
            vim.lsp.enable("nixd")
            if vim.fn.executable("rust-analyzer") == 1 then
              vim.lsp.enable("rust_analyzer")
            end

            vim.diagnostic.config(settings.diagnostics)

            -- LSP mappings only when an LSP attaches.
            vim.api.nvim_create_autocmd("LspAttach", {
              callback = function(event)
                local opts = function(desc)
                  return {
                    buffer = event.buf,
                    desc = desc,
                  }
                end

                for key, map in pairs(settings.keys.lsp) do
                  vim.keymap.set("n", key, vim.lsp.buf[map.action], opts(map.desc))
                end

                vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action,
                  opts("Code action"))

                vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float,
                  opts("Line diagnostics"))

                vim.keymap.set("n", "[d", function()
                  vim.diagnostic.jump({ count = -1, float = true })
                end, opts("Previous diagnostic"))

                vim.keymap.set("n", "]d", function()
                  vim.diagnostic.jump({ count = 1, float = true })
                end, opts("Next diagnostic"))

                -- Rust-analyzer supports inlay hints.
                if vim.lsp.inlay_hint then
                  pcall(vim.lsp.inlay_hint.enable, true, {
                    bufnr = event.buf,
                  })
                end
              end,
            })

            -- Formatting: rustfmt for Rust, nixfmt for Nix.
            local conform = require("conform")

            conform.setup(settings.conform)

            vim.keymap.set({ "n", "x" }, "<leader>f", function()
              conform.format({
                async = true,
                lsp_format = "fallback",
              })
            end, {
              desc = "Format buffer",
            })
          '';
        };
      };
    };
}
