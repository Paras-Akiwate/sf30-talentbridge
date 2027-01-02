public with sharing class PinCodeService {

    public class PinCodeException extends Exception {}

    public static Map<String, String> lookup(String pinCode) {

        HttpRequest req = new HttpRequest();

        req.setEndpoint('https://api.postalpincode.in/pincode/'
            + EncodingUtil.urlEncode(pinCode, 'UTF-8'));

        req.setMethod('GET');
        req.setTimeout(10000);

        HttpResponse res = new Http().send(req);

        if (res.getStatusCode() != 200) {
            throw new PinCodeException(
                'PIN service returned ' + res.getStatusCode()
            );
        }

        List<Object> body =
            (List<Object>) JSON.deserializeUntyped(res.getBody());

        Map<String, Object> first =
            (Map<String, Object>) body[0];

        List<Object> offices =
            (List<Object>) first.get('PostOffice');

        if (offices == null || offices.isEmpty()) {
            throw new PinCodeException(
                'Unknown PIN code: ' + pinCode
            );
        }

        Map<String, Object> office =
            (Map<String, Object>) offices[0];

        return new Map<String, String>{
            'city' => (String) office.get('District'),
            'state' => (String) office.get('State')
        };
    }
}