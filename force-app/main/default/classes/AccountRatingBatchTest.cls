@isTest
private class AccountRatingBatchTest {

    @isTest
    static void batchMovesColdToWarm() {
        List<Account> testAccounts = new List<Account>{
            new Account(Name = 'Batch Test 1', Rating = 'Cold'),
            new Account(Name = 'Batch Test 2', Rating = 'Cold')
        };
        insert testAccounts;

        Test.startTest();
        Database.executeBatch(new AccountRatingBatch('Cold', 'Warm'), 200);
        Test.stopTest();

        List<Account> updated = [SELECT Id, Rating FROM Account WHERE Id IN :testAccounts];
        for (Account a : updated) {
            Assert.areEqual('Warm', a.Rating, 'Batch should have moved Cold accounts to Warm');
        }
    }
}