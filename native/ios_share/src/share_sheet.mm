#include "share_sheet.h"

#include <godot_cpp/core/class_db.hpp>

#import <UIKit/UIKit.h>

using namespace godot;

static NSString *to_ns_string(const String &value) {
	return [NSString stringWithUTF8String:value.utf8().get_data()];
}

static UIWindow *key_window() {
	for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
		if (![scene isKindOfClass:UIWindowScene.class]) {
			continue;
		}
		for (UIWindow *window in ((UIWindowScene *)scene).windows) {
			if (window.isKeyWindow) {
				return window;
			}
		}
	}
	id<UIApplicationDelegate> delegate = UIApplication.sharedApplication.delegate;
	if ([delegate respondsToSelector:@selector(window)]) {
		return delegate.window;
	}
	return nil;
}

void ShareSheet::_bind_methods() {
	ClassDB::bind_method(D_METHOD("share", "text", "url", "anchor"), &ShareSheet::share);
}

bool ShareSheet::share(const String &text, const String &url, const Rect2 &anchor) {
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

	UIViewController *presenter = key_window().rootViewController;
	while (presenter.presentedViewController) {
		presenter = presenter.presentedViewController;
	}
	// Ignore repeat taps while a sheet is already open.
	if (!presenter || [presenter isKindOfClass:UIActivityViewController.class]) {
		return false;
	}

	UIActivityViewController *sheet = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
	sheet.excludedActivityTypes = @[ UIActivityTypeAssignToContact, UIActivityTypePrint, UIActivityTypeSaveToCameraRoll ];

	// iPad shows the sheet as a popover, which must point at something or UIKit
	// raises an exception. Godot reports positions in pixels; UIKit uses points.
	UIPopoverPresentationController *popover = sheet.popoverPresentationController;
	if (popover) {
		UIView *view = presenter.view;
		// The root view is a SwiftUI host reporting a scale of 1, so use the screen's.
		UIScreen *screen = view.window.screen ?: UIScreen.mainScreen;
		CGFloat scale = screen.nativeScale > 0 ? screen.nativeScale : 1.0;
		popover.sourceView = view;
		if (anchor.has_area()) {
			popover.sourceRect = CGRectMake(anchor.position.x / scale, anchor.position.y / scale, anchor.size.x / scale, anchor.size.y / scale);
			// The title menu sits at the bottom of the screen, so a popover below the
			// button would be clipped. Open it above or beside the button instead.
			popover.permittedArrowDirections = UIPopoverArrowDirectionDown | UIPopoverArrowDirectionLeft | UIPopoverArrowDirectionRight;
		} else {
			popover.sourceRect = CGRectMake(CGRectGetMidX(view.bounds), CGRectGetMidY(view.bounds), 0, 0);
			popover.permittedArrowDirections = 0;
		}
	}

	[presenter presentViewController:sheet animated:YES completion:nil];
	return true;
}
