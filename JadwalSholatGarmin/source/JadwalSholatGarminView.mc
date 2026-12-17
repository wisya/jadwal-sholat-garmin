import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Position;
import Toybox.System;
import Toybox.Math;
import Toybox.Attention;
import Toybox.Lang;

class JadwalSholatGarminView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Dc) as Void {
        // Kita tidak akan menggunakan layout bawaan (Rez.Layouts), kita gambar manual!
    }

    function onShow() as Void {
        // Menggunakan CONTINUOUS agar langsung bereaksi saat Anda memasukkan koordinat di Simulator
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
    }

    var mLat = null;
    var mLng = null;
    var mElevation = 0.0;
    private var mLastVibratedPrayer as Lang.String = "";

    function onPosition(info as Position.Info) as Void {
        // Saat GPS didapatkan, simpan datanya dan paksa layar untuk refresh
        if (info != null && info.position != null) {
            var coords = info.position.toDegrees();
            mLat = coords[0];
            mLng = coords[1];
            if (info.altitude != null) {
                mElevation = info.altitude;
            }
        }
        WatchUi.requestUpdate();
    }

    private function checkAndVibrate(nowDecimal, prayers) as Void {
        if (Attention has :vibrate) {
            for (var i = 0; i < prayers.size(); i++) {
                var pName = prayers[i]["name"];
                var pVal = prayers[i]["val"];
                
                var diff = (nowDecimal - pVal);
                if (diff >= 0 && diff < (1.0 / 60.0)) {
                    if (!mLastVibratedPrayer.equals(pName)) {
                        mLastVibratedPrayer = pName;
                        var vibeData = [
                            new Attention.VibeProfile(100, 400),
                            new Attention.VibeProfile(0, 200),
                            new Attention.VibeProfile(100, 400)
                        ];
                        Attention.vibrate(vibeData);
                    }
                    break;
                }
            }
        }
    }

    function onUpdate(dc as Dc) as Void {
        // 1. Siapkan Kanvas Layar
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        // 2. Judul Aplikasi
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.08, Graphics.FONT_XTINY, "JADWAL SHOLAT", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        // 3. Cek apakah GPS sudah dapat
        if (mLat == null || mLng == null) {
            // Coba ambil paksa dari cache terakhir
            var positionInfo = Position.getInfo();
            if (positionInfo != null && positionInfo.position != null) {
                var coords = positionInfo.position.toDegrees();
                mLat = coords[0];
                mLng = coords[1];
                if (positionInfo.altitude != null) {
                    mElevation = positionInfo.altitude;
                }
            }
        }
        
        if (mLat == null || mLng == null) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.45, Graphics.FONT_SMALL, "Mencari GPS...", Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }
        
        // 4. Kalkulasi Sholat (Berdasarkan Lintang, Bujur, dan Elevasi)
        var timeZoneOffset = System.getClockTime().timeZoneOffset / 3600.0;
        
        var jadwal = PrayerCalculator.calculate(mLat, mLng, mElevation, timeZoneOffset);
        
        // 5. Render Daftar Jadwal (Format Desimal -> Jam:Menit)
        var prayers = PrayerCalculator.getPrayerList(jadwal);
        
        // Cek getar saat masuk waktu sholat
        var clock = System.getClockTime();
        var nowDecimal = clock.hour + (clock.min / 60.0);
        checkAndVibrate(nowDecimal, prayers);
        
        // Atur tata letak vertikal mulai dari 20% tinggi layar (6 baris: Subuh, Syuruq, Dzuhur, Ashar, Maghrib, Isya)
        var startY = height * 0.20;
        var spacing = height * 0.11; 
        
        for (var i = 0; i < prayers.size(); i++) {
            var pName = prayers[i]["name"];
            var pVal = prayers[i]["val"];
            
            var timeStr = PrayerCalculator.formatTime(pVal);
            
            // Gambar nama sholat di rata kiri (Lebar 20%)
            dc.drawText(width * 0.20, startY + (i * spacing), Graphics.FONT_SMALL, pName, Graphics.TEXT_JUSTIFY_LEFT);
            // Gambar waktunya di rata kanan (Lebar 80%)
            dc.drawText(width * 0.80, startY + (i * spacing), Graphics.FONT_SMALL, timeStr, Graphics.TEXT_JUSTIFY_RIGHT);
        }
    }

    function onHide() as Void {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }
}
