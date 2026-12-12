@IsTest(IsParallel=true)
private class DoubleCollectionTest {
	@IsTest
	private static void sumShouldReturnSumIfItExists() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{100, 150});
		System.Assert.areEqual(250, c.sum().get());
	}

	@IsTest
	private static void maxShouldReturnAMaxIfItExists() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{100, 150, 120});
		System.Assert.areEqual(150, c.max().get());
	}

	@IsTest
	private static void maxShouldReturnEmptyIfItDoesNotExist() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{null, null, null});
		System.Assert.areEqual(OptionalDouble.empty(), c.max());
	}

	@IsTest
	private static void maxSupportsNumbersOutsideDocumentedRange() {
		// https://salesforce.stackexchange.com/questions/9320/what-is-max-and-min-range-for-double-valueof
		Double outsideDocumentedRange = Double.valueOf('-9.9E102');
		DoubleCollection c = DoubleCollection.of(new List<Double>{outsideDocumentedRange});
		System.Assert.areEqual(outsideDocumentedRange, c.max().get());
	}

	@IsTest
	private static void minShouldReturnAMinIfItExists() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{70, 80, 150, 120});
		System.Assert.areEqual(70, c.min().get());
	}

	@IsTest
	private static void minShouldReturnEmptyIfItDoesNotExist() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{null, null, null});
		System.Assert.areEqual(OptionalDouble.empty(), c.min());
	}

	@IsTest
	private static void minSupportsNumbersOutsideDocumentedRange() {
		// https://salesforce.stackexchange.com/questions/9320/what-is-max-and-min-range-for-double-valueof
		Double outsideDocumentedRange = Double.valueOf('9.9E102');
		DoubleCollection c = DoubleCollection.of(new List<Double>{outsideDocumentedRange});
		System.Assert.areEqual(outsideDocumentedRange, c.min().get());
	}

	@IsTest
	private static void averageShouldReturnAverageIfItExists() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{100, 150});
		System.Assert.areEqual(125, c.average().get());
	}

	private class IsGreaterThanTen implements DoublePredicate {
		public Boolean call(Double d) {
			return d != null && d > 10;
		}
	}

	@IsTest
	private static void doublePredicateShouldFilterNumbers() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{null, 20, 5, 23});
		List<Double> filtered = c.filter(new IsGreaterThanTen()).asList();
		System.Assert.areEqual(2, filtered.size());
		System.Assert.areEqual(20, filtered[0]);
		System.Assert.areEqual(23, filtered[1]);
	}

	@IsTest
	private static void nullsShouldBeSummedToEmpty() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{null, null});
		OptionalDouble d = c.sum();
		System.Assert.isFalse(d.isPresent(), 'Result should be empty');
	}

	@IsTest
	private static void asSetShouldReturnASet() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{null, 1, 1, null, 2});
		Set<Double> s = c.asSet();
		System.Assert.areEqual(3, s.size(), 'Set has more than 3 elements');
		System.Assert.isTrue(s.contains(1));
		System.Assert.isTrue(s.contains(2));
	}

	private class DoubleIterable implements Iterable<Double> {
		private final List<Double> items;
		public DoubleIterable(List<Double> items) {
			this.items = items;
		}
		public Iterator<Double> iterator() {
			return this.items.iterator();
		}
	}

	@IsTest
	private static void collectionCanBeBuiltFromNonListIterable() {
		DoubleCollection c = DoubleCollection.of(new DoubleIterable(new List<Double>{1, null, 2}));
		System.Assert.areEqual(new List<Double>{1, null, 2}, c.asList());
		System.Assert.areEqual(3, c.sum().get());
	}

	@IsTest
	private static void collectionIsIndependentOfSourceList() {
		List<Double> source = new List<Double>{1};
		DoubleCollection c = DoubleCollection.of(source);
		source.add(2);
		System.Assert.areEqual(1, c.asList().size());
	}

	@IsTest
	private static void averageIgnoresNulls() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{1, null, 3});
		System.Assert.areEqual(2, c.average().get());
	}

	@IsTest
	private static void averageOfNullsIsEmpty() {
		System.Assert.isFalse(DoubleCollection.of(new List<Double>{null, null}).average().isPresent());
		System.Assert.isFalse(DoubleCollection.of(new List<Double>()).average().isPresent());
	}

	@IsTest
	private static void sizeAndIsEmpty() {
		DoubleCollection c = DoubleCollection.of(new List<Double>{1, null});
		System.Assert.areEqual(2, c.size());
		System.Assert.isFalse(c.isEmpty());
		System.Assert.isTrue(DoubleCollection.of(new List<Double>()).isEmpty());
		System.Assert.areEqual(0, c.filter(new NeverMatches()).size());
	}

	private class NeverMatches implements DoublePredicate {
		public Boolean call(Double d) {
			return false;
		}
	}

	@IsTest
	private static void ofRecordsReadsAField() {
		List<Account> accounts = new List<Account>{ new Account(AnnualRevenue = 100), new Account(), new Account(AnnualRevenue = 50) };
		DoubleCollection c = DoubleCollection.of(accounts, Account.AnnualRevenue);
		System.Assert.areEqual(new List<Double>{ 100, null, 50 }, c.asList());
		System.Assert.areEqual(c.asList(), DoubleCollection.of(accounts, 'AnnualRevenue').asList());
	}

	@IsTest
	private static void ofRecordsReadsARelationPath() {
		List<Opportunity> opportunities = new List<Opportunity>{
			new Opportunity(Account = new Account(AnnualRevenue = 100)),
			new Opportunity()
		};
		System.Assert.areEqual(new List<Double>{ 100, null }, DoubleCollection.of(opportunities, 'Account.AnnualRevenue').asList());
	}

	@IsTest
	private static void ofRecordsReportsUnknownFieldsAndNullRecords() {
		try {
			DoubleCollection.of(new List<Account>{ new Account() }, 'Nope');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.isTrue(e.getMessage().startsWith('Cannot resolve'));
		}
		try {
			DoubleCollection.of(new List<Account>{ null }, 'AnnualRevenue');
			System.Assert.fail();
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('Provided record is null', e.getMessage());
		}
	}

	@IsTest
	private static void ofRecordsDoesNotKeepTheList() {
		List<Account> accounts = new List<Account>{ new Account(AnnualRevenue = 100) };
		DoubleCollection c = DoubleCollection.of(accounts, Account.AnnualRevenue);
		accounts.add(new Account(AnnualRevenue = 50));
		System.Assert.areEqual(1, c.size());
	}
}
