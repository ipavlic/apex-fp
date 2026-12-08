public with sharing class OptionalSObject {
	private static final OptionalSObject EMPTY = new OptionalSObject(null);
	private final SObject value;

	public static OptionalSObject of(SObject value) {
		return value == null ? EMPTY : new OptionalSObject(value);
	}

	public static OptionalSObject empty() {
		return EMPTY;
	}

	private OptionalSObject(SObject value) {
		this.value = value;
	}

	public Boolean isPresent() {
		return this.value != null;
	}

	public SObject orElse(SObject other) {
		return this.value ?? other;
	}

	public SObject orElseThrow(Exception e) {
		if (this.value != null) {
			return this.value;
		} else {
			throw e;
		}
	}

	public SObject get() {
		return this.orElseThrow(new NoSuchElementException('No value present'));
	}

	public Boolean isEmpty() {
		return this.value == null;
	}

	/**
	 * Returns the value if present, otherwise the result of `supplier`. Unlike orElse, the
	 * alternative is only computed when it is needed.
	 */
	public SObject orElseGet(Supplier supplier) {
		return this.value != null ? this.value : supplier.call();
	}

	/**
	 * Calls `fn` with the value if it is present; does nothing otherwise.
	 */
	public void ifPresent(SObjectFunction fn) {
		if (this.value != null) {
			fn.call(this.value);
		}
	}

	public interface Supplier {
		SObject call();
	}
}
