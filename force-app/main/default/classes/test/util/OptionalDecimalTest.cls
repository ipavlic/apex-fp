@IsTest(IsParallel=true)
private class OptionalDecimalTest {
	@IsTest
	private static void optionalCanBeNull() {
		OptionalDecimal optional = OptionalDecimal.of(null);
	}

	@IsTest
	private static void nullIsNotPresent() {
		OptionalDecimal optional = OptionalDecimal.of(null);
		System.Assert.isFalse(optional.isPresent());
	}

	@IsTest
	private static void getThrowsNoSuchElementExceptionWhenValueIsNotPresent() {
		OptionalDecimal optional = OptionalDecimal.of(null);
		try {
			Decimal value = optional.get();
			System.Assert.fail('Exception was not thrown');
		} catch (Exception e) {
			System.Assert.isInstanceOfType(e, NoSuchElementException.class);
		}
	}

	@IsTest
	private static void getReturnsValueWhenValueIsPresent() {
		Decimal d = 4.51;
		OptionalDecimal optional = OptionalDecimal.of(d);
		Decimal value = optional.get();
		System.Assert.areEqual(d, value);
	}

	@IsTest
	private static void orElseReturnsOtherValueWhenValueIsNotPresent() {
		OptionalDecimal optional = OptionalDecimal.of(null);
		Decimal other = 1.19;
		Decimal value = optional.orElse(other);
		System.Assert.areEqual(other, value);
	}

	@IsTest
	private static void orElseThrowThrowsWhenValueIsNotPreset() {
		OptionalDecimal optional = OptionalDecimal.of(null);
		Decimal other = 2.71;
		try {
			Decimal value = optional.orElseThrow(new IllegalArgumentException('test'));
			System.Assert.fail('Exception was not thrown');
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('test', e.getMessage());
		}
	}

	@IsTest
	private static void orElseThrowReturnsValueWhenValueIsPresent() {
		Decimal d = 1.3;
		OptionalDecimal optional = OptionalDecimal.of(d);
		try {
			Decimal value = optional.orElseThrow(new IllegalArgumentException('test'));
			System.Assert.areEqual(d, value);
		} catch (IllegalArgumentException e) {
			System.Assert.fail('Exception was thrown');
		}
	}

	@IsTest
	private static void emptyIsASingleton() {
		System.Assert.areEqual(OptionalDecimal.empty(), OptionalDecimal.empty());
	}

	@IsTest
	private static void emptyIsNotPresent() {
		System.Assert.isFalse(OptionalDecimal.empty().isPresent());
	}

	private class FallbackSupplier implements OptionalDecimal.Supplier {
		public Integer calls = 0;
		public Decimal call() {
			calls++;
			return 42;
		}
	}

	private class Recorder implements OptionalDecimal.Consumer {
		public List<Decimal> seen = new List<Decimal>();
		public void call(Decimal value) {
			seen.add(value);
		}
	}

	@IsTest
	private static void isEmptyIsOppositeOfIsPresent() {
		System.Assert.isTrue(OptionalDecimal.empty().isEmpty());
		System.Assert.isFalse(OptionalDecimal.of(1).isEmpty());
	}

	@IsTest
	private static void orElseGetOnlyCallsSupplierWhenEmpty() {
		FallbackSupplier supplier = new FallbackSupplier();
		System.Assert.areEqual(1, OptionalDecimal.of(1).orElseGet(supplier));
		System.Assert.areEqual(0, supplier.calls);
		System.Assert.areEqual(42, OptionalDecimal.empty().orElseGet(supplier));
		System.Assert.areEqual(1, supplier.calls);
	}

	@IsTest
	private static void ifPresentOnlyCallsConsumerWhenPresent() {
		Recorder recorder = new Recorder();
		OptionalDecimal.empty().ifPresent(recorder);
		System.Assert.isTrue(recorder.seen.isEmpty());
		OptionalDecimal.of(7).ifPresent(recorder);
		System.Assert.areEqual(new List<Decimal>{7}, recorder.seen);
	}
}
