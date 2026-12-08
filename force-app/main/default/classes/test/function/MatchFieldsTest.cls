@IsTest(IsParallel=true)
private class MatchFieldsTest {
	@IsTest
	static void isInDecimal() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).isIn(new Set<Decimal>{10.0}).call(new Opportunity(Amount = 10.0)));
	}

	@IsTest
	static void isInDouble() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).isIn(new Set<Double>{10.0}).call(new Opportunity(Amount = 10.0)));
	}

	@IsTest
	static void isInInteger() {
		System.Assert.isTrue(new MatchFields().field(Account.NumberOfEmployees).isIn(new Set<Integer>{10}).call(new Account(NumberOfEmployees = 10)));
	}

	@IsTest
	static void isInLong() {
		System.Assert.isTrue(new MatchFields().field(Account.NumberOfEmployees).isIn(new Set<Long>{10L}).call(new Account(NumberOfEmployees = 10)));
	}

	@IsTest
	static void isInBoolean() {
		System.Assert.isTrue(new MatchFields().field(Contact.DoNotCall).isIn(new Set<Boolean>{false}).call(new Contact(DoNotCall = false)));
		System.Assert.isFalse(new MatchFields().field(Contact.DoNotCall).isIn(new Set<Boolean>{true}).call(new Contact(DoNotCall = false)));
	}

	@IsTest
	static void isInDate() {
		Date today = Date.today();
		System.Assert.isTrue(new MatchFields().field(Event.ActivityDate).isIn(new Set<Date>{today}).call(new Event(ActivityDate = today)));
	}

	@IsTest
	static void isInDatetime() {
		Datetime now = Datetime.now();
		System.Assert.isTrue(new MatchFields().field(Event.ActivityDateTime).isIn(new Set<Datetime>{now}).call(new Event(ActivityDateTime = now)));
	}

	@IsTest
	static void isInId() {
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		System.Assert.isTrue(new MatchFields().field(Opportunity.Id).isIn(new Set<Id>{oppId}).call(new Opportunity(Id = oppId)));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Id).isIn(new Set<Id>{oppId}).call(new Opportunity(Id = TestUtility.getFakeId(Opportunity.SObjectType))));
	}

	@IsTest
	static void isInString() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).isIn(new Set<String>{'foo'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Name).isIn(new Set<String>{'foo'}).call(new Opportunity(Name = 'bar')));
	}

	@IsTest
	static void isInThrowsExceptionForUnsupportedSetTypes() {
		try {
			new MatchFields().field(Opportunity.Name).isIn(new Set<Opportunity>{}).call(new Opportunity(Name = 'foo'));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Provided set type is not supported'));
		}
	}

	@IsTest
	static void isNotIn() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).isNotIn(new Set<String>{'foo'}).call(new Opportunity(Name = 'bar')));
	}

	@IsTest
	static void fieldPathCanBeUsedForMatching() {
		Opportunity opp = new Opportunity(Account = new Account(Name = 'foo'));
		System.Assert.isTrue(new MatchFields().field('Account.Name').equals('foo').call(opp));
		System.Assert.isFalse(new MatchFields().field('Account.Name').equals('bar').call(opp));
	}

	@IsTest
	static void alsoAddsAnotherConditionWithFieldPath() {
		Opportunity opp = new Opportunity(Account = new Account(Name = 'foo'), Name = 'bar');
		System.Assert.isTrue(new MatchFields().field('Account.Name').equals('foo').also('Name').equals('bar').call(opp));
		System.Assert.isFalse(new MatchFields().field('Account.Name').equals('foo').also('Name').equals('baz').call(opp));
	}

	@IsTest
	static void nullEqualsNullIsTrue() {
		Opportunity opp = new Opportunity(Name = null);
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).equals(null).call(opp));
	}

	@IsTest
	static void notNullEqualsNullIsFalse() {
		Opportunity opp = new Opportunity(Name = 'foo');
		System.Assert.isFalse(new MatchFields().field(Opportunity.Name).equals(null).call(opp));
	}

	@IsTest
	static void nullNotEqualsNullIsFalse() {
		Opportunity opp = new Opportunity(Name = null);
		System.Assert.isFalse(new MatchFields().field(Opportunity.Name).notEquals(null).call(opp));
	}

	@IsTest
	static void notNullNotEqualsNullIsTrue() {
		Opportunity opp = new Opportunity(Name = 'foo');
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).notEquals(null).call(opp));
	}

	@IsTest
	static void inequalityComparisonsWithNullReturnFalse() {
		Opportunity opp = new Opportunity(Amount = 10);
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThan(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThanOrEquals(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThan(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThanOrEquals(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).gt(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).geq(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lt(null).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).leq(null).call(opp));
	}

	@IsTest
	static void lessThan() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).lessThan(200).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThan(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThan(50).call(opp));
	}

	@IsTest
	static void lessThanOrEquals() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).lessThanOrEquals(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThanOrEquals(50).call(opp));
	}

	@IsTest
	static void greaterThan() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).greaterThan(50).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThan(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThan(200).call(opp));
	}

	@IsTest
	static void greaterThanOrEquals() {
		Opportunity opp = new Opportunity(Amount = 100);
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).greaterThanOrEquals(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThanOrEquals(200).call(opp));
	}

	@IsTest
	static void extendingAPredicateDoesNotModifyIt() {
		MatchFields base = Fn.Match.field(Opportunity.StageName).equals('Prospecting');
		MatchFields a = base.also(Opportunity.Name).equals('A');
		MatchFields b = base.also(Opportunity.Name).equals('B');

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
		MatchFields m = new MatchFields().field(Opportunity.Amount).greaterThan(100);
		System.Assert.isTrue(m.call(new Opportunity(Amount = 150)));
		System.Assert.isFalse(m.call(new Opportunity(Amount = 50)));
		System.Assert.isFalse(m.call(new Opportunity(Amount = 100)));
	}

	@IsTest
	static void decimalValueComparesWithDecimalField() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).equals(100.5).call(new Opportunity(Amount = 100.5)));
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).lessThan(100.5).call(new Opportunity(Amount = 100)));
	}

	@IsTest
	static void integerValueComparesWithIntegerField() {
		System.Assert.isTrue(new MatchFields().field(Account.NumberOfEmployees).equals(10).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isTrue(new MatchFields().field(Account.NumberOfEmployees).greaterThan(5).call(new Account(NumberOfEmployees = 10)));
	}

	@IsTest
	static void dateValueComparesWithDateField() {
		Date today = Date.today();
		System.Assert.isTrue(new MatchFields().field(Opportunity.CloseDate).lessThan(today.addDays(1)).call(new Opportunity(CloseDate = today)));
		System.Assert.isTrue(new MatchFields().field(Opportunity.CloseDate).equals(today).call(new Opportunity(CloseDate = today)));
	}

	@IsTest
	static void stringValueComparesWithStringField() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).lessThan('b').call(new Opportunity(Name = 'a')));
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).notEquals('b').call(new Opportunity(Name = 'a')));
	}

	@IsTest
	static void mismatchedComparisonTypesThrow() {
		try {
			new MatchFields().field(Opportunity.Name).equals(5).call(new Opportunity(Name = 'foo'));
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Comparison for provided types is not supported', e.getMessage());
		}
	}

	@IsTest
	static void unsupportedSetTypeDoesNotThrowUntilEvaluated() {
		MatchFields m = new MatchFields().field(Opportunity.Name).isIn(new Set<Opportunity>{});
		System.Assert.isNotNull(m);
	}

	@IsTest
	static void inequalitiesAreNotSatisfiedByNullFieldValue() {
		Opportunity opp = new Opportunity(Amount = null);
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThan(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).lessThanOrEquals(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThan(100).call(opp));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).greaterThanOrEquals(100).call(opp));
	}

	@IsTest
	static void notEqualsIsSatisfiedByNullFieldValue() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).notEquals(100).call(new Opportunity(Amount = null)));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Amount).equals(100).call(new Opportunity(Amount = null)));
	}

	// isIn / notIn with lists

	@IsTest
	static void isInAcceptsLists() {
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		Date today = Date.today();
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).isIn(new List<String>{'foo', 'bar'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Name).isIn(new List<String>{'bar'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isTrue(new MatchFields().field(Opportunity.Id).isIn(new List<Id>{oppId}).call(new Opportunity(Id = oppId)));
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).isIn(new List<Decimal>{10.5}).call(new Opportunity(Amount = 10.5)));
		System.Assert.isTrue(new MatchFields().field(Account.NumberOfEmployees).isIn(new List<Integer>{10}).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isTrue(new MatchFields().field(Account.NumberOfEmployees).isIn(new List<Long>{10L}).call(new Account(NumberOfEmployees = 10)));
		System.Assert.isTrue(new MatchFields().field(Opportunity.Amount).isIn(new List<Double>{10.0}).call(new Opportunity(Amount = 10.0)));
		System.Assert.isTrue(new MatchFields().field(Contact.DoNotCall).isIn(new List<Boolean>{false}).call(new Contact(DoNotCall = false)));
		System.Assert.isTrue(new MatchFields().field(Opportunity.CloseDate).isIn(new List<Date>{today}).call(new Opportunity(CloseDate = today)));
		Datetime now = Datetime.now();
		System.Assert.isTrue(new MatchFields().field(Event.ActivityDateTime).isIn(new List<Datetime>{now}).call(new Event(ActivityDateTime = now)));
	}

	@IsTest
	static void notInAcceptsLists() {
		System.Assert.isTrue(new MatchFields().field(Opportunity.Name).notIn(new List<String>{'bar'}).call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(new MatchFields().field(Opportunity.Name).notIn(new List<String>{'foo'}).call(new Opportunity(Name = 'foo')));
	}

	@IsTest
	static void isInRejectsUnsupportedListTypes() {
		try {
			new MatchFields().field(Opportunity.Name).isIn(new List<Opportunity>()).call(new Opportunity(Name = 'foo'));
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
		MatchFields m = new MatchFields();
		MatchFields same = m.addCondition(new Fn.MatchFieldCondition('Name', Fn.BinaryOperation.EQUALS, 'foo'));
		System.Assert.isTrue(m === same);
		System.Assert.isTrue(m.call(new Opportunity(Name = 'foo')));
		System.Assert.isFalse(m.call(new Opportunity(Name = 'bar')));
	}

	@IsTest
	static void booleanDatetimeIdAndTimeComparisons() {
		Datetime now = Datetime.now();
		Id oppId = TestUtility.getFakeId(Opportunity.SObjectType);
		Time nine = Time.newInstance(9, 0, 0, 0);
		System.Assert.isTrue(new MatchFields().field(Contact.DoNotCall).equals(true).call(new Contact(DoNotCall = true)));
		System.Assert.isTrue(new MatchFields().field(Event.ActivityDateTime).lessThan(now.addHours(1)).call(new Event(ActivityDateTime = now)));
		System.Assert.isTrue(new MatchFields().field(Opportunity.Id).equals(oppId).call(new Opportunity(Id = oppId)));
		System.Assert.isTrue(new MatchFields().field(BusinessHours.MondayStartTime).greaterThan(Time.newInstance(8, 0, 0, 0)).call(new BusinessHours(MondayStartTime = nine)));
	}

	@IsTest
	static void textMatchingIsCaseInsensitive() {
		Account company = new Account(Name = 'Acme Corp');
		System.Assert.isTrue(new MatchFields().field(Account.Name).equals('ACME corp').call(company));
		System.Assert.isFalse(new MatchFields().field(Account.Name).notEquals('acme CORP').call(company));
		System.Assert.isTrue(new MatchFields().field(Account.Name).isIn(new Set<String>{ 'acme corp', 'Globex' }).call(company));
		System.Assert.isTrue(new MatchFields().field(Account.Name).isIn(new List<String>{ 'ACME CORP' }).call(company));
		System.Assert.isFalse(new MatchFields().field(Account.Name).notIn(new Set<String>{ 'aCmE cOrP' }).call(company));
		System.Assert.isTrue(new MatchFields().field(Account.Name).notIn(new Set<String>{ 'Acme' }).call(company));
		System.Assert.isTrue(Fn.Match.recordFields(new Account(Name = 'acme corp')).call(company));
	}

	@IsTest
	static void textIsInHandlesNullsAndIds() {
		System.Assert.isTrue(new MatchFields().field(Account.Name).isIn(new Set<String>{ null, 'x' }).call(new Account()));
		System.Assert.isFalse(new MatchFields().field(Account.Name).isIn(new Set<String>{ 'x' }).call(new Account()));
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Account company = new Account(Id = accountId);
		String upper = String.valueOf(accountId).toUpperCase();
		System.Assert.isTrue(new MatchFields().field(Account.Id).isIn(new Set<String>{ upper }).call(company));
		System.Assert.isTrue(new MatchFields().field(Account.Id).isIn(new Set<Id>{ accountId }).call(company));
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
		MatchFields mixed = Fn.Match.field(Account.Name).caseSensitive().equals('Acme').also(Account.Description).equals('BIG');
		System.Assert.isTrue(mixed.call(company));
		IncompleteMatchFields insensitive = Fn.Match.field(Account.Name);
		insensitive.caseSensitive();
		System.Assert.isTrue(insensitive.equals('ACME').call(company), 'caseSensitive() should return a copy');
	}

	@IsTest
	static void recordFieldsCaseSensitive() {
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Account company = new Account(Id = accountId, Name = 'Acme', NumberOfEmployees = 5);
		MatchRecordFields insensitive = Fn.Match.recordFields(new Account(Name = 'ACME', NumberOfEmployees = 5));
		System.Assert.isTrue(insensitive.call(company));
		System.Assert.isFalse(insensitive.caseSensitive().call(company));
		System.Assert.isTrue(insensitive.call(company), 'caseSensitive() should return a copy');
		MatchRecordFields exact = Fn.Match.recordFields(new Account(Id = accountId, Name = 'Acme', NumberOfEmployees = 5)).caseSensitive();
		System.Assert.isTrue(exact.call(company));
		System.Assert.isFalse(exact.call(new Account(Id = accountId, Name = 'Acme', NumberOfEmployees = 6)));
		System.Assert.isFalse(exact.call(new Account(Id = accountId, NumberOfEmployees = 5)));
	}
}
