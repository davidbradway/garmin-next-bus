import Toybox.Communications;
import Toybox.Lang;

module Api {
    const BASE = "https://godurham.rideralerts.com/InfoPoint/rest/";

    function get(path as String, asText as Boolean, callback) as Void {
        Communications.makeWebRequest(BASE + path, null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => { "Accept" => "application/json" },
            :responseType => asText
                ? Communications.HTTP_RESPONSE_CONTENT_TYPE_TEXT_PLAIN
                : Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, callback);
    }

    function explain(code as Number) as String {
        if (code == Communications.BLE_CONNECTION_UNAVAILABLE) {
            return "Phone not\nconnected";
        }
        if (code == Communications.BLE_HOST_TIMEOUT || code == Communications.NETWORK_REQUEST_TIMED_OUT) {
            return "Timed out";
        }
        return "Can't load\n(error " + code + ")";
    }
}
