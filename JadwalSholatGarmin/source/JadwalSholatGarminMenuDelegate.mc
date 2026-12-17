import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Application.Storage;

class JadwalSholatGarminMenuDelegate extends WatchUi.MenuInputDelegate {

    function initialize() {
        MenuInputDelegate.initialize();
    }

    function onMenuItem(item as Symbol) as Void {
        if (item == :item_city) {
            CityCatalog.showProvinces();
        } else if (item == :item_gps) {
            Storage.setValue("refreshGps", true);
            WatchUi.requestUpdate();
        } else if (item == :item_metode) {
            var currentMethod = Storage.getValue("calcMethod");
            if (currentMethod == null) { currentMethod = 0; }
            var nextMethod = (currentMethod + 1) % 5;
            Storage.setValue("calcMethod", nextMethod);

            var methodName = PrayerCalculator.getMethodName(nextMethod);
            WatchUi.pushView(new MessageDialogView("Metode Hitung", "Metode diubah ke:\n" + methodName), new MessageDialogDelegate(), WatchUi.SLIDE_UP);
        } else if (item == :item_offset) {
            var currentOffset = Storage.getValue("manualOffset");
            if (currentOffset == null) { currentOffset = 0; }
            
            var offsets = [0, 1, 2, 3, 5, -5, -3, -2, -1];
            var nextIndex = 0;
            for (var i = 0; i < offsets.size(); i++) {
                if (offsets[i] == currentOffset) {
                    nextIndex = (i + 1) % offsets.size();
                    break;
                }
            }
            var nextOffset = offsets[nextIndex];
            Storage.setValue("manualOffset", nextOffset);

            var offsetText = (nextOffset >= 0 ? "+" : "") + nextOffset + " menit";
            WatchUi.pushView(new MessageDialogView("Koreksi Waktu", "Koreksi diubah ke:\n" + offsetText), new MessageDialogDelegate(), WatchUi.SLIDE_UP);
        } else if (item == :item_info) {
            var place = Schedule.location();
            var locMsg = "Pilih kota / GPS";
            if (place != null) {
                var name = Storage.getValue("placeName");
                if (name.length() > 14) { name = name.substring(0, 12) + "..."; }
                var altitude = place[2].toNumber().toString() + " m";
                locMsg = name + "\n" + altitude + " UTC" + (place[4] >= 0 ? "+" : "") + (place[4] / 3600.0).format("%.1f");
            }
            WatchUi.pushView(new MessageDialogView("Info Lokasi", locMsg), new MessageDialogDelegate(), WatchUi.SLIDE_UP);
        } else if (item == :item_about) {
            WatchUi.pushView(new MessageDialogView("Tentang App", "Jadwal Sholat Garmin\nVersi 1.2\nKalkulasi 100% Offline"), new MessageDialogDelegate(), WatchUi.SLIDE_UP);
        }
    }
}

class MessageDialogDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onSelect() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}

class MessageDialogView extends WatchUi.View {
    private var mTitle as Lang.String;
    private var mMessage as Lang.String;

    function initialize(title as Lang.String, message as Lang.String) {
        View.initialize();
        mTitle = title;
        mMessage = message;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.15, Graphics.FONT_SMALL, mTitle, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.40, Graphics.FONT_XTINY, mMessage, Graphics.TEXT_JUSTIFY_CENTER);
    }
}