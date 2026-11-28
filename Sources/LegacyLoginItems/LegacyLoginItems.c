#include "LegacyLoginItems.h"

#include <CoreServices/CoreServices.h>
#include <limits.h>
#include <stdlib.h>
#include <string.h>

// macOS 11–12 expose user-controlled login items through the Shared File List API.
// Keep these deprecated declarations isolated from the macOS 13+ implementation.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static bool MatchApplication(CFURLRef application, CFURLRef candidate) {
    if (CFEqual(application, candidate)) {
        return true;
    }

    UInt8 applicationPath[PATH_MAX];
    UInt8 candidatePath[PATH_MAX];
    char resolvedApplication[PATH_MAX];
    char resolvedCandidate[PATH_MAX];
    return CFURLGetFileSystemRepresentation(application, true, applicationPath, sizeof(applicationPath))
        && CFURLGetFileSystemRepresentation(candidate, true, candidatePath, sizeof(candidatePath))
        && realpath((const char *) applicationPath, resolvedApplication) != NULL
        && realpath((const char *) candidatePath, resolvedCandidate) != NULL
        && strcmp(resolvedApplication, resolvedCandidate) == 0;
}

static LegacyLoginItemStatus FindLoginItemStatus(LSSharedFileListRef list, CFURLRef application) {
    CFArrayRef snapshot = LSSharedFileListCopySnapshot(list, NULL);
    if (snapshot == NULL) {
        return LegacyLoginItemStatusUnavailable;
    }

    LegacyLoginItemStatus status = LegacyLoginItemStatusDisabled;
    for (CFIndex i = 0; i < CFArrayGetCount(snapshot); ++i) {
        LSSharedFileListItemRef item = (LSSharedFileListItemRef) CFArrayGetValueAtIndex(snapshot, i);
        CFURLRef url = LSSharedFileListItemCopyResolvedURL(
            item, kLSSharedFileListNoUserInteraction | kLSSharedFileListDoNotMountVolumes, NULL);
        if (url == NULL) {
            continue;
        }
        bool matches = MatchApplication(application, url);
        CFRelease(url);
        if (matches) {
            status = LegacyLoginItemStatusEnabled;
            break;
        }
    }

    CFRelease(snapshot);
    return status;
}

LegacyLoginItemStatus ReadLegacyLoginItem(CFURLRef application) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, kLSSharedFileListSessionLoginItems, NULL);
    if (list == NULL) {
        return LegacyLoginItemStatusUnavailable;
    }

    LegacyLoginItemStatus status = FindLoginItemStatus(list, application);
    CFRelease(list);
    return status;
}

bool EnableLegacyLoginItem(CFURLRef application) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, kLSSharedFileListSessionLoginItems, NULL);
    if (list == NULL) {
        return false;
    }

    LegacyLoginItemStatus status = FindLoginItemStatus(list, application);
    bool success = status == LegacyLoginItemStatusEnabled;
    if (status == LegacyLoginItemStatusDisabled) {
        LSSharedFileListItemRef inserted = LSSharedFileListInsertItemURL(
            list, kLSSharedFileListItemLast, NULL, NULL, application, NULL, NULL);
        success = inserted != NULL;
        if (inserted != NULL) {
            CFRelease(inserted);
        }
    }

    CFRelease(list);
    return success;
}

#pragma clang diagnostic pop
