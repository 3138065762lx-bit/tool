const fs = require("node:fs");
const assert = require("node:assert");

function read(filePath) {
  assert.ok(fs.existsSync(filePath), `${filePath} should exist`);
  return fs.readFileSync(filePath, "utf8");
}

const workflow = read(".github/workflows/ios-build.yml");
[
  "macos",
  "xcodebuild",
  "MinnieSpaceIOS.xcodeproj",
  "APPLE_CERTIFICATE_BASE64",
  "APPLE_PROVISION_PROFILE_BASE64",
  "APPLE_CERTIFICATE_PASSWORD",
  "BUILD_EXPORT_METHOD",
  "minnie-ios-ipa"
].forEach((token) => {
  assert.ok(workflow.includes(token), `workflow should include ${token}`);
});

const guide = read("IOS_CLOUD_BUILD.md");
[
  "Apple Developer",
  "GitHub Actions",
  "APPLE_CERTIFICATE_BASE64",
  "APPLE_PROVISION_PROFILE_BASE64",
  "TestFlight",
  ".ipa"
].forEach((token) => {
  assert.ok(guide.includes(token), `guide should include ${token}`);
});

console.log("iOS cloud build checks passed");
