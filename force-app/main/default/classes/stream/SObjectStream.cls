public with sharing virtual class SObjectStream implements Iterator<SObject>, Iterable<SObject> {
    
	protected Iterator<SObject> recordsIterator;

	public static SObjectStream of(Iterable<SObject> records) {
		return new SObjectStream(records.iterator());
	}

	protected SObjectStream(Iterator<SObject> recordsIterator) {
		this.recordsIterator = recordsIterator;
	}

	public SObjectStream filter(SObjectPredicate predicate) {
		return new SObjectStreamFilter(this, predicate);
	}

	public SObjectStream remove(SObjectPredicate predicate) {
		return new SObjectStreamRemove(this, predicate);
	}

	public SObjectStream mapAll(SObjectToSObjectFunction fn) {
		return new SObjectStreamMap(this, fn);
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

	public List<SObject> toList() {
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
}
