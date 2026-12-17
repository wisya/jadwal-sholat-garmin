import Toybox.Lang;
import Toybox.WatchUi;

class JadwalSholatGarminDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onMenu() as Boolean {
        WatchUi.pushView(new Rez.Menus.MainMenu(), new JadwalSholatGarminMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

    function onSelect() as Boolean {
        WatchUi.pushView(new Rez.Menus.MainMenu(), new JadwalSholatGarminMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

}