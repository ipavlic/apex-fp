@IsTest(IsParallel=true)
private class OptionalDoubleTest {
	@IsTest
	private static void optionalCanBeNull() {
		OptionalDouble optional = OptionalDouble.of(null);
	}

	@IsTest
	private static void nullIsNotPresent() {
		OptionalDouble optional = OptionalDouble.of(null);
		System.Assert.isFalse(optional.isPresent());
	}

	@IsTest
	private static void getThrowsNoSuchElementExceptionWhenValueIsNotPresent() {
		OptionalDouble optional = OptionalDouble.of(null);
		try {
			Double value = optional.get();
			System.Assert.fail('Exception was not thrown');
		} catch (Exception e) {
			System.Assert.isInstanceOfType(e, NoSuchElementException.class);
		}
	}

	@IsTest
	private static void getReturnsValueWhenValueIsPresent() {
		Double d = 4.51;
		OptionalDouble optional = OptionalDouble.of(d);
		Double value = optional.get();
		System.Assert.areEqual(d, value);
	}

	@IsTest
	private static void orElseReturnsOtherValueWhenValueIsNotPresent() {
		OptionalDouble optional = OptionalDouble.of(null);
		Double other = 1.19;
		Double value = optional.orElse(other);
		System.Assert.areEqual(other, value);
	}

	@IsTest
	private static void orElseThrowThrowsWhenValueIsNotPreset() {
		OptionalDouble optional = OptionalDouble.of(null);
		Double other = 2.71;
		try {
			Double value = optional.orElseThrow(new IllegalArgumentException('test'));
			System.Assert.fail('Exception was not thrown');
		} catch (IllegalArgumentException e) {
			System.Assert.areEqual('test', e.getMessage());
		}
	}

	@IsTest
	private static void orElseThrowReturnsValueWhenValueIsPresent() {
		Double d = 1.3;
		OptionalDouble optional = OptionalDouble.of(d);
		try {
			Double value = optional.orElseThrow(new IllegalArgumentException('test'));
			System.Assert.areEqual(d, value);
		} catch (IllegalArgumentException e) {
			System.Assert.fail('Exception was thrown');
		}
	}

	@IsTest
	private static void emptyIsASingleton() {
		System.Assert.areEqual(OptionalDouble.empty(), OptionalDouble.empty());
	}

	@IsTest
	private static void emptyIsNotPresent() {
		System.Assert.isFalse(OptionalDouble.empty().isPresent());
	}

	private class FallbackSupplier implements OptionalDouble.Supplier {
		public Integer calls = 0;
		public Double call() {
			calls++;
			return 42;
		}
	}

	private class Recorder implements OptionalDouble.Consumer {
		public List<Double> seen = new List<Double>();
		public void call(Double value) {
			seen.add(value);
		}
	}

	@IsTest
	private static void isEmptyIsOppositeOfIsPresent() {
		System.Assert.isTrue(OptionalDouble.empty().isEmpty());
		System.Assert.isFalse(OptionalDouble.of(1).isEmpty());
	}

	@IsTest
	private static void orElseGetOnlyCallsSupplierWhenEmpty() {
		FallbackSupplier supplier = new FallbackSupplier();
		System.Assert.areEqual(1, OptionalDouble.of(1).orElseGet(supplier));
		System.Assert.areEqual(0, supplier.calls);
		System.Assert.areEqual(42, OptionalDouble.empty().orElseGet(supplier));
		System.Assert.areEqual(1, supplier.calls);
	}

	@IsTest
	private static void ifPresentOnlyCallsConsumerWhenPresent() {
		Recorder recorder = new Recorder();
		OptionalDouble.empty().ifPresent(recorder);
		System.Assert.isTrue(recorder.seen.isEmpty());
		OptionalDouble.of(7).ifPresent(recorder);
		System.Assert.areEqual(new List<Double>{7}, recorder.seen);
	}
}
