import { forwardRef, useEffect, useImperativeHandle, useRef } from "react";
import {
  Keyboard,
  Platform,
  ScrollView,
  type ScrollViewProps,
  TextInput,
  useWindowDimensions,
} from "react-native";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";

/**
 * The one scroll container for screens with text inputs.
 *
 * Why it exists: SDK 54 Android is edge-to-edge, so the window no longer
 * resizes for the keyboard. That silently disabled every classic mechanism —
 * KeyboardAvoidingView's "height" behavior does nothing, and Android's own
 * scroll-to-focused-input brings the field on screen but not above the
 * keyboard. iOS never had the problem: `automaticallyAdjustKeyboardInsets`
 * both pads the content and scrolls the focused field into view.
 *
 * So: on iOS this is a plain ScrollView with that flag. On Android it pads the
 * content by the keyboard height and scrolls the focused input clear itself.
 * Bottom bars (WizardBar) keep lifting themselves; this only moves content.
 */
export interface KeyboardAwareScrollProps extends ScrollViewProps {
  /**
   * Extra space to keep between the focused input and the keyboard. Wizard
   * screens pass ~110 so the field also clears the lifted WizardBar.
   */
  bottomClearance?: number;
}

export const KeyboardAwareScroll = forwardRef<ScrollView, KeyboardAwareScrollProps>(
  function KeyboardAwareScroll(
    { bottomClearance = 16, contentContainerStyle, onScroll, children, ...rest },
    ref,
  ) {
    const scrollRef = useRef<ScrollView>(null);
    useImperativeHandle(ref, () => scrollRef.current as ScrollView);

    const offsetY = useRef(0);
    const keyboard = useKeyboardHeight();
    const { height: windowH } = useWindowDimensions();

    // Scroll the focused input above the keyboard. measureInWindow gives
    // screen coordinates, which is the one frame of reference that agrees
    // with the keyboard's endCoordinates across OEMs.
    const ensureVisible = () => {
      if (Platform.OS !== "android") return;
      const input = TextInput.State.currentlyFocusedInput();
      const scroller = scrollRef.current;
      if (!input || !scroller) return;
      // Next frame, so the keyboard padding below has been applied first.
      requestAnimationFrame(() => {
        input.measureInWindow((_x, y, _w, h) => {
          // Read the height fresh: the keyboardDidShow listener below closes
          // over an older render, so state from that closure would be stale.
          const kbTop = windowH - (Keyboard.metrics()?.height ?? 0);
          const overlap = y + h + bottomClearance - kbTop;
          if (overlap > 0) {
            scroller.scrollTo({ y: offsetY.current + overlap, animated: true });
          }
        });
      });
    };

    useEffect(() => {
      if (Platform.OS !== "android") return;
      const sub = Keyboard.addListener("keyboardDidShow", ensureVisible);
      return () => sub.remove();
      // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [windowH, bottomClearance]);

    return (
      <ScrollView
        ref={scrollRef}
        // iOS: the native mechanism does everything (inset + scroll-into-view).
        automaticallyAdjustKeyboardInsets={Platform.OS === "ios"}
        keyboardShouldPersistTaps="handled"
        onScroll={(e) => {
          offsetY.current = e.nativeEvent.contentOffset.y;
          onScroll?.(e);
        }}
        scrollEventThrottle={16}
        // keyboardDidShow fires on open but not when focus hops between fields
        // while the keyboard stays up; a tap is how that happens, so re-check
        // shortly after every touch.
        onTouchEnd={Platform.OS === "android" ? () => setTimeout(ensureVisible, 250) : undefined}
        contentContainerStyle={[
          contentContainerStyle,
          // Android only: iOS gets the same room from the automatic insets.
          Platform.OS === "android" && keyboard > 0 ? { paddingBottom: keyboard } : null,
        ]}
        {...rest}
      >
        {children}
      </ScrollView>
    );
  },
);
