@IsTest(IsParallel=true)
private class SObjectCollectionTest {

	static Id firstUserId = TestUtility.getFakeId(User.SObjectType);
	static Id secondUserId = TestUtility.getFakeId(User.SObjectType);

	static List<Account> testAccounts() {
		return new List<Account>{
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = firstUserId, Name = 'Foo', AnnualRevenue = 100),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = firstUserId, Name = 'Bar', AnnualRevenue = 60),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = secondUserId, Name = 'Foo', AnnualRevenue = 150),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = secondUserId, Name = 'Bar', AnnualRevenue = 150)
		};
	}

	@IsTest
	private static void collectionCanBeInstantiatedFromAList() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{new Account(Name = 'Foo'), new Account(Name = 'Bar')});
		System.Assert.isNotNull(c);
	}

	@IsTest
	private static void sizeReturnsTheNumberOfRecordsInACollection() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{new Account(Name = 'Foo'), new Account(Name = 'Bar')});
		System.Assert.areEqual(2, c.size(), 'Size should be 2');

		c = SObjectCollection.of(new List<Account>());
		System.Assert.areEqual(0, c.size(), 'Size should be 0');
	}

	@IsTest
	private static void pluckIdsWithRelationReturnsIds() {
		Account fooAccount = new Account(Id = TestUtility.getFakeId(Account.SObjectType));
		Account barAccount = new Account(Id = TestUtility.getFakeId(Account.SObjectType));
		List<Opportunity> opportunities = new List<Opportunity>{
			new Opportunity(
				Name = 'Foo',
				Account = fooAccount
			),
			new Opportunity(
				Name = 'Bar',
				Account = barAccount
			)
		};
		SObjectCollection c = SObjectCollection.of(opportunities);
		List<Id> accountIds = c.pluckIds('Account.Id');

		System.Assert.areEqual(2, accountIds.size());
		System.Assert.areEqual(fooAccount.Id, accountIds[0]);
		System.Assert.areEqual(barAccount.Id, accountIds[1]);
	}

	@IsTest
	private static void groupByDates() {
		Date today = Date.today();
		SObjectCollection c = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(
				CloseDate = today,
				Name = 'Today'
			),
			new Opportunity(
				CloseDate = today,
				Name = 'Today'
			),
			new Opportunity(
				CloseDate = today.addDays(1),
				Name = 'Tomorrow'
			)
		});
		Map<Date, List<Opportunity>> oppsByDate = c.groupByDates(Opportunity.CloseDate);
		System.Assert.areEqual(2, oppsByDate.size());
		List<Opportunity> todaysOpps = oppsByDate.get(today);
		System.Assert.areEqual(2, todaysOpps.size());
		for (Opportunity o : todaysOpps) {
			System.Assert.areEqual('Today', o.Name);
		}

		List<Opportunity> tomorrowsOpps = oppsByDate.get(today.addDays(1));
		System.Assert.areEqual(1, tomorrowsOpps.size());
		for (Opportunity o : tomorrowsOpps) {
			System.Assert.areEqual('Tomorrow', o.Name);
		}
	}

	@IsTest
	private static void groupByDatetimes() {
		Datetime now = Datetime.now();
		SObjectCollection c = SObjectCollection.of(new List<Event>{
				new Event(
						ActivityDateTime = now
				),
				new Event(
						ActivityDateTime = now
				),
				new Event(
						ActivityDateTime = now.addHours(1)
				)
		});
		Map<Datetime, List<Event>> eventsByDatetimes = c.groupByDatetimes(Event.ActivityDateTime);
		System.Assert.areEqual(2, eventsByDatetimes.size());
		List<Event> nowEvents = eventsByDatetimes.get(now);
		System.Assert.areEqual(2, nowEvents.size());
		for (Event e : nowEvents) {
			System.Assert.areEqual(now, e.ActivityDateTime);
		}

		List<Event> nextHourEvents = eventsByDatetimes.get(now.addHours(1));
		System.Assert.areEqual(1, nextHourEvents.size());
		for (Event e : nextHourEvents) {
			System.Assert.areEqual(now.addHours(1), e.ActivityDateTime);
		}
	}

	@IsTest
	private static void testAsMap() {
		Map<Id, SObject> recordMap = SObjectCollection.of(testAccounts()).asMap();
		System.Assert.areEqual(4, recordMap.size());
	}

	@IsTest
	private static void testAsTypedMap() {
		List<Account> accounts = testAccounts();
		Map<Id, Account> accountMap = (Map<Id, Account>) SObjectCollection.of(accounts).asMap(Map<Id, Account>.class);
		System.Assert.areEqual(accounts[0], accountMap.get(accounts[0].Id));
	}

	@IsTest
	private static void testDifference() {
		Id accountId1 = TestUtility.getFakeId(Account.SObjectType);
		Id accountId2 = TestUtility.getFakeId(Account.SObjectType);
		Id accountId3 = TestUtility.getFakeId(Account.SObjectType);

		SObjectCollection c1 = SObjectCollection.of(new List<Account>{
			new Account(Id = accountId1, Name = 'Foo')
		});

		SObjectCollection c2 = SObjectCollection.of(new List<Account>{
			new Account(Id = accountId1, Name = 'Bar')
		});

		SObjectCollection diff1 = c1.difference(c2, new Set<Schema.SObjectField>{Account.Name});
		List<Account> diffList1 = diff1.asList();
		System.Assert.areEqual(1, diffList1.size());
		System.Assert.areEqual(accountId1, diffList1[0].Id);

		SObjectCollection diff2 = c1.difference(c2, new Set<Schema.SObjectField>{Account.Name});
		List<Account> diffList2 = diff2.asList();
		System.Assert.areEqual(1, diffList2.size());
		System.Assert.areEqual(accountId1, diffList2[0].Id);

		SObjectCollection diff3 = c1.difference(c2, new Set<Schema.SObjectField>{Account.Name, Account.Id});
		List<Account> diffList3 = diff3.asList();
		System.Assert.areEqual(1, diffList3.size());
		System.Assert.areEqual(accountId1, diffList3[0].Id);

		SObjectCollection c3 = SObjectCollection.of(new List<Account>{
			new Account(Id = accountId1, Name = 'Foo'),
			new Account(Id = accountId2, Name = 'Bar'),
			new Account(Id = accountId3, Name = 'Baz')
		});

		SObjectCollection c4 = SObjectCollection.of(new List<Account>{
			new Account(Id = accountId1, Name = 'Foo'),
			new Account(Id = accountId3, Name = 'Baz')
		});

		SObjectCollection diff4 = c3.difference(c4, new Set<Schema.SObjectField>{Account.Name, Account.Id});
		List<Account> diffList4 = diff4.asList();
		System.Assert.areEqual(1, diffList4.size());
		System.Assert.areEqual(accountId2, diffList4[0].Id);
	}

	@IsTest
	private static void testPluckDecimals() {
		List<Decimal> revenues = SObjectCollection.of(testAccounts()).pluckDecimals(Account.AnnualRevenue);
		System.Assert.areEqual(4, revenues.size());
		System.Assert.areEqual(100.0, revenues[0]);
		System.Assert.areEqual(60.0, revenues[1]);
		System.Assert.areEqual(150.0, revenues[2]);
		System.Assert.areEqual(150.0, revenues[3]);
	}

	@IsTest
	private static void testPluckDecimalsWithRelation() {
		List<Decimal> revenues = SObjectCollection.of(testAccounts()).pluckDecimals('AnnualRevenue');
		System.Assert.areEqual(4, revenues.size());
		System.Assert.areEqual(100.0, revenues[0]);
		System.Assert.areEqual(60.0, revenues[1]);
		System.Assert.areEqual(150.0, revenues[2]);
		System.Assert.areEqual(150.0, revenues[3]);
	}

	@IsTest
	private static void testPluckStrings() {
		List<String> names = SObjectCollection.of(testAccounts()).pluckStrings(Account.Name);
		System.Assert.areEqual(4, names.size());
		System.Assert.areEqual('Foo', names[0]);
		System.Assert.areEqual('Bar', names[1]);
		System.Assert.areEqual('Foo', names[2]);
		System.Assert.areEqual('Bar', names[3]);
	}

	@IsTest
	private static void testPluckStringsWithRelation() {
		List<String> names = SObjectCollection.of(testAccounts()).pluckStrings('Name');
		System.Assert.areEqual(4, names.size());
		System.Assert.areEqual('Foo', names[0]);
		System.Assert.areEqual('Bar', names[1]);
		System.Assert.areEqual('Foo', names[2]);
		System.Assert.areEqual('Bar', names[3]);
	}

	@IsTest
	private static void testPluckIdsAsStrings() {
		List<String> ownerIds = SObjectCollection.of(testAccounts()).pluckStrings(Account.OwnerId);
		System.Assert.areEqual(4, ownerIds.size());
		System.Assert.areEqual(firstUserId, ownerIds[0]);
		System.Assert.areEqual(firstUserId, ownerIds[1]);
		System.Assert.areEqual(secondUserId, ownerIds[2]);
		System.Assert.areEqual(secondUserId, ownerIds[3]);
	}

	@IsTest
	private static void testPluckIds() {
		List<Id> ownerIds = SObjectCollection.of(testAccounts()).pluckIds(Account.OwnerId);
		// workaround for List.contains bug
		Set<Id> idSet = new Set<Id>(ownerIds);
		System.Assert.areEqual(2, idSet.size());
		System.Assert.isTrue(idSet.contains(firstUserId));
		System.Assert.isTrue(idSet.contains(secondUserId));
	}

	@IsTest
	private static void testPluckRecordIds() {
		List<Account> accounts = testAccounts();
		List<Id> recordIds = SObjectCollection.of(accounts).pluckIds();
		System.Assert.areEqual(4, recordIds.size());
		// workaround for List.contains bug
		Set<Id> idSet = new Set<Id>(recordIds);
		System.Assert.isTrue(idSet.contains(accounts[0].Id));
		System.Assert.isTrue(idSet.contains(accounts[1].Id));
		System.Assert.isTrue(idSet.contains(accounts[2].Id));
		System.Assert.isTrue(idSet.contains(accounts[3].Id));
	}

	@IsTest
	private static void testPluckBooleans() {
		List<User> users = new List<User>{
			new User(Title = 'Foo', IsActive = true),
			new User(Title = 'Bar', IsActive = true),
			new User(Title = 'Baz', IsActive = false)
		};
		List<Boolean> active = SObjectCollection.of(users).pluckBooleans(User.IsActive);
		System.Assert.areEqual(3, active.size());
		System.Assert.isTrue(active[0]);
		System.Assert.isTrue(active[1]);
		System.Assert.isFalse(active[2]);
	}

	@IsTest
	private static void testPluckBooleansWithRelation() {
		List<User> users = new List<User>{
				new User(Title = 'Foo', IsActive = true),
				new User(Title = 'Bar', IsActive = true),
				new User(Title = 'Baz', IsActive = false)
		};
		List<Boolean> active = SObjectCollection.of(users).pluckBooleans('IsActive');
		System.Assert.areEqual(3, active.size());
		System.Assert.isTrue(active[0]);
		System.Assert.isTrue(active[1]);
		System.Assert.isFalse(active[2]);
	}

	@IsTest
	private static void testPluckDates() {
		Date today = Date.today();
		List<Opportunity> opps = new List<Opportunity>{
				new Opportunity(CloseDate = today),
				new Opportunity(CloseDate = today.addDays(1)),
				new Opportunity(CloseDate = today.addDays(2))
		};
		List<Date> closeDates = SObjectCollection.of(opps).pluckDates(Opportunity.CloseDate);
		System.Assert.areEqual(3, closeDates.size());
		System.Assert.areEqual(today, closeDates[0]);
		System.Assert.areEqual(today.addDays(1), closeDates[1]);
		System.Assert.areEqual(today.addDays(2), closeDates[2]);
	}

	@IsTest
	private static void testPluckDatesWithRelation() {
		Date today = Date.today();
		List<Opportunity> opps = new List<Opportunity>{
				new Opportunity(CloseDate = today),
				new Opportunity(CloseDate = today.addDays(1)),
				new Opportunity(CloseDate = today.addDays(2))
		};
		List<Date> closeDates = SObjectCollection.of(opps).pluckDates('CloseDate');
		System.Assert.areEqual(3, closeDates.size());
		System.Assert.areEqual(today, closeDates[0]);
		System.Assert.areEqual(today.addDays(1), closeDates[1]);
		System.Assert.areEqual(today.addDays(2), closeDates[2]);
	}

	@IsTest
	private static void testPluckDatetimes() {
		Datetime now = Datetime.now();
		List<Event> events = new List<Event>{
				new Event(ActivityDateTime = now),
				new Event(ActivityDateTime = now.addHours(1))
		};
		List<Datetime> completedDatetimes = SObjectCollection.of(events).pluckDatetimes(Event.ActivityDateTime);
		System.Assert.areEqual(2, completedDatetimes.size());
		System.Assert.areEqual(now, completedDatetimes[0]);
		System.Assert.areEqual(now.addHours(1), completedDatetimes[1]);
	}


	@IsTest
	private static void testPluckDatetimesWithRelation() {
		Datetime now = Datetime.now();
		List<Event> events = new List<Event>{
				new Event(ActivityDateTime = now),
				new Event(ActivityDateTime = now.addHours(1))
		};
		List<Datetime> completedDatetimes = SObjectCollection.of(events).pluckDatetimes('ActivityDateTime');
		System.Assert.areEqual(2, completedDatetimes.size());
		System.Assert.areEqual(now, completedDatetimes[0]);
		System.Assert.areEqual(now.addHours(1), completedDatetimes[1]);
	}

	@IsTest
	private static void testFieldsMatchFilter() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = firstUserId, Name = 'Foo', AnnualRevenue = 100),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = firstUserId, Name = 'Bar', AnnualRevenue = 60),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = secondUserId, Name = 'Foo', AnnualRevenue = 150),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), OwnerId = secondUserId, Name = 'Bar', AnnualRevenue = 150)
		});

		List<Account> filtered = c.filter(Fn.Match.field(Account.AnnualRevenue).eq(150)).asList();
		System.Assert.areEqual(2, filtered.size());

		for (Account a : filtered) {
			System.Assert.areEqual(150, a.AnnualRevenue);
		}
	}

	@IsTest
	private static void testGroupByStrings() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		Map<String, List<Account>> accountsByName = c.groupByStrings(Account.Name);
		System.Assert.areEqual(2, accountsByName.size());
		System.Assert.isTrue(accountsByName.keySet().contains('Foo'));
		System.Assert.isTrue(accountsByName.keySet().contains('Bar'));
		System.Assert.areEqual(2, accountsByName.get('Foo').size());
		System.Assert.areEqual(2, accountsByName.get('Bar').size());
		for (Account a : accountsByName.get('Foo')) {
			System.Assert.areEqual('Foo', a.Name);
		}
		for (Account a : accountsByName.get('Bar')) {
			System.Assert.areEqual('Bar', a.Name);
		}
	}

	@IsTest
	private static void testGroupByStringsApiFieldName() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		Map<String, List<Account>> accountsByName = c.groupByStrings('Name');
		System.Assert.areEqual(2, accountsByName.size());
		System.Assert.isTrue(accountsByName.keySet().contains('Foo'));
		System.Assert.isTrue(accountsByName.keySet().contains('Bar'));
		System.Assert.areEqual(2, accountsByName.get('Foo').size());
		System.Assert.areEqual(2, accountsByName.get('Bar').size());
		for (Account a : accountsByName.get('Foo')) {
			System.Assert.areEqual('Foo', a.Name);
		}
		for (Account a : accountsByName.get('Bar')) {
			System.Assert.areEqual('Bar', a.Name);
		}
	}

	@IsTest
	private static void testGroupByDecimals() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		Map<Decimal, List<Account>> accountsByRevenue = c.groupByDecimals(Account.AnnualRevenue);
		System.Assert.areEqual(3, accountsByRevenue.size());
		System.Assert.isTrue(accountsByRevenue.keySet().contains(60));
		System.Assert.isTrue(accountsByRevenue.keySet().contains(100));
		System.Assert.isTrue(accountsByRevenue.keySet().contains(150));
		System.Assert.areEqual(1, accountsByRevenue.get(60).size());
		System.Assert.areEqual(1, accountsByRevenue.get(100).size());
		System.Assert.areEqual(2, accountsByRevenue.get(150).size());
		for (Account a : accountsByRevenue.get(150)) {
			System.Assert.areEqual(150.0, a.AnnualRevenue);
		}
	}

	@IsTest
	private static void testGroupByDecimalsApiFieldName() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		Map<Decimal, List<Account>> accountsByRevenue = c.groupByDecimals('AnnualRevenue');
		System.Assert.areEqual(3, accountsByRevenue.size());
		System.Assert.isTrue(accountsByRevenue.keySet().contains(60));
		System.Assert.isTrue(accountsByRevenue.keySet().contains(100));
		System.Assert.isTrue(accountsByRevenue.keySet().contains(150));
		System.Assert.areEqual(1, accountsByRevenue.get(60).size());
		System.Assert.areEqual(1, accountsByRevenue.get(100).size());
		System.Assert.areEqual(2, accountsByRevenue.get(150).size());
		for (Account a : accountsByRevenue.get(150)) {
			System.Assert.areEqual(150.0, a.AnnualRevenue);
		}
	}

	@IsTest
	private static void testGroupByIds() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		Map<Id, List<Account>> accountsByOwners = c.groupByIds(Account.OwnerId);
		System.Assert.areEqual(2, accountsByOwners.size());
		System.Assert.isTrue(accountsByOwners.keySet().contains(firstUserId));
		System.Assert.isTrue(accountsByOwners.keySet().contains(secondUserId));
		System.Assert.areEqual(2, accountsByOwners.get(firstUserId).size());
		System.Assert.areEqual(2, accountsByOwners.get(secondUserId).size());
		for (Account a : accountsByOwners.get(firstUserId)) {
			System.Assert.areEqual(firstUserId, a.OwnerId);
		}
	}

	@IsTest
	private static void testGroupByIdsApiFieldName() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		Map<Id, List<Account>> accountsByOwners = c.groupByIds('OwnerId');
		System.Assert.areEqual(2, accountsByOwners.size());
		System.Assert.isTrue(accountsByOwners.keySet().contains(firstUserId));
		System.Assert.isTrue(accountsByOwners.keySet().contains(secondUserId));
		System.Assert.areEqual(2, accountsByOwners.get(firstUserId).size());
		System.Assert.areEqual(2, accountsByOwners.get(secondUserId).size());
		for (Account a : accountsByOwners.get(firstUserId)) {
			System.Assert.areEqual(firstUserId, a.OwnerId);
		}
	}

	@IsTest
	private static void testGroupByBooleans() {
		SObjectCollection c = SObjectCollection.of(new List<User>{
			new User(Title = 'Foo', IsActive = true),
			new User(Title = 'Bar', IsActive = true),
			new User(Title = 'Baz', IsActive = false)
		});
		Map<Boolean, List<User>> usersByActive = c.groupByBooleans(User.IsActive);
		System.Assert.areEqual(2, usersByActive.size());
		System.Assert.isTrue(usersByActive.keySet().contains(true));
		System.Assert.isTrue(usersByActive.keySet().contains(false));
		System.Assert.areEqual(2, usersByActive.get(true).size());
		System.Assert.areEqual(1, usersByActive.get(false).size());
		for (User u : usersByActive.get(true)) {
			System.Assert.isTrue(u.IsActive);
		}
	}

	@IsTest
	private static void testGroupByBooleansApiFieldName() {
		SObjectCollection c = SObjectCollection.of(new List<User>{
			new User(Title = 'Foo', IsActive = true),
			new User(Title = 'Bar', IsActive = true),
			new User(Title = 'Baz', IsActive = false)
		});
		Map<Boolean, List<User>> usersByActive = c.groupByBooleans('IsActive');
		System.Assert.areEqual(2, usersByActive.size());
		System.Assert.isTrue(usersByActive.keySet().contains(true));
		System.Assert.isTrue(usersByActive.keySet().contains(false));
		System.Assert.areEqual(2, usersByActive.get(true).size());
		System.Assert.areEqual(1, usersByActive.get(false).size());
		for (User u : usersByActive.get(true)) {
			System.Assert.isTrue(u.IsActive);
		}
	}

	@IsTest
	private static void pickShouldPickFields() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{
			new Account(Name = 'Test1', AnnualRevenue = 100),
			new Account(Name = 'Test2', AnnualRevenue = 200)
		});
		verifyNamePick(c.pick(new List<Schema.SObjectField>{Account.Name}));
		verifyNamePick(c.pick(new Set<Schema.SObjectField>{Account.Name}));
		verifyNamePick(c.pick(new List<String>{'Name'}));
		verifyNamePick(c.pick(new Set<String>{'Name'}));
	}

	@IsTest
	private static void pickedFieldsShouldHaveValues() {
		SObjectCollection c = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Name = 'Test', Amount = 100, Description = 'Test description')
		});
		List<Opportunity> picked = c.pick(new List<String>{'Name', 'Amount'}).asList();
		System.Assert.areEqual(1, picked.size());
		for (Opportunity opp : picked) {
			System.Assert.areEqual('Test', opp.Name);
			System.Assert.areEqual(100, opp.Amount);
		}
	}

	@IsTest
	private static void pickShouldPickHeterogenousRecords() {
		SObjectCollection c = SObjectCollection.of(new List<SObject>{
			new Account(Name = 'Test1', AnnualRevenue = 100),
			new Opportunity(Name = 'Test1', Description = 'Test description')
		});
		verifyNamePick(c.pick(new List<String>{'Name'}));
		verifyNamePick(c.pick(new Set<String>{'Name'}));
	}

	@IsTest
	private static void pickShouldHaveMatchingObjectTypes() {
		SObjectCollection c = SObjectCollection.of(new List<SObject>{
			new Account(Name = 'Test1', AnnualRevenue = 100),
			new Opportunity(Name = 'Test1', Description = 'Test description')
		});
		List<SObject> picked = c.pick(new List<String>{'Name'}).asList();
		System.Assert.areEqual(Account.SObjectType, picked[0].getSObjectType(), 'First picked element should be an Account.');
		System.Assert.areEqual(Opportunity.SObjectType, picked[1].getSObjectType(), 'Second picked element should be an Opportunity.');
	}

	private static void verifyNamePick(SObjectCollection picked) {
		for (SObject obj : picked.asList()) {
			Map<String, Object> fields = obj.getPopulatedFieldsAsMap();
			System.Assert.areEqual(1, fields.size());
			System.Assert.isTrue(fields.containsKey('Name'));
		}
	}

	static List<Account> testFilterAccounts() {
		List<Account> accounts = new List<Account>{
			new Account(Name = 'Ok', AnnualRevenue = 100),
			new Account(Name = 'Wrong', AnnualRevenue = 60),
			new Account(Name = 'Ok', AnnualRevenue = 150),
			new Account(Name = 'Wrong', AnnualRevenue = 150)
		};
		return accounts;
	}

	@IsTest
	private static void testRelationalFiltering() {
		List<Account> accounts = new List<Account>{
			new Account(Name = 'Ok', AnnualRevenue = 100),
			new Account(Name = 'Wrong', AnnualRevenue = 60)
		};
		List<Opportunity> opps = new List<Opportunity>{
			new Opportunity(
				Name = 'First',
				CloseDate = Date.today().addDays(3),
				Account = accounts[0]
			),
			new Opportunity(
				Name = 'Second',
				CloseDate = Date.today().addDays(6),
				Account = accounts[1]
			)
		};
		SObjectCollection c = SObjectCollection.of(opps);
		List<Opportunity> filtered = c.filter(Fn.Match.field('Account.AnnualRevenue').greaterThan(70)).asList();
		System.Assert.areEqual(1, filtered.size());
		System.Assert.areEqual('First', filtered[0].Name);
	}

	@IsTest
	private static void testHasValue() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		List<Account> filtered = c.filter(Fn.Match.field(Account.BillingCountry).hasValue()).asList();
		System.Assert.areEqual(0, filtered.size());

		filtered = c.filter(Fn.Match.field(Account.Name).hasValue()).asList();
		System.Assert.areEqual(4, filtered.size());

	}

	@IsTest
	private static void testIsIn() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		List<Account> filtered = c.filter(Fn.Match.field(Account.AnnualRevenue).isIn(new Set<Decimal>{60, 150})).asList();
		System.Assert.areEqual(3, filtered.size());
		for (Account acc : filtered) {
			System.Assert.isTrue(acc.AnnualRevenue == 60 || acc.AnnualRevenue == 150);
		}
	}

	@IsTest
	private static void testIsNotIn() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		List<Account> filtered = c.filter(Fn.Match.field(Account.AnnualRevenue).notIn(new Set<Decimal>{60})).asList();
		System.Assert.areEqual(3, filtered.size());
		for (Account acc : filtered) {
			System.Assert.isTrue(acc.AnnualRevenue == 100 || acc.AnnualRevenue == 150);
		}
	}

	@IsTest
	private static void testUnsupportedFilteringType() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		try {
			c.filter(Fn.Match.field(Account.Name).equals(TimeZone.getTimeZone('CET'))).asList();
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('not supported'));
		}
	}

	@IsTest
	private static void testFieldEqualsOkFilter() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.field(Account.Name).equals('Ok')).asList();

		System.Assert.areEqual(2, filtered.size());
		for (Account acc : filtered) {
			System.Assert.areEqual('Ok', acc.Name);
		}

		List<Account> remaining = c.remove(Fn.Match.field(Account.Name).equals('Ok')).asList();

		System.Assert.areEqual(2, remaining.size());
		for (Account acc : remaining) {
			System.Assert.areEqual('Wrong', acc.Name);
		}
	}

	@IsTest
	private static void testMultipleFieldFilter() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		List<Account> filtered = c.filter(Fn.Match.field(Account.Name).equals('Ok').also(Account.AnnualRevenue).gt(100)).asList();

		System.Assert.areEqual(1, filtered.size());
		for (Account acc : filtered) {
			System.Assert.areEqual('Ok', acc.Name);
			System.Assert.isTrue(acc.AnnualRevenue > 100);
		}

		List<Account> remaining = c.remove(Fn.Match.field(Account.Name).equals('Ok').also(Account.AnnualRevenue).gt(100)).asList();

		System.Assert.areEqual(3, remaining.size());
		for (Account acc : remaining) {
			System.Assert.isTrue(acc.AnnualRevenue <= 100 || acc.Name != 'Ok');
		}
	}

	@IsTest
	private static void testSameFieldTokenExclusionCriteria() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.field(Account.Name).equals('Ok').also(Account.Name).neq('Ok')).asList();
		System.Assert.areEqual(0, filtered.size());

		List<Account> remaining = c.remove(Fn.Match.field(Account.Name).equals('Ok').also(Account.Name).neq('Ok')).asList();
		System.Assert.areEqual(4, remaining.size());
	}

	@IsTest
	private static void testSameFieldExclusionCriteria() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.field(Account.Name).equals('Ok').also(Account.Name).neq('Ok')).asList();
		System.Assert.areEqual(0, filtered.size());

		List<Account> remaining = c.remove(Fn.Match.field(Account.Name).equals('Ok').also(Account.Name).neq('Ok')).asList();
		System.Assert.areEqual(4, remaining.size());
	}

	@IsTest
	private static void testLongChaining() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.field(Account.Name).equals('Ok').also(Account.AnnualRevenue).lt(150).also(Account.AnnualRevenue).geq(100)).asList();
		System.Assert.areEqual(1, filtered.size());

		List<Account> remaining = c.remove(Fn.Match.field(Account.Name).equals('Ok').also(Account.AnnualRevenue).lt(150).also(Account.AnnualRevenue).geq(100)).asList();
		System.Assert.areEqual(3, remaining.size());
	}

	@IsTest
	private static void testSameFieldSandwichCriteria() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.field(Account.AnnualRevenue).lt(150).also(Account.AnnualRevenue).gt(60)).asList();
		System.Assert.areEqual(1, filtered.size());

		List<Account> remaining = c.remove(Fn.Match.field(Account.AnnualRevenue).lt(150).also(Account.AnnualRevenue).gt(60)).asList();
		System.Assert.areEqual(3, remaining.size());
	}

	@IsTest
	private static void testSameTokenSandwichCriteria() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.field(Account.AnnualRevenue).lt(150).also(Account.AnnualRevenue).gt(60)).asList();
		System.Assert.areEqual(1, filtered.size());

		List<Account> remaining = c.remove(Fn.Match.field(Account.AnnualRevenue).lt(150).also(Account.AnnualRevenue).gt(60)).asList();
		System.Assert.areEqual(3, remaining.size());
	}

	@IsTest
	private static void testComparisonFilter() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());

		List<Account> filtered = c.filter(Fn.Match.recordFields(new Account(AnnualRevenue = 150))).asList();
		System.Assert.areEqual(2, filtered.size());
		for (Account acc : filtered) {
			System.Assert.areEqual(150, acc.AnnualRevenue);
		}

		List<Account> remaining = c.remove(Fn.Match.recordFields(new Account(AnnualRevenue = 150))).asList();
		System.Assert.areEqual(2, remaining.size());
		for (Account acc : remaining) {
			System.Assert.areNotEqual(150, acc.AnnualRevenue);
		}
	}

	@IsTest
	private static void testListTyping() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		List<SObject> filtered = c.filter(Fn.Match.field(Account.AnnualRevenue).lt(150)).asList(List<Account>.class);
		System.Assert.isInstanceOfType(filtered, List<Account>.class);
		System.Assert.isNotInstanceOfType(filtered, List<Opportunity>.class);

		List<SObject> filteredWithoutType = c.filter(Fn.Match.field(Account.AnnualRevenue).lt(150)).asList();
		// when no type is provided, the returned list is a list of sObjects which can be a list of anything!
		System.Assert.isInstanceOfType(filteredWithoutType, List<Account>.class);
		System.Assert.isInstanceOfType(filteredWithoutType, List<Opportunity>.class);

		List<SObject> remaining = c.remove(Fn.Match.field(Account.AnnualRevenue).lt(150)).asList(List<Account>.class);
		System.Assert.isInstanceOfType(remaining, List<Account>.class);
		System.Assert.isNotInstanceOfType(remaining, List<Opportunity>.class);

		List<SObject> remainingWithoutType = c.remove(Fn.Match.field(Account.AnnualRevenue).lt(150)).asList();
		// when no type is provided, the returned list is a list of sObjects which can be a list of anything!
		System.Assert.isInstanceOfType(remainingWithoutType, List<Account>.class);
		System.Assert.isInstanceOfType(remainingWithoutType, List<Opportunity>.class);
	}

	private class DoubleAmount implements SObjectToSObjectFunction {
		public SObject call(SObject record) {
			record.put('Amount', 2 * (Decimal) record.get('Amount'));
			return record;
		}
	}

	@IsTest
	private static void testMapAll() {
		List<Opportunity> opportunities = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Amount = 100),
			new Opportunity(Amount = 150)
		}).mapAll(new DoubleAmount()).asList();
		System.Assert.areEqual(2, opportunities.size());
		System.Assert.areEqual(200, opportunities[0].Amount);
		System.Assert.areEqual(300, opportunities[1].Amount);
	}

	@IsTest
	private static void testMapSome() {
		List<Opportunity> opportunities = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Amount = 100),
			new Opportunity(Amount = 150)
		}).mapSome(Fn.Match.field('Amount').eq(100), new DoubleAmount()).asList();
		System.Assert.areEqual(2, opportunities.size());
		System.Assert.areEqual(200, opportunities[0].Amount);
		System.Assert.areEqual(150, opportunities[1].Amount);
	}

	@IsTest
	private static void testForEachWithModify() {
		List<Opportunity> opportunities = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Amount = 100),
			new Opportunity(Amount = 150)
		}).forEach(Fn.Modify.setFields(new Opportunity(Amount = 123))).asList();
		System.Assert.areEqual(123, opportunities[0].Amount);
		System.Assert.areEqual(123, opportunities[1].Amount);
	}

	@IsTest
	private static void testMapToDecimal() {
		List<Decimal> amounts = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Amount = 100),
			new Opportunity(Amount = 150)
		}).mapToDecimal(Opportunity.Amount).asList();

		System.Assert.areEqual(100, amounts[0]);
		System.Assert.areEqual(150, amounts[1]);
	}

	@IsTest
	private static void testMapToDouble() {
		List<Double> amounts = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Amount = 100),
			new Opportunity(Amount = 150)
		}).mapToDouble(Opportunity.Amount).asList();

		System.Assert.areEqual(100, amounts[0]);
		System.Assert.areEqual(150, amounts[1]);
	}

	@IsTest
	private static void testFind() {
		List<Account> accounts = new List<Account>{new Account(Name = 'Foo'), new Account(Name = 'Bar')};
		SObjectCollection accountCollection = SObjectCollection.of(accounts);
		OptionalSObject maybeFoo = accountCollection.find(Fn.Match.field(Account.Name).equals('Foo'));
		System.Assert.isTrue(maybeFoo.isPresent());
		System.Assert.areEqual(accounts[0], maybeFoo.get());

		OptionalSObject maybeBaz = accountCollection.find(Fn.Match.field(Account.Name).equals('Baz'));
		System.Assert.isFalse(maybeBaz.isPresent());
	}

	private class MappingTarget {
		public String name;
	}

	@IsTest
	private static void testMapAllToObjects() {
		List<MappingTarget> result = (List<MappingTarget>) SObjectCollection.of(new List<Account>{new Account(Name = 'foo'), new Account(Name = 'bar')})
			.mapAll(
				Fn.MapTo(MappingTarget.class).mapField('name', Account.Name)
			)
			.asList(List<MappingTarget>.class);

		System.Assert.areEqual(2, result.size());
		System.Assert.areEqual('foo', result[0].name);
		System.Assert.areEqual('bar', result[1].name);
	}

	@IsTest
	private static void collectionIsIndependentOfSourceList() {
		List<Account> accounts = new List<Account>{new Account(Name = 'Test1')};
		SObjectCollection c = SObjectCollection.of(accounts);
		accounts.add(new Account(Name = 'Test2'));
		System.Assert.areEqual(1, c.size());
	}

	private class RecordIterable implements Iterable<SObject> {
		private final List<SObject> records;
		public RecordIterable(List<SObject> records) {
			this.records = records;
		}
		public Iterator<SObject> iterator() {
			return this.records.iterator();
		}
	}

	@IsTest
	private static void collectionCanBeBuiltFromNonListIterable() {
		SObjectCollection c = SObjectCollection.of(new RecordIterable(new List<SObject>{
			new Account(Name = 'Test1'),
			new Account(Name = 'Test2')
		}));
		System.Assert.areEqual(2, c.size());
		System.Assert.areEqual('Test2', c.pluckStrings(Account.Name)[1]);
	}

	@IsTest
	private static void chainedOperationsDoNotAffectEachOther() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		SObjectCollection ok = c.filter(Fn.Match.field(Account.Name).equals('Ok'));
		SObjectCollection wrong = c.remove(Fn.Match.field(Account.Name).equals('Ok'));
		System.Assert.areEqual(4, c.size());
		System.Assert.areEqual(2, ok.size());
		System.Assert.areEqual(2, wrong.size());
	}

	@IsTest
	private static void pickSkipsNamesThatAreNotFields() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{
			new Account(Name = 'Test1', AnnualRevenue = 100)
		});
		verifyNamePick(c.pick(new Set<String>{'Name', 'NotAField__c', 'Account.Name'}));
	}

	@IsTest
	private static void pickDoesNotIncludeUnsetFields() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{
			new Account(Name = 'Test1'),
			new Account(Name = 'Test2', AnnualRevenue = 100)
		});
		List<Account> picked = c.pick(new Set<String>{'Name', 'AnnualRevenue'}).asList();
		System.Assert.isFalse(picked[0].isSet('AnnualRevenue'));
		System.Assert.areEqual(100, picked[1].AnnualRevenue);
	}

	@IsTest
	private static void pluckFromEmptyCollectionIsEmpty() {
		SObjectCollection c = SObjectCollection.of(new List<Account>());
		System.Assert.isTrue(c.pluckStrings(Account.Name).isEmpty());
		System.Assert.isTrue(c.pluckStrings('Name').isEmpty());
		System.Assert.isTrue(c.pluckIds().isEmpty());
	}

	@IsTest
	private static void groupByPutsRecordsWithSameKeyTogether() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		Map<String, List<SObject>> grouped = c.groupByStrings(Account.Name);
		System.Assert.areEqual(2, grouped.size());
		System.Assert.areEqual(2, grouped.get('Ok').size());
		System.Assert.areEqual(2, grouped.get('Wrong').size());
	}

	@IsTest
	private static void differenceWithEmptyOrNullOtherReturnsAllRecords() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), Name = 'Foo'),
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), Name = 'Bar')
		});
		Set<Schema.SObjectField> fields = new Set<Schema.SObjectField>{Account.Name};
		System.Assert.areEqual(2, c.difference(SObjectCollection.of(new List<Account>()), fields).size());
		System.Assert.areEqual(2, c.difference(null, fields).size());
	}

	@IsTest
	private static void differenceOfEmptyCollectionIsEmpty() {
		SObjectCollection empty = SObjectCollection.of(new List<Account>());
		SObjectCollection other = SObjectCollection.of(new List<Account>{
			new Account(Id = TestUtility.getFakeId(Account.SObjectType), Name = 'Foo')
		});
		System.Assert.isTrue(empty.difference(other, new Set<Schema.SObjectField>{Account.Name}).isEmpty());
		System.Assert.isTrue(empty.difference(empty, new Set<Schema.SObjectField>{Account.Name}).isEmpty());
	}

	private class CountingPredicate implements SObjectPredicate {
		private final SObjectPredicate wrapped;
		public Integer calls = 0;
		public CountingPredicate(SObjectPredicate wrapped) {
			this.wrapped = wrapped;
		}
		public Boolean call(SObject record) {
			calls++;
			return wrapped.call(record);
		}
	}

	@IsTest
	private static void anyAllNone() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		SObjectPredicate isOk = Fn.Match.field(Account.Name).equals('Ok');
		SObjectPredicate isMissing = Fn.Match.field(Account.Name).equals('Missing');
		SObjectPredicate hasName = Fn.Match.field(Account.Name).hasValue();

		System.Assert.isTrue(c.any(isOk));
		System.Assert.isFalse(c.any(isMissing));
		System.Assert.isTrue(c.all(hasName));
		System.Assert.isFalse(c.all(isOk));
		System.Assert.isTrue(c.none(isMissing));
		System.Assert.isFalse(c.none(isOk));
	}

	@IsTest
	private static void anyAllNoneOnEmptyCollection() {
		SObjectCollection c = SObjectCollection.of(new List<Account>());
		System.Assert.isFalse(c.any(Fn.NotNull));
		System.Assert.isTrue(c.all(Fn.NotNull));
		System.Assert.isTrue(c.none(Fn.NotNull));
	}

	@IsTest
	private static void anyAndAllStopAtFirstDecisiveRecord() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		CountingPredicate anyOk = new CountingPredicate(Fn.Match.field(Account.Name).equals('Ok'));
		c.any(anyOk);
		System.Assert.areEqual(1, anyOk.calls);

		CountingPredicate allOk = new CountingPredicate(Fn.Match.field(Account.Name).equals('Ok'));
		c.all(allOk);
		System.Assert.areEqual(2, allOk.calls);
	}

	@IsTest
	private static void countCountsMatchingRecords() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		System.Assert.areEqual(2, c.count(Fn.Match.field(Account.Name).equals('Ok')));
		System.Assert.areEqual(0, c.count(Fn.Match.field(Account.Name).equals('Missing')));
		System.Assert.areEqual(0, SObjectCollection.of(new List<Account>()).count(Fn.NotNull));
	}

	@IsTest
	private static void firstReturnsFirstRecordOrEmpty() {
		List<Account> accounts = testFilterAccounts();
		System.Assert.areEqual(accounts[0], SObjectCollection.of(accounts).first().get());
		System.Assert.isFalse(SObjectCollection.of(new List<Account>()).first().isPresent());
	}

	@IsTest
	private static void takeReturnsFirstRecords() {
		List<Account> accounts = testFilterAccounts();
		SObjectCollection c = SObjectCollection.of(accounts);
		List<Account> taken = c.take(2).asList();
		System.Assert.areEqual(2, taken.size());
		System.Assert.areEqual(accounts[0], taken[0]);
		System.Assert.areEqual(accounts[1], taken[1]);
		System.Assert.areEqual(0, c.take(0).size());
		System.Assert.areEqual(4, c.take(10).size());
	}

	@IsTest
	private static void takeRejectsNegativeCount() {
		try {
			SObjectCollection.of(testFilterAccounts()).take(-1);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().contains('zero or more'));
		}
	}

	@IsTest
	private static void partitionSplitsRecords() {
		List<Account> accounts = testFilterAccounts();
		SObjectCollection.Partition p = SObjectCollection.of(accounts).partition(Fn.Match.field(Account.Name).equals('Ok'));
		List<Account> matching = p.matching.asList();
		List<Account> rest = p.rest.asList();
		System.Assert.areEqual(2, matching.size());
		System.Assert.areEqual(2, rest.size());
		System.Assert.areEqual(accounts[0], matching[0]);
		System.Assert.areEqual(accounts[2], matching[1]);
		System.Assert.areEqual(accounts[1], rest[0]);
		System.Assert.areEqual(accounts[3], rest[1]);
	}

	@IsTest
	private static void groupBySupportsRelationPaths() {
		Id ownerId = TestUtility.getFakeId(User.SObjectType);
		Account first = new Account(Name = 'First', OwnerId = ownerId);
		Account second = new Account(Name = 'Second');
		SObjectCollection c = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Name = 'A', Account = first),
			new Opportunity(Name = 'B', Account = first),
			new Opportunity(Name = 'C', Account = second)
		});
		Map<String, List<SObject>> byAccountName = c.groupByStrings('Account.Name');
		System.Assert.areEqual(2, byAccountName.get('First').size());
		System.Assert.areEqual(1, byAccountName.get('Second').size());

		Map<Id, List<SObject>> byOwner = c.groupByIds('Account.OwnerId');
		System.Assert.areEqual(2, byOwner.get(ownerId).size());
		System.Assert.areEqual(1, byOwner.get(null).size());
	}

	@IsTest
	private static void groupByFieldTokenAndNameAgree() {
		SObjectCollection c = SObjectCollection.of(testFilterAccounts());
		System.Assert.areEqual(c.groupByDecimals('AnnualRevenue'), c.groupByDecimals(Account.AnnualRevenue));
		System.Assert.areEqual(c.groupByStrings('Name'), c.groupByStrings(Account.Name));
	}

	@IsTest
	private static void groupByDatesAndDatetimesSupportRelationPaths() {
		Date today = Date.today();
		Datetime now = Datetime.now();
		SObjectCollection c = SObjectCollection.of(new List<Case>{
			new Case(Subject = 'A', Contact = new Contact(Birthdate = today)),
			new Case(Subject = 'B', Contact = new Contact(Birthdate = today)),
			new Case(Subject = 'C', Contact = new Contact(Birthdate = today.addDays(1)))
		});
		System.Assert.areEqual(2, c.groupByDates('Contact.Birthdate').get(today).size());

		SObjectCollection events = SObjectCollection.of(new List<Event>{
			new Event(ActivityDateTime = now),
			new Event(ActivityDateTime = now)
		});
		System.Assert.areEqual(2, events.groupByDatetimes('ActivityDateTime').get(now).size());
	}

	@IsTest
	private static void mapToNumbersSupportsRelationPaths() {
		SObjectCollection c = SObjectCollection.of(new List<Opportunity>{
			new Opportunity(Account = new Account(AnnualRevenue = 100)),
			new Opportunity(Account = new Account(AnnualRevenue = 300))
		});
		System.Assert.areEqual(400, c.mapToDecimal('Account.AnnualRevenue').sum().get());
		System.Assert.areEqual(200, c.mapToDouble('Account.AnnualRevenue').average().get());
	}

	@IsTest
	private static void indexByMapsEachKeyToOneRecord() {
		Account first = new Account(Name = 'First', AnnualRevenue = 100);
		Account second = new Account(Name = 'Second', AnnualRevenue = 200);
		SObjectCollection c = SObjectCollection.of(new List<Account>{first, second});
		Map<String, SObject> byName = c.indexByStrings(Account.Name);
		System.Assert.areEqual(2, byName.size());
		System.Assert.areEqual(first, byName.get('First'));
		System.Assert.areEqual(second, byName.get('Second'));
		System.Assert.areEqual(first, c.indexByDecimals('AnnualRevenue').get(100));
	}

	@IsTest
	private static void indexByKeepsLastRecordForDuplicateKeys() {
		List<Account> accounts = testFilterAccounts();
		Map<String, SObject> byName = SObjectCollection.of(accounts).indexByStrings(Account.Name);
		System.Assert.areEqual(2, byName.size());
		System.Assert.areEqual(accounts[2], byName.get('Ok'));
		System.Assert.areEqual(accounts[3], byName.get('Wrong'));
	}

	@IsTest
	private static void indexBySupportsAllKeyTypes() {
		Date today = Date.today();
		Datetime now = Datetime.now();
		Id accountId = TestUtility.getFakeId(Account.SObjectType);
		Contact person = new Contact(DoNotCall = true, Birthdate = today, AccountId = accountId);
		SObjectCollection contacts = SObjectCollection.of(new List<Contact>{person});
		System.Assert.areEqual(person, contacts.indexByBooleans(Contact.DoNotCall).get(true));
		System.Assert.areEqual(person, contacts.indexByBooleans('DoNotCall').get(true));
		System.Assert.areEqual(person, contacts.indexByDates(Contact.Birthdate).get(today));
		System.Assert.areEqual(person, contacts.indexByDates('Birthdate').get(today));
		System.Assert.areEqual(person, contacts.indexByIds(Contact.AccountId).get(accountId));
		System.Assert.areEqual(person, contacts.indexByIds('AccountId').get(accountId));

		Event meeting = new Event(ActivityDateTime = now);
		SObjectCollection events = SObjectCollection.of(new List<Event>{meeting});
		System.Assert.areEqual(meeting, events.indexByDatetimes(Event.ActivityDateTime).get(now));
		System.Assert.areEqual(meeting, events.indexByDatetimes('ActivityDateTime').get(now));

		Account company = new Account(Name = 'Acme', AnnualRevenue = 100);
		SObjectCollection accounts = SObjectCollection.of(new List<Account>{company});
		System.Assert.areEqual(company, accounts.indexByDecimals(Account.AnnualRevenue).get(100));
		System.Assert.areEqual(company, accounts.indexByStrings('Name').get('Acme'));
	}

	@IsTest
	private static void indexBySupportsRelationPaths() {
		Opportunity opp = new Opportunity(Name = 'Opp', Account = new Account(Name = 'Acme'));
		Map<String, SObject> byAccountName = SObjectCollection.of(new List<Opportunity>{opp}).indexByStrings('Account.Name');
		System.Assert.areEqual(opp, byAccountName.get('Acme'));
	}

	@IsTest
	private static void indexByIncludesNullKeys() {
		Account unnamed = new Account();
		Map<String, SObject> byName = SObjectCollection.of(new List<Account>{unnamed}).indexByStrings(Account.Name);
		System.Assert.areEqual(unnamed, byName.get(null));
	}

	private static List<String> names(SObjectCollection c) {
		return c.pluckStrings(Account.Name);
	}

	@IsTest
	private static void sortByTextIsCaseInsensitiveAndStable() {
		List<Account> accounts = new List<Account>{
			new Account(Name = 'b', Description = '1'),
			new Account(Name = 'A', Description = '2'),
			new Account(Name = 'B', Description = '3'),
			new Account(Name = 'a', Description = '4')
		};
		SObjectCollection sorted = SObjectCollection.of(accounts).sortBy(Account.Name);
		System.Assert.areEqual(new List<String>{ 'A', 'a', 'b', 'B' }, names(sorted));
		System.Assert.areEqual(new List<String>{ '2', '4', '1', '3' }, sorted.pluckStrings(Account.Description));
		System.Assert.areEqual('b', accounts[0].Name, 'The original list should be unchanged');
	}

	@IsTest
	private static void sortByDescendingPutsNullsLast() {
		List<Account> accounts = new List<Account>{
			new Account(Name = 'Mid', AnnualRevenue = 100),
			new Account(Name = 'None'),
			new Account(Name = 'Low', AnnualRevenue = 5.5),
			new Account(Name = 'High', AnnualRevenue = 1000)
		};
		SObjectCollection c = SObjectCollection.of(accounts);
		System.Assert.areEqual(new List<String>{ 'None', 'Low', 'Mid', 'High' }, names(c.sortBy(Account.AnnualRevenue)));
		System.Assert.areEqual(
			new List<String>{ 'High', 'Mid', 'Low', 'None' },
			names(c.sortBy(Account.AnnualRevenue, SObjectCollection.SortOrder.DESCENDING))
		);
		System.Assert.areEqual(
			new List<String>{ 'Low', 'Mid', 'High', 'None' },
			names(c.sortBy('AnnualRevenue', SObjectCollection.SortOrder.ASCENDING, SObjectCollection.NullsOrder.LAST))
		);
		System.Assert.areEqual(
			new List<String>{ 'None', 'High', 'Mid', 'Low' },
			names(c.sortBy(Account.AnnualRevenue, SObjectCollection.SortOrder.DESCENDING, SObjectCollection.NullsOrder.FIRST))
		);
	}

	@IsTest
	private static void sortByMixesIntegerAndDecimalValues() {
		List<Account> accounts = new List<Account>{
			new Account(Name = 'Ten', NumberOfEmployees = 10),
			new Account(Name = 'Two', NumberOfEmployees = 2),
			new Account(Name = 'Nine', NumberOfEmployees = 9)
		};
		System.Assert.areEqual(new List<String>{ 'Two', 'Nine', 'Ten' }, names(SObjectCollection.of(accounts).sortBy(Account.NumberOfEmployees)));
	}

	@IsTest
	private static void sortBySupportsDatesDatetimesTimesBooleansAndIds() {
		Date today = Date.today();
		List<Contact> people = new List<Contact>{
			new Contact(LastName = 'Late', Birthdate = today.addDays(2), DoNotCall = true),
			new Contact(LastName = 'Early', Birthdate = today.addDays(-2), DoNotCall = false),
			new Contact(LastName = 'Now', Birthdate = today, DoNotCall = true)
		};
		SObjectCollection contacts = SObjectCollection.of(people);
		System.Assert.areEqual(new List<String>{ 'Early', 'Now', 'Late' }, contacts.sortBy(Contact.Birthdate).pluckStrings(Contact.LastName));
		System.Assert.areEqual(new List<String>{ 'Early', 'Late', 'Now' }, contacts.sortBy(Contact.DoNotCall).pluckStrings(Contact.LastName));
		System.Assert.areEqual(
			new List<String>{ 'Late', 'Now', 'Early' },
			contacts.sortBy(Contact.DoNotCall, SObjectCollection.SortOrder.DESCENDING).pluckStrings(Contact.LastName)
		);

		Datetime now = Datetime.now();
		List<Event> events = new List<Event>{
			new Event(Subject = 'Second', ActivityDateTime = now.addHours(1)),
			new Event(Subject = 'First', ActivityDateTime = now)
		};
		System.Assert.areEqual(new List<String>{ 'First', 'Second' }, SObjectCollection.of(events).sortBy(Event.ActivityDateTime).pluckStrings(Event.Subject));

		List<BusinessHours> hours = new List<BusinessHours>{
			new BusinessHours(Name = 'Nine', MondayStartTime = Time.newInstance(9, 0, 0, 0)),
			new BusinessHours(Name = 'Seven', MondayStartTime = Time.newInstance(7, 0, 0, 0))
		};
		System.Assert.areEqual(new List<String>{ 'Seven', 'Nine' }, SObjectCollection.of(hours).sortBy(BusinessHours.MondayStartTime).pluckStrings(BusinessHours.Name));

		List<Account> accounts = testAccounts();
		List<Id> sortedIds = SObjectCollection.of(new List<Account>{ accounts[2], accounts[0], accounts[1] }).sortBy(Account.Id).pluckIds();
		System.Assert.areEqual(new List<Id>{ accounts[0].Id, accounts[1].Id, accounts[2].Id }, sortedIds);
	}

	@IsTest
	private static void sortByRelationPath() {
		List<Opportunity> opps = new List<Opportunity>{
			new Opportunity(Name = 'Beta deal', Account = new Account(Name = 'beta')),
			new Opportunity(Name = 'No account name', Account = new Account()),
			new Opportunity(Name = 'Alpha deal', Account = new Account(Name = 'Alpha'))
		};
		System.Assert.areEqual(
			new List<String>{ 'No account name', 'Alpha deal', 'Beta deal' },
			SObjectCollection.of(opps).sortBy('Account.Name').pluckStrings(Opportunity.Name)
		);
	}

	@IsTest
	private static void sortByHandlesEmptyAndAllNullCollections() {
		System.Assert.isTrue(SObjectCollection.of(new List<Account>()).sortBy(Account.Name).isEmpty());
		List<Account> unnamed = new List<Account>{ new Account(Description = '1'), new Account(Description = '2') };
		SObjectCollection sorted = SObjectCollection.of(unnamed).sortBy(Account.Name, SObjectCollection.SortOrder.DESCENDING);
		System.Assert.areEqual(new List<String>{ '1', '2' }, sorted.pluckStrings(Account.Description));
	}

	@IsTest
	private static void sortByRejectsNullOrdersAndUnsupportedTypes() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		try {
			c.sortBy(Account.Name, null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Sort order must not be null', e.getMessage());
		}
		try {
			c.sortBy(Account.Name, SObjectCollection.SortOrder.ASCENDING, null);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Nulls order must not be null', e.getMessage());
		}
		try {
			SObjectCollection.of(new List<Attachment>{ new Attachment(Body = Blob.valueOf('x')) }).sortBy(Attachment.Body);
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Cannot sort by values of this type', e.getMessage());
		}
	}

	@IsTest
	private static void distinctByKeepsFirstRecordPerValue() {
		List<Account> accounts = new List<Account>{
			new Account(Name = 'Foo', Description = '1'),
			new Account(Name = 'Bar', Description = '2'),
			new Account(Name = 'Foo', Description = '3'),
			new Account(Description = '4'),
			new Account(Name = 'foo', Description = '5'),
			new Account(Description = '6')
		};
		SObjectCollection distinct = SObjectCollection.of(accounts).distinctBy(Account.Name);
		System.Assert.areEqual(new List<String>{ '1', '2', '4', '5' }, distinct.pluckStrings(Account.Description));
		System.Assert.areEqual(6, accounts.size(), 'The original list should be unchanged');
	}

	@IsTest
	private static void distinctByRelationPathAndNumbers() {
		List<Opportunity> opps = new List<Opportunity>{
			new Opportunity(Name = '1', Amount = 10, Account = new Account(Name = 'Acme')),
			new Opportunity(Name = '2', Amount = 10, Account = new Account(Name = 'Globex')),
			new Opportunity(Name = '3', Amount = 20, Account = new Account(Name = 'Acme'))
		};
		SObjectCollection c = SObjectCollection.of(opps);
		System.Assert.areEqual(new List<String>{ '1', '2' }, c.distinctBy('Account.Name').pluckStrings(Opportunity.Name));
		System.Assert.areEqual(new List<String>{ '1', '3' }, c.distinctBy(Opportunity.Amount).pluckStrings(Opportunity.Name));
		System.Assert.isTrue(SObjectCollection.of(new List<Account>()).distinctBy(Account.Name).isEmpty());
	}

	@IsTest
	static void relationPathsThroughMissingParentsReadAsNull() {
		List<Opportunity> opps = new List<Opportunity>{
			new Opportunity(Name = 'with', Account = new Account(Name = 'Acme')),
			new Opportunity(Name = 'without')
		};
		SObjectCollection c = SObjectCollection.of(opps);
		System.Assert.areEqual(new List<String>{ 'Acme', null }, c.pluckStrings('Account.Name'));
		System.Assert.areEqual(1, c.groupByStrings('Account.Name').get(null).size());
		System.Assert.areEqual(new List<String>{ 'without', 'with' }, c.sortBy('Account.Name').pluckStrings(Opportunity.Name));
		System.Assert.areEqual(2, c.distinctBy('Account.Name').size());
		System.Assert.areEqual(1, c.filter(Fn.Match.field('Account.Name').equals(null)).size());
	}

	// ---- single-field String overloads (direct read) ----

	@IsTest
	private static void singleFieldStringOverloadsMatchTokenOverloads() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		System.Assert.areEqual(c.pluckStrings(Account.Name), c.pluckStrings('Name'));
		System.Assert.areEqual(c.pluckDecimals(Account.AnnualRevenue), c.pluckDecimals('AnnualRevenue'));
		System.Assert.areEqual(c.pluckIds(Account.OwnerId), c.pluckIds('OwnerId'));
		System.Assert.areEqual(c.groupByStrings(Account.Name), c.groupByStrings('Name'));
		System.Assert.areEqual(c.groupByIds(Account.OwnerId), c.groupByIds('OwnerId'));
		System.Assert.areEqual(c.indexByDecimals(Account.AnnualRevenue), c.indexByDecimals('AnnualRevenue'));
		System.Assert.areEqual(c.distinctBy(Account.Name).asList(), c.distinctBy('Name').asList());
		System.Assert.areEqual(c.sortBy(Account.AnnualRevenue).asList(), c.sortBy('AnnualRevenue').asList());
		System.Assert.areEqual(400 + 60, c.mapToDecimal('AnnualRevenue').sum().get());
	}

	@IsTest
	private static void singleFieldStringOverloadsReportUnknownFields() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		List<String> failures = new List<String>();
		try { c.pluckStrings('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		try { c.groupByStrings('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		try { c.indexByStrings('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		try { c.distinctBy('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		try { c.sortBy('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		try { c.mapToDecimal('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		try { c.mapToDouble('Nope'); } catch (IllegalArgumentException e) { failures.add(e.getMessage()); }
		System.Assert.areEqual(7, failures.size());
		for (String message : failures) {
			System.Assert.isTrue(message.startsWith('Cannot resolve'), message);
		}
	}

	@IsTest
	private static void singleFieldStringOverloadsReportNullRecords() {
		SObjectCollection c = SObjectCollection.of(new List<Account>{ new Account(Name = 'Foo'), null });
		try {
			c.pluckStrings('Name');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
		try {
			c.groupByStrings('Name');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	@IsTest
	private static void singleFieldStringOverloadsRethrowWrongTypes() {
		SObjectCollection c = SObjectCollection.of(testAccounts());
		try {
			c.pluckDecimals('Name');
			System.Assert.fail();
		} catch (TypeException e) {
			System.Assert.isNotNull(e.getMessage());
		}
	}

	// ---- chunk ----

	@IsTest
	private static void chunkSplitsRecordsInOrder() {
		List<Account> accounts = testAccounts();
		List<SObjectCollection> chunks = SObjectCollection.of(accounts).chunk(3);
		System.Assert.areEqual(2, chunks.size());
		System.Assert.areEqual(3, chunks[0].size());
		System.Assert.areEqual(1, chunks[1].size());
		System.Assert.areEqual(accounts[0].Id, chunks[0].asList()[0].Id);
		System.Assert.areEqual(accounts[3].Id, chunks[1].asList()[0].Id);
	}

	@IsTest
	private static void chunkOfExactMultipleHasNoEmptyChunk() {
		List<SObjectCollection> chunks = SObjectCollection.of(testAccounts()).chunk(2);
		System.Assert.areEqual(2, chunks.size());
		System.Assert.areEqual(2, chunks[1].size());
		System.Assert.areEqual(1, SObjectCollection.of(testAccounts()).chunk(10).size());
	}

	@IsTest
	private static void chunkOfEmptyCollectionIsEmpty() {
		System.Assert.isTrue(SObjectCollection.of(new List<Account>()).chunk(5).isEmpty());
	}

	@IsTest
	private static void chunkRejectsSizesBelowOne() {
		for (Integer size : new List<Integer>{ 0, -1, null }) {
			try {
				SObjectCollection.of(testAccounts()).chunk(size);
				System.Assert.fail();
			} catch (IllegalArgumentException e) {
				System.Assert.areEqual('Chunk size must be one or more', e.getMessage());
			}
		}
	}

	// ---- children ----

	static Account accountWithContacts(String name, List<String> lastNames) {
		List<String> contacts = new List<String>();
		for (String lastName : lastNames) {
			contacts.add('{"attributes":{"type":"Contact"},"LastName":"' + lastName + '"}');
		}
		String body = '{"attributes":{"type":"Account"},"Name":"' + name + '"';
		if (!lastNames.isEmpty()) {
			body += ',"Contacts":{"totalSize":' + lastNames.size() + ',"done":true,"records":[' + String.join(contacts, ',') + ']}';
		}
		return (Account) System.JSON.deserialize(body + '}', Account.class);
	}

	@IsTest
	private static void childrenCollectsChildRecordsInOrder() {
		SObjectCollection accounts = SObjectCollection.of(new List<Account>{
			accountWithContacts('First', new List<String>{ 'One', 'Two' }),
			accountWithContacts('Empty', new List<String>()),
			accountWithContacts('Second', new List<String>{ 'Three' })
		});
		SObjectCollection contacts = accounts.children('Contacts');
		System.Assert.areEqual(new List<String>{ 'One', 'Two', 'Three' }, contacts.pluckStrings(Contact.LastName));
	}

	@IsTest
	private static void childrenOfEmptyCollectionIsEmpty() {
		System.Assert.isTrue(SObjectCollection.of(new List<Account>()).children('Contacts').isEmpty());
	}

	@IsTest
	private static void childrenRejectsUnknownAndBlankRelationships() {
		SObjectCollection accounts = SObjectCollection.of(new List<Account>{ new Account(Name = 'Foo') });
		try {
			accounts.children('Nope');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve child relationship'), e.getMessage());
		}
		try {
			accounts.children(' ');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Relationship name must not be blank', e.getMessage());
		}
	}
}
