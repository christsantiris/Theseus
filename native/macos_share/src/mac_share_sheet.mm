#include "mac_share_sheet.h"

#include <godot_cpp/core/class_db.hpp>

#import <AppKit/AppKit.h>

using namespace godot;

static NSString *to_ns_string(const String &value) {
	return [NSString stringWithUTF8String:value.utf8().get_data()];
}

static NSWindow *active_window() {
	NSWindow *window = NSApp.keyWindow ?: NSApp.mainWindow;
	if (window) {
		return window;
	}
	for (NSWindow *candidate in NSApp.windows) {
		if (candidate.isVisible) {
			return candidate;
		}
	}
	return nil;
}

void MacShareSheet::_bind_methods() {
	ClassDB::bind_method(D_METHOD("share", "text", "url", "anchor"), &MacShareSheet::share);
}

bool MacShareSheet::share(const String &text, const String &url, const Rect2 &anchor) {
	NSMutableArray *items = [NSMutableArray array];
	if (!text.is_empty()) {
		[items addObject:to_ns_string(text)];
	}
	NSURL *link = url.is_empty() ? nil : [NSURL URLWithString:to_ns_string(url)];
	if (link) {
		[items addObject:link];
	}
	if (items.count == 0) {
		return false;
	}

	NSWindow *window = active_window();
	NSView *view = window.contentView;
	if (!window || !view) {
		return false;
	}

	// Godot reports control rects in top-left window pixels; AppKit views use
	// points and usually have a bottom-left origin.
	CGFloat scale = window.backingScaleFactor > 0.0 ? window.backingScaleFactor : 1.0;
	NSRect bounds = view.bounds;
	NSRect rect;
	if (anchor.has_area()) {
		CGFloat x = anchor.position.x / scale;
		CGFloat w = anchor.size.x / scale;
		CGFloat h = anchor.size.y / scale;
		CGFloat y = view.isFlipped
				? (anchor.position.y / scale)
				: (bounds.size.height - (anchor.position.y + anchor.size.y) / scale);
		rect = NSMakeRect(x, y, w, h);
	} else {
		rect = NSMakeRect(NSMidX(bounds) - 1.0, NSMidY(bounds) - 1.0, 2.0, 2.0);
	}

	NSSharingServicePicker *picker = [[NSSharingServicePicker alloc] initWithItems:items];
	[picker showRelativeToRect:rect ofView:view preferredEdge:NSRectEdgeMaxY];
	return true;
}
