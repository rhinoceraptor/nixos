{ config, pkgs, lib, ... }:

{
  imports = [ ./identities.nix ./options.nix ];

  home.username = "jack";
  home.homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/jack" else "/home/jack";
  home.stateVersion = "25.05";

  home.packages = [
    pkgs.git
    pkgs.wget
    pkgs.curl
    pkgs.httpie
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.acpi
  ];

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Jack Lewis";
      };

      push = {
        autoSetupRemote = true;
      };

      alias = {
        a = "add";
        aa = "add -A";
        b = "branch";
        bd = "branch -D";
        c = "commit";
        cm = "commit -m";
        cma = "commit --amend --no-edit";
        co = "checkout";
        cb = "checkout -b";
        cl = "clone";
        d = "diff HEAD -w";
        s = "status";
        st = "stash";
        sd = "stash show -p";
        sp = "stash pop";
        sh = "show HEAD";
        stls = "stash list";
        trash = "reset --hard HEAD";
        l = "log --pretty=oneline --decorate --abbrev-commit --max-count=15";
        ll = "log --graph --pretty=format:'%Cred%h%Creset %an: %s %Creset%Cgreen(%cr)%Creset' --abbrev-commit --date=relative";
      };
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*".IdentityAgent =
        if pkgs.stdenv.hostPlatform.isDarwin
        then ''"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"''
        else "~/.1password/agent.sock";
      "truenas".HostName = "192.168.1.2";
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = true;
    withPython3 = true;
    plugins = with pkgs.vimPlugins; [
      vim-sleuth
      obsidian-nvim
      git-worktree-nvim
      blink-cmp
      gitsigns-nvim
      # nvim-lspconfig
      plenary-nvim
      vim-tmux-navigator
      telescope-nvim
      persistence-nvim
      vim-better-whitespace
      neo-tree-nvim
      nvim-web-devicons
      vim-suda
      fzf-wrapper
      vim-jsonnet
      ack-vim
      (nvim-treesitter.withPlugins (p: [ p.nu p.nix ]))
      {
        plugin = catppuccin-nvim;
        type = "lua";
        config = ''vim.cmd.colorscheme "catppuccin-mocha"'';
      }
    ];

    initLua = ''
      vim.opt.list = true
      vim.opt.listchars = { tab = "> ", eol = "¬" }
      vim.opt.shiftwidth = 2
      vim.opt.number = true
      vim.opt.scrolloff = 10
      vim.opt.cursorline = true
      vim.opt.incsearch = true
      vim.opt.hlsearch = true
      vim.opt.laststatus = 2
      vim.opt.matchtime = 1
      vim.opt.shell = "zsh"
      vim.opt.redrawtime = 10000
      vim.opt.autoread = true

      -- autoread only fires on certain events, so poll for external changes
      -- when regaining focus or idling; unmodified buffers reload silently.
      vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
        command = "if mode() != 'c' | checktime | endif",
      })

      vim.keymap.set("n", "<C-p>", ":FZF<CR>")
      vim.keymap.set("n", "<F3>", ":Neotree toggle<CR>", { silent = true })

      require("neo-tree").setup({
        filesystem = {
          filtered_items = {
            visible = true,
            hide_dotfiles = false,
            hide_gitignored = true,
          },
        },
      })

      -- nvim-treesitter (main branch) no longer auto-enables highlighting;
      -- start it for any filetype with an installed parser.
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })

      vim.keymap.set("x", "<", "<gv")
      vim.keymap.set("x", ">", ">gv")
      vim.keymap.set("n", "<leader><space>", ":nohlsearch<CR>")
      vim.keymap.set("n", "<C-s>", ":Ag<Space>")

      vim.cmd [[
        cnoreabbrev W w
        cnoreabbrev Q q
        cnoreabbrev Wq wq
        cnoreabbrev Wa wa
        cnoreabbrev wQ wq
        cnoreabbrev WQ wq
        cnoreabbrev WQa wqa
        cnoreabbrev Wqa wqa
        cnoreabbrev Qa qa
        cnoreabbrev QA qa
        cnoreabbrev Sp sp
        cnoreabbrev Vsp vsp
      ]]

      vim.g.better_whitespace_enabled = 1
      vim.g.strip_whitespace_on_save = 1
      vim.g.suda_smart_edit = 1
      vim.g.ackprg = "ag --vimgrep"

      vim.opt.undofile = true
      vim.opt.undodir = vim.fn.expand("~/.vim/tmp/undo//")
      vim.opt.directory = vim.fn.expand("~/.vim/tmp/swp//")
    '';
  };

  programs.tmux = {
    enable = true;
    extraConfig = ''
      bind x confirm kill-pane
      bind X confirm kill-window
      set -g base-index 1
      unbind C-b
      set -g prefix C-a
      set -g mode-keys vi
      bind-key C-a send-prefix
      set -g mouse on
      set -g focus-events on
      bind m set -g mouse on\; display 'Mouse: ON'
      bind M set -g mouse off\; display 'Mouse: OFF'
      bind v split-window -h -c "#{pane_current_path}"
      bind s split-window -c "#{pane_current_path}"
      bind c new-window -c "$HOME"
      bind x confirm kill-pane
      bind R source-file ~/.config/tmux/tmux.conf \; display "Config reloaded!"
      bind-key < swap-window -t -
      bind-key > swap-window -t +
      set-option -g renumber-windows on
      set-option -g automatic-rename off
      set-option -g allow-rename off
      bind-key n command-prompt "rename-window %%"
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5
      set -g extended-keys on
      set -g extended-keys-format csi-u
      set -g status-interval 1
    '' + lib.optionalString (!config.hasBattery) ''
      set -g status-right ' %a %b %d %I:%M %p '
    '';
    plugins = with pkgs.tmuxPlugins; [
      vim-tmux-navigator
      {
        plugin = catppuccin;
        extraConfig = ''
          set -g @catppuccin_window_text " #W"
          set -g @catppuccin_window_current_text " #W"
        '';
      }
    ] ++ lib.optionals config.hasBattery [
      {
        plugin = battery.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            substituteInPlace $out/share/tmux-plugins/battery/scripts/helpers.sh \
              --replace-fail '"$version" == *"Linux"* || ' ""
          '';
        });
        extraConfig = ''
          set -g @batt_remain_short 'true'
          # Catppuccin Mocha: green -> yellow -> peach -> red, crust text
          set -g @batt_color_charge_primary_tier8 '#a6e3a1'
          set -g @batt_color_charge_primary_tier7 '#a6e3a1'
          set -g @batt_color_charge_primary_tier6 '#a6e3a1'
          set -g @batt_color_charge_primary_tier5 '#f9e2af'
          set -g @batt_color_charge_primary_tier4 '#f9e2af'
          set -g @batt_color_charge_primary_tier3 '#fab387'
          set -g @batt_color_charge_primary_tier2 '#f38ba8'
          set -g @batt_color_charge_primary_tier1 '#f38ba8'
          set -g @batt_color_charge_secondary_tier8 '#11111b'
          set -g @batt_color_charge_secondary_tier7 '#11111b'
          set -g @batt_color_charge_secondary_tier6 '#11111b'
          set -g @batt_color_charge_secondary_tier5 '#11111b'
          set -g @batt_color_charge_secondary_tier4 '#11111b'
          set -g @batt_color_charge_secondary_tier3 '#11111b'
          set -g @batt_color_charge_secondary_tier2 '#11111b'
          set -g @batt_color_charge_secondary_tier1 '#11111b'
          set -g status-right '#{battery_color_bg} #{battery_percentage} #{battery_icon_status} #{battery_remain} #{battery_charging_watts}#[default] %a %b %d %I:%M %p '
        '';
      }
    ];
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "ls -lAh";
      update =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "sudo darwin-rebuild switch --flake ~/git/nixos"
        else "sudo nixos-rebuild switch";
    };

    initContent = ''
      bindkey -v
      export KEYTIMEOUT=1
      bindkey '^w' backward-kill-word
      bindkey '^p' up-history
      bindkey '^n' down-history

      KEYTIMEOUT=1

      clear-screen() clear
      bindkey '^o' clear-screen
      bindkey -M viins '^?' backward-delete-char
      bindkey -M viins '^H' backward-delete-char
      zle -N history-substring-search-up
      zle -N history-substring-search-down
      bindkey '^P' history-substring-search-up
      bindkey '^N' history-substring-search-down
      zle -N history-substring-search-up
      zle -N history-substring-search-down

      eval "$(${pkgs.worktrunk}/bin/wt config shell init zsh)"
    '';

    antidote = {
      enable = true;
      plugins = [''
        "mafredri/zsh-async"
        "sindresorhus/pure"
        "zsh-users/zsh-syntax-highlighting"
        "zsh-users/zsh-history-substring-search"
        "zsh-users/zsh-completions"
      ''];
    };
  };

  programs.pi-coding-agent = {
    enable = true;
    # pi-coding-agent is installed system-wide via modules/packages.nix
    package = null;
    # pi writes runtime state (lastChangelogVersion, extensionChangelogVersions)
    # to settings.json, so merge declared keys rather than symlinking read-only.
    mutableSettings = true;
    settings = {
      defaultProvider = "anthropic";
      defaultModel = "claude-opus-5-5";
      packages = [
        "npm:@gotgenes/pi-anthropic-auth"
        "npm:modern-web-guidance"
        "npm:pi-web-access"
        "npm:context-mode"
        "npm:pi-memory"
        "npm:pi-context-view"
      ];
      warnings = {
        anthropicExtraUsage = false;
      };
    };
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    FZF_DEFAULT_OPTS = "--walker-skip=.git,node_modules,result";
  };

  home.file.".agents/skills" = {
    source = ./skills;
    recursive = true;
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.cargo/bin"
  ];

  programs.home-manager.enable = true;
}
