import Toybox.Application.Storage;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

class JadwalSholatGarminView extends WatchUi.View {
    private var refresh = new Timer.Timer();
    private var timeout = new Timer.Timer();
    private var label = "";
    private var locating = false;
    private var place = null;
    private var day = -1;
    private var times = null;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        place = Schedule.location();
        label = place == null ? "" : Storage.getValue("placeName");
        day = -1;
        if (Storage.getValue("refreshGps") == true) {
            Storage.deleteValue("refreshGps");
            locating = true;
            timeout.start(method(:cancelFix), 45000, false);
            try {
                Position.enableLocationEvents(Position.LOCATION_ONE_SHOT, method(:onPosition));
            } catch (error) {
                timeout.stop();
                locating = false;
            }
        }
        refresh.start(method(:tick), 1000, false);
    }

    function tick() as Void {
        WatchUi.requestUpdate();
        var seconds = Time.now().value();
        refresh.start(method(:tick), (60 - seconds % 60) * 1000, false);
    }

    function onPosition(info as Position.Info) as Void {
        if (!locating) { return; }
        locating = false;
        timeout.stop();
        if (info != null && info.position != null) {
            var coords = info.position.toDegrees();
            var elevation = info.altitude;
            if (elevation == null) { elevation = CityCatalog.nearestElevation(coords); }
            place = [coords[0], coords[1], elevation, 0, System.getClockTime().timeZoneOffset];
            Storage.deleteValue("evenDay");
            Storage.deleteValue("oddDay");
            Storage.setValue("place", place);
            label = info.altitude == null ? "GPS*" : "GPS";
            Storage.setValue("placeName", label);
            day = -1;
        }
        WatchUi.requestUpdate();
    }

    private function checkAndVibrate(nowMinute) {
        if (!(Attention has :vibrate)) { return; }
        for (var i = 0; i < times.size(); i++) {
            if (i == 1 || times[i] != nowMinute) { continue; }
            var token = day * 10 + i;
            if (Storage.getValue("lastVibration") != token) {
                Storage.setValue("lastVibration", token);
                Attention.vibrate([new Attention.VibeProfile(100, 400),
                    new Attention.VibeProfile(0, 200), new Attention.VibeProfile(100, 400)]);
            }
        }
    }

    // Instinct and Descent G1 have a monochrome display with a top-right inset.
    private function drawMono(dc, title, minute) {
        var w = dc.getWidth();
        var step = dc.getHeight() / 8;
        var font = Graphics.FONT_XTINY;
        var align = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        while (title.length() > 1 && dc.getTextWidthInPixels(title, font) > w / 3) {
            title = title.substring(0, title.length() - 1);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(w * 2 / 5, step * 3 / 4, font, title, align);
        var next = true;
        for (var i = 0; i < times.size(); i++) {
            var y = step * (i + 1) + step * 3 / 4;
            var x = i < 2 ? w / 3 : w / 2;
            var text = PrayerCalculator.nameAt(i) + " " + PrayerCalculator.formatTime(times[i]);
            if (next && times[i] > minute) {
                next = false;
                var width = dc.getTextWidthInPixels(text, font) + 4;
                dc.fillRectangle(x - width / 2, y - step / 2, width, step);
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawText(x, y, font, text, align);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var w = dc.getWidth();
        var h = dc.getHeight();
        var small = Graphics.FONT_XTINY;
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        if (place == null && w < 200) {
            dc.drawText(w / 2, h / 2, small, locating ? "Mencari GPS" : "Menu / Select", center);
            dc.drawText(w / 2, h / 2 + h / 7, small, locating ? "Tunggu" : "Kota / GPS", center);
            return;
        }
        if (place == null) {
            dc.drawText(w / 2, h / 2 - dc.getFontHeight(small) / 2, small,
                locating ? "Mencari GPS..." : "Tekan Menu / Select", center);
            dc.drawText(w / 2, h / 2 + dc.getFontHeight(small) / 2, small,
                locating ? "Tunggu di luar" : "Pilih kota atau GPS", center);
            return;
        }
        if (place[3] == 0 && place[4] != System.getClockTime().timeZoneOffset) {
            place[4] = System.getClockTime().timeZoneOffset;
            day = -1;
        }
        var seconds = Time.now().value() + place[4];
        var minute = Schedule.minuteAt(seconds);
        if (day != Schedule.dayAt(seconds)) {
            day = Schedule.dayAt(seconds);
            times = Schedule.times(place, day);
        }
        checkAndVibrate(minute);
        if (w < 200) {
            drawMono(dc, locating ? "GPS" : label, minute);
            return;
        }
        var step = h / 8;
        var compact = w <= 208;
        var font = compact || dc.getFontHeight(Graphics.FONT_SMALL) <= step ? Graphics.FONT_SMALL : small;
        var inset = compact ? w / 6 : w / 5;
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        var title = locating ? "Cari GPS" : label;
        if (dc.getTextWidthInPixels(title, small) > w * 3 / 5) {
            title = title.substring(0, 8) + "...";
        }
        dc.drawText(w / 2, step, small, title, center);
        var next = true;
        for (var i = 0; i < times.size(); i++) {
            var highlight = next && times[i] > minute;
            if (highlight) { next = false; }
            dc.setColor(highlight ? 0xFFEB45 : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            var y = (i + 2) * step - (compact ? 5 : 0);
            if (compact && i == times.size() - 1) { inset += 10; }
            dc.drawText(inset, y, font, PrayerCalculator.nameAt(i),
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.drawText(w - inset, y, font, PrayerCalculator.formatTime(times[i]),
                Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    function onHide() as Void {
        refresh.stop();
        timeout.stop();
        cancelFix();
    }

    function cancelFix() as Void {
        if (locating) {
            locating = false;
            Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
            WatchUi.requestUpdate();
        }
    }
}
