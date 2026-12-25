import appJson from "../app.json";
import pkg from "../package.json";

test("the app supports iPhone and Android", () => {
  expect(appJson.expo.platforms).toEqual(["ios", "android"]);
});

test("the app blocks device location", () => {
  expect(appJson.expo.android.permissions).toEqual([]);
  expect(appJson.expo.android.blockedPermissions).toEqual([
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.ACCESS_COARSE_LOCATION",
  ]);
});

// Packages can add iPhone permissions without changing app.json, so check the
// settings Expo generates.
test("no installed package adds iPhone location access", () => {
  const { execFileSync } = jest.requireActual("node:child_process");
  const config = execFileSync("npx", ["expo", "config", "--type", "introspect", "--json"], {
    encoding: "utf8",
  });
  expect(config).toContain("infoPlist");
  expect(config).not.toMatch(/NSLocation/);
}, 60_000);

test("the app is not published under an open license", () => {
  expect(pkg.private).toBe(true);
  expect(pkg.license).toBe("UNLICENSED");
});
