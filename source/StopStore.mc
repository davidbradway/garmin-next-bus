import Toybox.Application;
import Toybox.Lang;

// Saved stops live only in the watch's own storage: [[id, name], ...]
module StopStore {
    const KEY = "stops";
    var current as Number = 0;

    function all() as Array {
        var saved = Application.Storage.getValue(KEY);
        return (saved instanceof Array) ? saved as Array : [] as Array;
    }

    function save(stops as Array) as Void {
        Application.Storage.setValue(KEY, stops as Application.PropertyValueType);
    }

    // Saves a stop (or finds it if already saved) and makes it the one shown.
    function add(id as Number, name as String) as Void {
        var stops = all();
        for (var i = 0; i < stops.size(); i++) {
            if ((stops[i] as Array)[0] == id) {
                current = i;
                return;
            }
        }
        stops.add([id, name]);
        save(stops);
        current = stops.size() - 1;
    }

    function removeCurrent() as Void {
        var stops = all();
        var kept = [] as Array;
        for (var i = 0; i < stops.size(); i++) {
            if (i != current) {
                kept.add(stops[i]);
            }
        }
        save(kept);
        current = 0;
    }

    function step(delta as Number) as Void {
        var n = all().size();
        if (n > 0) {
            current = (current + delta + n) % n;
        }
    }
}
