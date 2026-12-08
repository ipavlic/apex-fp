@IsTest(IsParallel=true)
private class OptionalSObjectTest {
	@IsTest
	private static void optionalCanHoldNull() {
		OptionalSObject optional = OptionalSObject.of(null);
		System.Assert.isNotNull(optional);
	}

	@IsTest
	private static void nullIsNotPresent() {
		OptionalSObject optional = OptionalSObject.of(null);
		System.Assert.isFalse(optional.isPresent());
	}

	@IsTest
	private static void getThrowsNoSuchElementExceptionWhenValueIsNotPresent() {
		OptionalSObject optional = OptionalSObject.of(null);
		try {
			optional.get();
			System.Assert.fail('Exception was not thrown');
		} catch (NoSuchElementException e) {
			System.Assert.isInstanceOfType(e, NoSuchElementException.class);
		}
	}

	@IsTest
	private static void getReturnsValueWhenValueIsPresent() {
		Account account = new Account(Name = 'Foo');
		OptionalSObject optional = OptionalSObject.of(account);
		SObject record = optional.get();
		System.Assert.areEqual(account, record);
	}

	@IsTest
	private static void orElseReturnsOtherValueWhenValueIsNotPresent() {
		OptionalSObject optional = OptionalSObject.of(null);
		SObject other = new Account(Name = 'Foo');
		SObject value = optional.orElse(other);
		System.Assert.areEqual(other, value);
	}

	@IsTest
	private static void orElseThrowThrowsWhenValueIsNotPreset() {
		OptionalSObject optional = OptionalSObject.of(null);
		try {
			optional.orElseThrow(new IllegalArgumentException('test'));
			System.Assert.fail('Exception was not thrown');
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('test', e.getMessage());
		}
	}

	@IsTest
	private static void emptyIsASingleton() {
		System.Assert.areEqual(OptionalSObject.empty(), OptionalSObject.empty());
	}

	@IsTest
	private static void emptyIsNotPresent() {
		System.Assert.isFalse(OptionalSObject.empty().isPresent());
	}

	private class FallbackSupplier implements OptionalSObject.Supplier {
		public Integer calls = 0;
		public SObject call() {
			calls++;
			return new Account(Name = 'Fallback');
		}
	}

	private class Recorder implements SObjectFunction {
		public List<SObject> seen = new List<SObject>();
		public void call(SObject record) {
			seen.add(record);
		}
	}

	@IsTest
	private static void isEmptyIsOppositeOfIsPresent() {
		System.Assert.isTrue(OptionalSObject.empty().isEmpty());
		System.Assert.isFalse(OptionalSObject.of(new Account()).isEmpty());
	}

	@IsTest
	private static void orElseGetOnlyCallsSupplierWhenEmpty() {
		Account present = new Account(Name = 'Present');
		FallbackSupplier supplier = new FallbackSupplier();
		System.Assert.areEqual(present, OptionalSObject.of(present).orElseGet(supplier));
		System.Assert.areEqual(0, supplier.calls);
		System.Assert.areEqual('Fallback', ((Account) OptionalSObject.empty().orElseGet(supplier)).Name);
		System.Assert.areEqual(1, supplier.calls);
	}

	@IsTest
	private static void ifPresentOnlyCallsFunctionWhenPresent() {
		Account present = new Account(Name = 'Present');
		Recorder recorder = new Recorder();
		OptionalSObject.empty().ifPresent(recorder);
		System.Assert.isTrue(recorder.seen.isEmpty());
		OptionalSObject.of(present).ifPresent(recorder);
		System.Assert.areEqual(1, recorder.seen.size());
		System.Assert.areEqual(present, recorder.seen[0]);
	}
}
