import Toybox.System;
import Toybox.Math;
import Toybox.Time;
import Toybox.Position;
import Toybox.Lang;
import Toybox.Application.Storage;

// Konstanta Matematika Global
(:glance) const PI = 3.14159265359;
(:glance) const DEG_TO_RAD = PI / 180.0;
(:glance) const RAD_TO_DEG = 180.0 / PI;

(:glance)
class PrayerCalculator {

    // Menghitung Jadwal Sholat (Offline) dengan membaca preferensi dari Storage
    public static function calculate(lat, lng, elevation, timeZone) {
        var methodIdx = Storage.getValue("calcMethod");
        if (methodIdx == null) { methodIdx = 0; }
        var manualOffset = Storage.getValue("manualOffset");
        if (manualOffset == null) { manualOffset = 0; }
        return calculateWithSettings(lat, lng, elevation, timeZone, methodIdx, manualOffset);
    }

    public static function calculateWithSettings(lat, lng, elevation, timeZone, methodIdx, manualOffset) {
        var now = Time.now();
        var info = Time.Gregorian.info(now, Time.FORMAT_SHORT);
        
        // 1. Hitung Julian Date (JD)
        var jd = calculateJulianDate(info.year, info.month, info.day);
        
        // 2. Koreksi Ketinggian (Elevasi) dari Sensor Barometer Garmin
        var dipAngle = 0.0;
        if (elevation != null && elevation > 0) {
            dipAngle = 0.0347 * Math.sqrt(elevation);
        }

        // 3. Deklinasi Matahari & Equation of Time
        var d = jd - 2451545.0; // Hari sejak J2000
        var g = fixAngle(357.529 + 0.98560028 * d);
        var q = fixAngle(280.459 + 0.98564736 * d);
        var L = fixAngle(q + 1.915 * Math.sin(g * DEG_TO_RAD) + 0.020 * Math.sin(2 * g * DEG_TO_RAD));
        
        var e = 23.439 - 0.00000036 * d;
        var RA = Math.atan2(Math.cos(e * DEG_TO_RAD) * Math.sin(L * DEG_TO_RAD), Math.cos(L * DEG_TO_RAD)) * RAD_TO_DEG;
        RA = fixAngle(RA);
        
        var eqTimeDeg = fixAngle(q - RA);
        if (eqTimeDeg > 180.0) {
            eqTimeDeg -= 360.0;
        }
        var eqTime = eqTimeDeg / 15.0;
        
        // 4. Waktu Transit (Dzuhur)
        var dhuhr = 12 + timeZone - (lng / 15.0) - eqTime;
        
        // 5. Sudut Waktu (Hour Angle) berdasarkan Metode Kalkulasi
        // 0: Kemenag RI (20°, 18°)
        // 1: MWL (18°, 17°)
        // 2: ISNA (15°, 15°)
        // 3: Umm Al-Qura (18.5°, +90 min setelah Maghrib)
        // 4: Egyptian (19.5°, 17.5°)
        var fajrAngle = 20.0;
        var ishaAngle = 18.0;
        var ishaFixed = false;

        if (methodIdx == 1) {
            fajrAngle = 18.0;
            ishaAngle = 17.0;
        } else if (methodIdx == 2) {
            fajrAngle = 15.0;
            ishaAngle = 15.0;
        } else if (methodIdx == 3) {
            fajrAngle = 18.5;
            ishaFixed = true;
        } else if (methodIdx == 4) {
            fajrAngle = 19.5;
            ishaAngle = 17.5;
        }

        var fajrHA = calculateHourAngle(fajrAngle, lat, L, e);
        var maghribHA = calculateHourAngle(0.833 + dipAngle, lat, L, e);
        var ishaHA = ishaFixed ? 0.0 : calculateHourAngle(ishaAngle, lat, L, e);

        // Ashar (Metode Syafi'i = Panjang bayangan 1x tinggi benda + bayangan saat Dzuhur)
        var dec = Math.asin(Math.sin(e * DEG_TO_RAD) * Math.sin(L * DEG_TO_RAD));
        var latDiff = lat * DEG_TO_RAD - dec;
        var absLatDiff = latDiff < 0 ? -latDiff : latDiff;
        var asrAltRad = Math.atan(1.0 / (1.0 + Math.tan(absLatDiff)));
        var asrAngle = asrAltRad * RAD_TO_DEG;
        var asrHA = calculateHourAngle(-asrAngle, lat, L, e);

        // 6. Penyesuaian Ikhtiyati (Kehati-hatian +2 menit) & Manual Offset
        var ikhtiyati = 2.0 / 60.0;
        var offsetHours = (manualOffset != null ? manualOffset : 0) / 60.0;

        var maghribTime = dhuhr + maghribHA + ikhtiyati;
        var ishaTime = ishaFixed ? (maghribTime + 1.5) : (dhuhr + ishaHA + ikhtiyati);

        return {
            "Fajr" => fixHour(dhuhr - fajrHA + ikhtiyati + offsetHours),
            "Sunrise" => fixHour(dhuhr - maghribHA + offsetHours),
            "Dhuhr" => fixHour(dhuhr + ikhtiyati + offsetHours),
            "Asr" => fixHour(dhuhr + asrHA + ikhtiyati + offsetHours),
            "Maghrib" => fixHour(maghribTime + offsetHours),
            "Isha" => fixHour(ishaTime + offsetHours)
        };
    }

