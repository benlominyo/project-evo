import { render, screen } from "@testing-library/react-native";
import { StyleSheet } from "react-native";
import App from "../App";

// Safe areas of an iPhone XS: the notch at the top, the home bar at the bottom.
jest.mock("react-native-safe-area-context", () => ({
  ...jest.requireActual("react-native-safe-area-context/jest/mock").default,
  useSafeAreaInsets: () => ({ top: 44, bottom: 34, left: 0, right: 0 }),
}));

test("shows the title as a heading and says the app is in development", async () => {
  await render(<App />);
  expect(screen.getByRole("header", { name: "EVO" })).toBeTruthy();
  expect(screen.getByText("Find and join neighborhood cleanups.")).toBeTruthy();
  expect(screen.getByText("This app is still being built.")).toBeTruthy();
});

test("content scrolls and stays clear of the notch and home bar", async () => {
  await render(<App />);
  const scroll = screen.getByTestId("home-scroll");
  const padding = StyleSheet.flatten(scroll.props.contentContainerStyle);
  expect(padding.paddingTop).toBeGreaterThanOrEqual(44);
  expect(padding.paddingBottom).toBeGreaterThanOrEqual(34);
});
