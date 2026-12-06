{ config, pkgs, ... }:

{
  programs.jujutsu.enable = true;
  programs.jujutsu.settings = {
    user.name = "Ken Micklas";

    ui.default-command = "log";
    ui.conflict-marker-style = "git";

    "--scope" = [
      {
        "--when".environments = [ "JJUI" ];
        ui.diff-formatter = "${config.programs.delta.package}/bin/delta";
      }
    ];

    aliases.add = [
      "--config" "snapshot.max-new-file-size=1GB" "file" "track"
    ];

    templates.show = ''
      builtin_log_detailed ++ diff.stat()
    '';

    templates.draft_commit_description = ''
      concat(
        description,
        surround(
          "\nJJ: This commit contains the following changes:\n", "",
          indent("JJ:     ", diff.stat(72)),
        ),
        "\nJJ: ignore-rest\n",
        diff.git(),
      )
    '';
  };

  programs.delta.enableJujutsuIntegration = true;
  programs.mergiraf.enableJujutsuIntegration = true;

  programs.jjui.enable = true;
  programs.jjui.package =
    let
      # Keep the Wayland clipboard owner alive after the tmux window closes.
      detachedClipboard = pkgs.writeShellScriptBin "wl-copy" ''
        exec ${pkgs.util-linux}/bin/setsid --fork --wait ${pkgs.wl-clipboard}/bin/wl-copy "$@"
      '';
    in
    pkgs.symlinkJoin {
      name = "jjui-detached-clipboard";
      paths = [ pkgs.jjui ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/jjui" \
          --prefix PATH : ${pkgs.lib.makeBinPath [ detachedClipboard pkgs.wl-clipboard ]}
      '';
    };
  programs.jjui.settings = {
    preview.show_at_start = true;
    preview.file_command = [
      "diff" "--stat" "--tool" "${config.programs.delta.package}/bin/delta"
      "--color" "always" "-r" "$change_id" "$file"
    ];
    revisions.revset = "present(@) | ancestors(immutable_heads().., 2) | ancestors(trunk(), 100)";

    actions = [
      {
        name = "copy_file_path";
        lua = /* lua */ ''
          local file = context.file()
          if not file then return end
          local ok, err = copy_to_clipboard(file)
          if ok then
            flash("Copied: " .. file)
          else
            flash({ text = "Failed to copy file path: " .. err, error = true })
          end
        '';
        key = "y";
        scope = "revisions.details";
        desc = "copy file path";
      }
      {
        name = "revisions.split";
        lua = /* lua */ ''
          jj_interactive("split", "-r", context.change_id(), "-m", "")
          revisions.refresh()
        '';
      }
      {
        name = "git.push_allow_empty_description";
        lua = /* lua */ ''
          jj_async("git", "push", "--allow-empty-description")
          revisions.refresh()
        '';
        key = "G";
        scope = "revisions";
        desc = "push allowing empty description";
      }
    ];
  };

  programs.jjui.configLua = /* lua */ ''
    function setup(config)
      local escape_bindings = {}

      for _, binding in ipairs(config.bindings) do
        for _, key in ipairs(binding.key or {}) do
          if key == "esc" then
            table.insert(escape_bindings, {
              action = binding.action,
              desc = binding.desc,
              key = "ctrl+c",
              scope = binding.scope,
            })
            break
          end
        end
      end

      for _, binding in ipairs(escape_bindings) do
        config.bind(binding)
      end

      config.bind({
        action = "ui.quit",
        key = "ctrl+c",
        scope = "revisions",
      })
    end
  '';
}
