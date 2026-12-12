public with sharing class SObjectCollection {

	private final List<SObject> records;

	public static SObjectCollection of(Iterable<SObject> records) {
		Object source = records;
		if (source instanceof List<SObject>) {
			// native copy, much cheaper than adding element by element
			return new SObjectCollection(new List<SObject>((List<SObject>) source));
		}
		List<SObject> copied = new List<SObject>();
		for (SObject record : records) {
			copied.add(record);
		}
		return new SObjectCollection(copied);
	}

	/**
	 * Takes ownership of `records` without copying. Only pass lists built inside this class
	 * that nothing else holds a reference to.
	 */
	private SObjectCollection(List<SObject> records) {
		this.records = records;
	}

	public Integer size() {
		return this.records.size();
	}

	public List<SObject> asList() {
		return new List<SObject>(this.records);
	}

	public List<SObject> asList(Type listType) {
		List<SObject> typedList = (List<SObject>) listType.newInstance();
		typedList.addAll(this.records);
		return typedList;
	}

	public Map<Id, SObject> asMap() {
		return new Map<Id, SObject>(this.records);
	}

	public Map<Id, SObject> asMap(Type mapType) {
		Map<Id, SObject> typedMap = (Map<Id, SObject>) mapType.newInstance();
		typedMap.putAll(this.records);
		return typedMap;
	}

	public SObjectCollection difference(SObjectCollection other, Set<Schema.SObjectField> comparisonFields) {
		if (other == null || other.isEmpty()) {
			// no record has a counterpart, so all of them are different
			return new SObjectCollection(new List<SObject>(this.records));
		}
		List<SObject> different = new List<SObject>();
		if (!this.isEmpty()) {
			Map<Id, SObject> otherMap = new Map<Id, SObject>(other.records);
			List<Schema.SObjectField> fields = new List<Schema.SObjectField>(comparisonFields);
			Integer fieldCount = fields.size();
			for (SObject record : this.records) {
				SObject counterpart = otherMap.get(record.Id);
				if (counterpart == null) {
					different.add(record);
				} else {
					for (Integer i = 0; i < fieldCount; i++) {
						Schema.SObjectField field = fields[i];
						if (record.get(field) != counterpart.get(field)) {
							different.add(record);
							break;
						}
					}
				}
			}
		}
		return new SObjectCollection(different);
	}

	public Boolean isEmpty() {
		return this.records.isEmpty();
	}

	public SObjectCollection filter(SObjectPredicate predicate) {
		List<SObject> filtered = new List<SObject>();
		for (SObject record : this.records) {
			if (predicate.call(record)) {
				filtered.add(record);
			}
		}
		return new SObjectCollection(filtered);
	}

	public SObjectCollection remove(SObjectPredicate predicate) {
		List<SObject> remaining = new List<SObject>();
		for (SObject record : this.records) {
			if (!predicate.call(record)) {
				remaining.add(record);
			}
		}
		return new SObjectCollection(remaining);
	}

	/**
	 * Returns true if at least one record satisfies `predicate`. Stops at the first match.
	 */
	public Boolean any(SObjectPredicate predicate) {
		for (SObject record : this.records) {
			if (predicate.call(record)) {
				return true;
			}
		}
		return false;
	}

	/**
	 * Returns true if every record satisfies `predicate`, including when the collection is empty.
	 * Stops at the first record that does not.
	 */
	public Boolean all(SObjectPredicate predicate) {
		for (SObject record : this.records) {
			if (!predicate.call(record)) {
				return false;
			}
		}
		return true;
	}

	/**
	 * Returns true if no record satisfies `predicate`, including when the collection is empty.
	 * Stops at the first match.
	 */
	public Boolean none(SObjectPredicate predicate) {
		return !any(predicate);
	}

	public Integer count(SObjectPredicate predicate) {
		Integer matching = 0;
		for (SObject record : this.records) {
			if (predicate.call(record)) {
				matching++;
			}
		}
		return matching;
	}

	public OptionalSObject first() {
		return this.records.isEmpty() ? OptionalSObject.empty() : OptionalSObject.of(this.records[0]);
	}

	/**
	 * Returns a collection of the first `n` records, or all records if there are fewer than `n`.
	 */
	public SObjectCollection take(Integer n) {
		if (n == null || n < 0) {
			throw new IllegalArgumentException('Number of records to take must be zero or more');
		}
		Integer size = Math.min(n, this.records.size());
		List<SObject> taken = new SObject[size];
		for (Integer i = 0; i < size; i++) {
			taken[i] = this.records[i];
		}
		return new SObjectCollection(taken);
	}

	/**
	 * Splits the records into consecutive collections of `size` records each, in order. The last one holds
	 * the rest and can be smaller. An empty collection gives an empty list.
	 */
	public List<SObjectCollection> chunk(Integer size) {
		if (size == null || size < 1) {
			throw new IllegalArgumentException('Chunk size must be one or more');
		}
		Integer total = this.records.size();
		List<SObjectCollection> chunks = new List<SObjectCollection>();
		for (Integer start = 0; start < total; start += size) {
			Integer chunkSize = Math.min(size, total - start);
			List<SObject> chunked = new SObject[chunkSize];
			for (Integer i = 0; i < chunkSize; i++) {
				chunked[i] = this.records[start + i];
			}
			chunks.add(new SObjectCollection(chunked));
		}
		return chunks;
	}

	/**
	 * Returns the child records of every record under `relationshipName`, such as `Contacts` on Accounts queried
	 * with a subquery, as one collection: each record's children in order, then the next record's.
	 * Records without children for the relationship add nothing.
	 */
	public SObjectCollection children(String relationshipName) {
		if (String.isBlank(relationshipName)) {
			throw new IllegalArgumentException('Relationship name must not be blank');
		}
		List<SObject> all = new List<SObject>();
		SObject current;
		try {
			for (SObject record : this.records) {
				current = record;
				List<SObject> related = record.getSObjects(relationshipName);
				if (related != null) {
					all.addAll(related);
				}
			}
		} catch (SObjectException e) {
			throw new IllegalArgumentException(String.format('Cannot resolve child relationship "{0}" on {1} object', new String[]{
				relationshipName, current.getSObjectType().getDescribe().getName()
			}));
		} catch (NullPointerException e) {
			throw new IllegalArgumentException('Provided record is null');
		}
		return new SObjectCollection(all);
	}

	/**
	 * Splits the collection in a single pass into records that satisfy `predicate` and records that do not.
	 */
	public Partition partition(SObjectPredicate predicate) {
		List<SObject> matching = new List<SObject>();
		List<SObject> rest = new List<SObject>();
		for (SObject record : this.records) {
			if (predicate.call(record)) {
				matching.add(record);
			} else {
				rest.add(record);
			}
		}
		return new Partition(new SObjectCollection(matching), new SObjectCollection(rest));
	}

	public class Partition {
		public final SObjectCollection matching;
		public final SObjectCollection rest;

		private Partition(SObjectCollection matching, SObjectCollection rest) {
			this.matching = matching;
			this.rest = rest;
		}
	}

	/**
	 * Single-field String overloads read with `get(field)` inside one try around the whole loop, instead of
	 * going through `FieldPath.read`, which checks its arguments and sets up a try for every record.
	 * When that loop fails, reading the failing record again through the path throws the same error
	 * `read` would have thrown (a null record or a field that cannot be resolved). Other errors, such as
	 * a value of the wrong type, are rethrown unchanged.
	 */
	private static Exception readFailure(Fn.FieldPath path, SObject record, Exception e) {
		path.read(record);
		return e;
	}

	// pluck: one specialized loop per type and access mode (token or path) keeps casts and
	// path resolution out of the hot path. Results are pre-sized to avoid list growth.

	public List<Boolean> pluckBooleans(Schema.SObjectField field) {
		Integer size = this.records.size();
		List<Boolean> results = new Boolean[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = (Boolean) this.records[i].get(field);
		}
		return results;
	}

	public List<Boolean> pluckBooleans(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<Boolean> results = new Boolean[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				results[i] = (Boolean) path.read(this.records[i]);
			}
			return results;
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				results[i] = (Boolean) current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return results;
	}

	public List<Date> pluckDates(Schema.SObjectField field) {
		Integer size = this.records.size();
		List<Date> results = new Date[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = (Date) this.records[i].get(field);
		}
		return results;
	}

	public List<Date> pluckDates(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<Date> results = new Date[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				results[i] = (Date) path.read(this.records[i]);
			}
			return results;
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				results[i] = (Date) current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return results;
	}

	public List<Datetime> pluckDatetimes(Schema.SObjectField field) {
		Integer size = this.records.size();
		List<Datetime> results = new Datetime[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = (Datetime) this.records[i].get(field);
		}
		return results;
	}

	public List<Datetime> pluckDatetimes(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<Datetime> results = new Datetime[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				results[i] = (Datetime) path.read(this.records[i]);
			}
			return results;
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				results[i] = (Datetime) current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return results;
	}

	public List<Decimal> pluckDecimals(Schema.SObjectField field) {
		Integer size = this.records.size();
		List<Decimal> results = new Decimal[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = (Decimal) this.records[i].get(field);
		}
		return results;
	}

	public List<Decimal> pluckDecimals(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<Decimal> results = new Decimal[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				results[i] = (Decimal) path.read(this.records[i]);
			}
			return results;
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				results[i] = (Decimal) current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return results;
	}

	public List<Id> pluckIds() {
		Integer size = this.records.size();
		List<Id> results = new Id[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = this.records[i].Id;
		}
		return results;
	}

	public List<Id> pluckIds(Schema.SObjectField field) {
		Integer size = this.records.size();
		List<Id> results = new Id[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = (Id) this.records[i].get(field);
		}
		return results;
	}

	public List<Id> pluckIds(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<Id> results = new Id[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				results[i] = (Id) path.read(this.records[i]);
			}
			return results;
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				results[i] = (Id) current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return results;
	}

	public List<String> pluckStrings(Schema.SObjectField field) {
		Integer size = this.records.size();
		List<String> results = new String[size];
		for (Integer i = 0; i < size; i++) {
			results[i] = (String) this.records[i].get(field);
		}
		return results;
	}

	public List<String> pluckStrings(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<String> results = new String[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				results[i] = (String) path.read(this.records[i]);
			}
			return results;
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				results[i] = (String) current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return results;
	}

	// groupBy: a single get per record, and a put only when a new key appears.
	// Token overloads read the field directly; String overloads accept relation paths such as 'Account.OwnerId'.

	public Map<Boolean, List<SObject>> groupByBooleans(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Boolean, List<SObject>> grouped = new Map<Boolean, List<SObject>>();
		if (field == null) {
			for (SObject rec : this.records) {
				Boolean key = (Boolean) path.read(rec);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
			return grouped;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				Boolean key = (Boolean) rec.get(field);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return grouped;
	}

	public Map<Boolean, List<SObject>> groupByBooleans(Schema.SObjectField field) {
		Map<Boolean, List<SObject>> grouped = new Map<Boolean, List<SObject>>();
		for (SObject rec : this.records) {
			Boolean key = (Boolean) rec.get(field);
			List<SObject> bucket = grouped.get(key);
			if (bucket == null) {
				bucket = new List<SObject>();
				grouped.put(key, bucket);
			}
			bucket.add(rec);
		}
		return grouped;
	}

	public Map<Date, List<SObject>> groupByDates(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Date, List<SObject>> grouped = new Map<Date, List<SObject>>();
		if (field == null) {
			for (SObject rec : this.records) {
				Date key = (Date) path.read(rec);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
			return grouped;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				Date key = (Date) rec.get(field);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return grouped;
	}

	public Map<Date, List<SObject>> groupByDates(Schema.SObjectField field) {
		Map<Date, List<SObject>> grouped = new Map<Date, List<SObject>>();
		for (SObject rec : this.records) {
			Date key = (Date) rec.get(field);
			List<SObject> bucket = grouped.get(key);
			if (bucket == null) {
				bucket = new List<SObject>();
				grouped.put(key, bucket);
			}
			bucket.add(rec);
		}
		return grouped;
	}

	public Map<Datetime, List<SObject>> groupByDatetimes(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Datetime, List<SObject>> grouped = new Map<Datetime, List<SObject>>();
		if (field == null) {
			for (SObject rec : this.records) {
				Datetime key = (Datetime) path.read(rec);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
			return grouped;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				Datetime key = (Datetime) rec.get(field);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return grouped;
	}

	public Map<Datetime, List<SObject>> groupByDatetimes(Schema.SObjectField field) {
		Map<Datetime, List<SObject>> grouped = new Map<Datetime, List<SObject>>();
		for (SObject rec : this.records) {
			Datetime key = (Datetime) rec.get(field);
			List<SObject> bucket = grouped.get(key);
			if (bucket == null) {
				bucket = new List<SObject>();
				grouped.put(key, bucket);
			}
			bucket.add(rec);
		}
		return grouped;
	}

	public Map<Decimal, List<SObject>> groupByDecimals(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Decimal, List<SObject>> grouped = new Map<Decimal, List<SObject>>();
		if (field == null) {
			for (SObject rec : this.records) {
				Decimal key = (Decimal) path.read(rec);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
			return grouped;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				Decimal key = (Decimal) rec.get(field);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return grouped;
	}

	public Map<Decimal, List<SObject>> groupByDecimals(Schema.SObjectField field) {
		Map<Decimal, List<SObject>> grouped = new Map<Decimal, List<SObject>>();
		for (SObject rec : this.records) {
			Decimal key = (Decimal) rec.get(field);
			List<SObject> bucket = grouped.get(key);
			if (bucket == null) {
				bucket = new List<SObject>();
				grouped.put(key, bucket);
			}
			bucket.add(rec);
		}
		return grouped;
	}

	public Map<Id, List<SObject>> groupByIds(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Id, List<SObject>> grouped = new Map<Id, List<SObject>>();
		if (field == null) {
			for (SObject rec : this.records) {
				Id key = (Id) path.read(rec);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
			return grouped;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				Id key = (Id) rec.get(field);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return grouped;
	}

	public Map<Id, List<SObject>> groupByIds(Schema.SObjectField field) {
		Map<Id, List<SObject>> grouped = new Map<Id, List<SObject>>();
		for (SObject rec : this.records) {
			Id key = (Id) rec.get(field);
			List<SObject> bucket = grouped.get(key);
			if (bucket == null) {
				bucket = new List<SObject>();
				grouped.put(key, bucket);
			}
			bucket.add(rec);
		}
		return grouped;
	}

	public Map<String, List<SObject>> groupByStrings(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<String, List<SObject>> grouped = new Map<String, List<SObject>>();
		if (field == null) {
			for (SObject rec : this.records) {
				String key = (String) path.read(rec);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
			return grouped;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				String key = (String) rec.get(field);
				List<SObject> bucket = grouped.get(key);
				if (bucket == null) {
					bucket = new List<SObject>();
					grouped.put(key, bucket);
				}
				bucket.add(rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return grouped;
	}

	public Map<String, List<SObject>> groupByStrings(Schema.SObjectField field) {
		Map<String, List<SObject>> grouped = new Map<String, List<SObject>>();
		for (SObject rec : this.records) {
			String key = (String) rec.get(field);
			List<SObject> bucket = grouped.get(key);
			if (bucket == null) {
				bucket = new List<SObject>();
				grouped.put(key, bucket);
			}
			bucket.add(rec);
		}
		return grouped;
	}

	// indexBy: one record per key. When several records share a key, the last one wins.
	// Token overloads read the field directly; String overloads accept relation paths.

	public Map<Boolean, SObject> indexByBooleans(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Boolean, SObject> indexed = new Map<Boolean, SObject>();
		if (field == null) {
			for (SObject rec : this.records) {
				indexed.put((Boolean) path.read(rec), rec);
			}
			return indexed;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				indexed.put((Boolean) rec.get(field), rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return indexed;
	}

	public Map<Boolean, SObject> indexByBooleans(Schema.SObjectField field) {
		Map<Boolean, SObject> indexed = new Map<Boolean, SObject>();
		for (SObject rec : this.records) {
			indexed.put((Boolean) rec.get(field), rec);
		}
		return indexed;
	}

	public Map<Date, SObject> indexByDates(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Date, SObject> indexed = new Map<Date, SObject>();
		if (field == null) {
			for (SObject rec : this.records) {
				indexed.put((Date) path.read(rec), rec);
			}
			return indexed;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				indexed.put((Date) rec.get(field), rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return indexed;
	}

	public Map<Date, SObject> indexByDates(Schema.SObjectField field) {
		Map<Date, SObject> indexed = new Map<Date, SObject>();
		for (SObject rec : this.records) {
			indexed.put((Date) rec.get(field), rec);
		}
		return indexed;
	}

	public Map<Datetime, SObject> indexByDatetimes(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Datetime, SObject> indexed = new Map<Datetime, SObject>();
		if (field == null) {
			for (SObject rec : this.records) {
				indexed.put((Datetime) path.read(rec), rec);
			}
			return indexed;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				indexed.put((Datetime) rec.get(field), rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return indexed;
	}

	public Map<Datetime, SObject> indexByDatetimes(Schema.SObjectField field) {
		Map<Datetime, SObject> indexed = new Map<Datetime, SObject>();
		for (SObject rec : this.records) {
			indexed.put((Datetime) rec.get(field), rec);
		}
		return indexed;
	}

	public Map<Decimal, SObject> indexByDecimals(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Decimal, SObject> indexed = new Map<Decimal, SObject>();
		if (field == null) {
			for (SObject rec : this.records) {
				indexed.put((Decimal) path.read(rec), rec);
			}
			return indexed;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				indexed.put((Decimal) rec.get(field), rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return indexed;
	}

	public Map<Decimal, SObject> indexByDecimals(Schema.SObjectField field) {
		Map<Decimal, SObject> indexed = new Map<Decimal, SObject>();
		for (SObject rec : this.records) {
			indexed.put((Decimal) rec.get(field), rec);
		}
		return indexed;
	}

	public Map<Id, SObject> indexByIds(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<Id, SObject> indexed = new Map<Id, SObject>();
		if (field == null) {
			for (SObject rec : this.records) {
				indexed.put((Id) path.read(rec), rec);
			}
			return indexed;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				indexed.put((Id) rec.get(field), rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return indexed;
	}

	public Map<Id, SObject> indexByIds(Schema.SObjectField field) {
		Map<Id, SObject> indexed = new Map<Id, SObject>();
		for (SObject rec : this.records) {
			indexed.put((Id) rec.get(field), rec);
		}
		return indexed;
	}

	public Map<String, SObject> indexByStrings(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Map<String, SObject> indexed = new Map<String, SObject>();
		if (field == null) {
			for (SObject rec : this.records) {
				indexed.put((String) path.read(rec), rec);
			}
			return indexed;
		}
		SObject current;
		try {
			for (SObject rec : this.records) {
				current = rec;
				indexed.put((String) rec.get(field), rec);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return indexed;
	}

	public Map<String, SObject> indexByStrings(Schema.SObjectField field) {
		Map<String, SObject> indexed = new Map<String, SObject>();
		for (SObject rec : this.records) {
			indexed.put((String) rec.get(field), rec);
		}
		return indexed;
	}

	/**
	 * Returns the first record for each distinct value of `field`, in their original order.
	 * Records with a null value count as one value. Text is compared case-sensitively, as in groupBy and indexBy.
	 */
	public SObjectCollection distinctBy(Schema.SObjectField field) {
		Set<Object> seen = new Set<Object>();
		List<SObject> distinct = new List<SObject>();
		for (Integer i = 0, size = this.records.size(); i < size; i++) {
			SObject record = this.records[i];
			if (seen.add(record.get(field))) {
				distinct.add(record);
			}
		}
		return new SObjectCollection(distinct);
	}

	/**
	 * Returns the first record for each distinct value at `relation`, which can be a field or a relation path
	 * such as `Account.Name`, in their original order.
	 */
	public SObjectCollection distinctBy(String relation) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Set<Object> seen = new Set<Object>();
		List<SObject> distinct = new List<SObject>();
		Integer size = this.records.size();
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				SObject record = this.records[i];
				if (seen.add(path.read(record))) {
					distinct.add(record);
				}
			}
			return new SObjectCollection(distinct);
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				if (seen.add(current.get(field))) {
					distinct.add(current);
				}
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return new SObjectCollection(distinct);
	}

	public enum SortOrder { ASCENDING, DESCENDING }

	public enum NullsOrder { FIRST, LAST }

	/**
	 * Returns the records sorted by `field`, in ascending order with null values first, as in SOQL.
	 * Text is compared case-insensitively. Records with equal values keep their order.
	 */
	public SObjectCollection sortBy(Schema.SObjectField field) {
		return sortBy(field, SortOrder.ASCENDING, NullsOrder.FIRST);
	}

	/**
	 * Returns the records sorted by `field` in `order`. As in SOQL, null values come first in ascending order
	 * and last in descending order.
	 */
	public SObjectCollection sortBy(Schema.SObjectField field, SortOrder order) {
		return sortBy(field, order, order == SortOrder.DESCENDING ? NullsOrder.LAST : NullsOrder.FIRST);
	}

	public SObjectCollection sortBy(Schema.SObjectField field, SortOrder order, NullsOrder nullsPosition) {
		Integer size = this.records.size();
		List<Object> keys = new Object[size];
		for (Integer i = 0; i < size; i++) {
			keys[i] = this.records[i].get(field);
		}
		return sortByKeys(keys, order, nullsPosition);
	}

	/**
	 * Returns the records sorted by the value at `relation`, which can be a field or a relation path such as
	 * `Account.Name`, in ascending order with null values first.
	 */
	public SObjectCollection sortBy(String relation) {
		return sortBy(relation, SortOrder.ASCENDING, NullsOrder.FIRST);
	}

	public SObjectCollection sortBy(String relation, SortOrder order) {
		return sortBy(relation, order, order == SortOrder.DESCENDING ? NullsOrder.LAST : NullsOrder.FIRST);
	}

	public SObjectCollection sortBy(String relation, SortOrder order, NullsOrder nullsPosition) {
		Fn.FieldPath path = Fn.path(relation);
		String field = path.fieldName();
		Integer size = this.records.size();
		List<Object> keys = new Object[size];
		if (field == null) {
			for (Integer i = 0; i < size; i++) {
				keys[i] = path.read(this.records[i]);
			}
			return sortByKeys(keys, order, nullsPosition);
		}
		SObject current;
		try {
			for (Integer i = 0; i < size; i++) {
				current = this.records[i];
				keys[i] = current.get(field);
			}
		} catch (Exception e) {
			throw readFailure(path, current, e);
		}
		return sortByKeys(keys, order, nullsPosition);
	}

	/**
	 * Sorts records by keys read once per record. Records are grouped by key, the distinct keys are sorted
	 * with the native List.sort(), and the groups are joined in key order. This is stable, and far cheaper
	 * than a Comparator that reads both records on every comparison.
	 */
	private SObjectCollection sortByKeys(List<Object> keys, SortOrder order, NullsOrder nullsPosition) {
		if (order == null) {
			throw new IllegalArgumentException('Sort order must not be null');
		}
		if (nullsPosition == null) {
			throw new IllegalArgumentException('Nulls order must not be null');
		}
		Integer size = keys.size();
		Object sample;
		for (Integer i = 0; i < size && sample == null; i++) {
			sample = keys[i];
		}
		if (sample == null) {
			return new SObjectCollection(new List<SObject>(this.records));
		}
		List<SObject> nullRecords = new List<SObject>();
		Map<Object, List<SObject>> groups = new Map<Object, List<SObject>>();
		Boolean isText = sample instanceof String;
		// Integer, Long and Double keys are cast to Decimal, so they match the sorted Decimal keys
		Boolean isNumber = !isText && sample instanceof Decimal;
		for (Integer i = 0; i < size; i++) {
			Object key = keys[i];
			SObject record = this.records[i];
			if (key == null) {
				nullRecords.add(record);
				continue;
			}
			if (isText) {
				key = ((String) key).toLowerCase();
			} else if (isNumber) {
				key = (Decimal) key;
			}
			List<SObject> grouped = groups.get(key);
			if (grouped == null) {
				grouped = new List<SObject>();
				groups.put(key, grouped);
			}
			grouped.add(record);
		}

		List<Object> sortedKeys = sortKeys(groups.keySet(), sample);
		List<SObject> sorted = new List<SObject>();
		if (nullsPosition == NullsOrder.FIRST) {
			sorted.addAll(nullRecords);
		}
		Integer keyCount = sortedKeys.size();
		if (order == SortOrder.ASCENDING) {
			for (Integer i = 0; i < keyCount; i++) {
				sorted.addAll(groups.get(sortedKeys[i]));
			}
		} else {
			for (Integer i = keyCount - 1; i >= 0; i--) {
				sorted.addAll(groups.get(sortedKeys[i]));
			}
		}
		if (nullsPosition == NullsOrder.LAST) {
			sorted.addAll(nullRecords);
		}
		return new SObjectCollection(sorted);
	}

	// sorts distinct keys natively in a list of their own type; the sample decides the type
	private static List<Object> sortKeys(Set<Object> keys, Object sample) {
		if (sample instanceof String) {
			// Ids are Strings too, and are compared like text
			List<String> typed = new List<String>();
			for (Object key : keys) {
				typed.add((String) key);
			}
			typed.sort();
			return typed;
		}
		if (sample instanceof Decimal) {
			// Integer, Long and Double values are all Decimals
			List<Decimal> typed = new List<Decimal>();
			for (Object key : keys) {
				typed.add((Decimal) key);
			}
			typed.sort();
			return typed;
		}
		// a Date value also passes instanceof Datetime, so Date is checked first
		if (sample instanceof Date) {
			List<Date> typed = new List<Date>();
			for (Object key : keys) {
				typed.add((Date) key);
			}
			typed.sort();
			return typed;
		}
		if (sample instanceof Datetime) {
			List<Datetime> typed = new List<Datetime>();
			for (Object key : keys) {
				typed.add((Datetime) key);
			}
			typed.sort();
			return typed;
		}
		if (sample instanceof Time) {
			List<Time> typed = new List<Time>();
			for (Object key : keys) {
				typed.add((Time) key);
			}
			typed.sort();
			return typed;
		}
		if (sample instanceof Boolean) {
			List<Object> typed = new List<Object>();
			if (keys.contains(false)) {
				typed.add(false);
			}
			if (keys.contains(true)) {
				typed.add(true);
			}
			return typed;
		}
		throw new IllegalArgumentException('Cannot sort by values of this type');
	}

	public SObjectCollection pick(List<Schema.SObjectField> fields) {
		return pick(new Set<Schema.SObjectField>(fields));
	}

	public SObjectCollection pick(Set<Schema.SObjectField> fields) {
		Set<String> fieldNames = new Set<String>();
		for (Schema.SObjectField field : fields) {
			Schema.DescribeFieldResult describe = field.getDescribe();
			fieldNames.add(describe.getName());
		}
		return pick(fieldNames);
	}

	public SObjectCollection pick(Set<String> apiFieldNames) {
		Integer size = this.records.size();
		List<SObject> picked = new SObject[size];
		// field names valid for each SObject type, resolved once per type rather than once per record
		Map<Schema.SObjectType, List<String>> fieldsByType = new Map<Schema.SObjectType, List<String>>();
		Schema.SObjectType lastType;
		List<String> lastFields;
		for (Integer i = 0; i < size; i++) {
			SObject record = this.records[i];
			Schema.SObjectType recordType = record.getSObjectType();
			if (recordType != lastType) {
				lastFields = fieldsByType.get(recordType);
				if (lastFields == null) {
					lastFields = pickableFields(record, apiFieldNames);
					fieldsByType.put(recordType, lastFields);
				}
				lastType = recordType;
			}
			SObject result = recordType.newSObject();
			for (String fieldName : lastFields) {
				if (record.isSet(fieldName)) {
					result.put(fieldName, record.get(fieldName));
				}
			}
			picked[i] = result;
		}
		return new SObjectCollection(picked);
	}

	// names that are not fields of the record's type are skipped, as they never appear among populated fields
	private static List<String> pickableFields(SObject record, Set<String> apiFieldNames) {
		List<String> valid = new List<String>();
		for (String fieldName : apiFieldNames) {
			try {
				record.isSet(fieldName);
				valid.add(fieldName);
			} catch (SObjectException e) {
				// not a field on this SObject type
			}
		}
		return valid;
	}

	public SObjectCollection pick(List<String> apiFieldNames) {
		return pick(new Set<String>(apiFieldNames));
	}

	public SObjectCollection mapAll(SObjectToSObjectFunction fn) {
		Integer size = this.records.size();
		List<SObject> mapped = new SObject[size];
		for (Integer i = 0; i < size; i++) {
			mapped[i] = fn.call(this.records[i]);
		}
		return new SObjectCollection(mapped);
	}

	public ObjectCollection mapAll(SObjectToObjectFunction fn) {
		return ObjectCollection.of(this.records, fn);
	}

	public SObjectCollection mapSome(SObjectPredicate predicate, SObjectToSObjectFunction fn) {
		Integer size = this.records.size();
		List<SObject> transformed = new SObject[size];
		for (Integer i = 0; i < size; i++) {
			SObject record = this.records[i];
			transformed[i] = predicate.call(record) ? fn.call(record) : record;
		}
		return new SObjectCollection(transformed);
	}

	// the typed collections build their lists straight from the records, so nothing is copied twice

	public DecimalCollection mapToDecimal(Schema.SObjectField field) {
		return DecimalCollection.of(this.records, field);
	}

	public DecimalCollection mapToDecimal(String relation) {
		return DecimalCollection.of(this.records, relation);
	}

	public DoubleCollection mapToDouble(Schema.SObjectField field) {
		return DoubleCollection.of(this.records, field);
	}

	public DoubleCollection mapToDouble(String relation) {
		return DoubleCollection.of(this.records, relation);
	}

	public OptionalSObject find(SObjectPredicate predicate) {
		for (SObject record : this.records) {
			if (predicate.call(record)) {
				return OptionalSObject.of(record);
			}
		}
		return OptionalSObject.empty();
	}

	public SObjectCollection forEach(SObjectFunction fn) {
		for (SObject record : this.records) {
			fn.call(record);
		}
		return this;
	}
}
