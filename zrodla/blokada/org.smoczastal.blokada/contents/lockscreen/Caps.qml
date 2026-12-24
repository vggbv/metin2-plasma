import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import QtQuick
Item { property bool wlaczony: k.locked; KeyboardIndicator.KeyState { id: k; key: Qt.Key_CapsLock } }
