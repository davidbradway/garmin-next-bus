import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

class ArrivalsView extends WatchUi.View {
    private const REFRESH_S = 30;
    private const STALE_S = 120;

    private var _timer as Timer.Timer = new Timer.Timer();
    private var _arrivals as Array<Arrival>?;
    private var _error as String?;
    private var _loadedAt as Number = 0;
    private var _askedAt as Number = 0;
    private var _busy as Boolean = false;
    private var _askedId as Number = 0;
    private var _asText as Boolean = false;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        _timer.start(method(:onTick), 5000, true);
        reload();
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        if (Time.now().value() - _askedAt >= REFRESH_S) {
            fetch();
        }
        WatchUi.requestUpdate();
    }

    // Forget what's on screen and load the current stop.
    function reload() as Void {
        _arrivals = null;
        _error = null;
        fetch();
        WatchUi.requestUpdate();
    }

    private function currentId() as Number {
        var stops = StopStore.all();
        return stops.size() == 0 ? 0 : (stops[StopStore.current] as Array)[0] as Number;
    }

    private function fetch() as Void {
        var id = currentId();
        if (_busy || id == 0) {
            return;
        }
        _busy = true;
        _askedId = id;
        _askedAt = Time.now().value();
        Api.get("StopDepartures/Get/" + id, _asText, method(:onData));
    }

    function onData(code as Number, data) as Void {
        _busy = false;
        if (_askedId != currentId()) {
            // The wearer switched stops while this was loading.
            fetch();
            return;
        }
        if (code == 200) {
            var list = (data instanceof String) ? Arrivals.fromText(data) : Arrivals.fromJson(data);
            if (list == null) {
                _error = "Unexpected\nreply";
            } else {
                _arrivals = list;
                _error = null;
                _loadedAt = Time.now().value();
            }
        } else if (code == -400 && !_asText) {
            _asText = true;
            fetch();
            return;
        } else {
            _error = Api.explain(code);
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var compact = InstinctLayout.enabled();
        var w = compact ? InstinctLayout.mainWidth(dc) : dc.getWidth();
        var h = dc.getHeight();
        var stops = StopStore.all();
        if (stops.size() == 0) {
            message(dc, compact ? "Durham Bus Times\n\nPress GPS to add a stop"
                : "Durham\nBus Times\n\nPress START\nto add a stop", w, compact);
            return;
        }

        var name = (stops[StopStore.current] as Array)[1] as String;
        var small = Graphics.FONT_XTINY;
        var sh = dc.getFontHeight(small);
        var top = drawStopName(dc, name, w, sh, compact);

        var foot = (h * 0.89).toNumber();
        dc.setColor(compact ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        if (stops.size() > 1) {
            dc.drawText(w / 2, foot, small, (StopStore.current + 1) + "/" + stops.size(),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        var list = _arrivals;
        if (list == null || Time.now().value() - _loadedAt > STALE_S) {
            message(dc, _error != null ? _error as String : "Loading...", w, compact);
            return;
        }

        var rowH = (foot - sh / 2 - top) / 3;
        var now = Time.now().value();
        var shown = 0;
        for (var i = 0; i < list.size() && shown < 3; i++) {
            if (list[i].due < now - 30) {
                continue;
            }
            row(dc, list[i], now, top + rowH * shown + rowH / 2, w, compact);
            shown++;
        }
        if (shown == 0) {
            message(dc, "No more buses\nlisted", w, compact);
        }
    }

    private function drawStopName(dc as Graphics.Dc, name as String, w as Number, sh as Number,
            compact as Boolean) as Number {
        var line1 = name;
        var line2 = "";
        var at = name.find(" at ");
        if (at != null) {
            line1 = name.substring(0, at) as String;
            line2 = name.substring(at + 1, name.length()) as String;
        }
        var small = Graphics.FONT_XTINY;
        var y = (dc.getHeight() * 0.09).toNumber();
        var top = y + sh * 2 + 4;
        if (!compact) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, y, small, fit(dc, line1, small, w * 0.62), Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, y + sh, small, fit(dc, line2, small, w * 0.80), Graphics.TEXT_JUSTIFY_CENTER);
            return top;
        }

        var sub = InstinctLayout.subscreen();
        var left = w * 0.12;
        var right = sub != null && sub.x != null ? (sub.x as Number) - 4 : w * 0.88;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y, small, fit(dc, line1, small, right - left), Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(left, y + sh, small, fit(dc, line2, small, right - left), Graphics.TEXT_JUSTIFY_LEFT);
        if (sub != null && sub.y != null) {
            var belowSubscreen = (sub.y as Number) + sub.height + 2;
            return belowSubscreen > top ? belowSubscreen : top;
        }
        return top;
    }

    private function row(dc as Graphics.Dc, a as Arrival, now as Number, y as Number,
            w as Number, compact as Boolean) as Void {
        var vc = Graphics.TEXT_JUSTIFY_VCENTER;
        var big = compact ? Graphics.FONT_TINY : Graphics.FONT_SMALL;
        var mins = (a.due - now) / 60;
        var eta = mins <= 0 ? "Due" : mins + " min";
        var left = w * 0.12;
        var right = w * 0.88;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y, big, a.route, Graphics.TEXT_JUSTIFY_LEFT | vc);
        dc.drawText(right, y, big, eta, Graphics.TEXT_JUSTIFY_RIGHT | vc);

        var note = "on time";
        var color = Graphics.COLOR_GREEN;
        if (a.late >= 60) {
            note = (a.late / 60) + " late";
            color = Graphics.COLOR_ORANGE;
        } else if (a.late <= -60) {
            note = (-a.late / 60) + " early";
            color = Graphics.COLOR_BLUE;
        } else if (a.late == 0) {
            // Exactly the timetable: the feed may have no live estimate yet.
            note = "sched";
            color = Graphics.COLOR_LT_GRAY;
        }
        var small = Graphics.FONT_XTINY;
        var center = w * 0.43;
        if (compact) {
            var noteLeft = left + dc.getTextWidthInPixels(a.route, big) + 3;
            var noteRight = right - dc.getTextWidthInPixels(eta, big) - 3;
            var noteWidth = noteRight - noteLeft;
            if (dc.getTextWidthInPixels(note, small) > noteWidth) {
                var minutes = a.late.abs() / 60;
                if (minutes > 0) {
                    note = (a.late > 0 ? "+" : "-") + minutes;
                } else if (a.late != 0) {
                    note = "OK";
                }
                if (dc.getTextWidthInPixels(note, small) > noteWidth) {
                    return;
                }
            }
            center = (noteLeft + noteRight) / 2;
            color = Graphics.COLOR_WHITE;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(center, y, small, note, Graphics.TEXT_JUSTIFY_CENTER | vc);
    }

    private function message(dc as Graphics.Dc, text as String, w as Number, compact as Boolean) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var font = compact ? Graphics.FONT_XTINY : Graphics.FONT_SMALL;
        dc.drawText(w / 2, dc.getHeight() * (compact ? 0.61 : 0.56), font, text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function fit(dc as Graphics.Dc, text as String, font as Graphics.FontDefinition, max as Numeric) as String {
        if (dc.getTextWidthInPixels(text, font) <= max) {
            return text;
        }
        var t = text;
        while (t.length() > 1 && dc.getTextWidthInPixels(t + "...", font) > max) {
            t = t.substring(0, t.length() - 1) as String;
        }
        return t + "...";
    }
}

class ArrivalsDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ArrivalsView;

    function initialize(view as ArrivalsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        StopStore.step(1);
        _view.reload();
        return true;
    }

    function onPreviousPage() as Boolean {
        StopStore.step(-1);
        _view.reload();
        return true;
    }

    function onMenu() as Boolean {
        return onSelect();
    }

    function onSelect() as Boolean {
        if (StopStore.all().size() == 0) {
            openStopEntry(false);
            return true;
        }
        var menu = new WatchUi.Menu2({ :title => "Durham Bus Times" });
        menu.addItem(new WatchUi.MenuItem("Add stop", null, "add", null));
        menu.addItem(new WatchUi.MenuItem("Remove this stop", null, "remove", null));
        WatchUi.pushView(menu, new StopMenuDelegate(), WatchUi.SLIDE_LEFT);
        return true;
    }
}

class StopMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if ("add".equals(item.getId())) {
            openStopEntry(true);
        } else {
            StopStore.removeCurrent();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
