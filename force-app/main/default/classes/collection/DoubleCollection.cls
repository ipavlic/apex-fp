public with sharing class DoubleCollection {
	private final List<Double> doubles;

	public static DoubleCollection of(Iterable<Double> doubles) {
		Object source = doubles;
		if (source instanceof List<Double>) {
			// native copy, much cheaper than adding element by element
			return new DoubleCollection(new List<Double>((List<Double>) source));
		}
		List<Double> copied = new List<Double>();
		for (Double d : doubles) {
			copied.add(d);
		}
		return new DoubleCollection(copied);
	}

	/**
	 * Returns a DoubleCollection of the values of `field` in `records`, in record order, without an intermediate list.
	 * `records` is read, not kept.
	 */
	public static DoubleCollection of(List<SObject> records, Schema.SObjectField field) {
		Integer size = records.size();
		List<Double> values = new Double[size];
		for (Integer i = 0; i < size; i++) {
			values[i] = (Double) records[i].get(field);
		}
		return new DoubleCollection(values);
	}

	/**
	 * Returns a DoubleCollection of the values at `relation`, a field or a relation path such as `Account.AnnualRevenue`,
	 * in record order, without an intermediate list. `records` is read, not kept.
	 */
	public static DoubleCollection of(List<SObject> records, String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = records.size();
		List<Double> values = new Double[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				values[i] = (Double) path.read(records[i]);
			}
			return new DoubleCollection(values);
		}
		// a single field is read directly inside one try; see SObjectCollection.readFailure
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = records[i];
				values[i] = (Double) current.get(field);
			}
		} catch (Exception e) {
			path.read(current);
			throw e;
		}
		return new DoubleCollection(values);
	}

	/**
	 * Takes ownership of `doubles` without copying. Only pass lists built inside this class
	 * that nothing else holds a reference to.
	 */
	private DoubleCollection(List<Double> doubles) {
		this.doubles = doubles;
	}

	public Integer size() {
		return this.doubles.size();
	}

	public Boolean isEmpty() {
		return this.doubles.isEmpty();
	}

	public List<Double> asList() {
		return new List<Double>(this.doubles);
	}

	public Set<Double> asSet() {
		return new Set<Double>(this.doubles);
	}

	public OptionalDouble sum() {
		Double sum;
		for (Double d : this.doubles) {
			if (d != null) {
				sum = sum == null ? d : sum + d;
			}
		}
		return OptionalDouble.of(sum);
	}

	public OptionalDouble max() {
		Double max;
		for (Double d : this.doubles) {
			if (d != null) {
				if (max == null) {
					max = d;
				} else {
					max = d > max ? d : max;
				}
			}
		}
		return OptionalDouble.of(max);
	}

	public OptionalDouble min() {
		Double min;
		for (Double d : this.doubles) {
			if (d != null) {
				if (min == null) {
					min = d;
				} else {
					min = d < min ? d : min;
				}
			}
		}
		return OptionalDouble.of(min);
	}

	public OptionalDouble average() {
		Double sum = 0;
		Integer count = 0;
		for (Double d : this.doubles) {
			if (d != null) {
				sum += d;
				count++;
			}
		}
		return count == 0 ? OptionalDouble.empty() : OptionalDouble.of(sum / count);
	}

	public DoubleCollection filter(DoublePredicate predicate) {
		List<Double> filtered = new List<Double>();
		for (Double d : this.doubles) {
			if (predicate.call(d)) {
				filtered.add(d);
			}
		}
		return new DoubleCollection(filtered);
	}
}
