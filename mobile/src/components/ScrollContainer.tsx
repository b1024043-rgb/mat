import { ScrollView, StyleSheet } from "react-native";
import type { ReactNode } from "react";

type ScrollContainerProps = { children: ReactNode };

export default function ScrollContainer({ children }: ScrollContainerProps) {
    return (
        <ScrollView style={styles.container}>
            {children}
        </ScrollView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1
    }
});