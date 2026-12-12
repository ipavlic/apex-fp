public with sharing class DecimalCollection {
	private final List<Decimal> decimals;

	public static DecimalCollection of(Iterable<Decimal> decimals) {
		Object source = decimals;
		if (source instanceof List<Decimal>) {
			// native copy, much cheaper than adding element by element
			return new DecimalCollection(new List<Decimal>((List<Decimal>) source));
		}
		List<Decimal> copied = new List<Decimal>();
		for (Decimal d : decimals) {
			copied.add(d);
		}
		return new DecimalCollection(copied);
	}

	/**
	 * Returns a DecimalCollection of the values of `field` in `records`, in record order, without an intermediate list.
	 * `records` is read, not kept.
	 */
	public static DecimalCollection of(List<SObject> records, Schema.SObjectField field) {
		Integer size = records.size();
		List<Decimal> values = new Decimal[size];
		for (Integer i = 0; i < size; i++) {
			values[i] = (Decimal) records[i].get(field);
		}
		return new DecimalCollection(values);
	}

	/**
	 * Returns a DecimalCollection of the values at `relation`, a field or a relation path such as `Account.AnnualRevenue`,
	 * in record order, without an intermediate list. `records` is read, not kept.
	 */
	public static DecimalCollection of(List<SObject> records, String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = records.size();
		List<Decimal> values = new Decimal[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				values[i] = (Decimal) path.read(records[i]);
			}
			return new DecimalCollection(values);
		}
		// a single field is read directly inside one try; see SObjectCollection.readFailure
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = records[i];
				values[i] = (Decimal) current.get(field);
			}
		} catch (Exception e) {
			path.read(current);
			throw e;
		}
		return new DecimalCollection(values);
	}

	/**
	 * Takes ownership of `decimals` without copying. Only pass lists built inside this class
	 * that nothing else holds a reference to.
	 */
	private DecimalCollection(List<Decimal> decimals) {
		this.decimals = decimals;
	}

	public Integer size() {
		return this.decimals.size();
	}

	public Boolean isEmpty() {
		return this.decimals.isEmpty();
	}

	public List<Decimal> asList() {
		return new List<Decimal>(this.decimals);
	}

	public Set<Decimal> asSet() {
		return new Set<Decimal>(this.decimals);
	}

	public OptionalDecimal sum() {
		Decimal sum;
		for (Decimal d : this.decimals) {
			if (d != null) {
				sum = sum == null ? d : sum + d;
			}
		}
		return OptionalDecimal.of(sum);
	}

	public OptionalDecimal max() {
		Decimal max;
		for (Decimal d : this.decimals) {
			if (d != null) {
				if (max == null) {
					max = d;
				} else {
					max = d > max ? d : max;
				}
			}
		}
		return OptionalDecimal.of(max);
	}

	public OptionalDecimal min() {
		Decimal min;
		for (Decimal d : this.decimals) {
			if (d != null) {
				if (min == null) {
					min = d;
				} else {
					min = d < min ? d : min;
				}
			}
		}
		return OptionalDecimal.of(min);
	}

	public OptionalDecimal average(Integer scale) {
		return this.average(scale, System.RoundingMode.HALF_EVEN);
	}

	public OptionalDecimal average(Integer scale, System.RoundingMode roundingMode) {
		Decimal sum = 0;
		Integer count = 0;
		for (Decimal d : this.decimals) {
			if (d != null) {
				sum += d;
				count++;
			}
		}
		return count == 0 ? OptionalDecimal.empty() : OptionalDecimal.of(sum.divide(count, scale, roundingMode));
	}

	public DecimalCollection filter(DecimalPredicate predicate) {
		List<Decimal> filtered = new List<Decimal>();
		for (Decimal d : this.decimals) {
			if (predicate.call(d)) {
				filtered.add(d);
			}
		}
		return new DecimalCollection(filtered);
	}
}
