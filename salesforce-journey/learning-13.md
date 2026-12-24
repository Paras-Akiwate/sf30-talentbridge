# Day 13 – Apex Testing & Code Coverage

## What I Learned

Today, I learned how to test Salesforce Apex code using an Apex test class.

I created `ApplicationTriggerTest` to test the functionality of my `ApplicationTrigger` and `ApplicationTriggerHandler`.

### Key Concepts

- **@IsTest:** Used to define test classes and methods.
- **@TestSetup:** Creates common test data that can be reused by multiple test methods.
- **Test.startTest() and Test.stopTest():** Used to isolate the code being tested and reset governor limit context.
- **System Assertions:** Used to verify whether the actual results match the expected results.
- **Code Coverage:** Measures how much Apex code is executed by tests. Salesforce requires at least 75% Apex code coverage for deployment.

## Tests Performed

I created three test methods:

1. **blocksASecondApplicationForTheSameJob()** – Verified that duplicate applications are blocked.
2. **hiringClosesTheJob()** – Tested whether a job automatically closes when an application moves to Hired.
3. **handles200ApplicationsAtOnce()** – Tested bulk processing by inserting 200 candidates and their applications in one transaction.

## Code Coverage Results

- ApplicationTrigger: **100%**
- ApplicationTriggerHandler: **94%**

Both components achieved more than the required 75% code coverage.

## What I Learned Today

I understood why Apex testing is important before deploying code. I also learned how to test bulk operations and verify business logic using assertions.

**Day 13 completed – PermiesIntelli Salesforce 30-Day Challenge.**

#PermiesIntelliSF30
