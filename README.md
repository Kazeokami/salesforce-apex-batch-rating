# Salesforce Apex — Account Rating Batch (Bulk Async)

A Batch Apex job that updates Account Ratings in bulk, processing records in chunks so it scales to large volumes. The transition is parameterized (passed at runtime), with a unit test at 100% coverage. A Salesforce developer portfolio piece demonstrating Batch Apex and how to test it.

Built and verified in a Trailhead Playground. Not connected to any production org.

## Problem

Some jobs are too big to run synchronously — updating thousands or millions of records would blow governor limits in one transaction. Batch Apex splits the work into chunks, each in its own transaction. The challenge is writing it correctly (the three-method interface, chunk-safe) and testing it, since async code doesn't run during a test by default.

## Solution

**Batch class (`AccountRatingBatch`):** implements `Database.Batchable`. `start` returns the records via a QueryLocator that streams them, `execute` runs on each chunk, and `finish` runs once at the end. It's **parameterized** — a constructor takes `fromRating` and `toRating`, so the same class runs any rating transition without code edits (e.g. `new AccountRatingBatch('Cold', 'Warm')`).

**Unit test (`AccountRatingBatchTest`):** runs the batch inside `Test.startTest()/Test.stopTest()`. `stopTest()` forces the batch to finish so the test can assert the result. 100% coverage across all three methods.

## Tech stack

Apex (Database.Batchable interface, test class), dynamic SOQL with a bind variable, the standard Account object, built in a Trailhead Playground via the Developer Console.

## Result

The unit test passes with zero failures and 100% code coverage on the Batch class, past the 75% deployment threshold.

![100% code coverage in the Developer Console](docs/test-coverage.png)

## Repository structure

Files live under `force-app/main/default/classes/`: `AccountRatingBatch.cls` (the job) and `AccountRatingBatchTest.cls` (its test), each with a `.cls-meta.xml` so it deploys via SFDX.

## What I learned

Batch Apex finally made "how do you handle millions of records?" make sense. The key is it doesn't load everything at once — `start` returns a QueryLocator that *streams* the records, and the framework feeds them to `execute` in chunks (200 at a time by default). So whether it's 16 records or 16 million, the code is identical; each chunk runs in its own transaction with fresh limits.

Things that clicked by experimenting:

- **The `start` query is the gatekeeper** — the batch only touches records that query returns. When I'd already changed them all, a re-run did nothing, because the query found nothing. That's my first check now when a batch "doesn't work."
- **Batch size controls chunking** — running it at size 1 vs 200 and watching how many times `execute` fired made chunking real, not just a definition.
- **Parameterizing it** — I gave the class a constructor (`fromRating`, `toRating`) so the transition is data I pass at runtime, no code edits. A batch is instantiated, so unlike a static helper it can hold that state.
- **Testing async** — same trick as the Queueable: run it inside `Test.startTest()/stopTest()` so `stopTest()` forces it to finish before I assert.