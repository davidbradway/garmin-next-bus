import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

class Arrival {
    var route as String;
    var due as Number;    // estimated departure, seconds since 1970 (UTC)
    var late as Number;   // seconds behind schedule (negative = early)

    function initialize(route_ as String, due_ as Number, late_ as Number) {
        route = route_;
        due = due_;
        late = late_;
    }
}

module Arrivals {
    // Durham wall-clock time with no zone. Only good for the difference between
    // two such times; use epoch() to compare with the watch's clock.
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

    // "/Date(1798423740000-0500)/" -> 1798423740, a true time in any zone.
    // The milliseconds are cut off as text because they overflow a Number.
    function epoch(s as String) as Number? {
        var open = s.find("(");
        if (open == null || s.length() < open + 14) {
            return null;
        }
        return (s.substring(open + 1, open + 11) as String).toNumber();
    }

    // "10B: Sample Rd" -> "10B". Route 1's signs have no number, so those use the
    // route id. Ids over 99 are internal (10B is 1012), so they are never shown.
    function routeLabel(sign as String, routeId) as String {
        var colon = sign.find(":");
        if (colon != null && colon > 0 && colon <= 5) {
            return sign.substring(0, colon) as String;
        }
        if (routeId instanceof Number && routeId < 100) {
            return routeId.toString();
        }
        return sign.length() > 5 ? sign.substring(0, 5) as String : sign;
    }

    function make(edt, edtLocal, sdtLocal, sign, routeId) as Arrival? {
        if (!(edt instanceof String) || !(sign instanceof String)) {
            return null;
        }
        var due = epoch(edt);
        if (due == null) {
            return null;
        }
        var estimated = (edtLocal instanceof String) ? wallClock(edtLocal) : null;
        var planned = (sdtLocal instanceof String) ? wallClock(sdtLocal) : null;
        var late = (estimated == null || planned == null) ? 0 : estimated - planned;
        return new Arrival(routeLabel(sign, routeId), due, late);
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
            var routeId = (dirs[i] as Dictionary)["RouteId"];
            var deps = (dirs[i] as Dictionary)["Departures"];
            if (!(deps instanceof Array)) {
                continue;
            }
            for (var j = 0; j < deps.size(); j++) {
                var dep = deps[j] as Dictionary;
                var trip = dep["Trip"];
                var sign = (trip instanceof Dictionary) ? trip["InternetServiceDesc"] : null;
                insertSorted(out, make(dep["EDT"], dep["EDTLocalTime"], dep["SDTLocalTime"], sign, routeId));
            }
        }
        return out;
    }

    // Raw-text fallback, for firmware that refuses JSON whose root is a list.
    function fromText(text as String) as Array<Arrival>? {
        if (text.find("\"RouteDirections\"") == null) {
            return null;
        }
        var out = [] as Array<Arrival>;
        // One piece of text per direction. Its RouteId follows its departures.
        var needle = "\"Departures\":";
        var rest = text;
        var at = rest.find(needle);
        while (at != null) {
            rest = rest.substring(at + needle.length(), rest.length()) as String;
            at = rest.find(needle);
            var part = at == null ? rest : rest.substring(0, at) as String;
            var edt = valuesOf(part, "EDT");
            var edtLocal = valuesOf(part, "EDTLocalTime");
            var sdtLocal = valuesOf(part, "SDTLocalTime");
            var sign = valuesOf(part, "InternetServiceDesc");
            if (edt.size() != edtLocal.size() || edt.size() != sdtLocal.size()
                    || edt.size() != sign.size()) {
                return null;
            }
            var routeId = numberOf(part, "RouteId");
            for (var i = 0; i < edt.size(); i++) {
                insertSorted(out, make(edt[i], edtLocal[i], sdtLocal[i], sign[i], routeId));
            }
        }
        return out;
    }

    // The first number stored under "key", or null.
    function numberOf(text as String, key as String) as Number? {
        var needle = "\"" + key + "\":";
        var at = text.find(needle);
        if (at == null) {
            return null;
        }
        var rest = text.substring(at + needle.length(), text.length()) as String;
        var end = rest.find(",");
        return end == null ? null : (rest.substring(0, end) as String).toNumber();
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
