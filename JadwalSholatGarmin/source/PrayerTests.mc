import Toybox.Test;

// Fixtures from jadwal-sholat-api (tiered, no manual offset).
(:test)
function testJakarta(logger) {
    var place = [-6.1700889d, 106.83105d, 9.77d, 3191, 25200];
    var values = PrayerCalculator.calculate(20454, place, 0, 0);
    var expected = [259, 339, 720, 926, 1094, 1169];
    for (var i = 0; i < expected.size(); i++) {
        Test.assertEqual(expected[i], values[i]);
    }
    Test.assertEqual(260, PrayerCalculator.calculate(20455, place, 0, 0)[0]);
    Test.assertEqual("04:19", PrayerCalculator.formatTime(values[0]));
    return true;
}

(:test)
function testLeapAndProfile(logger) {
    var bandung = [-6.9215833d, 107.6059972d, 712.02d, 3273, 25200];
    var bogor = [-6.6073d, 106.7719528d, 246.74d, 3271, 25200];
    Test.assertEqual(279, PrayerCalculator.calculate(21243, bandung, 0, 0)[0]);
    Test.assertEqual(1099, PrayerCalculator.calculate(20453, bogor, 0, 0)[4]);
    Test.assertEqual(20454, Schedule.dayAt(1767225600));
    Test.assertEqual(0, Schedule.minuteAt(1767225600));
    Test.assertEqual(1439, Schedule.minuteAt(1767225599));
    return true;
}
