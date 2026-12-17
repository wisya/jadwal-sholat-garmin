import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Math;

(:glance)
class JadwalSholatGlanceView extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var positionInfo = Position.getInfo();
        if (positionInfo == null || positionInfo.position == null) {
            dc.drawText(0, dc.getHeight() / 2, Graphics.FONT_TINY, "Buka App utk GPS", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var lat = positionInfo.position.toDegrees()[0];
        var lng = positionInfo.position.toDegrees()[1];
        var elevation = positionInfo.altitude != null ? positionInfo.altitude : 0.0;
        var timeZoneOffset = System.getClockTime().timeZoneOffset / 3600.0;

        var jadwal = PrayerCalculator.calculate(lat, lng, elevation, timeZoneOffset);

        // Ambil waktu sekarang dalam desimal
        var clock = System.getClockTime();
        var nowDecimal = clock.hour + (clock.min / 60.0);

        var prayers = PrayerCalculator.getPrayerList(jadwal);

        var nextName = "Subuh";
        var nextVal = jadwal["Fajr"];

        // Cari sholat selanjutnya
        var found = false;
        for (var i = 0; i < prayers.size(); i++) {
            if (prayers[i]["val"] > nowDecimal) {
                nextName = prayers[i]["name"];
                nextVal = prayers[i]["val"];
                found = true;
                break;
            }
        }
        
        // Jika tidak ketemu, berarti sholat selanjutnya adalah Subuh besok hari
        if (!found) {
            nextName = "Subuh";
            nextVal = prayers[0]["val"];
        }

        var timeStr = PrayerCalculator.formatTime(nextVal);

        // Hitung Countdown
        var diffDecimal = nextVal - nowDecimal;
        if (diffDecimal < 0) {
            diffDecimal += 24.0;
        }
        var diffH = Math.floor(diffDecimal).toNumber();
        var diffM = Math.floor((diffDecimal - diffH) * 60).toNumber();
        var countdownStr = "-" + diffH.format("%02d") + ":" + diffM.format("%02d");

        var height = dc.getHeight();
        var posX = 10;

        // 1. Teks Utama: Countdown (Oranye)
        dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(posX, height * 0.20, Graphics.FONT_SMALL, countdownStr, Graphics.TEXT_JUSTIFY_LEFT);
        
        // 2. Teks Kecil: Nama Sholat dan Jam (Hijau)
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(posX, height * 0.60, Graphics.FONT_XTINY, nextName + ": " + timeStr, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
