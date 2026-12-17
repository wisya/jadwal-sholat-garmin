import Toybox.Application;
import Toybox.WatchUi;

class JadwalSholatGarminApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new JadwalSholatGarminView(), new JadwalSholatGarminDelegate() ];
    }

    (:glance)
    function getGlanceView() {
        return [ new JadwalSholatGlanceView() ];
    }
}
