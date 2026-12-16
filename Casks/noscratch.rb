cask "noscratch" do
  version "0.6.10"
  sha256 "fbb2a1e5f112bde89c8644218c84c35cd68092d00e465857a3ce531d25c30420"

  url "https://noscratch.nowly.co.jp/releases/versions/#{version}/Noscratch-#{version}-arm64.dmg"
  name "Noscratch"
  desc "Turn Slack, Chatwork, Gmail, X and Teams threads into terminal work"
  homepage "https://noscratch.nowly.co.jp/"

  livecheck do
    url "https://noscratch.nowly.co.jp/releases/stable/release.json"
    strategy :json do |json|
      json["version"]
    end
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :monterey

  # The person's own ~/Applications: no administrator rights, and the app still updates itself there.
  app "Noscratch.app", target: "~/Applications/Noscratch.app"

  # `slack-terminal stop` marks the service explicitly stopped, so neither the running app nor the
  # Chrome extension starts it again; launchctl and quit then remove what is left.
  uninstall early_script: {
              executable:   "/bin/sh",
              args:         [
                "-c",
                'cli="$HOME/Library/Application Support/Slack Terminal/bin/slack-terminal"; ' \
                '[ ! -x "$cli" ] || "$cli" stop',
              ],
              must_succeed: false,
            },
            launchctl:    "com.nowly.slack-terminal.server",
            quit:         "com.nowly.slack-terminal"

  zap trash: [
    "~/Library/Application Support/Google/Chrome/NativeMessagingHosts/com.nowly.slack_terminal.json",
    "~/Library/Application Support/Slack Terminal",
    "~/Library/Caches/com.nowly.slack-terminal.ShipIt",
    "~/Library/Caches/slack-terminal-updater",
    "~/Library/HTTPStorages/com.nowly.slack-terminal",
    "~/Library/Preferences/com.nowly.slack-terminal.plist",
    "~/Library/Saved Application State/com.nowly.slack-terminal.savedState",
  ]

  caveats <<~EOS
    Noscratch is installed in ~/Applications. If another Noscratch.app is in /Applications,
    quit it and delete it, so that only one copy runs and updates itself.
  EOS
end
