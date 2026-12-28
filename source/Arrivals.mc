import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

class Arrival {
    var route as String;
    var due as Number;    // estimated departure, seconds, Durham wall-clock
    var late as Number;   // seconds behind schedule (negative = early)

    function initialize(route_ as String, due_ as Number, late_ as Number) {
        route = route_;
        due = due_;
        late = late_;
    }
}

module Arrivals {
    // The service reports Durham wall-clock times with no zone. Both those and
    // the watch's clock are converted the same way, so only differences matter.
    function wallClock(s as String) as Number? {
        if (s.length() < 19) {
            return null;
        }
        var y = s.substring(0, 4).toNumber();
        var mo = s.substring(5, 7).toNumber();
        var d = s.substring(8, 10).toNumber();
        var h = s.substring(11, 13).toNumber();
        var mi = s.substring(14, 16).toNumber();
        var sec = s.substring(17, 19).toNumber();
        if (y == null || mo == null || d == null || h == null || mi == null || sec == null) {
            return null;
        }
        return Gregorian.moment({
            :year => y, :month => mo, :day => d,
            :hour => h, :minute => mi, :second => sec
        }).value();
    }

    function nowWallClock() as Number {
        var t = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return Gregorian.moment({
            :year => t.year as Number, :month => t.month as Number, :day => t.day as Number,
            :hour => t.hour, :minute => t.min, :second => t.sec
        }).value();
    }

    // "10B: Sample Rd" -> "10B"
    function routeLabel(sign as String) as String {
        var colon = sign.find(":");
        if (colon != null && colon > 0 && colon <= 5) {
            return sign.substring(0, colon) as String;
        }
        return sign.length() > 5 ? sign.substring(0, 5) as String : sign;
    }

    function make(edt, sdt, sign) as Arrival? {
        if (!(edt instanceof String) || !(sign instanceof String)) {
            return null;
        }
        var due = wallClock(edt);
        if (due == null) {
            return null;
        }
        var planned = (sdt instanceof String) ? wallClock(sdt) : null;
        return new Arrival(routeLabel(sign), due, planned == null ? 0 : due - planned);
    }

    function insertSorted(list as Array<Arrival>, item as Arrival?) as Void {
        if (item == null) {
            return;
        }
        list.add(item);
        for (var i = list.size() - 1; i > 0 && list[i].due < list[i - 1].due; i--) {
            var t = list[i];
            list[i] = list[i - 1];
            list[i - 1] = t;
        }
    }

    // Parsed JSON reply. Returns null if it isn't a departures reply.
    function fromJson(data) as Array<Arrival>? {
        if (!(data instanceof Array) || data.size() == 0 || !(data[0] instanceof Dictionary)) {
            return null;
        }
        var out = [] as Array<Arrival>;
        var dirs = (data[0] as Dictionary)["RouteDirections"];
        if (!(dirs instanceof Array)) {
            return null;
        }
        for (var i = 0; i < dirs.size(); i++) {
            var deps = (dirs[i] as Dictionary)["Departures"];
            if (!(deps instanceof Array)) {
                continue;
            }
            for (var j = 0; j < deps.size(); j++) {
                var dep = deps[j] as Dictionary;
                var trip = dep["Trip"];
                var sign = (trip instanceof Dictionary) ? trip["InternetServiceDesc"] : null;
                insertSorted(out, make(dep["EDTLocalTime"], dep["SDTLocalTime"], sign));
            }
        }
        return out;
    }

    // Raw-text fallback, for firmware that refuses JSON whose root is a list.
    function fromText(text as String) as Array<Arrival>? {
        if (text.find("\"RouteDirections\"") == null) {
            return null;
        }
        var edt = valuesOf(text, "EDTLocalTime");
        var sdt = valuesOf(text, "SDTLocalTime");
        var sign = valuesOf(text, "InternetServiceDesc");
        if (edt.size() != sdt.size() || edt.size() != sign.size()) {
            return null;
        }
        var out = [] as Array<Arrival>;
        for (var i = 0; i < edt.size(); i++) {
            insertSorted(out, make(edt[i], sdt[i], sign[i]));
        }
        return out;
    }

    // Every value of "key" in order; null where the value isn't a string.
    function valuesOf(text as String, key as String) as Array {
        var out = [] as Array;
        var needle = "\"" + key + "\":";
        var rest = text;
        var at = rest.find(needle);
        while (at != null) {
            rest = rest.substring(at + needle.length(), rest.length()) as String;
            if (rest.find("\"") == 0) {
                rest = rest.substring(1, rest.length()) as String;
                var end = rest.find("\"");
                out.add(end == null ? null : rest.substring(0, end));
            } else {
                out.add(null);
            }
            at = rest.find(needle);
        }
        return out;
    }
}
