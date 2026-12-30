import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class DurhamBusTimesApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        seedStops();
        var view = new ArrivalsView();
        return [view, new ArrivalsDelegate(view)];
    }

    (:noDemo)
    function seedStops() as Void {
    }

    // Sample stop for simulator screenshots only.
    (:demo)
    function seedStops() as Void {
        StopStore.add(5178, "Club Blvd at Northgate Mall");
    }
}
