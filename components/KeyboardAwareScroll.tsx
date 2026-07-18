import { forwardRef, useCallback, useEffect, useImperativeHandle, useRef, useState } from "react";
import {
  Keyboard,
  type KeyboardEvent,
  Platform,
  ScrollView,
  type ScrollViewProps,
  TextInput,
} from "react-native";

/**
 * The one scroll container for screens with text inputs.
 *
 * Why it exists: SDK 54 Android is edge-to-edge, so the window never resizes for
 * the keyboard, which silently broke every classic mechanism (KeyboardAvoiding
 * View "height" is a no-op; `automaticallyAdjustKeyboardInsets` is iOS-only and,
 * even there, only lifts a field to just above the keyboard, not above a floating
 * bottom bar). So this does the work itself, the same way on both platforms:
 *
 *   - while the keyboard is open, pad the content by keyboard height + clearance
 *     so there is always room to scroll the LAST field clear of the keyboard AND
 *     of a floating WizardBar;
 *   - on the keyboard opening (and when focus hops between fields), scroll the
 *     focused input so its bottom sits `bottomClearance` above the keyboard's
 *     top (its real `screenY`, the one coordinate every OEM agrees on).
 */
export interface KeyboardAwareScrollProps extends ScrollViewProps {
  /**
   * Gap kept between the focused input's bottom and the top of the keyboard.
   * Screens with a floating bottom bar (WizardBar, ~70px) pass ~130 so the
   * field clears the bar too; plain screens use the small default.
   */
  bottomClearance?: number;
}

export const KeyboardAwareScroll = forwardRef<ScrollView, KeyboardAwareScrollProps>(
  function KeyboardAwareScroll(
    { bottomClearance = 24, contentContainerStyle, onScroll, children, ...rest },
    ref,
  ) {
    const scrollRef = useRef<ScrollView>(null);
    useImperativeHandle(ref, () => scrollRef.current as ScrollView);

    const offsetY = useRef(0);
    const [keyboard, setKeyboard] = useState(0);

    // Bring the focused input above the keyboard top (screenY). measureInWindow
    // is in screen coordinates, the same frame as endCoordinates.screenY.
    const scrollToFocused = useCallback(
      (keyboardTop: number) => {
        const input = TextInput.State.currentlyFocusedInput?.();
        const scroller = scrollRef.current;
        if (!input || !scroller || keyboardTop <= 0) return;
        // Next frame, so the padding below is applied before we measure/scroll.
        requestAnimationFrame(() => {
          input.measureInWindow((_x, y, _w, h) => {
            const overlap = y + h + bottomClearance - keyboardTop;
            if (overlap > 0) {
              scroller.scrollTo({ y: offsetY.current + overlap, animated: true });
            }
          });
        });
      },
      [bottomClearance],
    );

    useEffect(() => {
      const showEvt = Platform.OS === "ios" ? "keyboardWillShow" : "keyboardDidShow";
      const hideEvt = Platform.OS === "ios" ? "keyboardWillHide" : "keyboardDidHide";
      const onShow = (e: KeyboardEvent) => {
        setKeyboard(e.endCoordinates.height);
        scrollToFocused(e.endCoordinates.screenY);
      };
      const show = Keyboard.addListener(showEvt, onShow);
      const hide = Keyboard.addListener(hideEvt, () => setKeyboard(0));
      return () => {
        show.remove();
        hide.remove();
      };
    }, [scrollToFocused]);

    return (
      <ScrollView
        ref={scrollRef}
        keyboardShouldPersistTaps="handled"
        keyboardDismissMode="interactive"
        onScroll={(e) => {
          offsetY.current = e.nativeEvent.contentOffset.y;
          onScroll?.(e);
        }}
        scrollEventThrottle={16}
        // keyboardDidShow does not re-fire when focus hops between fields while
        // the keyboard stays up; re-check shortly after a tap settles.
        onTouchEnd={() => {
          if (keyboard <= 0) return;
          setTimeout(() => {
            const m = Keyboard.metrics?.();
            if (m) scrollToFocused(m.screenY);
          }, 80);
        }}
        contentContainerStyle={[
          contentContainerStyle,
          // Room to lift the last field clear of the keyboard and the bar. This
          // overrides the screen's own paddingBottom while the keyboard is open.
          keyboard > 0 ? { paddingBottom: keyboard + bottomClearance } : null,
        ]}
        {...rest}
      >
        {children}
      </ScrollView>
    );
  },
);
