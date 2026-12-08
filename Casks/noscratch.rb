cask "noscratch" do
  version "0.6.9"
  sha256 "27ab1dd866b6bc5f372333e6de63e4c3772530e7f695e6db3ed9d8633d88755e"

  url "https://noscratch.nowly.co.jp/releases/versions/#{version}/Noscratch-#{version}-arm64.dmg"
  name "Noscratch"
  desc "Turn Slack, Chatwork, Gmail, X and Teams threads into Mac terminal work"
  homepage "https://noscratch.nowly.co.jp/"

  livecheck do
    url "https://noscratch.nowly.co.jp/releases/stable/release.json"
    strategy :json do |json|
      json["version"]
    end
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: ">= :monterey"

  app "Noscratch.app"

  uninstall launchctl: "com.nowly.slack-terminal.server",
            quit:      "com.nowly.slack-terminal"

  zap trash: [
    "~/Library/Application Support/Google/Chrome/NativeMessagingHosts/com.nowly.slack_terminal.json",
    "~/Library/Application Support/Slack Terminal",
    "~/Library/Preferences/com.nowly.slack-terminal.plist",
  ]
end
