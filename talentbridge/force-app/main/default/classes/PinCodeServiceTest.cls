@IsTest
private class PinCodeServiceTest {

    private class Mock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest req) {

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);

            res.setBody(
                '[{"Status":"Success","PostOffice":' +
                '[{"District":"Hyderabad","State":"Telangana"}]}]'
            );

            return res;
        }
    }
    
    private class EmptyMock implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        res.setBody(
            '[{"Status":"Success","PostOffice":null}]'
        );
        return res;
    }
}

    @IsTest
    static void returnsCityAndState() {

        Test.setMock(HttpCalloutMock.class, new Mock());

        Map<String, String> place =
            PinCodeService.lookup('500081');

        Assert.areEqual('Hyderabad', place.get('city'));
        Assert.areEqual('Telangana', place.get('state'));
    }
    
    @IsTest
static void throwsExceptionForUnknownPin() {
    Test.setMock(HttpCalloutMock.class, new EmptyMock());

    try {
        PinCodeService.lookup('000000');
        System.assert(false, 'Expected PinCodeException.');
    } catch (PinCodeService.PinCodeException e) {
        System.assert(
            e.getMessage().contains('Unknown PIN code'),
            'Expected an unknown PIN code error.'
        );
    }
}
    
}