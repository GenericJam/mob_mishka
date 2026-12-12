defmodule MobMishka.MixProject do
  use Mix.Project

  @source_url "https://github.com/GenericJam/mob_mishka"
  @version "0.2.1"

  def project do
    [
      app: :mob_mishka,
      version: @version,
      elixir: "~> 1.17",
      deps: deps(),
      aliases: aliases(),
      description:
        "Mishka Chelekom composites for Mob apps — plugin-shipped, no vendoring into user code",
      package: package(),
      docs: [
        main: "readme",
        extras: [
          "README.md",
          "MIGRATIONS.md": [title: "Migrating from vendored composites"],
          "CHANGELOG.md": [title: "Changelog"]
        ],
        source_url: @source_url,
        source_ref: "master",
        groups_for_modules: [
          Composites: [~r/^MobMishka\.Components\.Mishka/],
          Support: [
            MobMishka.Components.Anchored,
            MobMishka.Components.Color,
            MobMishka.Components.Event
          ],
          "Mix Tasks": [~r/^Mix\.Tasks\.MobMishka\./]
        ],
        nest_modules_by_prefix: [MobMishka.Components]
      ],
      source_url: @source_url
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp aliases do
    # `mix setup` after cloning: fetches deps and activates the shared git
    # hooks (.githooks): format / Credo --strict / compile run on every push
    # and the full suite when mix.exs changes — the same gate CI enforces.
    [setup: ["deps.get", "cmd git config core.hooksPath .githooks"]]
  end

  defp deps do
    [
      # Plugin-manifest tag discovery (MOB-247, this plugin's headline
      # mechanism) ships in mob 0.9.0. Below that the ~MOB sigil doesn't
      # union plugin manifest :tags into its whitelist and a consuming app
      # sees "unknown tag" errors on every <Mishka…> tag
      # unless the app adds a config :mob, :extra_tags block — the block
      # this plugin exists to retire.
      # 0.9.15 adds Mob.Plugin.SelfTest (MobMishka.SelfTest); 0.9.32 draws
      # clip_width, which MishkaRating's half star needs (MOB-536); 0.9.34
      # divides iOS `weight` by ratio (MOB-569), without which every fluid
      # progress fill (MishkaStatBar, horizontal MishkaBarChart) draws at 50%;
      # 0.9.39 clips children to an iOS corner_radius (MOB-602), which the
      # rounded multicolour fills need.
      {:mob, "~> 0.9 and >= 0.9.39"},
      # 0.7.2+ signs v2 envelopes; mob_dev hosts refuse the v1 envelope
      # earlier versions write, so CI's `mix mob.plugin.sign` needs this floor.
      # 0.7.17 knows the selftest: manifest key (MOB-411).
      {:mob_dev, "~> 0.7.17", only: [:dev, :test], runtime: false},
      # MishkaJsonInput.parse/1 uses Jason.decode/1 — the composite ships
      # a JSON parser (surprising, but Chelekom's json-input is a real
      # validating editor, not just a textarea). Runtime dep, not a
      # dev-only one — a consumer app must have it linked.
      {:jason, "~> 1.4"},
      # Code quality — Credo + ex_slop (AI-pattern checks) + jump_credo_checks,
      # mirroring mob core's pre-commit gate.
      {:ex_doc, "~> 0.34", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:ex_slop, "~> 0.4.2", only: [:dev, :test], runtime: false},
      {:jump_credo_checks, "~> 0.1.0", only: [:dev, :test], runtime: false}
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      # Ship priv/: the plugin manifest .exs plus mob_plugin.pub and the
      # mob_plugin.sig the release workflow regenerates before publish. No
      # `src/` — this is a pure-Elixir composite plugin.
      files: ~w(lib priv mix.exs README* CHANGELOG* LICENSE*)
    ]
  end
end
