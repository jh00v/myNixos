let
  bind = action: desc: { inherit action desc; };
in
{
  editor = {
    number = true;
    relativenumber = true;
    mouse = "a";
    clipboard = "unnamedplus";
    breakindent = true;
    undofile = true;
    ignorecase = true;
    smartcase = true;
    signcolumn = "yes";
    updatetime = 250;
    timeoutlen = 300;
    splitright = true;
    splitbelow = true;
    cursorline = true;
    scrolloff = 8;
    sidescrolloff = 8;
    termguicolors = true;
    completeopt = [
      "menu"
      "menuone"
      "noselect"
    ];
    tabstop = 2;
    shiftwidth = 2;
    softtabstop = 2;
    expandtab = true;
    smartindent = true;
    pumblend = 10;
    winblend = 0;
  };

  # Let the terminal's background show through buffers and floating windows.
  transparentGroups = [
    "Normal"
    "NormalNC"
    "NormalFloat"
    "SignColumn"
    "EndOfBuffer"
    "MsgArea"
    "FloatBorder"
    "TelescopeNormal"
    "TelescopeBorder"
    "TelescopePromptNormal"
    "TelescopePromptBorder"
    "TelescopeResultsNormal"
    "TelescopeResultsBorder"
    "TelescopePreviewNormal"
    "TelescopePreviewBorder"
  ];

  indent = {
    nix = 2;
    rust = 4;
  };

  keys = {
    normal = {
      "<Esc>".action = "<cmd>nohlsearch<CR>";
      "<C-s>" = bind "<cmd>write<CR>" "Save file";
      "<C-h>" = bind "<C-w>h" "Focus left window";
      "<C-j>" = bind "<C-w>j" "Focus lower window";
      "<C-k>" = bind "<C-w>k" "Focus upper window";
      "<C-l>" = bind "<C-w>l" "Focus right window";
      "<leader>e" = bind "<cmd>Explore<CR>" "File explorer";
    };

    telescope = {
      "<leader>ff" = bind "find_files" "Find files";
      "<leader>fg" = bind "live_grep" "Live grep";
      "<leader>fb" = bind "buffers" "Find buffers";
      "<leader>fh" = bind "help_tags" "Help tags";
      "<leader>fr" = bind "oldfiles" "Recent files";
    };

    lsp = {
      gd = bind "definition" "Go to definition";
      gD = bind "declaration" "Go to declaration";
      gr = bind "references" "Find references";
      gi = bind "implementation" "Go to implementation";
      K = bind "hover" "Hover documentation";
      "<leader>rn" = bind "rename" "Rename symbol";
    };
  };

  gitsigns = {
    current_line_blame = false;
    signs = {
      add.text = "+";
      change.text = "~";
      delete.text = "_";
      topdelete.text = "‾";
      changedelete.text = "~";
    };
  };

  lualine.options = {
    theme = "auto";
    globalstatus = true;
    section_separators = {
      left = "";
      right = "";
    };
    component_separators = {
      left = "│";
      right = "│";
    };
  };

  servers = {
    rust_analyzer = {
      cmd = [ "rust-analyzer" ];
      filetypes = [ "rust" ];
      root_markers = [
        "Cargo.toml"
        "rust-project.json"
        ".git"
      ];
      settings.rust-analyzer = {
        cargo.allFeatures = true;
        check.command = "clippy";
        procMacro.enable = true;
      };
    };
    nixd = {
      cmd = [ "nixd" ];
      filetypes = [ "nix" ];
      root_markers = [
        "flake.nix"
        ".git"
      ];
      settings.nixd.formatting.command = [ "nixfmt" ];
    };
  };

  diagnostics = {
    severity_sort = true;
    underline = true;
    signs = true;
    virtual_text = {
      spacing = 2;
      prefix = "●";
    };
    float = {
      border = "rounded";
      source = true;
    };
  };

  conform = {
    formatters_by_ft = {
      rust = [ "rustfmt" ];
      nix = [ "nixfmt" ];
    };
    format_on_save = {
      timeout_ms = 2000;
      lsp_format = "fallback";
    };
  };
}
