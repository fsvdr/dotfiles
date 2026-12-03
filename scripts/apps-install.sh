#!/usr/bin/env bash

: '
  Install user defined applications via the Mac App Store command line interface and Homebrew Cask
'
apps-install() {
  local mas_apps=(
    441258766  # Magnet
    803453959  # Slack
    747648890  # Telegram
    425424353  # The Unarchiver
    497799835  # Xcode
    1502839586 # Hand Mirror
    6502835663 # Proton Pass for Safari
  )

  local formula_apps=(
    proton-pass-cli
  )

  local cask_apps=(
    # Dev
    claude
    fork
    insomnia
    postgres
    t3-code
    tableplus
    tailscale-app
    sf-symbols
    warp
    whatsapp
    zed

    # Design
    figma

    # Entertainment
    spotify

    # Everything else
    bambu-studio
    firefox
    firefox-developer-edition
    google-chrome
    imageoptim
    mole-app
    proton-pass
    protonvpn
    raycast
    signal
    zoom
  )

  type mas &>/dev/null
  if [[ $? -eq 1 ]]; then
    brew install mas
  fi

  echo -ne "\n  ⏬ Installing Mac App Store apps\n"
  for app in "${mas_apps[@]}"; do
    mas install "$app"
  done

  echo -ne "\n  ⏬ Installing Homebrew formulas\n"
  for app in "${formula_apps[@]}"; do
    brew install "$app"
  done

  echo -ne "\n  ⏬ Installing Cask apps\n"
  for app in "${cask_apps[@]}"; do
    brew install "$app"
  done

  browser-extensions-install
}

: '
  Install the Proton Pass browser extension in Chrome, Firefox and Firefox Developer Edition.
  Safari gets it through its Mac App Store app (see mas_apps above).

  Chrome picks up the External Extensions file on its next launch and asks once to enable it.
  Firefox reads a user-level enterprise policy from its preferences domain and installs the
  extension on its next launch. Both writes replace what is there, so re-running is safe.
'
browser-extensions-install() {
  local chrome_extension_id="ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
  local chrome_extensions_dir="$HOME/Library/Application Support/Google/Chrome/External Extensions"
  local firefox_extension_url="https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi"
  local firefox_domains=(
    org.mozilla.firefox
    org.mozilla.firefoxdeveloperedition
  )

  echo -ne "\n  ⏬ Installing browser extensions\n"

  mkdir -p "$chrome_extensions_dir"
  echo '{ "external_update_url": "https://clients2.google.com/service/update2/crx" }' \
    > "$chrome_extensions_dir/$chrome_extension_id.json"

  for domain in "${firefox_domains[@]}"; do
    defaults write "$domain" EnterprisePoliciesEnabled -bool true
    defaults write "$domain" Extensions "{ Install = (\"$firefox_extension_url\"); }"
  done
}
