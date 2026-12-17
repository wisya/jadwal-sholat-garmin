import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Time;

(:glance)
class JadwalSholatGlanceView extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var place = Schedule.location();
        var middle = dc.getHeight() / 2;
        var align = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        if (place == null) {
            dc.drawText(0, middle, Graphics.FONT_XTINY, "Pilih kota / GPS", align);
            return;
        }
        var seconds = Time.now().value() + place[4];
        var next = Schedule.next(place, Schedule.dayAt(seconds), Schedule.minuteAt(seconds));
        var title = PrayerCalculator.nameAt(next[0]) + " " + PrayerCalculator.formatTime(next[1]);
        var font = Graphics.FONT_XTINY;
        var x = 4;
        if (dc.getHeight() < dc.getFontHeight(font) * 2) {
            dc.drawText(x, middle, font, title, align);
            return;
        }
        dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, middle / 2, font, "-" + PrayerCalculator.formatTime(next[2]), align);
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, middle + middle / 2, font, title, align);
    }
}
