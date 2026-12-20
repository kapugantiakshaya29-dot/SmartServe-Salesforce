public with sharing class CaseSlaEscalationScheduler
    implements Schedulable {

    public void execute(SchedulableContext context) {

        Database.executeBatch(
            new CaseSlaEscalationBatch(),
            200
        );
    }
}