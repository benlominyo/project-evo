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
  expect(JSON.stringify(appJson)).not.toMatch(/NSLocation|expo-location/);
});

test("the app is not published under an open license", () => {
  expect(pkg.private).toBe(true);
  expect(pkg.license).toBe("UNLICENSED");
});
