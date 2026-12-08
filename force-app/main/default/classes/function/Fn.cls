/**
 * Entry point for the functions and predicates of Apex FP.
 * Implementation classes that users never name are inner classes of Fn, so the library adds fewer top-level
 * names to an org. Apex does not allow static members in inner classes, so their constants, caches and
 * helpers live here.
 */
public with sharing class Fn {

	public static final SObjectNotNull NotNull = new SObjectNotNull();
	public static final MatchSObject Match = new MatchSObject();

	public static ModifySObject Modify {
		get {
			return new ModifySObject();
		}
	}

	public static MapToSObject MapTo(Schema.SObjectType type) {
		return new MapToSObject(type);
	}

	public static MapToObject MapTo(Type type) {
		return new MapToObject(type);
	}

	// ---- Field paths ----

	private static final Map<String, FieldPath> PATH_CACHE = new Map<String, FieldPath>();

	/**
	 * Returns a compiled, reusable reader for a field path such as `Name` or `Account.Owner.Name`.
	 * Compile once per operation and call `read` per record; this keeps path parsing out of record loops.
	 * Compiled paths are cached. Compiling never throws: errors are reported by `read`.
	 */
	public static FieldPath path(String relation) {
		FieldPath compiled = PATH_CACHE.get(relation);
		if (compiled == null) {
			compiled = new FieldPath(relation);
			PATH_CACHE.put(relation, compiled);
		}
		return compiled;
	}

	public with sharing class FieldPath {
		private final String relation;
		private final Boolean isBlank;
		private final String[] parts;
		private final Integer lastIndex;
		private final String lastPart;

		// prefer Fn.path(), which returns a cached instance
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

	// ---- Comparisons used by MatchFieldCondition ----

	@TestVisible
	private static Integer compareBooleans(Boolean a, Boolean b) {
		return (a == b) ? 0 : (a ? 1 : -1);
	}

	@TestVisible
	private static Integer compareDates(Date a, Date b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	@TestVisible
	private static Integer compareTimes(Time a, Time b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	@TestVisible
	private static Integer compareDatetimes(Datetime a, Datetime b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	@TestVisible
	private static Integer compareDecimals(Decimal a, Decimal b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	@TestVisible
	private static Integer compareIds(Id a, Id b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	@TestVisible
	private static Integer compareLongs(Long a, Long b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	// == and > ignore case for Strings
	@TestVisible
	private static Integer compareStrings(String a, String b) {
		return (a == b) ? 0 : (a > b ? 1 : -1);
	}

	// ---- Constants used by MatchFieldCondition ----

	// comparison kinds, in the order a value's types are tried
	private static final Integer KIND_BOOLEAN = 0;
	private static final Integer KIND_DATE = 1;
	private static final Integer KIND_DATETIME = 2;
	private static final Integer KIND_ID = 3;
	private static final Integer KIND_LONG = 4;
	private static final Integer KIND_DECIMAL = 5;
	private static final Integer KIND_STRING = 6;
	private static final Integer KIND_TIME = 7;

	// set kinds for IS_IN / NOT_IN
	private static final Integer SET_UNSUPPORTED = -1;
	private static final Integer SET_BOOLEAN = 0;
	private static final Integer SET_DATE = 1;
	private static final Integer SET_DATETIME = 2;
	private static final Integer SET_DECIMAL = 3;
	private static final Integer SET_DOUBLE = 4;
	private static final Integer SET_ID = 5;
	private static final Integer SET_INTEGER = 6;
	private static final Integer SET_LONG = 7;
	private static final Integer SET_STRING = 8;

	// Lists are accepted for IS_IN / NOT_IN and converted once to a Set of the same element type
	private static Object toSet(Object value) {
		if (value instanceof List<Boolean>) {
			return new Set<Boolean>((List<Boolean>) value);
		} else if (value instanceof List<Date>) {
			return new Set<Date>((List<Date>) value);
		} else if (value instanceof List<Datetime>) {
			return new Set<Datetime>((List<Datetime>) value);
		} else if (value instanceof List<Decimal>) {
			return new Set<Decimal>((List<Decimal>) value);
		} else if (value instanceof List<Double>) {
			return new Set<Double>((List<Double>) value);
		} else if (value instanceof List<String>) {
			// Apex reports a List<String> as instanceof List<Id> (unlike sets), so strings are checked first.
			// A List<Id> also lands here; its elements are 18-character Ids, the same form as Id field values.
			return new Set<String>((List<String>) value);
		} else if (value instanceof List<Id>) {
			return new Set<Id>((List<Id>) value);
		} else if (value instanceof List<Integer>) {
			return new Set<Integer>((List<Integer>) value);
		} else if (value instanceof List<Long>) {
			return new Set<Long>((List<Long>) value);
		}
		return value;
	}

	// ---- Helpers used by MatchSObject ----

	private static List<SObjectPredicate> copyOf(List<SObjectPredicate> predicates) {
		if (predicates == null) {
			throw new IllegalArgumentException('Predicates must not be null');
		}
		return new List<SObjectPredicate>(predicates);
	}

	// ---- Predicates ----

	public with sharing class SObjectNotNull implements SObjectPredicate {
		public Boolean call(SObject record) {
			return record != null;
		}
	}

	public enum BinaryOperation {
		LESS_THAN, GREATER_THAN, EQUALS, NOT_EQUALS, LESS_THAN_OR_EQUALS, GREATER_THAN_OR_EQUALS, IS_IN, NOT_IN
	}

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
	}

	private with sharing class AnyOf implements SObjectPredicate {
		private final List<SObjectPredicate> predicates;
		private final Integer count;

		public AnyOf(List<SObjectPredicate> predicates) {
			this.predicates = Fn.copyOf(predicates);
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

	private with sharing class AllOf implements SObjectPredicate {
		private final List<SObjectPredicate> predicates;
		private final Integer count;

		public AllOf(List<SObjectPredicate> predicates) {
			this.predicates = Fn.copyOf(predicates);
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

	private with sharing class NoneOf implements SObjectPredicate {
		private final List<SObjectPredicate> predicates;
		private final Integer count;

		public NoneOf(List<SObjectPredicate> predicates) {
			this.predicates = Fn.copyOf(predicates);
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

	private with sharing class Changed implements SObjectPredicate {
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

	public with sharing class MatchFieldCondition {

		private final FieldPath path;
		private final BinaryOperation relation;
		private final Object value;
		// text is compared case-insensitively unless this is set
		private final Boolean caseSensitive;

		// comparison kinds `value` matches, in compare() order; the first one the field value
		// also matches decides the comparison, in the order of the kinds above
		private final List<Integer> valueKinds;
		private final Integer valueKindCount;

		// typed view of the IS_IN / NOT_IN set; only the one matching setKind is assigned
		private final Integer setKind;
		private Set<Boolean> booleanSet;
		private Set<Date> dateSet;
		private Set<Datetime> datetimeSet;
		private Set<Decimal> decimalSet;
		private Set<Double> doubleSet;
		private Set<Id> idSet;
		private Set<Integer> integerSet;
		private Set<Long> longSet;
		private Set<String> stringSet;

		public MatchFieldCondition(String fieldPath, BinaryOperation relation, Object value) {
			this(fieldPath, relation, value, false);
		}

		public MatchFieldCondition(String fieldPath, BinaryOperation relation, Object value, Boolean caseSensitive) {
			this.path = Fn.path(fieldPath);
			this.relation = relation;
			this.value = value;
			this.caseSensitive = caseSensitive == true;

			this.valueKinds = new List<Integer>();
			if (value != null && relation != BinaryOperation.IS_IN && relation != BinaryOperation.NOT_IN) {
				if (value instanceof Boolean) { this.valueKinds.add(Fn.KIND_BOOLEAN); }
				if (value instanceof Date) { this.valueKinds.add(Fn.KIND_DATE); }
				if (value instanceof Datetime) { this.valueKinds.add(Fn.KIND_DATETIME); }
				if (value instanceof Id) { this.valueKinds.add(Fn.KIND_ID); }
				if (value instanceof Long) { this.valueKinds.add(Fn.KIND_LONG); }
				if (value instanceof Decimal) { this.valueKinds.add(Fn.KIND_DECIMAL); }
				if (value instanceof String) { this.valueKinds.add(Fn.KIND_STRING); }
				if (value instanceof Time) { this.valueKinds.add(Fn.KIND_TIME); }
			}
			this.valueKindCount = this.valueKinds.size();

			Integer kind = Fn.SET_UNSUPPORTED;
			if (relation == BinaryOperation.IS_IN || relation == BinaryOperation.NOT_IN) {
				Object candidates = Fn.toSet(value);
				if (candidates instanceof Set<Boolean>) {
					kind = Fn.SET_BOOLEAN;
					this.booleanSet = (Set<Boolean>) candidates;
				} else if (candidates instanceof Set<Date>) {
					kind = Fn.SET_DATE;
					this.dateSet = (Set<Date>) candidates;
				} else if (candidates instanceof Set<Datetime>) {
					kind = Fn.SET_DATETIME;
					this.datetimeSet = (Set<Datetime>) candidates;
				} else if (candidates instanceof Set<Decimal>) {
					kind = Fn.SET_DECIMAL;
					this.decimalSet = (Set<Decimal>) candidates;
				} else if (candidates instanceof Set<Double>) {
					kind = Fn.SET_DOUBLE;
					this.doubleSet = (Set<Double>) candidates;
				} else if (candidates instanceof Set<Id>) {
					kind = Fn.SET_ID;
					this.idSet = (Set<Id>) candidates;
				} else if (candidates instanceof Set<Integer>) {
					kind = Fn.SET_INTEGER;
					this.integerSet = (Set<Integer>) candidates;
				} else if (candidates instanceof Set<Long>) {
					kind = Fn.SET_LONG;
					this.longSet = (Set<Long>) candidates;
				} else if (candidates instanceof Set<String>) {
					kind = Fn.SET_STRING;
					if (this.caseSensitive) {
						this.stringSet = (Set<String>) candidates;
					} else {
						// text matches case-insensitively, like equals: the set is lowercased once here,
						// and each field value is lowercased in contains()
						this.stringSet = new Set<String>();
						for (String candidate : (Set<String>) candidates) {
							this.stringSet.add(candidate == null ? null : candidate.toLowerCase());
						}
					}
				}
			}
			this.setKind = kind;
		}

		public Boolean isSatisfied(SObject record) {
			Object fieldValue = this.path.read(record);
			switch on this.relation {
				when IS_IN {
					return contains(fieldValue);
				}
				when NOT_IN {
					return !contains(fieldValue);
				}
				when EQUALS {
					return this.value == null ? fieldValue == null : compareToValue(fieldValue) == 0;
				}
				when NOT_EQUALS {
					return this.value == null ? fieldValue != null : compareToValue(fieldValue) != 0;
				}
				when LESS_THAN {
					return this.value != null && fieldValue != null && compareToValue(fieldValue) < 0;
				}
				when LESS_THAN_OR_EQUALS {
					return this.value != null && fieldValue != null && compareToValue(fieldValue) <= 0;
				}
				when GREATER_THAN {
					return this.value != null && fieldValue != null && compareToValue(fieldValue) > 0;
				}
				when GREATER_THAN_OR_EQUALS {
					return this.value != null && fieldValue != null && compareToValue(fieldValue) >= 0;
				}
				when else {
					throw new IllegalArgumentException('Relation not recognized: ' + this.relation);
				}
			}
		}

		// Inequalities are never satisfied by a null field value, matching SOQL.
		// Same result as Fn.compare(fieldValue, value) for a non-null value,
		// but only tests the kinds the value is known to match.
		private Integer compareToValue(Object fieldValue) {
			if (fieldValue == null) {
				return -1;
			}
			for (Integer i = 0; i < this.valueKindCount; i++) {
				switch on this.valueKinds[i] {
					when 0 {
						if (fieldValue instanceof Boolean) {
							return Fn.compareBooleans((Boolean) fieldValue, (Boolean) this.value);
						}
					}
					when 1 {
						if (fieldValue instanceof Date) {
							return Fn.compareDates((Date) fieldValue, (Date) this.value);
						}
					}
					when 2 {
						if (fieldValue instanceof Datetime) {
							return Fn.compareDatetimes((Datetime) fieldValue, (Datetime) this.value);
						}
					}
					when 3 {
						if (fieldValue instanceof Id) {
							return Fn.compareIds((Id) fieldValue, (Id) this.value);
						}
					}
					when 4 {
						if (fieldValue instanceof Long) {
							return Fn.compareLongs((Long) fieldValue, (Long) this.value);
						}
					}
					when 5 {
						if (fieldValue instanceof Decimal) {
							return Fn.compareDecimals((Decimal) fieldValue, (Decimal) this.value);
						}
					}
					when 6 {
						if (fieldValue instanceof String) {
							if (this.caseSensitive) {
								return ((String) fieldValue).compareTo((String) this.value);
							}
							return Fn.compareStrings((String) fieldValue, (String) this.value);
						}
					}
					when 7 {
						if (fieldValue instanceof Time) {
							return Fn.compareTimes((Time) fieldValue, (Time) this.value);
						}
					}
				}
			}
			throw new IllegalArgumentException('Comparison for provided types is not supported');
		}

		private Boolean contains(Object fieldValue) {
			switch on this.setKind {
				when 0 {
					return this.booleanSet.contains((Boolean) fieldValue);
				}
				when 1 {
					return this.dateSet.contains((Date) fieldValue);
				}
				when 2 {
					return this.datetimeSet.contains((Datetime) fieldValue);
				}
				when 3 {
					return this.decimalSet.contains((Decimal) fieldValue);
				}
				when 4 {
					return this.doubleSet.contains((Double) fieldValue);
				}
				when 5 {
					return this.idSet.contains((Id) fieldValue);
				}
				when 6 {
					return this.integerSet.contains((Integer) fieldValue);
				}
				when 7 {
					return this.longSet.contains((Long) fieldValue);
				}
				when 8 {
					if (this.caseSensitive || fieldValue == null) {
						return this.stringSet.contains((String) fieldValue);
					}
					return this.stringSet.contains(((String) fieldValue).toLowerCase());
				}
			}
			throw new IllegalArgumentException('Provided set type is not supported');
		}
	}
}
