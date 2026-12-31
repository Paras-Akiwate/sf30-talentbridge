# Day 20 — HTTP Callouts, JSON Parsing & Testing with Mock

## 1. Today's Objective

The goal was to connect Salesforce with an external API, retrieve location details using an Indian PIN code, update Candidate records, and test the integration without depending on the real API.

## 2. Fields Created on Candidate

Created three custom fields on `Candidate__c`:

| Field Label | API Name | Data Type |
|---|---|---|
| PIN Code | `PIN_Code__c` | Text(6) |
| City | `City__c` | Text(80) |
| State | `State__c` | Text(80) |

These fields store location details retrieved from the India Post PIN code API.

## 3. Remote Site Settings

Created a Remote Site Setting:

- **Name:** PostalPinCode
- **URL:** `https://api.postalpincode.in`
- **Active:** Checked

**Purpose:** Salesforce blocks HTTP callouts to external websites unless the destination is authorized. Remote Site Settings allow Salesforce to access the specified endpoint.

## 4. Created PinCodeService Apex Class

Created an Apex class named `PinCodeService`.

Main responsibilities:

1. Accept a PIN code.
2. Send an HTTP GET request to the India Post API.
3. Check the HTTP response status.
4. Parse the JSON response.
5. Extract District and State.
6. Return the location details.
7. Throw a custom exception if the response is unsuccessful or no post office is found.

### Important concepts

- `HttpRequest` — Creates an HTTP request.
- `Http` — Sends the request.
- `HttpResponse` — Receives the API response.
- `JSON.deserializeUntyped()` — Converts JSON into Apex objects.
- `EncodingUtil.urlEncode()` — Encodes the PIN code for the URL.
- `setTimeout(10000)` — Sets the request timeout to 10 seconds.
- `PinCodeException` — Custom exception for PIN lookup errors.

### Actual API endpoint

`https://api.postalpincode.in/pincode/500081`

## 5. Tested the Real API

Executed this code using Developer Console → Execute Anonymous:

```java
System.debug(PinCodeService.lookup('500081'));
```

### Actual response

```text
{city=Hyderabad, state=Telangana}
```

This confirmed that Salesforce successfully connected to the external API and retrieved the location details.

## 6. Updated a Candidate Record

Selected the existing Candidate:

- **Name:** Arjun Reddy
- **PIN Code:** 500081

Executed the following code:

```java
Map<String, String> place =
    PinCodeService.lookup('500081');

Candidate__c candidate = [
    SELECT Id, Name, PIN_Code__c, City__c, State__c
    FROM Candidate__c
    WHERE Id = 'a01g700001XhEc7AAF'
];

candidate.PIN_Code__c = '500081';
candidate.City__c = place.get('city');
candidate.State__c = place.get('state');

update candidate;

System.debug('Updated Candidate: ' + candidate);
```

### Verified result

| Field | Value |
|---|---|
| Candidate | Arjun Reddy |
| PIN Code | 500081 |
| City | Hyderabad |
| State | Telangana |

**Important learning:** Perform the HTTP callout before DML operations in the same transaction. This avoids the Salesforce error related to uncommitted work pending.

## 7. Created PinCodeServiceTest

Created an Apex test class named `PinCodeServiceTest`.

### Why do we need HttpCalloutMock?

Apex tests cannot depend on real external API responses. `HttpCalloutMock` provides a fake HTTP response so that we can test our callout logic without making an actual external request.

### Successful response test

Created a mock response containing:

```json
[
  {
    "Status": "Success",
    "PostOffice": [
      {
        "District": "Hyderabad",
        "State": "Telangana"
      }
    ]
  }
]
```

Test method:

`returnsCityAndState()`

It verifies that the service returns:

- City: Hyderabad
- State: Telangana

### Bonus: Unknown PIN code test

Created another mock class named `EmptyMock`.

It returns:

```json
[
  {
    "Status": "Success",
    "PostOffice": null
  }
]
```

Test method:

`throwsExceptionForUnknownPin()`

It verifies that the service throws `PinCodeException` when no post office is available.

## 8. Test Results

Both test methods passed successfully.

| Test Method | Expected Result | Actual Result |
|---|---|---|
| `returnsCityAndState()` | Returns Hyderabad and Telangana | Pass |
| `throwsExceptionForUnknownPin()` | Throws PinCodeException | Pass |

## 9. Bonus Theory — Named Credentials vs Remote Site Settings

| Remote Site Settings | Named Credentials |
|---|---|
| Authorizes an external endpoint. | Manages an endpoint and authentication configuration. |
| Does not store API credentials. | Supports secure authentication management. |
| Useful for basic callouts. | Recommended for authenticated integrations. |

**My learning:** Named Credentials make external integrations easier to manage securely, especially when APIs require authentication.

## 10. Challenges Faced

- Understanding how Salesforce communicates with external APIs.
- Understanding how JSON responses are converted into Apex objects.
- Extracting the correct fields from nested JSON data.
- Understanding why the callout should happen before DML.
- Learning how to test HTTP callouts without using a real API.
- Handling an unknown PIN code using a custom exception.

## 11. Key Takeaways

Today I learned that Salesforce is not limited to working with data inside its own organization.

Using HTTP callouts, Salesforce can communicate with external services, retrieve information, process JSON responses, and update its records.

I also learned that `HttpCalloutMock` is important for writing reliable tests for external integrations.

## 12. Screenshot Checklist

- [ ] `Day20_01_PIN_Code_Field.png`
- [ ] `Day20_02_City_Field.png`
- [ ] `Day20_03_State_Field.png`
- [ ] `Day20_04_Remote_Site_Settings.png`
- [ ] `Day20_05_PinCodeService_Class.png`
- [ ] `Day20_06_Real_API_Response.png`
- [ ] `Day20_07_Candidate_API_Update.png`
- [ ] `Day20_08_Candidate_Updated_Fields.png`
- [ ] `Day20_09_PinCodeServiceTest_Class.png`
- [ ] `Day20_10_PinCodeServiceTest_Passed.png`
- [ ] `Day20_11_Empty_PostOffice_Mock_Test.png`
- [ ] `Day20_12_All_PinCode_Tests_Passed.png`

## 13. Final Status

**Day 20 completed successfully.**

- Real API integration tested.
- Candidate record updated successfully.
- Successful response test passed.
- Unknown PIN code bonus test passed.
- Named Credentials and Remote Site Settings understood.

**Next: Day 21 — Continue the Salesforce 30-Day Challenge.**
