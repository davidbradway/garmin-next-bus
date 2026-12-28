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

// Four-digit stop number: UP/DOWN change a digit, START moves on, BACK goes back.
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
        if (_pos < 3) {
            _pos++;
        } else {
            _busy = true;
            _status = "Checking...";
            Api.get("Stops/Get/" + number(), false, method(:onStop));
        }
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
        return _digits[0] * 1000 + _digits[1] * 100 + _digits[2] * 10 + _digits[3];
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
        var w = dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.drawText(w / 2, h * 0.24, Graphics.FONT_SMALL, "Stop number", c);
        for (var i = 0; i < 4; i++) {
            dc.setColor(i == _pos ? Graphics.COLOR_YELLOW : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            var x = w * (0.23 + 0.18 * i);
            dc.drawText(x, h * 0.5, Graphics.FONT_NUMBER_MEDIUM, _digits[i].toString(), c);
            if (i == _pos) {
                dc.fillRectangle(x - w * 0.07, h * 0.66, w * 0.14, 4);
            }
        }
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var hint = _status.length() > 0 ? _status : (_pos < 3 ? "START: next" : "START: save");
        dc.drawText(w / 2, h * 0.8, Graphics.FONT_XTINY, hint, c);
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

    function onSelect() as Boolean {
        _view.next();
        return true;
    }

    function onBack() as Boolean {
        return _view.back();
    }
}
