# CardScope 0.1
Native iOS 16.2+ Live Activity demo. All prices are fictional. No screen capture, card recognition, or live pricing yet.

## GitHub
Extract the ZIP. Copy the contents, including the hidden `.github` folder, into your repository root. Commit to main. Open Actions and inspect Build iOS prototype. The workflow generates an Xcode project and builds an unsigned simulator app. Standard public GitHub-hosted runners are generally free; check account limits.

## Device test
A successful simulator build is not an installable iPhone app. Device signing and installation require an appropriate Apple provisioning setup. TestFlight normally requires paid Apple Developer membership. On a signed installation, start the demo and switch to Whatnot to check Dynamic Island visibility. Actual background recognition and updates remain untested.

This starter was authored without access to Xcode; compilation has not been verified.
