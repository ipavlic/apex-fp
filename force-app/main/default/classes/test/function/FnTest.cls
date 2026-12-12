@IsTest(IsParallel=true)
private class FnTest {

	// ---- Field matching (MatchFields, IncompleteMatchFields, MatchRecordFields, MatchSObject) ----

	@IsTest
	static void isInDecimal() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).isIn(new Set<Decimal>{10.0}).call(new Opportunity(Amount = 10.0)));
	}

	@IsTest
	static void isInDouble() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).isIn(new Set<Double>{10.0}).call(new Opportunity(Amount = 10.0)));
	}

	@IsTest
	static void isInInteger() {
		System.Assert.isTrue(new Fn.MatchFields().field(Account.NumberOfEmployees).isIn(new Set<Integer>{10}).call(new Account(NumberOfEmployees = 10)));
	}

	@IsTest
	static void isInLong() {
		System.Assert.isTrue(new Fn.MatchFields().field(Account.NumberOfEmployees).isIn(new Set<Long>{10L}).call(new Account(NumberOfEmployees = 10)));
	}

	@IsTest
	static void isInMatchesNumbersByValueWhateverTheirTypeOrScale() {
		Opportunity hundred = new Opportunity(Amount = 100.00);
		// sets and lists of every number type match a Decimal field, at any scale, as equals() does
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).equals(100).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{100}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{100.0}).call(new Opportunity(Amount = 100)));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Integer>{100}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Long>{100L}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Double>{100}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new List<Integer>{1, 100}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new List<Decimal>{100.000}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Double>{10.5}).call(new Opportunity(Amount = 10.50)));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).isIn(new Set<Integer>{10}).call(new Opportunity(Amount = 10.5)));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).notIn(new Set<Integer>{100}).call(hundred));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).notIn(new Set<Integer>{100}).call(new Opportunity(Amount = 100.01)));
		// and an Integer field matches Decimals
		System.Assert.isTrue(Fn.Match.field(Account.NumberOfEmployees).isIn(new Set<Decimal>{10.0}).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isFalse(Fn.Match.field(Account.NumberOfEmployees).isIn(new Set<Decimal>{10.5}).call(new Account(NumberOfEmployees = 10)));
		// a relation path reads the same way
		System.Assert.isTrue(Fn.Match.field('Account.AnnualRevenue').isIn(new Set<Integer>{5}).call(new Opportunity(Account = new Account(AnnualRevenue = 5.00))));
	}

	@IsTest
	static void isInMatchesNullNumbersOnlyWhenTheSetHoldsNull() {
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{null, 1}).call(new Opportunity()));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{1}).call(new Opportunity()));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).notIn(new List<Integer>{1}).call(new Opportunity()));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{null}).call(new Opportunity(Amount = 0)));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{0}).call(new Opportunity(Amount = 0.00)));
	}

	@IsTest
	static void isInTellsApartLargeNumbersThatShareADouble() {
		// these differ in the 18th significant digit, past what a Double holds
		Decimal first = 12345678901234567.1;
		Decimal second = 12345678901234567.2;
		System.Assert.areEqual(first.doubleValue(), second.doubleValue(), 'the test needs numbers that share a Double');
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{first}).call(new Opportunity(Amount = first)));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{first}).call(new Opportunity(Amount = second)));
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Decimal>{first, second}).call(new Opportunity(Amount = second)));
		Long bigLong = 9007199254740993L;
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Long>{bigLong}).call(new Opportunity(Amount = bigLong)));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).isIn(new Set<Long>{bigLong}).call(new Opportunity(Amount = bigLong - 1)));
	}

	@IsTest
	static void isInSkipsNaN() {
		Double notANumber = Double.valueOf('NaN');
		System.Assert.isTrue(Fn.Match.field(Opportunity.Amount).isIn(new Set<Double>{notANumber, 3}).call(new Opportunity(Amount = 3)));
		System.Assert.isFalse(Fn.Match.field(Opportunity.Amount).isIn(new Set<Double>{notANumber}).call(new Opportunity(Amount = 3)));
	}

	@IsTest
	static void isInBoolean() {
		System.Assert.isTrue(new Fn.MatchFields().field(Contact.DoNotCall).isIn(new Set<Boolean>{false}).call(new Contact(DoNotCall = false)));
		System.Assert.isFalse(new Fn.MatchFields().field(Contact.DoNotCall).isIn(new Set<Boolean>{true}).call(new Contact(DoNotCall = false)));
	}

	@IsTest
	static void isInDate() {
		Date today = Date.today();
		System.Assert.isTrue(new Fn.MatchFields().field(Event.ActivityDate).isIn(new Set<Date>{today}).call(new Event(ActivityDate = today)));
	}

	@IsTest
	static void isInDatetime() {
		Datetime now = Datetime.now();
		System.Assert.isTrue(new Fn.MatchFields().field(Event.ActivityDateTime).isIn(new Set<Datetime>{now}).call(new Event(ActivityDateTime = now)));
	}

	@IsTest
	static void isInId() {
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Id).isIn(new Set<Id>{oppId}).call(new Opportunity(Id = oppId)));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Id).isIn(new Set<Id>{oppId}).call(new Opportunity(Id = TestUtility.getFakeId(Opportunity.SObjectType))));
	}

	@IsTest
	static void isInString() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).isIn(new Set<String>{'foo'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Name).isIn(new Set<String>{'foo'}).call(new Opportunity(Name = 'bar')));
	}

	@IsTest
	static void isInThrowsExceptionForUnsupportedSetTypes() {
		try {
			new Fn.MatchFields().field(Opportunity.Name).isIn(new Set<Opportunity>{}).call(new Opportunity(Name = 'foo'));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Provided set type is not supported'));
		}
	}

	@IsTest
	static void isNotIn() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).isNotIn(new Set<String>{'foo'}).call(new Opportunity(Name = 'bar')));
	}

	@IsTest
	static void fieldPathCanBeUsedForMatching() {
		Opportunity opp = new Opportunity(Account = new Account(Name = 'foo'));
		System.Assert.isTrue(new Fn.MatchFields().field('Account.Name').equals('foo').call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field('Account.Name').equals('bar').call(opp));
	}

	@IsTest
	static void alsoAddsAnotherConditionWithFieldPath() {
		Opportunity opp = new Opportunity(Account = new Account(Name = 'foo'), Name = 'bar');
		System.Assert.isTrue(new Fn.MatchFields().field('Account.Name').equals('foo').also('Name').equals('bar').call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field('Account.Name').equals('foo').also('Name').equals('baz').call(opp));
	}

	@IsTest
	static void nullEqualsNullIsTrue() {
		Opportunity opp = new Opportunity(Name = null);
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).equals(null).call(opp));
	}

	@IsTest
	static void notNullEqualsNullIsFalse() {
		Opportunity opp = new Opportunity(Name = 'foo');
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Name).equals(null).call(opp));
	}

	@IsTest
	static void nullNotEqualsNullIsFalse() {
		Opportunity opp = new Opportunity(Name = null);
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Name).notEquals(null).call(opp));
	}

	@IsTest
	static void notNullNotEqualsNullIsTrue() {
		Opportunity opp = new Opportunity(Name = 'foo');
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).notEquals(null).call(opp));
	}

	@IsTest
	static void inequalityComparisonsWithNullReturnFalse() {
		Opportunity opp = new Opportunity(Amount = 10);
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThan(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThanOrEquals(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThan(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThanOrEquals(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).gt(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).geq(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lt(null).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).leq(null).call(opp));
	}

	@IsTest
	static void lessThan() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).lessThan(200).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThan(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThan(50).call(opp));
	}

	@IsTest
	static void lessThanOrEquals() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).lessThanOrEquals(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThanOrEquals(50).call(opp));
	}

	@IsTest
	static void greaterThan() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).greaterThan(50).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThan(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThan(200).call(opp));
	}

	@IsTest
	static void greaterThanOrEquals() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).greaterThanOrEquals(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThanOrEquals(200).call(opp));
	}

	@IsTest
	static void extendingAPredicateDoesNotModifyIt() {
		Fn.MatchFields base = Fn.Match.field(Opportunity.StageName).equals('Prospecting');
		Fn.MatchFields a = base.also(Opportunity.Name).equals('A');
		Fn.MatchFields b = base.also(Opportunity.Name).equals('B');

		Opportunity oppA = new Opportunity(StageName = 'Prospecting', Name = 'A');
		Opportunity oppB = new Opportunity(StageName = 'Prospecting', Name = 'B');

		System.Assert.isTrue(base.call(oppA), 'base should only check the stage');
		System.Assert.isTrue(base.call(oppB), 'base should only check the stage');
		System.Assert.isTrue(a.call(oppA));
		System.Assert.isFalse(a.call(oppB));
		System.Assert.isTrue(b.call(oppB));
		System.Assert.isFalse(b.call(oppA));
	}

	@IsTest
	static void conditionIsReusableAcrossRecords() {
		Fn.MatchFields m = new Fn.MatchFields().field(Opportunity.Amount).greaterThan(100);
		System.Assert.isTrue(m.call(new Opportunity(Amount = 150)));
		System.Assert.isFalse(m.call(new Opportunity(Amount = 50)));
		System.Assert.isFalse(m.call(new Opportunity(Amount = 100)));
	}

	@IsTest
	static void decimalValueComparesWithDecimalField() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).equals(100.5).call(new Opportunity(Amount = 100.5)));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).lessThan(100.5).call(new Opportunity(Amount = 100)));
	}

	@IsTest
	static void integerValueComparesWithIntegerField() {
		System.Assert.isTrue(new Fn.MatchFields().field(Account.NumberOfEmployees).equals(10).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.NumberOfEmployees).greaterThan(5).call(new Account(NumberOfEmployees = 10)));
	}

	@IsTest
	static void dateValueComparesWithDateField() {
		Date today = Date.today();
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.CloseDate).lessThan(today.addDays(1)).call(new Opportunity(CloseDate = today)));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.CloseDate).equals(today).call(new Opportunity(CloseDate = today)));
	}

	@IsTest
	static void stringValueComparesWithStringField() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).lessThan('b').call(new Opportunity(Name = 'a')));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).notEquals('b').call(new Opportunity(Name = 'a')));
	}

	@IsTest
	static void mismatchedComparisonTypesThrow() {
		try {
			new Fn.MatchFields().field(Opportunity.Name).equals(5).call(new Opportunity(Name = 'foo'));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Comparison for provided types is not supported', e.getMessage());
		}
	}

	@IsTest
	static void unsupportedSetTypeDoesNotThrowUntilEvaluated() {
		Fn.MatchFields m = new Fn.MatchFields().field(Opportunity.Name).isIn(new Set<Opportunity>{});
		System.Assert.isNotNull(m);
	}

	@IsTest
	static void inequalitiesAreNotSatisfiedByNullFieldValue() {
		Opportunity opp = new Opportunity(Amount = null);
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThan(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).lessThanOrEquals(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThan(100).call(opp));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).greaterThanOrEquals(100).call(opp));
	}

	@IsTest
	static void notEqualsIsSatisfiedByNullFieldValue() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).notEquals(100).call(new Opportunity(Amount = null)));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Amount).equals(100).call(new Opportunity(Amount = null)));
	}

	// isIn / notIn with lists

	@IsTest
	static void isInAcceptsLists() {
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		Date today = Date.today();
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).isIn(new List<String>{'foo', 'bar'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Name).isIn(new List<String>{'bar'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Id).isIn(new List<Id>{oppId}).call(new Opportunity(Id = oppId)));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).isIn(new List<Decimal>{10.5}).call(new Opportunity(Amount = 10.5)));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.NumberOfEmployees).isIn(new List<Integer>{10}).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.NumberOfEmployees).isIn(new List<Long>{10L}).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Amount).isIn(new List<Double>{10.0}).call(new Opportunity(Amount = 10.0)));
		System.Assert.isTrue(new Fn.MatchFields().field(Contact.DoNotCall).isIn(new List<Boolean>{false}).call(new Contact(DoNotCall = false)));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.CloseDate).isIn(new List<Date>{today}).call(new Opportunity(CloseDate = today)));
		Datetime now = Datetime.now();
		System.Assert.isTrue(new Fn.MatchFields().field(Event.ActivityDateTime).isIn(new List<Datetime>{now}).call(new Event(ActivityDateTime = now)));
	}

	@IsTest
	static void notInAcceptsLists() {
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Name).notIn(new List<String>{'bar'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(new Fn.MatchFields().field(Opportunity.Name).notIn(new List<String>{'foo'}).call(new Opportunity(Name = 'foo')));
	}

	@IsTest
	static void isInRejectsUnsupportedListTypes() {
		try {
			new Fn.MatchFields().field(Opportunity.Name).isIn(new List<Opportunity>()).call(new Opportunity(Name = 'foo'));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Provided set type is not supported'));
		}
	}

	// combinators

	@IsTest
	static void anyOfMatchesWhenAnyPredicateMatches() {
		SObjectPredicate isFoo = Fn.Match.field(Opportunity.Name).equals('foo');
		SObjectPredicate isBar = Fn.Match.field(Opportunity.Name).equals('bar');
		SObjectPredicate isBaz = Fn.Match.field(Opportunity.Name).equals('baz');
		System.Assert.isTrue(Fn.Match.anyOf(isFoo, isBar).call(new Opportunity(Name = 'bar')));
		System.Assert.isFalse(Fn.Match.anyOf(isFoo, isBar).call(new Opportunity(Name = 'baz')));
		System.Assert.isTrue(Fn.Match.anyOf(isFoo, isBar, isBaz).call(new Opportunity(Name = 'baz')));
		System.Assert.isTrue(Fn.Match.anyOf(new List<SObjectPredicate>{isFoo}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(Fn.Match.anyOf(new List<SObjectPredicate>()).call(new Opportunity(Name = 'foo')));
	}

	@IsTest
	static void allOfMatchesWhenEveryPredicateMatches() {
		SObjectPredicate isFoo = Fn.Match.field(Opportunity.Name).equals('foo');
		SObjectPredicate isLarge = Fn.Match.field(Opportunity.Amount).greaterThan(100);
		SObjectPredicate isOpen = Fn.Match.field(Opportunity.StageName).equals('Open');
		System.Assert.isTrue(Fn.Match.allOf(isFoo, isLarge).call(new Opportunity(Name = 'foo', Amount = 200)));
		System.Assert.isFalse(Fn.Match.allOf(isFoo, isLarge).call(new Opportunity(Name = 'foo', Amount = 50)));
		System.Assert.isTrue(Fn.Match.allOf(isFoo, isLarge, isOpen).call(new Opportunity(Name = 'foo', Amount = 200, StageName = 'Open')));
		System.Assert.isTrue(Fn.Match.allOf(new List<SObjectPredicate>()).call(new Opportunity()));
	}

	@IsTest
	static void noneOfNegates() {
		SObjectPredicate isFoo = Fn.Match.field(Opportunity.Name).equals('foo');
		SObjectPredicate isBar = Fn.Match.field(Opportunity.Name).equals('bar');
		SObjectPredicate isBaz = Fn.Match.field(Opportunity.Name).equals('baz');
		System.Assert.isFalse(Fn.Match.noneOf(isFoo).call(new Opportunity(Name = 'foo')));
		System.Assert.isTrue(Fn.Match.noneOf(isFoo).call(new Opportunity(Name = 'bar')));
		System.Assert.isFalse(Fn.Match.noneOf(isFoo, isBar).call(new Opportunity(Name = 'bar')));
		System.Assert.isTrue(Fn.Match.noneOf(isFoo, isBar, isBaz).call(new Opportunity(Name = 'qux')));
		System.Assert.isTrue(Fn.Match.noneOf(new List<SObjectPredicate>{isFoo}).call(new Opportunity(Name = 'qux')));
	}

	@IsTest
	static void combinatorsNest() {
		SObjectPredicate customerOrPartner = Fn.Match.anyOf(
			Fn.Match.field(Account.Type).equals('Customer'),
			Fn.Match.field(Account.Type).equals('Partner')
		);
		SObjectPredicate largeNonProspect = Fn.Match.allOf(
			customerOrPartner,
			Fn.Match.noneOf(Fn.Match.field(Account.AnnualRevenue).lessThan(1000))
		);
		System.Assert.isTrue(largeNonProspect.call(new Account(Type = 'Partner', AnnualRevenue = 5000)));
		System.Assert.isFalse(largeNonProspect.call(new Account(Type = 'Partner', AnnualRevenue = 10)));
		System.Assert.isFalse(largeNonProspect.call(new Account(Type = 'Prospect', AnnualRevenue = 5000)));
	}

	@IsTest
	static void combinatorsRejectNullList() {
		try {
			Fn.Match.anyOf((List<SObjectPredicate>) null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('must not be null'));
		}
	}

	@IsTest
	static void combinatorsAreNotAffectedByLaterChangesToTheList() {
		List<SObjectPredicate> predicates = new List<SObjectPredicate>{Fn.Match.field(Opportunity.Name).equals('foo')};
		SObjectPredicate anyFoo = Fn.Match.anyOf(predicates);
		predicates.add(Fn.Match.field(Opportunity.Name).equals('bar'));
		System.Assert.isFalse(anyFoo.call(new Opportunity(Name = 'bar')));
	}

	// changed

	@IsTest
	static void changedDetectsFieldChanges() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{
			accountId => new Account(Id = accountId, Name = 'Acme', AnnualRevenue = 100)
		};
		SObjectPredicate nameChanged = Fn.Match.changed(Account.Name, oldRecords);
		SObjectPredicate revenueChanged = Fn.Match.changed(Account.AnnualRevenue, oldRecords);

		System.Assert.isFalse(nameChanged.call(new Account(Id = accountId, Name = 'Acme', AnnualRevenue = 200)));
		System.Assert.isTrue(revenueChanged.call(new Account(Id = accountId, Name = 'Acme', AnnualRevenue = 200)));
		System.Assert.isTrue(nameChanged.call(new Account(Id = accountId, Name = 'Other')));
		System.Assert.isTrue(nameChanged.call(new Account(Id = accountId, Name = null)));
	}

	@IsTest
	static void changedDetectsCaseOnlyChanges() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{accountId => new Account(Id = accountId, Name = 'acme')};
		System.Assert.isTrue(Fn.Match.changed(Account.Name, oldRecords).call(new Account(Id = accountId, Name = 'Acme')));
	}

	@IsTest
	static void changedDetectsValueSetFromNull() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{accountId => new Account(Id = accountId)};
		System.Assert.isTrue(Fn.Match.changed(Account.Name, oldRecords).call(new Account(Id = accountId, Name = 'Acme')));
		System.Assert.isTrue(Fn.Match.changed(Account.AnnualRevenue, oldRecords).call(new Account(Id = accountId, AnnualRevenue = 1)));
		System.Assert.isFalse(Fn.Match.changed(Account.Name, oldRecords).call(new Account(Id = accountId)));
	}

	@IsTest
	static void changedWithSeveralFieldsMatchesWhenAnyChanged() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{accountId => new Account(Id = accountId, Name = 'Acme', AnnualRevenue = 100)};
		SObjectPredicate anyChanged = Fn.Match.changed(new Set<Schema.SObjectField>{Account.Name, Account.AnnualRevenue}, oldRecords);
		System.Assert.isFalse(anyChanged.call(new Account(Id = accountId, Name = 'Acme', AnnualRevenue = 100)));
		System.Assert.isTrue(anyChanged.call(new Account(Id = accountId, Name = 'Acme', AnnualRevenue = 101)));
	}

	@IsTest
	static void recordsWithoutOldCounterpartCountAsChanged() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{accountId => new Account(Id = accountId, Name = 'Acme')};
		System.Assert.isTrue(Fn.Match.changed(Account.Name, oldRecords).call(new Account(Id = TestUtility.getFakeId(Account.SObjectType), Name = 'Acme')));
		System.Assert.isTrue(Fn.Match.changed(Account.Name, null).call(new Account(Name = 'Acme')));
	}

	@IsTest
	static void changedFiltersCollections() {
		Id firstId = TestUtility.getFakeId(Account.SObjectType);
		Id secondId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{
			firstId => new Account(Id = firstId, Name = 'First'),
			secondId => new Account(Id = secondId, Name = 'Second')
		};
		List<Account> changed = SObjectCollection.of(new List<Account>{
			new Account(Id = firstId, Name = 'First'),
			new Account(Id = secondId, Name = 'Renamed')
		}).filter(Fn.Match.changed(Account.Name, oldRecords)).asList();
		System.Assert.areEqual(1, changed.size());
		System.Assert.areEqual(secondId, changed[0].Id);
	}

	@IsTest
	static void addConditionModifiesPredicate() {
		Fn.MatchFields m = new Fn.MatchFields();
		Fn.MatchFields same = m.addCondition(new Fn.MatchFieldCondition('Name', Fn.BinaryOperation.EQUALS, 'foo'));
		System.Assert.isTrue(m === same);
		System.Assert.isTrue(m.call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(m.call(new Opportunity(Name = 'bar')));
	}

	@IsTest
	static void booleanDatetimeIdAndTimeComparisons() {
		Datetime now = Datetime.now();
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		Time nine = Time.newInstance(9, 0, 0, 0);
		System.Assert.isTrue(new Fn.MatchFields().field(Contact.DoNotCall).equals(true).call(new Contact(DoNotCall = true)));
		System.Assert.isTrue(new Fn.MatchFields().field(Event.ActivityDateTime).lessThan(now.addHours(1)).call(new Event(ActivityDateTime = now)));
		System.Assert.isTrue(new Fn.MatchFields().field(Opportunity.Id).equals(oppId).call(new Opportunity(Id = oppId)));
		System.Assert.isTrue(new Fn.MatchFields().field(BusinessHours.MondayStartTime).greaterThan(Time.newInstance(8, 0, 0, 0)).call(new BusinessHours(MondayStartTime = nine)));
	}

	@IsTest
	static void textMatchingIsCaseInsensitive() {
		Account company = new Account(Name = 'Acme Corp');
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Name).equals('ACME corp').call(company));
		System.Assert.isFalse(new Fn.MatchFields().field(Account.Name).notEquals('acme CORP').call(company));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Name).isIn(new Set<String>{ 'acme corp', 'Globex' }).call(company));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Name).isIn(new List<String>{ 'ACME CORP' }).call(company));
		System.Assert.isFalse(new Fn.MatchFields().field(Account.Name).notIn(new Set<String>{ 'aCmE cOrP' }).call(company));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Name).notIn(new Set<String>{ 'Acme' }).call(company));
		System.Assert.isTrue(Fn.Match.recordFields(new Account(Name = 'acme corp')).call(company));
	}

	@IsTest
	static void textIsInHandlesNullsAndIds() {
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Name).isIn(new Set<String>{ null, 'x' }).call(new Account()));
		System.Assert.isFalse(new Fn.MatchFields().field(Account.Name).isIn(new Set<String>{ 'x' }).call(new Account()));
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Account company = new Account(Id = accountId);
		String upper = String.valueOf(accountId).toUpperCase();
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Id).isIn(new Set<String>{ upper }).call(company));
		System.Assert.isTrue(new Fn.MatchFields().field(Account.Id).isIn(new Set<Id>{ accountId }).call(company));
	}

	@IsTest
	static void idIsInMatchesShortIds() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Account company = new Account(Id = accountId, ParentId = accountId);
		String shortId = String.valueOf(accountId).left(15);
		System.Assert.isTrue(Fn.Match.field(Account.Id).isIn(new Set<String>{ shortId }).call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Id).isIn(new List<String>{ 'Prospecting', shortId }).call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Id).caseSensitive().isIn(new Set<String>{ shortId }).call(company));
		System.Assert.isFalse(Fn.Match.field(Account.Id).notIn(new Set<String>{ shortId }).call(company));
		System.Assert.isTrue(Fn.Match.field('Parent.Id').isIn(new Set<String>{ shortId }).call(new Account(Parent = company)));
		// a 15-character Id matches its own Id only, and a missing value matches nothing
		Id otherId = TestUtility.getFakeId(Account.SObjectType);
		System.Assert.isFalse(Fn.Match.field(Account.Id).isIn(new Set<String>{ String.valueOf(otherId).left(15) }).call(company));
		System.Assert.isFalse(Fn.Match.field(Account.Id).isIn(new Set<String>{ shortId }).call(new Account()));
		// text that is not an Id is left alone
		System.Assert.isTrue(Fn.Match.field(Account.Name).isIn(new Set<String>{ 'not an id 12345', 'Acme' }).call(new Account(Name = 'acme')));
	}

	@IsTest
	static void caseSensitiveComparesTextExactly() {
		Account company = new Account(Name = 'Acme', Description = 'Big');
		System.Assert.isFalse(Fn.Match.field(Account.Name).caseSensitive().equals('acme').call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().equals('Acme').call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().notEquals('ACME').call(company));
		System.Assert.isFalse(Fn.Match.field(Account.Name).caseSensitive().isIn(new Set<String>{ 'acme' }).call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().isIn(new List<String>{ 'Acme' }).call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().notIn(new Set<String>{ 'ACME' }).call(company));
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().isIn(new Set<String>{ null }).call(new Account()));
		// 'A' sorts before 'a' when case matters, and equal to it when it does not
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().lessThan('acme').call(company));
		System.Assert.isFalse(Fn.Match.field(Account.Name).lessThan('acme').call(company));
	}

	@IsTest
	static void caseSensitiveAppliesToOneConditionOnly() {
		Account company = new Account(Name = 'Acme', Description = 'Big');
		Fn.MatchFields mixed = Fn.Match.field(Account.Name).caseSensitive().equals('Acme').also(Account.Description).equals('BIG');
		System.Assert.isTrue(mixed.call(company));
		Fn.IncompleteMatchFields insensitive = Fn.Match.field(Account.Name);
		insensitive.caseSensitive();
		System.Assert.isTrue(insensitive.equals('ACME').call(company), 'caseSensitive() should return a copy');
	}

	@IsTest
	static void recordFieldsCaseSensitive() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Account company = new Account(Id = accountId, Name = 'Acme', NumberOfEmployees = 5);
		Fn.MatchRecordFields insensitive = Fn.Match.recordFields(new Account(Name = 'ACME', NumberOfEmployees = 5));
		System.Assert.isTrue(insensitive.call(company));
		System.Assert.isFalse(insensitive.caseSensitive().call(company));
		System.Assert.isTrue(insensitive.call(company), 'caseSensitive() should return a copy');
		Fn.MatchRecordFields exact = Fn.Match.recordFields(new Account(Id = accountId, Name = 'Acme', NumberOfEmployees = 5)).caseSensitive();
		System.Assert.isTrue(exact.call(company));
		System.Assert.isFalse(exact.call(new Account(Id = accountId, Name = 'Acme', NumberOfEmployees = 6)));
		System.Assert.isFalse(exact.call(new Account(Id = accountId, NumberOfEmployees = 5)));
	}

	@IsTest
	static void recordFieldsMatchesRelatedRecordsByTheirPopulatedFields() {
		Fn.MatchRecordFields acmeContact = Fn.Match.recordFields(new Contact(LastName = 'Doe', Account = new Account(Name = 'Acme')));
		System.Assert.isTrue(acmeContact.call(new Contact(LastName = 'Doe', Account = new Account(Name = 'ACME', Industry = 'Tech'))));
		System.Assert.isFalse(acmeContact.call(new Contact(LastName = 'Doe', Account = new Account(Name = 'Globex'))));
		System.Assert.isFalse(acmeContact.call(new Contact(LastName = 'Roe', Account = new Account(Name = 'Acme'))));
		System.Assert.isFalse(acmeContact.call(new Contact(LastName = 'Doe')), 'a missing related record does not match');
		// related records can nest
		Fn.MatchRecordFields acmeOwner = Fn.Match.recordFields(new Contact(Account = new Account(Owner = new User(LastName = 'Boss'))));
		System.Assert.isTrue(acmeOwner.call(new Contact(Account = new Account(Owner = new User(LastName = 'Boss')))));
		System.Assert.isFalse(acmeOwner.call(new Contact(Account = new Account(Owner = new User(LastName = 'Other')))));
		System.Assert.isFalse(acmeOwner.call(new Contact(Account = new Account())));
	}

	@IsTest
	static void recordFieldsMatchesARelatedRecordSetToNullOnlyWhenTheRecordHasNone() {
		Contact prototype = new Contact(LastName = 'Doe');
		prototype.putSObject('Account', null);
		Fn.MatchRecordFields withoutAccount = Fn.Match.recordFields(prototype);
		System.Assert.isTrue(withoutAccount.call(new Contact(LastName = 'Doe')));
		System.Assert.isFalse(withoutAccount.call(new Contact(LastName = 'Doe', Account = new Account(Name = 'Acme'))));
		// a field set to null still matches a null field value
		System.Assert.isTrue(Fn.Match.recordFields(new Contact(LastName = 'Doe', Email = null)).call(new Contact(LastName = 'Doe')));
		System.Assert.isFalse(Fn.Match.recordFields(new Contact(LastName = 'Doe', Email = null)).call(new Contact(LastName = 'Doe', Email = 'a@b.c')));
	}

	@IsTest
	static void recordFieldsCaseSensitiveAppliesToRelatedRecords() {
		Fn.MatchRecordFields insensitive = Fn.Match.recordFields(new Contact(Account = new Account(Name = 'Acme')));
		Contact shouting = new Contact(Account = new Account(Name = 'ACME'));
		System.Assert.isTrue(insensitive.call(shouting));
		System.Assert.isFalse(insensitive.caseSensitive().call(shouting));
		System.Assert.isTrue(insensitive.caseSensitive().call(new Contact(Account = new Account(Name = 'Acme'))));
		System.Assert.isTrue(insensitive.call(shouting), 'caseSensitive() should return a copy');
	}

	// ---- SObjectNotNull ----

	@IsTest
	private static void nullSObjectReturnsFalse() {
		Assert.areEqual(false, new Fn.SObjectNotNull().call(null));
	}

	@IsTest
	private static void nonNullSObjectReturnsTrue() {
		Assert.areEqual(true, new Fn.SObjectNotNull().call(new Opportunity()));
	}

	// ---- ModifySObject ----

	@IsTest
	private static void stringDefinedFieldIsUsed() {
		Opportunity opp = new Opportunity();
		new Fn.ModifySObject().setField('Amount', 1000).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
	}

	@IsTest
	private static void fieldTokenDefinedFieldIsUsed() {
		Opportunity opp = new Opportunity();
		new Fn.ModifySObject().setField(Opportunity.Amount, 1000).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
	}

	@IsTest
	private static void fieldTokenDefinedFieldAreUsed() {
		Opportunity opp = new Opportunity();
		new Fn.ModifySObject().setFields(new Map<SObjectField, Object>{
			Opportunity.Name => 'Test',
			Opportunity.Amount => 1000
		}).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
		System.Assert.areEqual('Test', opp.Name);
	}

	@IsTest
	private static void prototypeDefinedFieldsAreUsed() {
		Opportunity opp = new Opportunity();
		new Fn.ModifySObject().setFields(new Opportunity(Amount = 1000, Name = 'Test')).call(opp);
		System.Assert.areEqual(1000, opp.Amount);
		System.Assert.areEqual('Test', opp.Name);
	}

	@IsTest
	private static void fieldsAreOverwritten() {
		Opportunity opp = new Opportunity(Amount = 1000);
		new Fn.ModifySObject().setFields(new Opportunity(Amount = 2000)).call(opp);
		System.Assert.areEqual(2000, opp.Amount);
	}

	@IsTest
	private static void exceptionIsThrownForNull() {
		try {
			new Fn.ModifySObject().setField(Opportunity.Amount, 100).call(null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Record is null', e.getMessage());
		}
	}

	@IsTest
	private static void modificationIsReusableAcrossRecords() {
		Fn.ModifySObject modify = new Fn.ModifySObject().setField(Opportunity.Amount, 1000);
		Opportunity first = new Opportunity();
		Opportunity second = new Opportunity();
		modify.call(first);
		modify.call(second);
		System.Assert.areEqual(1000, first.Amount);
		System.Assert.areEqual(1000, second.Amount);
	}

	@IsTest
	private static void fieldsSetAfterCallAreUsed() {
		Fn.ModifySObject modify = new Fn.ModifySObject().setField(Opportunity.Amount, 1000);
		modify.call(new Opportunity());
		modify.setField(Opportunity.Amount, 2000).setField(Opportunity.Name, 'Test');
		Opportunity opp = new Opportunity();
		modify.call(opp);
		System.Assert.areEqual(2000, opp.Amount);
		System.Assert.areEqual('Test', opp.Name);
	}

	@IsTest
	private static void modifyPrototypeWithRelatedRecordSetsRelationship() {
		Account account = new Account(Name = 'Parent');
		Contact contact = new Contact();
		new Fn.ModifySObject().setFields(new Contact(LastName = 'Doe', Account = account)).call(contact);
		System.Assert.areEqual('Doe', contact.LastName);
		System.Assert.areEqual('Parent', contact.Account.Name);
	}

	@IsTest
	private static void relatedRecordCanBeSetByName() {
		Contact contact = new Contact();
		new Fn.ModifySObject().setField('Account', new Account(Name = 'Parent')).call(contact);
		System.Assert.areEqual('Parent', contact.Account.Name);
	}

	// ---- MapToSObject ----

	@IsTest
	private static void testSetFieldWithFieldValue() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).setField(Task.Subject, 'Test').call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}
	@IsTest
	private static void testSetFieldWithRelationValue() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).setField('Subject', 'Test').call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}

	@IsTest
	private static void testSetFieldsWithFieldValues() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).setFields(new Map<Schema.SObjectField, Object>{
				Task.Subject => 'Test'
		}).call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}

	@IsTest
	private static void testSetFieldsWithPrototype() {
		Opportunity opp = new Opportunity();
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).setFields(new Task(Subject = 'Test')).call(opp);
		System.Assert.areEqual('Test', task.Subject);
	}

	@IsTest
	private static void testMapFieldWithField() {
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		Opportunity opp = new Opportunity(Id = oppId);
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).mapField(Task.WhatId, Opportunity.Id).call(opp);
		System.Assert.areEqual(oppId, task.WhatId);
	}

	@IsTest
	private static void testMapFieldWithRelation() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Opportunity opp = new Opportunity(Account = new Account(Id = accountId));
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).mapField(Task.WhatId, 'Account.Id').call(opp);
		System.Assert.areEqual(accountId, task.WhatId);
	}

	@IsTest
	private static void testMapFieldNameWithRelation() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Opportunity opp = new Opportunity(Account = new Account(Id = accountId));
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).mapField('WhatId', 'Account.Id').call(opp);
		System.Assert.areEqual(accountId, task.WhatId);
	}

	@IsTest
	private static void testMapFieldsWithFields() {
		Opportunity opp = new Opportunity(Description = 'Test', Amount = 500);
		Account account = (Account) new Fn.MapToSObject(Account.SObjectType).mapFields(new Map<Schema.SObjectfield, Schema.SObjectField>{
			Account.Description => Opportunity.Description,
			Account.AnnualRevenue => Opportunity.Amount
		}).call(opp);
		System.Assert.areEqual(account.Description, opp.Description);
		System.Assert.areEqual(account.AnnualRevenue, opp.Amount);
	}

	@IsTest
	private static void testMapFieldsWithRelations() {
		Opportunity opp = new Opportunity(Description = 'Test', Amount = 500);
		Account account = (Account) new Fn.MapToSObject(Account.SObjectType).mapFields(new Map<Schema.SObjectfield, String>{
				Account.Description => 'Description',
				Account.AnnualRevenue => 'Amount'
		}).call(opp);
		System.Assert.areEqual(account.Description, opp.Description);
		System.Assert.areEqual(account.AnnualRevenue, opp.Amount);
	}

	@IsTest
	private static void mappingIsReusableAcrossRecords() {
		Fn.MapToSObject mapTo = new Fn.MapToSObject(Task.SObjectType)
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
		Fn.MapToSObject mapTo = new Fn.MapToSObject(Task.SObjectType).setField(Task.Subject, 'Follow up');
		mapTo.call(new Opportunity(Name = 'First'));
		mapTo.mapField(Task.Description, Opportunity.Name).setField(Task.Subject, 'Call');
		Task task = (Task) mapTo.call(new Opportunity(Name = 'Second'));
		System.Assert.areEqual('Call', task.Subject);
		System.Assert.areEqual('Second', task.Description);
	}

	@IsTest
	private static void prototypeWithRelatedRecordSetsRelationship() {
		Account account = new Account(Name = 'Parent');
		Contact mapped = (Contact) new Fn.MapToSObject(Contact.SObjectType)
			.setFields(new Contact(LastName = 'Doe', Account = account))
			.mapField(Contact.Description, Opportunity.Name)
			.call(new Opportunity(Name = 'Opp'));
		System.Assert.areEqual('Doe', mapped.LastName);
		System.Assert.areEqual('Parent', mapped.Account.Name);
		System.Assert.areEqual('Opp', mapped.Description);
	}

	@IsTest
	private static void mappedRecordsAreIndependentCopies() {
		Fn.MapToSObject mapping = new Fn.MapToSObject(Task.SObjectType).setField(Task.Subject, 'Call');
		Task first = (Task) mapping.call(new Opportunity());
		first.Subject = 'Changed';
		Task second = (Task) mapping.call(new Opportunity());
		System.Assert.areEqual('Call', second.Subject);
		System.Assert.areNotEqual(first, second);
	}

	@IsTest
	private static void constantIdIsKept() {
		Id taskId = TestUtility.getFakeId(Task.SObjectType);
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).setFields(new Task(Id = taskId, Subject = 'Call')).call(new Opportunity());
		System.Assert.areEqual(taskId, task.Id);
		System.Assert.areEqual('Call', task.Subject);
	}

	@IsTest
	private static void nullConstantIsSet() {
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType).setField(Task.Subject, null).call(new Opportunity());
		System.Assert.isTrue(task.isSet('Subject'));
		System.Assert.isNull(task.Subject);
	}

	@IsTest
	private static void constantsChangedAfterCallAreUsed() {
		Fn.MapToSObject mapping = new Fn.MapToSObject(Task.SObjectType).setField(Task.Subject, 'Call');
		mapping.call(new Opportunity());
		mapping.setField(Task.Subject, 'Email').setField(Task.Description, 'Follow up');
		Task task = (Task) mapping.call(new Opportunity());
		System.Assert.areEqual('Email', task.Subject);
		System.Assert.areEqual('Follow up', task.Description);
	}

	@IsTest
	private static void mappedValueOverridesConstant() {
		Task task = (Task) new Fn.MapToSObject(Task.SObjectType)
			.setField(Task.Description, 'Constant')
			.mapField(Task.Description, Opportunity.Name)
			.call(new Opportunity(Name = 'Mapped'));
		System.Assert.areEqual('Mapped', task.Description);
	}

	// ---- MapToObject ----

	private class MappingTarget {
		public String name;
		public MappingTarget child;
	}

	@IsTest
	private static void setFieldSetsFieldValue() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).setField('name', 'foo');
		MappingTarget mapped = (MappingTarget) m.call(new Account());
		System.Assert.areEqual('foo', mapped.name);
	}

	@IsTest
	private static void setFieldSetsNestedFieldValue() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).setField('child.name', 'foo');
		MappingTarget mapped = (MappingTarget) m.call(new Account());
		System.Assert.areEqual('foo', mapped.child.name);
	}

	@IsTest
	private static void fieldValuesCanBeProvidedAsAMap() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).setFields(
			new Map<String, Object>{
				'name' => 'foo',
				'child.name' => 'bar'
			});
		MappingTarget mapped = (MappingTarget) m.call(new Account(Name = 'foo'));
		System.Assert.areEqual('foo', mapped.name);
		System.Assert.areEqual('bar', mapped.child.name);
	}

	@IsTest
	private static void fieldRelationsCanBeMappedToFieldPaths() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).mapField('name', 'Name');
		MappingTarget mapped = (MappingTarget) m.call(new Account(Name = 'foo'));
		System.Assert.areEqual('foo', mapped.name);
	}


	@IsTest
	private static void fieldRelationsCanBeMappedToNestedFieldPaths() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).mapField('child.name', 'Name');
		MappingTarget mapped = (MappingTarget) m.call(new Account(Name = 'foo'));
		System.Assert.areEqual('foo', mapped.child.name);
	}

	@IsTest
	private static void nestedFieldRelationsCanBeMappedToNestedFieldPaths() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).mapField('child.name', 'Account.Name');
		MappingTarget mapped = (MappingTarget) m.call(new Opportunity(Account = new Account(Name = 'foo')));
		System.Assert.areEqual('foo', mapped.child.name);
	}

	@IsTest
	private static void fieldRelationsMappingsCanBeProvidedAsAMap() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).mapFields(
			new Map<String, String>{
				'name' => 'Name',
				'child.name' => 'Name'
			});
		MappingTarget mapped = (MappingTarget) m.call(new Account(Name = 'foo'));
		System.Assert.areEqual('foo', mapped.name);
		System.Assert.areEqual('foo', mapped.child.name);
	}

	@IsTest
	private static void fieldMappingsCanBeProvidedAsAMap() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).mapFields(
			new Map<String, Schema.SObjectField>{
				'name' => Account.Name,
				'child.name' => Account.Name
			});
		MappingTarget mapped = (MappingTarget) m.call(new Account(Name = 'foo'));
		System.Assert.areEqual('foo', mapped.name);
		System.Assert.areEqual('foo', mapped.child.name);
	}

	@IsTest
	private static void objectMappingIsReusableAcrossRecords() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class)
			.setField('name', 'constant')
			.mapField('child.name', 'Name');
		MappingTarget first = (MappingTarget) m.call(new Account(Name = 'first'));
		MappingTarget second = (MappingTarget) m.call(new Account(Name = 'second'));
		System.Assert.areEqual('constant', first.name);
		System.Assert.areEqual('first', first.child.name);
		System.Assert.areEqual('constant', second.name);
		System.Assert.areEqual('second', second.child.name);
	}

	@IsTest
	private static void objectMappingsAddedAfterCallAreUsed() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class).mapField('name', 'Name');
		m.call(new Account(Name = 'first'));
		m.mapField('child.name', 'Description');
		MappingTarget mapped = (MappingTarget) m.call(new Account(Name = 'second', Description = 'desc'));
		System.Assert.areEqual('second', mapped.name);
		System.Assert.areEqual('desc', mapped.child.name);
	}

	@IsTest
	private static void conflictingTargetPathsThrow() {
		Fn.MapToObject m = new Fn.MapToObject(MappingTarget.class)
			.mapField('child', 'Name')
			.mapField('child.name', 'Name');
		try {
			m.call(new Account(Name = 'foo'));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('conflicts'));
		}
	}

	@IsTest
	private static void targetPathBelowAValueThrows() {
		try {
			new Fn.MapToObject(MappingTarget.class).setField('name', 'foo').setField('name.child', 'bar');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('conflicts'));
		}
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
	private static void missingParentReadsAsNull() {
		System.Assert.isNull(Fn.path('Account.Name').read(new Opportunity()));
		System.Assert.isNull(Fn.path('Account.Owner.Name').read(new Opportunity(Account = new Account())));
		System.Assert.isTrue(Fn.Match.field('Account.Name').equals(null).call(new Opportunity()));
		System.Assert.isFalse(Fn.Match.field('Account.Name').equals('Acme').call(new Opportunity()));
	}

	@IsTest
	private static void invalidRelationThrowsEvenWithAParent() {
		try {
			Fn.path('Acount.Name').read(new Opportunity(Account = new Account()));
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

	// ---- direct field reads in conditions ----

	@IsTest
	private static void tokenConditionReadsByNameOnAnotherSObjectType() {
		System.Assert.isTrue(Fn.Match.field(Account.Description).equals('x').call(new Contact(Description = 'x')));
	}

	@IsTest
	private static void caseSensitiveTokenConditionStillMatches() {
		SObjectPredicate exact = Fn.Match.field(Account.Name).caseSensitive().equals('Foo');
		System.Assert.isTrue(exact.call(new Account(Name = 'Foo')));
		System.Assert.isFalse(exact.call(new Account(Name = 'foo')));
	}

	@IsTest
	private static void singleFieldConditionsReportErrorsAsBefore() {
		try {
			Fn.Match.field('Nope').equals(1).call(new Account());
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
		try {
			Fn.Match.field(Account.Name).equals('Foo').call(null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	// ---- remembered comparison kind ----

	@IsTest
	private static void rememberedKindKeepsComparisonsCorrectAcrossRecords() {
		SObjectPredicate over100 = Fn.Match.field(Account.AnnualRevenue).greaterThan(100);
		List<Boolean> results = new List<Boolean>();
		for (Account acc : new List<Account>{
			new Account(AnnualRevenue = 150), new Account(AnnualRevenue = 50), new Account(), new Account(AnnualRevenue = 100.5)
		}) {
			results.add(over100.call(acc));
		}
		System.Assert.areEqual(new List<Boolean>{ true, false, false, true }, results);
	}

	@IsTest
	private static void textThatLooksLikeAnIdStillComparesAsAnId() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		String shortId = ((String) accountId).left(15);
		SObjectPredicate matchesId = Fn.Match.field(Account.Description).equals(accountId);
		// plain text first, so String decides once; the next record's Id-like text must still compare as an Id
		System.Assert.isFalse(matchesId.call(new Account(Description = 'plain text')));
		System.Assert.isTrue(matchesId.call(new Account(Description = shortId)));
	}

	// ---- text matching ----

	@IsTest
	private static void textMatchingIgnoresCaseByDefault() {
		Account acc = new Account(Name = 'Acme Corporation');
		System.Assert.isTrue(Fn.Match.field(Account.Name).contains('CORP').call(acc));
		System.Assert.isTrue(Fn.Match.field(Account.Name).startsWith('acme').call(acc));
		System.Assert.isTrue(Fn.Match.field('Name').endsWith('ATION').call(acc));
		System.Assert.isFalse(Fn.Match.field(Account.Name).contains('Inc').call(acc));
		System.Assert.isFalse(Fn.Match.field(Account.Name).startsWith('Corp').call(acc));
		System.Assert.isFalse(Fn.Match.field(Account.Name).endsWith('Acme').call(acc));
	}

	@IsTest
	private static void textMatchingCanBeCaseSensitive() {
		Account acc = new Account(Name = 'Acme Corporation');
		System.Assert.isTrue(Fn.Match.field(Account.Name).caseSensitive().contains('Corp').call(acc));
		System.Assert.isFalse(Fn.Match.field(Account.Name).caseSensitive().contains('corp').call(acc));
		System.Assert.isFalse(Fn.Match.field(Account.Name).caseSensitive().startsWith('acme').call(acc));
		System.Assert.isFalse(Fn.Match.field(Account.Name).caseSensitive().endsWith('ATION').call(acc));
	}

	@IsTest
	private static void textMatchingNeverMatchesNullAndFollowsRelations() {
		System.Assert.isFalse(Fn.Match.field(Account.Name).contains('a').call(new Account()));
		System.Assert.isTrue(Fn.Match.field('Account.Name').startsWith('Ac').call(new Opportunity(Account = new Account(Name = 'Acme'))));
		System.Assert.isFalse(Fn.Match.field('Account.Name').startsWith('Ac').call(new Opportunity()));
		System.Assert.areEqual(1, SObjectCollection.of(new List<Account>{ new Account(Name = 'Acme'), new Account(Name = 'Globex') })
			.filter(Fn.Match.field(Account.Name).contains('cm')).size());
	}

	@IsTest
	private static void textMatchingRejectsNullTextAndNonTextFields() {
		try {
			Fn.Match.field(Account.Name).contains(null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Text to match must be a non-null String', e.getMessage());
		}
		try {
			Fn.Match.field(Account.AnnualRevenue).startsWith('1').call(new Account(AnnualRevenue = 100));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Text matching is only supported for text fields', e.getMessage());
		}
	}

	// ---- changedTo / changedFrom ----

	@IsTest
	private static void changedToMatchesChangesToAValue() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{ accountId => new Account(Id = accountId, Rating = 'Cold') };
		SObjectPredicate becameHot = Fn.Match.changedTo(Account.Rating, 'Hot', oldRecords);
		System.Assert.isTrue(becameHot.call(new Account(Id = accountId, Rating = 'Hot')));
		System.Assert.isTrue(becameHot.call(new Account(Id = accountId, Rating = 'hot')), 'values compare as in equals()');
		System.Assert.isFalse(becameHot.call(new Account(Id = accountId, Rating = 'Warm')));
		System.Assert.isFalse(becameHot.call(new Account(Id = accountId, Rating = 'Cold')));
	}

	@IsTest
	private static void changedToMatchesNewRecordsWithTheValue() {
		SObjectPredicate becameHot = Fn.Match.changedTo(Account.Rating, 'Hot', null);
		System.Assert.isTrue(becameHot.call(new Account(Rating = 'Hot')));
		System.Assert.isFalse(becameHot.call(new Account(Rating = 'Cold')));
	}

	@IsTest
	private static void changedToNullMatchesClearedValues() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{ accountId => new Account(Id = accountId, AnnualRevenue = 10) };
		System.Assert.isTrue(Fn.Match.changedTo(Account.AnnualRevenue, null, oldRecords).call(new Account(Id = accountId)));
	}

	@IsTest
	private static void changedFromMatchesChangesAwayFromAValue() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{ accountId => new Account(Id = accountId, Rating = 'Cold') };
		SObjectPredicate leftCold = Fn.Match.changedFrom(Account.Rating, 'Cold', oldRecords);
		System.Assert.isTrue(leftCold.call(new Account(Id = accountId, Rating = 'Warm')));
		System.Assert.isTrue(leftCold.call(new Account(Id = accountId)));
		System.Assert.isFalse(leftCold.call(new Account(Id = accountId, Rating = 'Cold')));
		System.Assert.isFalse(Fn.Match.changedFrom(Account.Rating, 'Hot', oldRecords).call(new Account(Id = accountId, Rating = 'Warm')));
	}

	@IsTest
	private static void changedFromNeverMatchesNewRecords() {
		System.Assert.isFalse(Fn.Match.changedFrom(Account.Rating, 'Cold', null).call(new Account(Rating = 'Warm')));
		System.Assert.isFalse(Fn.Match.changedFrom(Account.Rating, null, new Map<Id, SObject>()).call(new Account(Rating = 'Warm')));
	}

	@IsTest
	private static void changedToAndFromCombine() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Map<Id, SObject> oldRecords = new Map<Id, SObject>{ accountId => new Account(Id = accountId, Rating = 'Cold') };
		SObjectPredicate coldToHot = Fn.Match.allOf(
			Fn.Match.changedFrom(Account.Rating, 'Cold', oldRecords),
			Fn.Match.changedTo(Account.Rating, 'Hot', oldRecords)
		);
		System.Assert.isTrue(coldToHot.call(new Account(Id = accountId, Rating = 'Hot')));
		System.Assert.isFalse(coldToHot.call(new Account(Id = accountId, Rating = 'Warm')));
	}
}
