public with sharing class OptionalDouble {
	private static final OptionalDouble EMPTY = new OptionalDouble(null);
	private final Double value;

	public static OptionalDouble of(Double value) {
		return value == null ? EMPTY : new OptionalDouble(value);
	}

	public static OptionalDouble empty() {
		return EMPTY;
	}

	private OptionalDouble(Double value) {
		this.value = value;
	}

	public Boolean isPresent() {
		return this.value != null;
	}

	public Double orElse(Double other) {
		return this.value ?? other;
	}

	public Double orElseThrow(Exception e) {
		if (this.value != null) {
			return value;
		} else {
			throw e;
		}
	}

	public Double get() {
		return this.orElseThrow(new NoSuchElementException('No value present'));
	}

	public Boolean isEmpty() {
		return this.value == null;
	}

	/**
	 * Returns the value if present, otherwise the result of `supplier`. Unlike orElse, the
	 * alternative is only computed when it is needed.
	 */
	public Double orElseGet(Supplier supplier) {
		return this.value != null ? this.value : supplier.call();
	}

	/**
	 * Calls `fn` with the value if it is present; does nothing otherwise.
	 */
	public void ifPresent(Consumer fn) {
		if (this.value != null) {
			fn.call(this.value);
		}
	}

	public interface Supplier {
		Double call();
	}

	public interface Consumer {
		void call(Double value);
	}
}
