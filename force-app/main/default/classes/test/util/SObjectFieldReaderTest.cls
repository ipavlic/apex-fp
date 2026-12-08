@IsTest(IsParallel=true)
private class SObjectFieldReaderTest {
	@IsTest
	private static void testResolving() {
		Account acc = new Account(Name = 'Test');
		Opportunity opp = new Opportunity(AccountId = acc.Id, Name = 'Opportunity', StageName = 'Prospecting', CloseDate = Date.today().addDays(7));
		opp.Account = acc;

		Object value = new SObjectFieldReader().read(opp, 'Account.Name');
		System.Assert.areEqual('Test', value);
	}

	@IsTest
	private static void testBlankRelationException() {
		try {
			new SObjectFieldReader().read(new Opportunity(), '');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('is blank'));
		}
	}

	@IsTest
	private static void invalidFieldThrowsAnException() {
		try {
			new SObjectFieldReader().read(new Opportunity(), '!');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
	}

	@IsTest
	private static void nullRelatedRecordThrowsAnException() {
		Account a = null;
		Opportunity opp = new Opportunity();
		opp.Account = a;
		try {
			new SObjectFieldReader().read(opp, 'Account.Name');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
	}

	@IsTest
	private static void invalidObjectThrowsAnException() {
		Opportunity opp = new Opportunity();
		try {
			new SObjectFieldReader().read(opp, '!.Amount');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
	}

	@IsTest
	private static void nullRecordThrowsAnException() {
		try {
			new SObjectFieldReader().read(null, 'Amount');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	@IsTest
	private static void compiledPathIsReusableAcrossRecords() {
		SObjectFieldReader.FieldPath path = SObjectFieldReader.path('Account.Name');
		System.Assert.areEqual('first', path.read(new Opportunity(Account = new Account(Name = 'first'))));
		System.Assert.areEqual('second', path.read(new Opportunity(Account = new Account(Name = 'second'))));
	}

	@IsTest
	private static void compiledPathsAreCached() {
		System.Assert.isTrue(SObjectFieldReader.path('Name') === SObjectFieldReader.path('Name'), 'Same path should return the cached instance');
	}

	@IsTest
	private static void singleFieldPathReadsField() {
		System.Assert.areEqual(100, SObjectFieldReader.path('Amount').read(new Opportunity(Amount = 100)));
	}

	@IsTest
	private static void compilingInvalidPathsDoesNotThrowUntilRead() {
		SObjectFieldReader.FieldPath blank = SObjectFieldReader.path('');
		SObjectFieldReader.FieldPath dots = SObjectFieldReader.path('..');
		try {
			blank.read(new Opportunity());
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('is blank'));
		}
		try {
			dots.read(new Opportunity());
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
	}

	@IsTest
	private static void nullRecordIsReportedBeforeBlankRelation() {
		try {
			new SObjectFieldReader().read(null, '');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}
}
