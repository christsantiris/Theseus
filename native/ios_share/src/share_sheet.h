#pragma once

#include <godot_cpp/classes/object.hpp>
#include <godot_cpp/variant/rect2.hpp>
#include <godot_cpp/variant/string.hpp>

namespace godot {

// Presents the iOS share sheet (UIActivityViewController) from GDScript.
class ShareSheet : public Object {
	GDCLASS(ShareSheet, Object)

protected:
	static void _bind_methods();

public:
	// Shares text and a link. anchor is the tapped control in window pixels; the
	// iPad popover points at it. Returns false when the sheet cannot be shown.
	bool share(const String &text, const String &url, const Rect2 &anchor);
};

} // namespace godot
