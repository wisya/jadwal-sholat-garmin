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
        } else if (item == :item_offset) {
            var current = Schedule.setting("manualOffset") as Number;
            var menu = new WatchUi.Menu2({:title => "Koreksi Waktu"});
            for (var minutes = -5; minutes <= 5; minutes++) {
                var label = (minutes > 0 ? "+" : "") + minutes.toString() + " menit";
                menu.addItem(new WatchUi.MenuItem(label, null, minutes, null));
            }
            menu.setFocus(current + 5);
            WatchUi.pushView(menu, new OffsetDelegate(), WatchUi.SLIDE_UP);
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
            WatchUi.pushView(new MessageDialogView("Tentang App", "Jadwal Sholat\nIndonesia 1.2\niOnline Studio"), new MessageDialogDelegate(), WatchUi.SLIDE_UP);
        }
    }
}

class OffsetDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        Storage.setValue("manualOffset", item.getId() as Number);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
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

        if (w < 200) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 2 / 5, Graphics.FONT_XTINY, mMessage, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.15, Graphics.FONT_SMALL, mTitle, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.40, Graphics.FONT_XTINY, mMessage, Graphics.TEXT_JUSTIFY_CENTER);
    }
}