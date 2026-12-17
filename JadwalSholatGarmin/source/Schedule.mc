import Toybox.Application.Storage;
import Toybox.System;
import Toybox.Time;

// A single stored location serves both the widget and the low-memory glance.
// GPS locations follow the watch zone. Manual cities have a fixed Indonesian zone.
(:glance)
class Schedule {
    static function setting(key) {
        var value = Storage.getValue(key);
        return value == null ? 0 : value;
    }

    static function location() {
        var place = Storage.getValue("place") as Toybox.Lang.Array?;
        if (place != null && place[3] == 0) {
            place[4] = System.getClockTime().timeZoneOffset;
        }
        return place;
    }

    static function dayAt(seconds) {
        return (seconds / 86400).toNumber();
    }

    static function minuteAt(seconds) {
        return ((seconds % 86400) / 60).toNumber();
    }

    static function times(place, day) {
        // Preserve the old cache layout. Only slot 1 = 0 holds Kemenag times.
        var offset = setting("manualOffset");
        var key = day % 2 == 0 ? "evenDay" : "oddDay";
        var cache = Storage.getValue(key) as Toybox.Lang.Array?;
        if (cache != null && cache[0] == day && cache[1] == 0 && cache[2] == offset &&
            cache[3] == place[0] && cache[4] == place[1] && cache[5] == place[2] &&
            cache[6] == place[3] && cache[7] == place[4]) {
            return cache[8];
        }
        var result = PrayerCalculator.calculate(day, place, offset);
        Storage.setValue(key, [day, 0, offset, place[0], place[1], place[2],
            place[3], place[4], result]);
        return result;
    }

    static function next(place, day, nowMinute) {
        var today = times(place, day);
        for (var i = 0; i < today.size(); i++) {
            if (today[i] > nowMinute) {
                return [i, today[i], today[i] - nowMinute];
            }
        }
        var dawn = times(place, day + 1)[0];
        return [0, dawn, 1440 - nowMinute + dawn];
    }
}
