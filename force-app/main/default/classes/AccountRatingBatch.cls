public class AccountRatingBatch implements Database.Batchable<sObject> {

    private String fromRating;
    private String toRating;

    public AccountRatingBatch(String fromRating, String toRating) {
        this.fromRating = fromRating;
        this.toRating = toRating;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT Id, Rating FROM Account WHERE Rating = :fromRating'
        );
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {
        for (Account a : scope) {
            a.Rating = toRating;
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch finished: ' + fromRating + ' -> ' + toRating);
    }
}