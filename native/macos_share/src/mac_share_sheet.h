#pragma once

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/rect2.hpp>
#include <godot_cpp/variant/string.hpp>

namespace godot {

// Presents the native macOS share menu (NSSharingServicePicker) from GDScript.
class MacShareSheet : public RefCounted {
	GDCLASS(MacShareSheet, RefCounted)

protected:
	static void _bind_methods();

public:
	// Shares text and a link. anchor is the clicked control in window pixels; the
	// share menu points at it. Returns false when no window is available.
	bool share(const String &text, const String &url, const Rect2 &anchor);
};

} // namespace godot
