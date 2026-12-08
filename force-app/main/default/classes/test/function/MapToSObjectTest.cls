@IsTest(IsParallel=true)
private class MapToSObjectTest {
	
	@IsTest
	private static void testSetFieldWithFieldValue() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new MapToSObject(Task.SObjectType).setField(Task.Subject, 'Test').call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}
	@IsTest
	private static void testSetFieldWithRelationValue() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new MapToSObject(Task.SObjectType).setField('Subject', 'Test').call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}

	@IsTest
	private static void testSetFieldsWithFieldValues() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new MapToSObject(Task.SObjectType).setFields(new Map<Schema.SObjectField, Object>{
				Task.Subject => 'Test'
		}).call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}

	@IsTest
	private static void testSetFieldsWithPrototype() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new MapToSObject(Task.SObjectType).setFields(new Task(Subject = 'Test')).call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}

	@IsTest
	private static void testMapFieldWithField() {
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		Opportunity opp = new Opportunity(Id = oppId);
		Task task = (Task) new MapToSObject(Task.SObjectType).mapField(Task.WhatId, Opportunity.Id).call(opp);
		System.Assert.areEqual(oppId, task.WhatId);
	}

	@IsTest
	private static void testMapFieldWithRelation() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Opportunity opp = new Opportunity(Account = new Account(Id = accountId));
		Task task = (Task) new MapToSObject(Task.SObjectType).mapField(Task.WhatId, 'Account.Id').call(opp);
		System.Assert.areEqual(accountId, task.WhatId);
	}

	@IsTest
	private static void testMapFieldNameWithRelation() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Opportunity opp = new Opportunity(Account = new Account(Id = accountId));
		Task task = (Task) new MapToSObject(Task.SObjectType).mapField('WhatId', 'Account.Id').call(opp);
		System.Assert.areEqual(accountId, task.WhatId);
	}

	@IsTest
	private static void testMapFieldsWithFields() {
		Opportunity opp = new Opportunity(Description = 'Test', Amount = 500);
		Account account = (Account) new MapToSObject(Account.SObjectType).mapFields(new Map<Schema.SObjectfield, Schema.SObjectField>{
			Account.Description => Opportunity.Description,
			Account.AnnualRevenue => Opportunity.Amount
		}).call(opp);
		System.Assert.areEqual(account.Description, opp.Description);
		System.Assert.areEqual(account.AnnualRevenue, opp.Amount);
	}

	@IsTest
	private static void testMapFieldsWithRelations() {
		Opportunity opp = new Opportunity(Description = 'Test', Amount = 500);
		Account account = (Account) new MapToSObject(Account.SObjectType).mapFields(new Map<Schema.SObjectfield, String>{
				Account.Description => 'Description',
				Account.AnnualRevenue => 'Amount'
		}).call(opp);
		System.Assert.areEqual(account.Description, opp.Description);
		System.Assert.areEqual(account.AnnualRevenue, opp.Amount);
	}

	@IsTest
	private static void mappingIsReusableAcrossRecords() {
		MapToSObject mapTo = new MapToSObject(Task.SObjectType)
			.setField(Task.Subject, 'Follow up')
			.mapField(Task.Description, Opportunity.Name);
		Task first = (Task) mapTo.call(new Opportunity(Name = 'First'));
		Task second = (Task) mapTo.call(new Opportunity(Name = 'Second'));
		System.Assert.areEqual('Follow up', first.Subject);
		System.Assert.areEqual('First', first.Description);
		System.Assert.areEqual('Follow up', second.Subject);
		System.Assert.areEqual('Second', second.Description);
	}

	@IsTest
	private static void mappingsAddedAfterCallAreUsed() {
		MapToSObject mapTo = new MapToSObject(Task.SObjectType).setField(Task.Subject, 'Follow up');
		mapTo.call(new Opportunity(Name = 'First'));
		mapTo.mapField(Task.Description, Opportunity.Name).setField(Task.Subject, 'Call');
		Task task = (Task) mapTo.call(new Opportunity(Name = 'Second'));
		System.Assert.areEqual('Call', task.Subject);
		System.Assert.areEqual('Second', task.Description);
	}

	@IsTest
	private static void prototypeWithRelatedRecordSetsRelationship() {
		Account account = new Account(Name = 'Parent');
		Contact mapped = (Contact) new MapToSObject(Contact.SObjectType)
			.setFields(new Contact(LastName = 'Doe', Account = account))
			.mapField(Contact.Description, Opportunity.Name)
			.call(new Opportunity(Name = 'Opp'));
		System.Assert.areEqual('Doe', mapped.LastName);
		System.Assert.areEqual('Parent', mapped.Account.Name);
		System.Assert.areEqual('Opp', mapped.Description);
	}

	@IsTest
	private static void mappedRecordsAreIndependentCopies() {
		MapToSObject mapping = new MapToSObject(Task.SObjectType).setField(Task.Subject, 'Call');
		Task first = (Task) mapping.call(new Opportunity());
		first.Subject = 'Changed';
		Task second = (Task) mapping.call(new Opportunity());
		System.Assert.areEqual('Call', second.Subject);
		System.Assert.areNotEqual(first, second);
	}

	@IsTest
	private static void constantIdIsKept() {
		Id taskId = TestUtility.getFakeId(Task.SObjectType);
		Task task = (Task) new MapToSObject(Task.SObjectType).setFields(new Task(Id = taskId, Subject = 'Call')).call(new Opportunity());
		System.Assert.areEqual(taskId, task.Id);
		System.Assert.areEqual('Call', task.Subject);
	}

	@IsTest
	private static void nullConstantIsSet() {
		Task task = (Task) new MapToSObject(Task.SObjectType).setField(Task.Subject, null).call(new Opportunity());
		System.Assert.isTrue(task.isSet('Subject'));
		System.Assert.isNull(task.Subject);
	}

	@IsTest
	private static void constantsChangedAfterCallAreUsed() {
		MapToSObject mapping = new MapToSObject(Task.SObjectType).setField(Task.Subject, 'Call');
		mapping.call(new Opportunity());
		mapping.setField(Task.Subject, 'Email').setField(Task.Description, 'Follow up');
		Task task = (Task) mapping.call(new Opportunity());
		System.Assert.areEqual('Email', task.Subject);
		System.Assert.areEqual('Follow up', task.Description);
	}

	@IsTest
	private static void mappedValueOverridesConstant() {
		Task task = (Task) new MapToSObject(Task.SObjectType)
			.setField(Task.Description, 'Constant')
			.mapField(Task.Description, Opportunity.Name)
			.call(new Opportunity(Name = 'Mapped'));
		System.Assert.areEqual('Mapped', task.Description);
	}
}
