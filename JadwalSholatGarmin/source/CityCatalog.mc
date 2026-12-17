import Toybox.WatchUi;
import Toybox.Math;
import Toybox.Application.Storage;

// Each header is id(4), shifted latitude(9), longitude(10), elevation(6),
// zone(1), name length(2). Only load the selected province into the menu.
class CityCatalog {
    static function field(data, start, length) {
        return data.substring(start, start + length).toNumber();
    }

    static function latitude(data, index) {
        return (field(data, index + 4, 9) - 200000000) / 10000000.0d;
    }

    static function longitude(data, index) {
        return field(data, index + 13, 10) / 10000000.0d;
    }

    static function nearestElevation(coords) {
        var keys = Provinces.resources();
        var scale = Math.cos(PrayerCalculator.rad(coords[0]));
        var best = 2.7 * 2.7; // Approximate 300 km cutoff near the equator.
        var result = 0.0;
        for (var p = 0; p < keys.size(); p++) {
            var data = WatchUi.loadResource(keys[p]);
            var end = data.length();
            var index = 0;
            while (index < end) {
                var dy = latitude(data, index) - coords[0];
                if (dy * dy < best) {
                    var dx = (longitude(data, index) - coords[1]) * scale;
                    var distance = dx * dx + dy * dy;
                    if (distance < best) {
                        best = distance;
                        result = field(data, index + 23, 6) / 100.0d;
                    }
                }
                index += 32 + field(data, index + 30, 2);
            }
        }
        return result;
    }

    static function showProvinces() {
        var menu = new WatchUi.Menu2({:title => "Provinsi"});
        var names = Provinces.names();
        for (var i = 0; i < names.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(names[i], null, i, null));
        }
        WatchUi.pushView(menu, new CityDelegate(null), WatchUi.SLIDE_UP);
    }
}

class CityDelegate extends WatchUi.Menu2InputDelegate {
    private var data;

    function initialize(records) {
        Menu2InputDelegate.initialize();
        data = records;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var index = item.getId() as Toybox.Lang.Number;
        if (data == null) {
            var records = WatchUi.loadResource(Provinces.resources()[index]);
            var menu = new WatchUi.Menu2({:title => "Kota / Kab."});
            var pos = 0;
            while (pos < records.length()) {
                var end = pos + 32 + CityCatalog.field(records, pos + 30, 2);
                menu.addItem(new WatchUi.MenuItem(records.substring(pos + 32, end), null, pos, null));
                pos = end;
            }
            WatchUi.switchToView(menu, new CityDelegate(records), WatchUi.SLIDE_LEFT);
            return;
        }
        Storage.deleteValue("evenDay");
        Storage.deleteValue("oddDay");
        Storage.setValue("place", [CityCatalog.latitude(data, index), CityCatalog.longitude(data, index),
            CityCatalog.field(data, index + 23, 6) / 100.0d, CityCatalog.field(data, index, 4),
            CityCatalog.field(data, index + 29, 1) * 3600]);
        Storage.setValue("placeName", item.getLabel());
        Storage.deleteValue("refreshGps");
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
