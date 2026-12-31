import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

function openStopEntry(replaceMenu as Boolean) as Void {
    var view = new StopEntryView();
    var delegate = new StopEntryDelegate(view);
    if (replaceMenu) {
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_LEFT);
    } else {
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_LEFT);
    }
}

module StopNumber {
    function value(digits as Array<Number>) as Number {
        var n = 0;
        for (var i = 0; i < digits.size(); i++) {
            n = n * 10 + digits[i];
        }
        return n;
    }

    // Same digits, cut short or filled with zeros to reach the new length.
    function resize(digits as Array<Number>, length as Number) as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < length; i++) {
            out.add(i < digits.size() ? digits[i] : 0);
        }
        return out;
    }
}

// UP/DOWN change a digit, START (GPS on Instinct) moves on, and BACK goes back.
// Nearly all stops have four digits. Holding UP switches to six and back.
class StopEntryView extends WatchUi.View {
    private var _digits as Array<Number> = [5, 0, 0, 0] as Array<Number>;
    private var _pos as Number = 0;
    private var _status as String = "";
    private var _busy as Boolean = false;
    private var _open as Boolean = true;

    function initialize() {
        View.initialize();
    }

    function change(delta as Number) as Void {
        if (!_busy) {
            _digits[_pos] = (_digits[_pos] + delta + 10) % 10;
            _status = "";
            WatchUi.requestUpdate();
        }
    }

    function next() as Void {
        if (_busy) {
            return;
        }
        if (_pos < _digits.size() - 1) {
            _pos++;
        } else {
            _busy = true;
            _status = "Checking...";
            Api.get("Stops/Get/" + number(), false, method(:onStop));
        }
        WatchUi.requestUpdate();
    }

    function toggleLength() as Void {
        if (_busy) {
            return;
        }
        _digits = StopNumber.resize(_digits, _digits.size() == 4 ? 6 : 4);
        if (_pos >= _digits.size()) {
            _pos = _digits.size() - 1;
        }
        _status = "";
        WatchUi.requestUpdate();
    }

    // False when there is nothing to go back to, so the screen should close.
    function back() as Boolean {
        if (_busy || _pos == 0) {
            _open = false;
            return false;
        }
        _pos--;
        _status = "";
        WatchUi.requestUpdate();
        return true;
    }

    private function number() as Number {
        return StopNumber.value(_digits);
    }

    function onStop(code as Number, data) as Void {
        if (!_open) {
            return;
        }
        _busy = false;
        if (code == 200 && data instanceof Dictionary && data["StopId"] == number()
                && data["Name"] instanceof String) {
            _open = false;
            StopStore.add(number(), data["Name"] as String);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        _status = code > 0 || code == -400 ? "Stop not found" : "No connection";
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var compact = InstinctLayout.enabled();
        var w = compact ? InstinctLayout.mainWidth(dc) : dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        if (compact) {
            dc.drawText(w * 0.12, h * 0.24, Graphics.FONT_TINY, "Stop ID",
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(w / 2, h * 0.24, Graphics.FONT_SMALL, "Stop number", c);
        }
        var n = _digits.size();
        var step = w * (n == 4 ? 0.18 : 0.14);
        var font = compact ? Graphics.FONT_NUMBER_MILD : Graphics.FONT_NUMBER_MEDIUM;
        if (dc.getTextWidthInPixels("0", font) > step * 0.9) {
            font = compact ? Graphics.FONT_SMALL : Graphics.FONT_NUMBER_MILD;
        }
        for (var i = 0; i < n; i++) {
            var color = i == _pos && !compact ? Graphics.COLOR_YELLOW : Graphics.COLOR_WHITE;
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            var x = w / 2 + step * (i - (n - 1) / 2.0);
            dc.drawText(x, h * 0.5, font, _digits[i].toString(), c);
            if (i == _pos) {
                dc.fillRectangle(x - step * 0.4, h * 0.66, step * 0.8, 4);
            }
        }
        dc.setColor(compact ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var select = compact ? "GPS" : "START";
        var hint = _status.length() > 0 ? _status : select + (_pos < n - 1 ? ": next" : ": save");
        dc.drawText(w / 2, h * 0.78, Graphics.FONT_XTINY, hint, c);
        if (!_busy) {
            dc.drawText(w / 2, h * 0.88, Graphics.FONT_XTINY, n == 4 ? "Hold UP: 6 digits" : "Hold UP: 4 digits", c);
        }
    }
}

class StopEntryDelegate extends WatchUi.BehaviorDelegate {
    private var _view as StopEntryView;

    function initialize(view as StopEntryView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onPreviousPage() as Boolean {
        _view.change(1);
        return true;
    }

    function onNextPage() as Boolean {
        _view.change(-1);
        return true;
    }

    // Holding UP is the menu button on five-button watches.
    function onMenu() as Boolean {
        _view.toggleLength();
        return true;
    }

    function onSelect() as Boolean {
        _view.next();
        return true;
    }

    function onBack() as Boolean {
        return _view.back();
    }
}
