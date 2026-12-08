cask "noscratch" do
  version "0.6.8"
  sha256 "185461142bcb7410b0a6f4b8ea2fc06305da50ca1a4c33e5753ac729ee62c8e8"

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

  app "Noscratch.app"

  uninstall launchctl: "com.nowly.slack-terminal.server",
            quit:      "com.nowly.slack-terminal"

  zap trash: [
    "~/Library/Application Support/Google/Chrome/NativeMessagingHosts/com.nowly.slack_terminal.json",
    "~/Library/Application Support/Slack Terminal",
    "~/Library/Preferences/com.nowly.slack-terminal.plist",
  ]
end
