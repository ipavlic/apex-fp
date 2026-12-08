public with sharing virtual class SObjectStream implements Iterator<SObject>, Iterable<SObject> {
    
	protected Iterator<SObject> recordsIterator;
	// true for a stream made by of(), which only passes its iterator through
	private Boolean isSource = false;

	public static SObjectStream of(Iterable<SObject> records) {
		SObjectStream stream = new SObjectStream(records.iterator());
		stream.isSource = true;
		return stream;
	}

	protected SObjectStream(Iterator<SObject> recordsIterator) {
		this.recordsIterator = recordsIterator;
	}

	public SObjectStream filter(SObjectPredicate predicate) {
		return fuse(STEP_FILTER, predicate, null);
	}

	public SObjectStream remove(SObjectPredicate predicate) {
		return fuse(STEP_REMOVE, predicate, null);
	}

	public SObjectStream mapAll(SObjectToSObjectFunction fn) {
		return fuse(STEP_MAP, null, fn);
	}

	private static final Integer STEP_FILTER = 0;
	private static final Integer STEP_REMOVE = 1;
	private static final Integer STEP_MAP = 2;

	/**
	 * Consecutive filter, remove and mapAll steps are fused into one Pipeline stage, which reads each upstream
	 * record once and applies the steps in order, instead of passing it through one iterator per step.
	 */
	private SObjectStream fuse(Integer kind, SObjectPredicate predicate, SObjectToSObjectFunction fn) {
		// a record already read by hasNext() must still go through the new step, so then the stage is wrapped instead
		if (this instanceof Pipeline && !((Pipeline) this).hasNextRecord) {
			return ((Pipeline) this).withStep(kind, predicate, fn);
		}
		// a source stream only passes its iterator through, so the pipeline can read the iterator directly
		Pipeline pipeline = new Pipeline(this.isSource ? this.recordsIterator : this);
		return pipeline.withStep(kind, predicate, fn);
	}

	/**
	 * Limits the stream to its first `n` records. Upstream records past the limit are never read.
	 */
	public SObjectStream take(Integer n) {
		if (n == null || n < 0) {
			throw new IllegalArgumentException('Number of records to take must be zero or more');
		}
		return new TakeStream(this, n);
	}

	/**
	 * Passes records through while they satisfy `predicate`, and ends the stream at the first record that does not.
	 */
	public SObjectStream takeWhile(SObjectPredicate predicate) {
		return new TakeWhileStream(this, predicate);
	}

	/**
	 * Returns this stream, so it can be used in a for loop or passed where an Iterable is expected.
	 * A stream can be consumed only once.
	 */
	public Iterator<SObject> iterator() {
		return this;
	}

	public OptionalSObject find(SObjectPredicate predicate) {
		while (hasNext()) {
			SObject record = next();
			if (predicate.call(record)) {
				return OptionalSObject.of(record);
			}
		}
		return OptionalSObject.empty();
	}

	public void forEach(SObjectFunction fn) {
		while (hasNext()) {
			SObject record = next();
			fn.call(record);
		}
	}

	public virtual Boolean hasNext() {
		return recordsIterator.hasNext();
	}

	public virtual SObject next() {
		return recordsIterator.next();
	}

	public virtual List<SObject> toList() {
		List<SObject> records = new List<SObject>();
		while (hasNext()) {
			records.add(next());
		}
		return records;
	}

	private class TakeStream extends SObjectStream {
		private final Integer limitCount;
		private Integer taken = 0;

		private TakeStream(Iterator<SObject> recordsIterator, Integer limitCount) {
			super(recordsIterator);
			this.limitCount = limitCount;
		}

		public override Boolean hasNext() {
			return this.taken < this.limitCount && this.recordsIterator.hasNext();
		}

		public override SObject next() {
			if (this.taken >= this.limitCount) {
				throw new NoSuchElementException();
			}
			this.taken++;
			return this.recordsIterator.next();
		}
	}

	private class TakeWhileStream extends SObjectStream {
		private final SObjectPredicate predicate;
		private SObject nextRecord;
		private Boolean hasNextRecord = false;
		private Boolean done = false;

		private TakeWhileStream(Iterator<SObject> recordsIterator, SObjectPredicate predicate) {
			super(recordsIterator);
			this.predicate = predicate;
		}

		public override Boolean hasNext() {
			if (this.hasNextRecord) {
				return true;
			}
			if (this.done) {
				return false;
			}
			if (this.recordsIterator.hasNext()) {
				SObject candidate = this.recordsIterator.next();
				if (this.predicate.call(candidate)) {
					this.nextRecord = candidate;
					this.hasNextRecord = true;
					return true;
				}
			}
			this.done = true;
			return false;
		}

		public override SObject next() {
			if (!hasNext()) {
				throw new NoSuchElementException();
			}
			SObject result = this.nextRecord;
			this.nextRecord = null;
			this.hasNextRecord = false;
			return result;
		}
	}

	private class Pipeline extends SObjectStream {
		// parallel step lists; predicates[i] is set for STEP_FILTER and STEP_REMOVE, functions[i] for STEP_MAP
		private final List<Integer> kinds = new List<Integer>();
		private final List<SObjectPredicate> predicates = new List<SObjectPredicate>();
		private final List<SObjectToSObjectFunction> functions = new List<SObjectToSObjectFunction>();
		private Integer stepCount = 0;
		private SObject nextRecord;
		private Boolean hasNextRecord = false;

		private Pipeline(Iterator<SObject> recordsIterator) {
			super(recordsIterator);
		}

		// returns a new stage, so a stream that was extended twice does not share steps
		private Pipeline withStep(Integer kind, SObjectPredicate predicate, SObjectToSObjectFunction fn) {
			if ((kind == STEP_MAP && fn == null) || (kind != STEP_MAP && predicate == null)) {
				throw new IllegalArgumentException(kind == STEP_MAP ? 'Function must not be null' : 'Predicate must not be null');
			}
			Pipeline extended = new Pipeline(this.recordsIterator);
			extended.kinds.addAll(this.kinds);
			extended.predicates.addAll(this.predicates);
			extended.functions.addAll(this.functions);
			extended.kinds.add(kind);
			extended.predicates.add(predicate);
			extended.functions.add(fn);
			extended.stepCount = this.stepCount + 1;
			return extended;
		}

		public override Boolean hasNext() {
			if (this.hasNextRecord) {
				return true;
			}
			while (this.recordsIterator.hasNext()) {
				SObject candidate = this.recordsIterator.next();
				// a dropped record and a mapping that returns null both look like null here,
				// so the dropped flag keeps null mapping results in the stream
				Boolean dropped = false;
				for (Integer i = 0; i < this.stepCount; i++) {
					Integer kind = this.kinds[i];
					if (kind == STEP_MAP) {
						candidate = this.functions[i].call(candidate);
					} else if (this.predicates[i].call(candidate) != (kind == STEP_FILTER)) {
						dropped = true;
						break;
					}
				}
				if (!dropped) {
					this.nextRecord = candidate;
					this.hasNextRecord = true;
					return true;
				}
			}
			return false;
		}

		public override SObject next() {
			if (!hasNext()) {
				throw new NoSuchElementException();
			}
			SObject result = this.nextRecord;
			this.nextRecord = null;
			this.hasNextRecord = false;
			return result;
		}

		public override List<SObject> toList() {
			List<SObject> records = new List<SObject>();
			if (this.hasNextRecord) {
				records.add(next());
			}
			while (this.recordsIterator.hasNext()) {
				SObject candidate = this.recordsIterator.next();
				Boolean dropped = false;
				for (Integer i = 0; i < this.stepCount; i++) {
					Integer kind = this.kinds[i];
					if (kind == STEP_MAP) {
						candidate = this.functions[i].call(candidate);
					} else if (this.predicates[i].call(candidate) != (kind == STEP_FILTER)) {
						dropped = true;
						break;
					}
				}
				if (!dropped) {
					records.add(candidate);
				}
			}
			return records;
		}
	}
}
