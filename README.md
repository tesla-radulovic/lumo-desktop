# lumo-desktop (Nix)

Unofficial Nix flake for [Proton Lumo Desktop](https://github.com/ProtonLumo/lumo-desktop).
Not affiliated with, endorsed by, or supported by Proton AG.

Builds the official GPL-3.0 Tauri app from source. Official Linux packages
are amd64 `.deb`/`.rpm` only; this flake also targets `aarch64-linux` (Asahi).

The desktop binary is what adds **local filesystem**, **shell/bash**, and
**MCP** connectors. A browser tab or an Electron wrapper around
`lumo.proton.me` does not.

## Use

```nix
{
  inputs.lumo-desktop.url = "git+ssh://git@github.com/tesla-radulovic/lumo-desktop.git";
  inputs.lumo-desktop.inputs.nixpkgs.follows = "nixpkgs";
}
```

```nix
environment.systemPackages = [
  inputs.lumo-desktop.packages.${pkgs.system}.default
];
```

Or the overlay:

```nix
nixpkgs.overlays = [ inputs.lumo-desktop.overlays.default ];
# then pkgs.lumo-desktop
```

Run once:

```sh
nix run git+ssh://git@github.com/tesla-radulovic/lumo-desktop.git
```

## Packaging notes

- `LUMO_URL` is baked to `https://lumo.proton.me` (upstream defaults to the
  internal `lumo.proton.dev`).
- The Tauri auto-updater is off (`cargoBuildNoDefaultFeatures`). Updates
  come from this flake.
- Sign-in still happens in your own browser (session fork). Connectors live
  in Settings after you log in.

## License

This packaging is MIT. The application itself is GPL-3.0-only, Proton AG.
