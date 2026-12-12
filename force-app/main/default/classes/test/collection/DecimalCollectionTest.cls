@IsTest(IsParallel=true)
private class DecimalCollectionTest {
	@IsTest
	private static void sumShouldReturnSumIfItExists() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{100, 150});
		System.Assert.areEqual(250, c.sum().get());
	}

	@IsTest
	private static void maxShouldReturnAMaxIfItExists() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{100, 150, 120});
		System.Assert.areEqual(150, c.max().get());
	}

	@IsTest
	private static void maxShouldReturnEmptyIfItDoesNotExist() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{null, null, null});
		System.Assert.areEqual(OptionalDecimal.empty(), c.max());
	}

	@IsTest
	private static void maxSupportsNumbersOutsideDocumentedRange() {
		// https://salesforce.stackexchange.com/questions/9320/what-is-max-and-min-range-for-double-valueof
		Decimal outsideDocumentedRange = Double.valueOf('-9.9E102');
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{outsideDocumentedRange});
		System.Assert.areEqual(outsideDocumentedRange, c.max().get());
	}

	@IsTest
	private static void minShouldReturnAMinIfItExists() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{70, 80, 150, 120});
		System.Assert.areEqual(70, c.min().get());
	}

	@IsTest
	private static void minShouldReturnEmptyIfItDoesNotExist() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{null, null, null});
		System.Assert.areEqual(OptionalDecimal.empty(), c.min());
	}

	@IsTest
	private static void minSupportsNumbersOutsideDocumentedRange() {
		// https://salesforce.stackexchange.com/questions/9320/what-is-max-and-min-range-for-double-valueof
		Decimal outsideDocumentedRange = Double.valueOf('9.9E102');
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{outsideDocumentedRange});
		System.Assert.areEqual(outsideDocumentedRange, c.min().get());
	}

	@IsTest
	private static void averageShouldReturnAverageIfExists() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{100, 150});
		System.Assert.areEqual(125, c.average(0).get());
	}

	@IsTest
	private static void averageShouldReturnAverageIfExistsWithRoundingMode() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{1, 2});
		System.Assert.areEqual(1, c.average(0, System.RoundingMode.DOWN).get());
	}

	private class IsTen implements DecimalPredicate {
		public Boolean call(Decimal d) {
			return d == 10;
		}
	}

	@IsTest
	private static void decimalPredicateShouldFilterNumbers() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{null, 10, null, 20, null, 10});
		List<Decimal> filtered = c.filter(new IsTen()).asList();
		System.Assert.areEqual(2, filtered.size());
		System.Assert.areEqual(10, filtered[0]);
		System.Assert.areEqual(10, filtered[1]);
	}

	@IsTest
	private static void nullsShouldBeSummedToEmpty() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{null, null});
		OptionalDecimal d = c.sum();
		System.Assert.isFalse(d.isPresent(), 'Result should be empty');
	}

	@IsTest
	private static void asSetShouldReturnASet() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{null, 1, 1, null, 2});
		Set<Decimal> s = c.asSet();
		System.Assert.areEqual(3, s.size(), 'Set has more than 3 elements');
		System.Assert.isTrue(s.contains(1));
		System.Assert.isTrue(s.contains(2));
	}

	private class DecimalIterable implements Iterable<Decimal> {
		private final List<Decimal> items;
		public DecimalIterable(List<Decimal> items) {
			this.items = items;
		}
		public Iterator<Decimal> iterator() {
			return this.items.iterator();
		}
	}

	@IsTest
	private static void collectionCanBeBuiltFromNonListIterable() {
		DecimalCollection c = DecimalCollection.of(new DecimalIterable(new List<Decimal>{1, null, 2}));
		System.Assert.areEqual(new List<Decimal>{1, null, 2}, c.asList());
		System.Assert.areEqual(3, c.sum().get());
	}

	@IsTest
	private static void collectionIsIndependentOfSourceList() {
		List<Decimal> source = new List<Decimal>{1};
		DecimalCollection c = DecimalCollection.of(source);
		source.add(2);
		System.Assert.areEqual(1, c.asList().size());
	}

	@IsTest
	private static void averageIgnoresNulls() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{1, null, 3});
		System.Assert.areEqual(2, c.average(0).get());
	}

	@IsTest
	private static void averageOfNullsIsEmpty() {
		System.Assert.isFalse(DecimalCollection.of(new List<Decimal>{null, null}).average(0).isPresent());
		System.Assert.isFalse(DecimalCollection.of(new List<Decimal>()).average(0).isPresent());
	}

	@IsTest
	private static void sizeAndIsEmpty() {
		DecimalCollection c = DecimalCollection.of(new List<Decimal>{1, null});
		System.Assert.areEqual(2, c.size());
		System.Assert.isFalse(c.isEmpty());
		System.Assert.isTrue(DecimalCollection.of(new List<Decimal>()).isEmpty());
		System.Assert.areEqual(0, c.filter(new NeverMatches()).size());
	}

	private class NeverMatches implements DecimalPredicate {
		public Boolean call(Decimal d) {
			return false;
		}
	}

	@IsTest
	private static void ofRecordsReadsAField() {
		List<Account> accounts = new List<Account>{ new Account(AnnualRevenue = 100), new Account(), new Account(AnnualRevenue = 50) };
		DecimalCollection c = DecimalCollection.of(accounts, Account.AnnualRevenue);
		System.Assert.areEqual(new List<Decimal>{ 100, null, 50 }, c.asList());
		System.Assert.areEqual(c.asList(), DecimalCollection.of(accounts, 'AnnualRevenue').asList());
	}

	@IsTest
	private static void ofRecordsReadsARelationPath() {
		List<Opportunity> opportunities = new List<Opportunity>{
			new Opportunity(Account = new Account(AnnualRevenue = 100)),
			new Opportunity()
		};
		System.Assert.areEqual(new List<Decimal>{ 100, null }, DecimalCollection.of(opportunities, 'Account.AnnualRevenue').asList());
	}

	@IsTest
	private static void ofRecordsReportsUnknownFieldsAndNullRecords() {
		try {
			DecimalCollection.of(new List<Account>{ new Account() }, 'Nope');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
		try {
			DecimalCollection.of(new List<Account>{ null }, 'AnnualRevenue');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	@IsTest
	private static void ofRecordsDoesNotKeepTheList() {
		List<Account> accounts = new List<Account>{ new Account(AnnualRevenue = 100) };
		DecimalCollection c = DecimalCollection.of(accounts, Account.AnnualRevenue);
		accounts.add(new Account(AnnualRevenue = 50));
		System.Assert.areEqual(1, c.size());
	}
}
