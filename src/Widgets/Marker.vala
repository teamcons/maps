/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: 2025 elementary, Inc. (https://elementary.io)
 *                         2018-2025 Ryo Nakano <ryonakaknock3@gmail.com>
 *                         2014-2015 Atlas Developers
 */

/**
 * Marker is a subclass of {@link Shumate.Marker} built from a {@link Maps.MarkerData}
 *
 * It displays a pointer on the map which when clicked shows a popover presenting the MarkerData informations.
 *
 * It is created by {@link Maps.MarkerManager} from the content of a {@link Maps.Storage}
 */
public class Maps.Marker : Shumate.Marker {

    public signal void changed ();
    public signal void deletion_requested (Shumate.Marker marker);

    private Gtk.Popover popover;
    private Gtk.Entry name_entry;
    private Gtk.Entry address_entry;
    private Granite.HyperTextView comments_textview;

    public string location_name {
        owned get {
            return name_entry.text.dup ();
        }
        set {
            name_entry.text = value;
            changed ();
        }
    }

    public string location_address {
        owned get {
            return address_entry.text.dup ();
        }
        set {
            address_entry.text = value;
            changed ();
        }
    }

    public string location_comments {
        owned get {
            return comments_textview.buffer.text.dup ();
        }
        set {
            comments_textview.buffer.text = value;
            changed ();
        }
    }

    public Marker (MarkerData markerdata) {
        Object (
            latitude: markerdata.latitude,
            longitude: markerdata.longitude,
            location_name: markerdata.name,
            location_address: markerdata.address,
            location_comments: markerdata.comments
        );
    }

    construct {
        var box = new Granite.Box (Gtk.Orientation.VERTICAL, Granite.Box.Spacing.SINGLE) {
            margin_top = 10,
            margin_bottom = 10,
            margin_start = 10,
            margin_end = 10,
            width_request = 240
        };

        name_entry = new Gtk.Entry () {
            show_emoji_icon = true,
            placeholder_text = _("What is this location?")
        };

        var name_label = new Granite.HeaderLabel (_("Name:")) {
            mnemonic_widget = name_entry
        };

        var name_box = new Granite.Box (VERTICAL, NONE);
        name_box.append (name_label);
        name_box.append (name_entry);

        address_entry = new Gtk.Entry () {
            placeholder_text = _("Where is it?")
        };

        var address_label = new Granite.HeaderLabel (_("Address:")) {
            mnemonic_widget = address_entry
        };

        var address_box = new Granite.Box (VERTICAL, NONE);
        address_box.append (address_label);
        address_box.append (address_entry);

        comments_textview = new Granite.HyperTextView () {
            accepts_tab = false,
            wrap_mode = WORD_CHAR,
            top_margin = 3,
            right_margin = 3,
            bottom_margin = 3,
            left_margin = 3,
        };

        var comments_scrolled = new Gtk.ScrolledWindow () {
            child = comments_textview,
            hscrollbar_policy = NEVER
        };

        var comments_frame = new Gtk.Frame (null) {
            child = comments_scrolled,
            height_request = 70,
            hexpand = true,
            vexpand = true
        };

        var comments_label = new Granite.HeaderLabel (_("Comments:")) {
            mnemonic_widget = comments_textview
        };

        var comments_box = new Granite.Box (VERTICAL, NONE);
        comments_box.append (comments_label);
        comments_box.append (comments_frame);

        var delete_button = new Gtk.Button.from_icon_name ("user-trash-symbolic") {
            tooltip_text = _("Delete this location"),
        };
        delete_button.add_css_class (Granite.CssClass.DESTRUCTIVE);

        var toolbar_box = new Granite.Box (HORIZONTAL, HALF) {
            halign = Gtk.Align.START,
        };
        toolbar_box.append (delete_button);

        box.append (name_box);
        box.append (address_box);
        box.append (comments_box);
        box.append (toolbar_box);

        popover = new Gtk.Popover () {
            child = box
        };

        var image = new Gtk.Image.from_icon_name ("pointer") {
            icon_size = Gtk.IconSize.LARGE
        };

        var menubutton = new Gtk.MenuButton () {
            popover = popover,
            child = image,
            has_frame = false,
        };

        popover.position = Gtk.PositionType.TOP;
        child = menubutton;
        comments_textview.grab_focus ();

        name_entry.bind_property ("text",
            this, "tooltip-text",
            GLib.BindingFlags.DEFAULT | GLib.BindingFlags.SYNC_CREATE
        );

        popover.show.connect (on_show);
        name_entry.changed.connect (on_changed);
        name_entry.activate.connect (popover.popdown);
        address_entry.changed.connect (on_changed);
        address_entry.activate.connect (popover.popdown);
        comments_textview.buffer.changed.connect (on_changed);
        delete_button.clicked.connect (delete_marker);
    }

    public void delete_marker () {
        popover.popdown ();
        deletion_requested (this);
    }

    public void popup () {
        popover.popup ();
    }

    // We use a dedicated handler as there may be a lot of markers
    // To avoid the infamous vala lambda leak bug
    public void on_changed () {
        changed ();
    }

    private void on_show () {
        // Prevent name_entry from stealing the show by selecting its content
        name_entry.select_region (-1, -1);
        comments_textview.grab_focus ();
    }

    public void grab_entry () {
        name_entry.grab_focus ();
    }

    public MarkerData to_markerdata () {
        return new MarkerData (latitude, longitude) {
            name = location_name,
            address = location_address,
            comments = location_comments
        };
    }
}
