@IsTest(IsParallel=true)
private class ObjectCollectionTest {
	@IsTest
	private static void asListReturnsItems() {
		ObjectCollection c = ObjectCollection.of(new List<Integer>{1, 2, 3});
		List<Integer> items = (List<Integer>) c.asList(List<Integer>.class);
		System.Assert.areEqual(3, items.size());
		System.Assert.areEqual(1, items.get(0));
		System.Assert.areEqual(2, items.get(1));
		System.Assert.areEqual(3, items.get(2));
	}

	private class ObjectIterable implements Iterable<Object> {
		private final List<Object> items;
		public ObjectIterable(List<Object> items) {
			this.items = items;
		}
		public Iterator<Object> iterator() {
			return this.items.iterator();
		}
	}

	@IsTest
	private static void collectionCanBeBuiltFromNonListIterable() {
		ObjectCollection c = ObjectCollection.of(new ObjectIterable(new List<Object>{1, 2}));
		List<Integer> items = (List<Integer>) c.asList(List<Integer>.class);
		System.Assert.areEqual(new List<Integer>{1, 2}, items);
	}

	@IsTest
	private static void sizeAndIsEmpty() {
		ObjectCollection c = ObjectCollection.of(new List<Object>{1, 'a', null});
		System.Assert.areEqual(3, c.size());
		System.Assert.isFalse(c.isEmpty());
		System.Assert.isTrue(ObjectCollection.of(new List<Object>()).isEmpty());
	}

	private class NameOf implements SObjectToObjectFunction {
		public Object call(SObject record) {
			return record.get('Name');
		}
	}

	@IsTest
	private static void ofRecordsAppliesAFunction() {
		List<Account> accounts = new List<Account>{ new Account(Name = 'Foo'), new Account(Name = 'Bar') };
		ObjectCollection c = ObjectCollection.of(accounts, new NameOf());
		System.Assert.areEqual(new List<String>{ 'Foo', 'Bar' }, (List<String>) c.asList(List<String>.class));
		accounts.add(new Account(Name = 'Baz'));
		System.Assert.areEqual(2, c.size());
	}
}
