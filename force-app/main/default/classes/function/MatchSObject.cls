public with sharing class MatchSObject {
	public MatchRecordFields recordFields(SObject prototype) {
		return new MatchRecordFields(prototype);
	}

	public IncompleteMatchFields field(Schema.SObjectField field) {
		return new IncompleteMatchFields(new MatchFields(), field);
	}

	public IncompleteMatchFields field(String fieldPath) {
		return new IncompleteMatchFields(new MatchFields(), fieldPath);
	}

	// Combinators. Apex has no varargs, so two- and three-predicate overloads cover the common cases
	// and a List covers the rest. Evaluation stops as soon as the result is known.

	public SObjectPredicate anyOf(SObjectPredicate first, SObjectPredicate second) {
		return new AnyOf(new List<SObjectPredicate>{first, second});
	}

	public SObjectPredicate anyOf(SObjectPredicate first, SObjectPredicate second, SObjectPredicate third) {
		return new AnyOf(new List<SObjectPredicate>{first, second, third});
	}

	public SObjectPredicate anyOf(List<SObjectPredicate> predicates) {
		return new AnyOf(predicates);
	}

	public SObjectPredicate allOf(SObjectPredicate first, SObjectPredicate second) {
		return new AllOf(new List<SObjectPredicate>{first, second});
	}

	public SObjectPredicate allOf(SObjectPredicate first, SObjectPredicate second, SObjectPredicate third) {
		return new AllOf(new List<SObjectPredicate>{first, second, third});
	}

	public SObjectPredicate allOf(List<SObjectPredicate> predicates) {
		return new AllOf(predicates);
	}

	/**
	 * Negation: true when `predicate` is false.
	 */
	public SObjectPredicate noneOf(SObjectPredicate predicate) {
		return new NoneOf(new List<SObjectPredicate>{predicate});
	}

	public SObjectPredicate noneOf(SObjectPredicate first, SObjectPredicate second) {
		return new NoneOf(new List<SObjectPredicate>{first, second});
	}

	public SObjectPredicate noneOf(SObjectPredicate first, SObjectPredicate second, SObjectPredicate third) {
		return new NoneOf(new List<SObjectPredicate>{first, second, third});
	}

	public SObjectPredicate noneOf(List<SObjectPredicate> predicates) {
		return new NoneOf(predicates);
	}

	/**
	 * True when `field` differs between a record and its counterpart in `oldRecords`, found by Id.
	 * Records without a counterpart (for example on insert, where Trigger.oldMap is null) count as changed.
	 * Text values are compared exactly, so a change in case alone counts as a change.
	 */
	public SObjectPredicate changed(Schema.SObjectField field, Map<Id, SObject> oldRecords) {
		return new Changed(new List<Schema.SObjectField>{field}, oldRecords);
	}

	/**
	 * True when any of `fields` differs between a record and its counterpart in `oldRecords`.
	 */
	public SObjectPredicate changed(Set<Schema.SObjectField> fields, Map<Id, SObject> oldRecords) {
		return new Changed(new List<Schema.SObjectField>(fields), oldRecords);
	}

	private static List<SObjectPredicate> copyOf(List<SObjectPredicate> predicates) {
		if (predicates == null) {
			throw new IllegalArgumentException('Predicates must not be null');
		}
		return new List<SObjectPredicate>(predicates);
	}

	public class AnyOf implements SObjectPredicate {
		private final List<SObjectPredicate> predicates;
		private final Integer count;

		public AnyOf(List<SObjectPredicate> predicates) {
			this.predicates = copyOf(predicates);
			this.count = this.predicates.size();
		}

		public Boolean call(SObject record) {
			for (Integer i = 0; i < this.count; i++) {
				if (this.predicates[i].call(record)) {
					return true;
				}
			}
			return false;
		}
	}

	public class AllOf implements SObjectPredicate {
		private final List<SObjectPredicate> predicates;
		private final Integer count;

		public AllOf(List<SObjectPredicate> predicates) {
			this.predicates = copyOf(predicates);
			this.count = this.predicates.size();
		}

		public Boolean call(SObject record) {
			for (Integer i = 0; i < this.count; i++) {
				if (!this.predicates[i].call(record)) {
					return false;
				}
			}
			return true;
		}
	}

	public class NoneOf implements SObjectPredicate {
		private final List<SObjectPredicate> predicates;
		private final Integer count;

		public NoneOf(List<SObjectPredicate> predicates) {
			this.predicates = copyOf(predicates);
			this.count = this.predicates.size();
		}

		public Boolean call(SObject record) {
			for (Integer i = 0; i < this.count; i++) {
				if (this.predicates[i].call(record)) {
					return false;
				}
			}
			return true;
		}
	}

	public class Changed implements SObjectPredicate {
		private final Map<Id, SObject> oldRecords;
		private final List<Schema.SObjectField> fields;
		// text fields are compared case-sensitively; whether a field holds text is resolved once here
		private final List<Boolean> isText;
		private final Integer count;

		public Changed(List<Schema.SObjectField> fields, Map<Id, SObject> oldRecords) {
			this.oldRecords = oldRecords;
			this.fields = fields;
			this.count = fields.size();
			this.isText = new Boolean[this.count];
			for (Integer i = 0; i < this.count; i++) {
				this.isText[i] = fields[i].getDescribe().getSoapType() == Schema.SoapType.STRING;
			}
		}

		public Boolean call(SObject record) {
			SObject oldRecord = this.oldRecords == null ? null : this.oldRecords.get(record.Id);
			if (oldRecord == null) {
				return true;
			}
			for (Integer i = 0; i < this.count; i++) {
				Schema.SObjectField field = this.fields[i];
				Object newValue = record.get(field);
				Object oldValue = oldRecord.get(field);
				if (this.isText[i]) {
					if (newValue == null || oldValue == null) {
						if (newValue != oldValue) {
							return true;
						}
					} else if (!((String) newValue).equals((String) oldValue)) {
						return true;
					}
				} else if (newValue != oldValue) {
					return true;
				}
			}
			return false;
		}
	}
}
