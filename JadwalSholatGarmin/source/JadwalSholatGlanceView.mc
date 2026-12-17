import Toybox.System;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Time;

(:glance)
class JadwalSholatGlanceView extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    // Keep both lines centered around the icon, even on tall Glance cards.
    private function fit(dc, text, width, height, preferred) {
        // Match the system Glance label and value on the larger display.
        if (dc.getWidth() >= 200) {
            if (dc.getFontHeight(preferred) <= height &&
                dc.getTextWidthInPixels(text, preferred) <= width) {
                return preferred;
            }
            height = dc.getFontHeight(preferred) < height ? dc.getFontHeight(preferred) : height;
        }
        var fonts = dc.getWidth() < 200 ? [Graphics.FONT_TINY, Graphics.FONT_XTINY] :
            [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
        for (var i = 0; i < fonts.size(); i++) {
            var font = fonts[i];
            if (dc.getFontHeight(font) <= height &&
                dc.getTextWidthInPixels(text, font) <= width) {
                return font;
            }
        }
        return null;
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var place = Schedule.location();
        var title = "Kota / GPS";
        var detail = "Lokasi";
        if (place != null) {
            var seconds = Time.now().value() + place[4];
            var next = Schedule.next(place, Schedule.dayAt(seconds), Schedule.minuteAt(seconds));
            title = PrayerCalculator.nameAt(next[0]) + " " + PrayerCalculator.formatTime(next[1]);
            var minutes = next[2];
            detail = minutes < 60 ? minutes.toString() + " menit" :
                (minutes / 60).toString() + "j " + (minutes % 60).format("%02d") + "m";
        }

        var x = dc.getWidth() >= 200 ? 8 : 3;
        var width = dc.getWidth() - 2 * x;
        if (dc.getWidth() < 200) { width -= 10; } // Leave room for the round edge.
        var middle = dc.getHeight() / 2;
        var top = fit(dc, detail, width * 4 / 5, middle - 1, Graphics.FONT_GLANCE);
        var bottom = fit(dc, title, width, middle - 1, Graphics.FONT_GLANCE_NUMBER);
        if (top != null && bottom != null && dc.getFontHeight(top) > dc.getFontHeight(bottom)) {
            top = bottom;
        }
        var align = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        if (top == null || bottom == null) {
            var single = fit(dc, title, width, dc.getHeight(), Graphics.FONT_GLANCE);
            dc.drawText(x, middle, single == null ? Graphics.FONT_XTINY : single, title, align);
            return;
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, middle - 1 - dc.getFontHeight(top) / 2, top, detail, align);
        dc.setColor(System.getDeviceSettings().screenWidth < 200 ? Graphics.COLOR_WHITE : 0x50FFDF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, middle + 1 + dc.getFontHeight(bottom) / 2, bottom, title, align);
    }
}
