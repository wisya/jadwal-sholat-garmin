import Toybox.Lang;
import Toybox.Math;

// Keep fractional days in Double precision and round only the final local minutes.
(:glance)
class PrayerCalculator {
    static function rad(deg) {
        return deg * 0.017453292519943295d;
    }

    static function wrap(deg) {
        return deg - 360 * Math.floor(deg / 360.0d);
    }

    // [declination in radians, local transit in hours]
    static function sun(days, meridian) {
        var g = rad(wrap(357.529d + 0.98560028d * days));
        var q = wrap(280.459d + 0.98564736d * days);
        var lon = rad(q + 1.915d * Math.sin(g) + 0.020d * Math.sin(2 * g));
        var tilt = rad(23.439d - 0.00000036d * days);
        var ra = Math.atan2(Math.cos(tilt) * Math.sin(lon), Math.cos(lon)) / rad(15);
        var eq = q / 15.0d - ra;
        eq -= 24 * Math.floor(eq / 24.0d + 0.5d);
        return [Math.asin(Math.sin(tilt) * Math.sin(lon)), meridian - eq];
    }

    static function angle(lat, dec, altitude) {
        var ratio = (Math.sin(altitude) - Math.sin(lat) * Math.sin(dec)) /
                    (Math.cos(lat) * Math.cos(dec));
        if (ratio > 1) { ratio = 1; }
        if (ratio < -1) { ratio = -1; }
        return Math.acos(ratio) / rad(15);
    }

    static function crossing(days, meridian, zone, lat, start, altitude, sign) {
        var estimate = start[1] + sign * angle(lat, start[0], altitude);
        var eventSun = sun(days + (estimate - zone) / 24.0d, meridian);
        return eventSun[1] + sign * angle(lat, eventSun[0], altitude);
    }

    static function adjusted(hour, offset, local) {
        var minute = local ? Math.ceil(hour * 60) : Math.floor(hour * 60);
        return (minute.toNumber() + offset + 1440) % 1440;
    }

    // day is the local calendar day counted from 1970-01-01.
    // place = [latitude, longitude, elevation, city ID (0 for GPS), zone seconds].
    static function calculate(day, place, methodIdx, offset) {
        var days = day - 10957.5d;
        var lat = rad(place[0]);
        var zone = place[4] / 3600.0d;
        var meridian = 12 + zone - place[1] / 15.0d;
        var start = sun(days, meridian);
        var elevation = place[2];
        var id = place[3];
        var local = methodIdx == 0;
        var horizon = elevation >= 500 ? -2 : -1;
        if (id == 1203 || id == 1307 || id == 1376) { horizon = -1; }
        if (id == 3271 || id == 5313) { horizon = -2; }
        var dawn = elevation >= 1750 ? -21 : -20;
        var night = elevation >= 1750 ? -19 : -18;
        if (!local) {
            horizon = -0.833d;
            if (elevation > 0) { horizon -= 0.0347d * Math.sqrt(elevation); }
            if (methodIdx == 1) { dawn = -18; night = -17; }
            if (methodIdx == 2) { dawn = -15; night = -15; }
            if (methodIdx == 3) { dawn = -18.5d; }
            if (methodIdx == 4) { dawn = -19.5d; night = -17.5d; }
        }
        var diff = lat - start[0];
        var shadow = 1 + Math.tan(diff < 0 ? -diff : diff);
        var asrAlt = Math.atan(1.0d / shadow);
        var noon = sun(days + (start[1] - zone) / 24.0d, meridian)[1];
        var fajr = crossing(days, meridian, zone, lat, start, rad(dawn), -1);
        var sunrise = crossing(days, meridian, zone, lat, start, rad(horizon), -1);
        var asr = crossing(days, meridian, zone, lat, start, asrAlt, 1);
        var sunset = crossing(days, meridian, zone, lat, start, rad(horizon), 1);
        var isha = methodIdx == 3 ? sunset + 1.5d :
            crossing(days, meridian, zone, lat, start, rad(night), 1);
        return [
            adjusted(fajr, offset + 2, local),
            adjusted(sunrise, offset - (local ? 2 : 0), false),
            adjusted(noon, offset + (local ? 3 : 2), local),
            adjusted(asr, offset + 2, local),
            adjusted(sunset, offset + 2, local),
            adjusted(isha, offset + 2, local)
        ];
    }

    static function getMethodName(idx) {
        var names = ["Kemenag RI", "MWL", "ISNA", "Umm Al-Qura", "Egyptian"];
        return names[idx];
    }

    static function nameAt(idx) {
        var names = ["Subuh", "Syuruq", "Dzuhur", "Ashar", "Maghrib", "Isya"];
        return names[idx];
    }

    static function formatTime(minutes) {
        var hours = minutes / 60;
        var remainder = minutes % 60;
        return hours.format("%02d") + ":" + remainder.format("%02d");
    }
}
