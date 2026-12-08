@IsTest(IsParallel=true)
private class ModifySObjectTest {

	@IsTest
	private static void stringDefinedFieldIsUsed() {
		Opportunity opp = new Opportunity();
		new ModifySObject().setField('Amount', 1000).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
	}

	@IsTest
	private static void fieldTokenDefinedFieldIsUsed() {
		Opportunity opp = new Opportunity();
		new ModifySObject().setField(Opportunity.Amount, 1000).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
	}

	@IsTest
	private static void fieldTokenDefinedFieldAreUsed() {
		Opportunity opp = new Opportunity();
		new ModifySObject().setFields(new Map<SObjectField, Object>{
			Opportunity.Name => 'Test',
			Opportunity.Amount => 1000
		}).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
		System.Assert.areEqual('Test', opp.Name);
	}

	@IsTest
	private static void prototypeDefinedFieldsAreUsed() {
		Opportunity opp = new Opportunity();
		new ModifySObject().setFields(new Opportunity(Amount = 1000, Name = 'Test')).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
		System.Assert.areEqual('Test', opp.Name);
	}

	@IsTest
	private static void fieldsAreOverwritten() {
		Opportunity opp = new Opportunity(Amount = 1000);
		new ModifySObject().setFields(new Opportunity(Amount = 2000)).call(opp);
		System.Assert.areEqual(2000, opp.Amount);
	}

	@IsTest
	private static void exceptionIsThrownForNull() {
		try {
			new ModifySObject().setField(Opportunity.Amount, 100).call(null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Record is null', e.getMessage());
		}
	}

	@IsTest
	private static void modificationIsReusableAcrossRecords() {
		ModifySObject modify = new ModifySObject().setField(Opportunity.Amount, 1000);
		Opportunity first = new Opportunity();
		Opportunity second = new Opportunity();
		modify.call(first);
		modify.call(second);
		System.Assert.areEqual(1000, first.Amount);
		System.Assert.areEqual(1000, second.Amount);
	}

	@IsTest
	private static void fieldsSetAfterCallAreUsed() {
		ModifySObject modify = new ModifySObject().setField(Opportunity.Amount, 1000);
		modify.call(new Opportunity());
		modify.setField(Opportunity.Amount, 2000).setField(Opportunity.Name, 'Test');
		Opportunity opp = new Opportunity();
		modify.call(opp);
		System.Assert.areEqual(2000, opp.Amount);
		System.Assert.areEqual('Test', opp.Name);
	}

	@IsTest
	private static void prototypeWithRelatedRecordSetsRelationship() {
		Account account = new Account(Name = 'Parent');
		Contact contact = new Contact();
		new ModifySObject().setFields(new Contact(LastName = 'Doe', Account = account)).call(contact);
		System.Assert.areEqual('Doe', contact.LastName);
		System.Assert.areEqual('Parent', contact.Account.Name);
	}

	@IsTest
	private static void relatedRecordCanBeSetByName() {
		Contact contact = new Contact();
		new ModifySObject().setField('Account', new Account(Name = 'Parent')).call(contact);
		System.Assert.areEqual('Parent', contact.Account.Name);
	}
}
