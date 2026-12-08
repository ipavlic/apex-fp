@IsTest(IsParallel=true)
private class FnTest {

	// ---- SObjectNotNull ----

	@IsTest
	private static void nullSObjectReturnsFalse() {
		Assert.areEqual(false, new Fn.SObjectNotNull().call(null));
	}

	@IsTest
	private static void nonNullSObjectReturnsTrue() {
		Assert.areEqual(true, new Fn.SObjectNotNull().call(new Opportunity()));
	}

	// ---- Field paths (Fn.path, Fn.FieldPath) ----

	@IsTest
	private static void testResolving() {
		Account acc = new Account(Name = 'Test');
		Opportunity opp = new Opportunity(AccountId = acc.Id, Name = 'Opportunity', StageName = 'Prospecting', CloseDate = Date.today().addDays(7));
		opp.Account = acc;

		Object value = Fn.path('Account.Name').read(opp);
		System.Assert.areEqual('Test', value);
	}

	@IsTest
	private static void testBlankRelationException() {
		try {
			Fn.path('').read(new Opportunity());
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('is blank'));
		}
	}

	@IsTest
	private static void invalidFieldThrowsAnException() {
		try {
			Fn.path('!').read(new Opportunity());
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
			Fn.path('Account.Name').read(opp);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
	}

	@IsTest
	private static void invalidObjectThrowsAnException() {
		Opportunity opp = new Opportunity();
		try {
			Fn.path('!.Amount').read(opp);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
	}

	@IsTest
	private static void nullRecordThrowsAnException() {
		try {
			Fn.path('Amount').read(null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	@IsTest
	private static void compiledPathIsReusableAcrossRecords() {
		Fn.FieldPath path = Fn.path('Account.Name');
		System.Assert.areEqual('first', path.read(new Opportunity(Account = new Account(Name = 'first'))));
		System.Assert.areEqual('second', path.read(new Opportunity(Account = new Account(Name = 'second'))));
	}

	@IsTest
	private static void compiledPathsAreCached() {
		System.Assert.isTrue(Fn.path('Name') === Fn.path('Name'), 'Same path should return the cached instance');
	}

	@IsTest
	private static void singleFieldPathReadsField() {
		System.Assert.areEqual(100, Fn.path('Amount').read(new Opportunity(Amount = 100)));
	}

	@IsTest
	private static void compilingInvalidPathsDoesNotThrowUntilRead() {
		Fn.FieldPath blank = Fn.path('');
		Fn.FieldPath dots = Fn.path('..');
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
			Fn.path('').read(null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	// ---- Comparisons ----

	@IsTest
	private static void comparisonsOrderValues() {
		System.Assert.areEqual(0, Fn.compareBooleans(true, true));
		System.Assert.areEqual(-1, Fn.compareBooleans(false, true));
		System.Assert.areEqual(1, Fn.compareBooleans(true, false));
		Date today = Date.today();
		System.Assert.areEqual(-1, Fn.compareDates(today, today.addDays(1)));
		System.Assert.areEqual(0, Fn.compareDates(today, today));
		Datetime now = Datetime.now();
		System.Assert.areEqual(1, Fn.compareDatetimes(now.addSeconds(1), now));
		System.Assert.areEqual(-1, Fn.compareTimes(Time.newInstance(8, 0, 0, 0), Time.newInstance(9, 0, 0, 0)));
		System.Assert.areEqual(1, Fn.compareDecimals(2.5, 1));
		System.Assert.areEqual(0, Fn.compareLongs(5L, 5L));
		Id first = TestUtility.getFakeId(Account.SObjectType);
		Id second = TestUtility.getFakeId(Account.SObjectType);
		System.Assert.areEqual(-1, Fn.compareIds(first, second));
		System.Assert.areEqual(0, Fn.compareStrings('abc', 'ABC'), 'Text comparison ignores case');
		System.Assert.areEqual(-1, Fn.compareStrings('abc', 'abd'));
	}
}
