import { StatusBar } from "expo-status-bar";
import { ScrollView, StyleSheet, Text } from "react-native";
import { SafeAreaProvider, useSafeAreaInsets } from "react-native-safe-area-context";

const GAP = 24;

function HomeScreen() {
  const insets = useSafeAreaInsets();

  return (
    <ScrollView
      testID="home-scroll"
      style={styles.screen}
      contentContainerStyle={{
        paddingTop: insets.top + GAP,
        paddingBottom: insets.bottom + GAP,
        paddingLeft: insets.left + GAP,
        paddingRight: insets.right + GAP,
      }}
    >
      <Text accessibilityRole="header" style={styles.title}>
        EVO
      </Text>
      <Text style={styles.body}>Find and join neighborhood cleanups.</Text>
      <Text style={styles.body}>This app is still being built.</Text>
    </ScrollView>
  );
}

export default function App() {
  return (
    <SafeAreaProvider>
      <StatusBar style="dark" />
      <HomeScreen />
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: "#f3efe7" },
  title: { color: "#20180f", fontSize: 40, fontWeight: "700", marginBottom: 12 },
  body: { color: "#20180f", fontSize: 18, marginBottom: 8 },
});
