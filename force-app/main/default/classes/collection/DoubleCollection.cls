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
