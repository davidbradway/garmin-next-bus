import Toybox.Lang;
import Toybox.Test;

(:test)
function readsLateBusFromJson(logger as Test.Logger) as Boolean {
    var dep = {
        "EDT" => "/Date(1798422027000-0500)/",
        "EDTLocalTime" => "2026-12-27T20:40:27", "SDTLocalTime" => "2026-12-27T20:39:00",
        "Trip" => { "InternetServiceDesc" => "1: Sample" }
    };
    var sooner = {
        "EDT" => "/Date(1798421400000-0500)/",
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
    Test.assertEqual(l[0].due, 1798421400);
    Test.assertEqual(l[1].due, 1798422027);
    return true;
}

(:test)
function readsSameThingFromText(logger as Test.Logger) as Boolean {
    var text = "[{\"RouteDirections\":[{\"Departures\":["
        + "{\"EDT\":\"\\/Date(1798434060000-0500)\\/\",\"EDTLocalTime\":\"2026-12-28T00:01:00\",\"SDTLocalTime\":\"2026-12-27T23:59:00\",\"Trip\":{\"InternetServiceDesc\":\"1: Sample\"}},"
        + "{\"EDT\":null,\"EDTLocalTime\":null,\"SDTLocalTime\":\"2026-12-27T23:59:00\",\"Trip\":{\"InternetServiceDesc\":\"1: Sample\"}}"
        + "]}]}]";
    var list = Arrivals.fromText(text);
    Test.assert(list != null);
    var l = list as Array<Arrival>;
    Test.assertEqual(l.size(), 1);
    Test.assertEqual(l[0].route, "1");
    Test.assertEqual(l[0].due, 1798434060);
    Test.assertEqual(l[0].late, 120);
    return true;
}

(:test)
function rejectsOtherReplies(logger as Test.Logger) as Boolean {
    Test.assert(Arrivals.fromJson(null) == null);
    Test.assert(Arrivals.fromJson({}) == null);
    Test.assert(Arrivals.fromText("<html>") == null);
    Test.assert(Arrivals.epoch("/Date()/") == null);
    return true;
}

(:test)
function usesRouteIdWhenSignHasNoNumber(logger as Test.Logger) as Boolean {
    var list = Arrivals.fromJson([{ "RouteDirections" => [{ "RouteId" => 7, "Departures" => [{
        "EDT" => "/Date(1798421400000-0500)/",
        "EDTLocalTime" => "2026-12-27T20:30:00", "SDTLocalTime" => "2026-12-27T20:30:00",
        "Trip" => { "InternetServiceDesc" => "Sample HS" }
    }] }] }]);
    Test.assert(list != null);
    Test.assertEqual((list as Array<Arrival>)[0].route, "7");

    var dep = "{\"EDT\":\"\\/Date(1798421400000-0500)\\/\",\"EDTLocalTime\":\"2026-12-27T20:30:00\","
        + "\"SDTLocalTime\":\"2026-12-27T20:30:00\",\"Trip\":{\"InternetServiceDesc\":\"Sample HS\"}}";
    list = Arrivals.fromText("[{\"RouteDirections\":["
        + "{\"Departures\":[" + dep + "],\"RouteId\":7,\"RouteRecordId\":1},"
        + "{\"Departures\":[" + dep + "],\"RouteId\":12,\"RouteRecordId\":2}]}]");
    Test.assert(list != null);
    var l = list as Array<Arrival>;
    Test.assertEqual(l.size(), 2);
    Test.assertEqual(l[0].route, "7");
    Test.assertEqual(l[1].route, "12");
    Test.assertEqual(Arrivals.routeLabel("Sample HS", 1012), "Sampl");
    Test.assertEqual(Arrivals.routeLabel("10B: Sample", 1012), "10B");
    return true;
}

(:test)
function readsFourAndSixDigitStops(logger as Test.Logger) as Boolean {
    var four = [1, 2, 3, 4] as Array<Number>;
    Test.assertEqual(StopNumber.value(four), 1234);
    var six = StopNumber.resize(four, 6);
    Test.assertEqual(StopNumber.value(six), 123400);
    six[5] = 9;
    Test.assertEqual(StopNumber.value(six), 123409);
    Test.assertEqual(StopNumber.value(StopNumber.resize(six, 4)), 1234);
    return true;
}
