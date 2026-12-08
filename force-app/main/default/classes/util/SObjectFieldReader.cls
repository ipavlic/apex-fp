public with sharing class SObjectFieldReader {
	private static final Map<String, FieldPath> PATH_CACHE = new Map<String, FieldPath>();

	/**
	 * Returns a compiled, reusable reader for a field path such as `Name` or `Account.Owner.Name`.
	 * Compile once per operation and call `read` per record; this keeps path parsing out of record loops.
	 * Compiled paths are cached. Compiling never throws: errors are reported by `read`, as before.
	 */
	public static FieldPath path(String relation) {
		FieldPath compiled = PATH_CACHE.get(relation);
		if (compiled == null) {
			compiled = new FieldPath(relation);
			PATH_CACHE.put(relation, compiled);
		}
		return compiled;
	}

	public Object read(SObject record, String relation) {
		if (record == null) {
			throw new IllegalArgumentException('Provided record is null');
		}
		return path(relation).read(record);
	}

	public class FieldPath {
		private final String relation;
		private final Boolean isBlank;
		private final String[] parts;
		private final Integer lastIndex;
		private final String lastPart;

		// prefer SObjectFieldReader.path(), which returns a cached instance
		public FieldPath(String relation) {
			this.relation = relation;
			this.isBlank = String.isBlank(relation);
			if (!this.isBlank) {
				String[] split = relation.split('\\.');
				// a path of only dots splits into nothing: keep it as one (unresolvable) part so read() reports it
				this.parts = split.isEmpty() ? new String[]{relation} : split;
				this.lastIndex = this.parts.size() - 1;
				this.lastPart = this.parts[this.lastIndex];
			} else {
				this.parts = new String[0];
				this.lastIndex = 0;
				this.lastPart = null;
			}
		}

		public Object read(SObject record) {
			if (record == null) {
				throw new IllegalArgumentException('Provided record is null');
			}
			if (this.isBlank) {
				throw new IllegalArgumentException('Provided relation is blank');
			}
			SObject currentRecord = record;
			for (Integer i = 0; i < this.lastIndex; i++) {
				String relationPart = this.parts[i];
				SObject nextRecord;
				try {
					nextRecord = currentRecord.getSObject(relationPart);
				} catch (SObjectException e) {
					throw cannotResolve(relationPart, currentRecord);
				}
				if (nextRecord == null) {
					throw cannotResolve(relationPart, currentRecord);
				}
				currentRecord = nextRecord;
			}
			try {
				return currentRecord.get(this.lastPart);
			} catch (SObjectException e) {
				throw cannotResolve(this.lastPart, currentRecord);
			}
		}

		private IllegalArgumentException cannotResolve(String part, SObject record) {
			return new IllegalArgumentException(String.format('Cannot resolve "{0}" ({1}) on {2} object', new String[]{
				part, this.relation, record.getSObjectType().getDescribe().getName()
			}));
		}
	}
}
