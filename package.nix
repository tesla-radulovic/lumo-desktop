{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  aws-lc,
  cargo-tauri,
  cmake,
  glib-networking,
  gtk3,
  libayatana-appindicator,
  libsoup_3,
  nodejs_22,
  npmHooks,
  openssl,
  perl,
  pkg-config,
  webkitgtk_4_1,
  wrapGAppsHook3,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lumo-desktop";
  version = "0.5.12";

  src = fetchFromGitHub {
    owner = "ProtonLumo";
    repo = "lumo-desktop";
    rev = "54d374ad3db80d844e22fe67ba352b788728ac31";
    hash = "sha256-Rmim7njaHAMaFxuJSML4SIxwTS93oMPPclRW3miroKI=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = "src-tauri";
  cargoHash = "sha256-rfUrHowaG+UOJ8zV+myhktr/jPvdZrylY+TJLcBmTbI=";

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    hash = "sha256-mkloJHWIQiuGTieQguaa+nmA5C/Dx7pT/10iIkYK1Hw=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    cmake
    nodejs_22
    npmHooks.npmConfigHook
    perl
    pkg-config
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ];

  buildInputs = [
    aws-lc
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    gtk3
    libayatana-appindicator
    libsoup_3
    webkitgtk_4_1
  ];

  # Production web app. Upstream defaults to lumo.proton.dev (internal).
  # Nix owns updates; skip Tauri's signed auto-updater.
  cargoBuildNoDefaultFeatures = true;

  env = {
    LUMO_URL = "https://lumo.proton.me";
    OPENSSL_NO_VENDOR = "1";
  };

  doCheck = false;

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
      --prefix GIO_EXTRA_MODULES : "${glib-networking}/lib/gio/modules"
    )
  '';

  meta = {
    description = "Desktop app for Lumo, Proton's privacy-first AI assistant";
    homepage = "https://github.com/ProtonLumo/lumo-desktop";
    changelog = "https://github.com/ProtonLumo/lumo-desktop/blob/master/changelog.md";
    license = lib.licenses.gpl3Only;
    mainProgram = "lumo-desktop";
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
