#ifndef APP_HOTKEYS_LEGACY_LOGIN_ITEMS_H
#define APP_HOTKEYS_LEGACY_LOGIN_ITEMS_H

#include <CoreFoundation/CoreFoundation.h>
#include <stdbool.h>

typedef CF_ENUM(CFIndex, LegacyLoginItemStatus) {
    LegacyLoginItemStatusUnavailable = -1,
    LegacyLoginItemStatusDisabled = 0,
    LegacyLoginItemStatusEnabled = 1,
};

LegacyLoginItemStatus ReadLegacyLoginItem(CFURLRef application);
bool EnableLegacyLoginItem(CFURLRef application);

#endif