    public static function getMethodName(methodIdx) as Lang.String {
        var names = ["Kemenag RI", "MWL", "ISNA", "Umm Al-Qura", "Egyptian"];
        if (methodIdx != null && methodIdx >= 0 && methodIdx < names.size()) {
            return names[methodIdx];
        }
        return names[0];
    }

    // Helper: Format desimal jam (misal 4.5 -> "04:30")
    public static function formatTime(decimalTime) as Lang.String {
        var time = fixHour(decimalTime);
        var hour = Math.floor(time).toNumber();
        var min = Math.floor((time - hour) * 60.0).toNumber();
        if (min >= 60) {
            hour = (hour + 1) % 24;
            min = 0;
        }
        return hour.format("%02d") + ":" + min.format("%02d");
    }

    // Helper: Mengembalikan list sholat standar (termasuk Syuruq)
    public static function getPrayerList(jadwal as Lang.Dictionary) as Lang.Array<Lang.Dictionary> {
        return [
            {"name" => "Subuh",   "val" => jadwal["Fajr"]},
            {"name" => "Syuruq",  "val" => jadwal["Sunrise"]},
            {"name" => "Dzuhur",  "val" => jadwal["Dhuhr"]},
            {"name" => "Ashar",   "val" => jadwal["Asr"]},
            {"name" => "Maghrib", "val" => jadwal["Maghrib"]},
            {"name" => "Isya",    "val" => jadwal["Isha"]}
        ] as Lang.Array<Lang.Dictionary>;
    }

    private static function calculateJulianDate(year, month, day) {
        if (month <= 2) {
            year -= 1;
            month += 12;
        }
        var a = Math.floor(year / 100.0);
        var b = 2 - a + Math.floor(a / 4.0);
        return Math.floor(365.25 * (year + 4716)) + Math.floor(30.6001 * (month + 1)) + day + b - 1524.5;
    }

    private static function fixAngle(a) {
        var aNorm = a - 360.0 * Math.floor(a / 360.0);
        return aNorm < 0 ? aNorm + 360.0 : aNorm;
    }

    private static function fixHour(h) {
        var a = h - 24.0 * Math.floor(h / 24.0);
        return a < 0 ? a + 24.0 : a;
    }

    private static function calculateHourAngle(angle, lat, L, e) {
        var dec = Math.asin(Math.sin(e * DEG_TO_RAD) * Math.sin(L * DEG_TO_RAD));
        var num = -Math.sin(angle * DEG_TO_RAD) - Math.sin(lat * DEG_TO_RAD) * Math.sin(dec);
        var denom = Math.cos(lat * DEG_TO_RAD) * Math.cos(dec);
        
        var acosVal = num / denom;
        
        // Cegah error jika nilai di luar batas fungsi acos (-1 hingga 1)
        if (acosVal < -1.0) {
            acosVal = -1.0;
        } else if (acosVal > 1.0) {
            acosVal = 1.0;
        }
        
        return Math.acos(acosVal) * RAD_TO_DEG / 15.0;
    }
}
