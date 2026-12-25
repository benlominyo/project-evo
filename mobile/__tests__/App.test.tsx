import { render, screen } from "@testing-library/react-native";
import { StyleSheet } from "react-native";
import App from "../App";

// Safe areas of an iPhone XS: the notch at the top, the home bar at the bottom.
// The provider is the real one, so these tests fail if the app forgets it.
jest.mock("react-native-safe-area-context", () => {
  const { createElement } = jest.requireActual("react");
  const real = jest.requireActual("react-native-safe-area-context");
  const initialMetrics = {
    frame: { x: 0, y: 0, width: 375, height: 812 },
    insets: { top: 44, bottom: 34, left: 0, right: 0 },
  };
  return {
    ...real,
    SafeAreaProvider: (props: object) =>
      createElement(real.SafeAreaProvider, { ...props, initialMetrics }),
  };
});

test("shows the title as a heading and says the app is in development", async () => {
  await render(<App />);
  expect(screen.getByRole("header", { name: "Evo" })).toBeTruthy();
  expect(screen.getByText("Find and join neighborhood cleanups.")).toBeTruthy();
  expect(screen.getByText("This app is still being built.")).toBeTruthy();
});

test("content scrolls and stays clear of the notch and home bar", async () => {
  await render(<App />);
  const scroll = screen.getByTestId("home-scroll");
  const padding = StyleSheet.flatten(scroll.props.contentContainerStyle);
  expect(padding.paddingTop).toBeGreaterThanOrEqual(44);
  expect(padding.paddingBottom).toBeGreaterThanOrEqual(34);
  expect(scroll.props.scrollEnabled).not.toBe(false);
});

test("text grows with the phone's text size setting", async () => {
  await render(<App />);
  const texts = screen.getAllByText(/./);
  expect(texts).toHaveLength(3);
  for (const text of texts) expect(text.props.allowFontScaling).not.toBe(false);
});
