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

        settings.config_directory = pkgs.writeTextDir "init.lua" ''
          -- Leader
          vim.g.mapleader = " "
          vim.g.maplocalleader = " "

          -- General editor options
          vim.opt.number = true
          vim.opt.relativenumber = true
          vim.opt.mouse = "a"
          vim.opt.clipboard = "unnamedplus"
          vim.opt.breakindent = true
          vim.opt.undofile = true
          vim.opt.ignorecase = true
          vim.opt.smartcase = true
          vim.opt.signcolumn = "yes"
          vim.opt.updatetime = 250
          vim.opt.timeoutlen = 300
          vim.opt.splitright = true
          vim.opt.splitbelow = true
          vim.opt.cursorline = true
          vim.opt.scrolloff = 8
          vim.opt.sidescrolloff = 8
          vim.opt.termguicolors = true
          vim.opt.completeopt = { "menu", "menuone", "noselect" }

          -- Defaults. FileType autocmds below override these for Rust/Nix.
          vim.opt.tabstop = 2
          vim.opt.shiftwidth = 2
          vim.opt.softtabstop = 2
          vim.opt.expandtab = true
          vim.opt.smartindent = true

          -- Keep the actual terminal opacity controlled by Ghostty.
          -- These transparent highlight groups allow Ghostty's 0.70
          -- background opacity to remain visible through Neovim.
          vim.cmd.colorscheme("habamax")

          local transparent_groups = {
            "Normal",
            "NormalNC",
            "NormalFloat",
            "SignColumn",
            "EndOfBuffer",
            "MsgArea",
            "FloatBorder",
            "TelescopeNormal",
            "TelescopeBorder",
            "TelescopePromptNormal",
            "TelescopePromptBorder",
            "TelescopeResultsNormal",
            "TelescopeResultsBorder",
            "TelescopePreviewNormal",
            "TelescopePreviewBorder",
          }

          for _, group in ipairs(transparent_groups) do
            vim.api.nvim_set_hl(0, group, { bg = "NONE" })
          end

          -- Slight transparency for popup menus/floating windows.
          vim.opt.pumblend = 10
          vim.opt.winblend = 0

          -- File-specific indentation.
          vim.api.nvim_create_autocmd("FileType", {
            pattern = "rust",
            callback = function()
              vim.bo.tabstop = 4
              vim.bo.shiftwidth = 4
              vim.bo.softtabstop = 4
              vim.bo.expandtab = true
            end,
          })

          vim.api.nvim_create_autocmd("FileType", {
            pattern = "nix",
            callback = function()
              vim.bo.tabstop = 2
              vim.bo.shiftwidth = 2
              vim.bo.softtabstop = 2
              vim.bo.expandtab = true
            end,
          })

          -- Treesitter: parsers are supplied by Nix.
          vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
              pcall(vim.treesitter.start, args.buf)
            end,
          })

          -- Basic keymaps
          vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
          vim.keymap.set("n", "<C-s>", "<cmd>write<CR>", { desc = "Save file" })

          -- Window navigation
          vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Focus left window" })
          vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Focus lower window" })
          vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Focus upper window" })
          vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focus right window" })

          -- Built-in file explorer
          vim.keymap.set("n", "<leader>e", "<cmd>Explore<CR>", { desc = "File explorer" })

          -- Telescope
          local telescope = require("telescope.builtin")

          vim.keymap.set("n", "<leader>ff", telescope.find_files, {
            desc = "Find files",
          })

          vim.keymap.set("n", "<leader>fg", telescope.live_grep, {
            desc = "Live grep",
          })

          vim.keymap.set("n", "<leader>fb", telescope.buffers, {
            desc = "Find buffers",
          })

          vim.keymap.set("n", "<leader>fh", telescope.help_tags, {
            desc = "Help tags",
          })

          vim.keymap.set("n", "<leader>fr", telescope.oldfiles, {
            desc = "Recent files",
          })

          -- Git signs
          require("gitsigns").setup({
            current_line_blame = false,
            signs = {
              add = { text = "+" },
              change = { text = "~" },
              delete = { text = "_" },
              topdelete = { text = "‾" },
              changedelete = { text = "~" },
            },
          })

          -- Which-key
          require("which-key").setup({})

          -- Status line
          require("lualine").setup({
            options = {
              theme = "auto",
              globalstatus = true,
              section_separators = { left = "", right = "" },
              component_separators = { left = "│", right = "│" },
            },
          })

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

          -- LSP capabilities including completion support.
          local capabilities =
            require("cmp_nvim_lsp").default_capabilities()

          -- Rust LSP
          vim.lsp.config("rust_analyzer", {
            cmd = { "rust-analyzer" },
            filetypes = { "rust" },
            root_markers = {
              "Cargo.toml",
              "rust-project.json",
              ".git",
            },
            capabilities = capabilities,
            settings = {
              ["rust-analyzer"] = {
                cargo = {
                  allFeatures = true,
                },
                check = {
                  command = "clippy",
                },
                procMacro = {
                  enable = true,
                },
              },
            },
          })

          -- Nix LSP
          vim.lsp.config("nixd", {
            cmd = { "nixd" },
            filetypes = { "nix" },
            root_markers = {
              "flake.nix",
              ".git",
            },
            capabilities = capabilities,
            settings = {
              nixd = {
                formatting = {
                  command = { "nixfmt" },
                },
              },
            },
          })

          vim.lsp.enable("nixd")
          if vim.fn.executable("rust-analyzer") == 1 then
            vim.lsp.enable("rust_analyzer")
          end

          -- Diagnostics
          vim.diagnostic.config({
            severity_sort = true,
            underline = true,
            signs = true,
            virtual_text = {
              spacing = 2,
              prefix = "●",
            },
            float = {
              border = "rounded",
              source = true,
            },
          })

          -- LSP mappings only when an LSP attaches.
          vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(event)
              local opts = function(desc)
                return {
                  buffer = event.buf,
                  desc = desc,
                }
              end

              vim.keymap.set("n", "gd", vim.lsp.buf.definition,
                opts("Go to definition"))

              vim.keymap.set("n", "gD", vim.lsp.buf.declaration,
                opts("Go to declaration"))

              vim.keymap.set("n", "gr", vim.lsp.buf.references,
                opts("Find references"))

              vim.keymap.set("n", "gi", vim.lsp.buf.implementation,
                opts("Go to implementation"))

              vim.keymap.set("n", "K", vim.lsp.buf.hover,
                opts("Hover documentation"))

              vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename,
                opts("Rename symbol"))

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

          conform.setup({
            formatters_by_ft = {
              rust = { "rustfmt" },
              nix = { "nixfmt" },
            },

            format_on_save = {
              timeout_ms = 2000,
              lsp_format = "fallback",
            },
          })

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
}
