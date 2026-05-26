const fs = require("node:fs");
const path = require("node:path");
const assert = require("node:assert");

function read(filePath) {
  assert.ok(fs.existsSync(filePath), `${filePath} should exist`);
  return fs.readFileSync(filePath, "utf8");
}

function assertContains(filePath, patterns) {
  const content = read(filePath);
  for (const pattern of patterns) {
    assert.match(content, pattern, `${filePath} should contain ${pattern}`);
  }
}

const root = "MinnieSpaceIOS";
assert.ok(fs.existsSync(root), "MinnieSpaceIOS folder should exist");

assertContains(path.join(root, "README.md"), [
  /米妮专属空间/,
  /Xcode/,
  /DeepSeek/,
  /TestFlight/
]);

assertContains(path.join(root, "MinnieSpaceIOS.xcodeproj", "project.pbxproj"), [
  /MinnieSpaceIOS/,
  /IPHONEOS_DEPLOYMENT_TARGET = 17.0/,
  /PRODUCT_BUNDLE_IDENTIFIER/
]);

assertContains(path.join(root, "MinnieSpaceIOS", "MinnieSpaceIOSApp.swift"), [
  /@main/,
  /struct MinnieSpaceIOSApp/,
  /ContentView/
]);

assertContains(path.join(root, "MinnieSpaceIOS", "ContentView.swift"), [
  /TabView/,
  /HomeView/,
  /WeatherView/,
  /PeriodView/,
  /CareGuideView/,
  /HabitsView/,
  /TodosView/
]);

assertContains(path.join(root, "MinnieSpaceIOS", "Models.swift"), [
  /struct HabitTask/,
  /struct TodoItem/,
  /struct PeriodRecord/,
  /struct WeatherSnapshot/,
  /struct CareGuide/
]);

assertContains(path.join(root, "MinnieSpaceIOS", "AppStore.swift"), [
  /final class AppStore/,
  /@Published var relationshipStartDate/,
  /func togglePeriodDate/,
  /func addTodo/,
  /func markHabit/
]);

assertContains(path.join(root, "MinnieSpaceIOS", "Services.swift"), [
  /protocol AgentServicing/,
  /protocol WeatherServicing/,
  /protocol NotificationServicing/,
  /protocol PhotoCheckServicing/,
  /MockAgentService/
]);

assertContains(path.join(root, "MinnieSpaceIOS", "Theme.swift"), [
  /enum MinnieTheme/,
  /struct MinnieCard/
]);

const views = [
  "HomeView",
  "WeatherView",
  "PeriodView",
  "CareGuideView",
  "HabitsView",
  "TodosView"
];

for (const view of views) {
  assertContains(path.join(root, "MinnieSpaceIOS", "Views", `${view}.swift`), [
    new RegExp(`struct ${view}`),
    /MinnieCard/
  ]);
}

console.log("iOS project smoke checks passed");
