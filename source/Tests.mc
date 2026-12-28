import Toybox.Lang;
import Toybox.Test;

(:test)
function readsLateBusFromJson(logger as Test.Logger) as Boolean {
    var dep = {
        "EDTLocalTime" => "2026-12-27T20:40:27", "SDTLocalTime" => "2026-12-27T20:39:00",
        "Trip" => { "InternetServiceDesc" => "1: Sample" }
    };
    var sooner = {
        "EDTLocalTime" => "2026-12-27T20:30:00", "SDTLocalTime" => "2026-12-27T20:30:00",
        "Trip" => { "InternetServiceDesc" => "10B: Sample" }
    };
    var list = Arrivals.fromJson([{ "RouteDirections" => [
        { "Departures" => [dep] }, { "Departures" => [] }, { "Departures" => [sooner] }
    ] }]);
    Test.assert(list != null);
    var l = list as Array<Arrival>;
    Test.assertEqual(l.size(), 2);
    Test.assertEqual(l[0].route, "10B");
    Test.assertEqual(l[1].route, "1");
    Test.assertEqual(l[1].late, 87);
    Test.assertEqual(l[1].due - l[0].due, 627);
    return true;
}

(:test)
function readsSameThingFromText(logger as Test.Logger) as Boolean {
    var text = "[{\"RouteDirections\":[{\"Departures\":["
        + "{\"EDTLocalTime\":\"2026-12-28T00:01:00\",\"SDTLocalTime\":\"2026-12-27T23:59:00\",\"Trip\":{\"InternetServiceDesc\":\"1: Sample\"}},"
        + "{\"EDTLocalTime\":null,\"SDTLocalTime\":\"2026-12-27T23:59:00\",\"Trip\":{\"InternetServiceDesc\":\"1: Sample\"}}"
        + "]}]}]";
    var list = Arrivals.fromText(text);
    Test.assert(list != null);
    var l = list as Array<Arrival>;
    Test.assertEqual(l.size(), 1);
    Test.assertEqual(l[0].route, "1");
    Test.assertEqual(l[0].late, 120);
    return true;
}

(:test)
function rejectsOtherReplies(logger as Test.Logger) as Boolean {
    Test.assert(Arrivals.fromJson(null) == null);
    Test.assert(Arrivals.fromJson({}) == null);
    Test.assert(Arrivals.fromText("<html>") == null);
    return true;
}
