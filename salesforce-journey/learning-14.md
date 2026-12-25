# Day 14 – Break-Fix Lab: The Bulk Hire

## What I Learned

Today, I worked on a real-world Salesforce debugging scenario as part of the PermiesIntelli Salesforce 30-Day Challenge.

The task was to identify and fix a bulk-processing issue in an Apex trigger.

## Incident: Too Many SOQL Queries

A teammate simplified the `closeFilledJobs()` method by placing a SOQL query and DML update inside a loop.

When I updated 150 applications to Hired together, Salesforce threw this error:

`System.LimitException: Too many SOQL queries: 101`

## Root Cause

I identified two problems in the teammate's implementation:

1. SOQL query inside the loop.
2. DML update inside the loop.

These operations caused inefficient database usage and exceeded Salesforce governor limits.

## Fix Implemented

I restored the bulk-safe implementation in `ApplicationTriggerHandler`.

- Collected Job Opening IDs using a `Set<Id>`.
- Prepared job updates using a `List<Job_Opening__c>`.
- Performed one bulk DML update outside the loop.
- Processed only applications newly moved to Hired.

## Regression Testing

I added a new test method:

`hiring150AtOnceClosesTheJob()`

This test creates 150 candidates and applications, updates all 150 applications to Hired in one transaction, and verifies that the related job is Closed.

### Test Results

- `blocksASecondApplicationForTheSameJob()` – Passed
- `hiringClosesTheJob()` – Passed
- `handles200ApplicationsAtOnce()` – Passed
- `hiring150AtOnceClosesTheJob()` – Passed

## Biggest Learning

Apex code that works for one record may fail when processing many records. Bulkification and regression testing are essential for reliable Salesforce development.

**Day 14 completed – PermiesIntelli Salesforce 30-Day Challenge.**

#PermiesIntelliSF30
