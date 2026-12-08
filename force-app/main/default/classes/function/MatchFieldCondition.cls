public with sharing class MatchFieldCondition {

	private static final PrimitiveComparer primitiveComparer = new PrimitiveComparer();

	// Comparison kinds, in the order PrimitiveComparer.compare tries them
	private static final Integer KIND_BOOLEAN = 0;
	private static final Integer KIND_DATE = 1;
	private static final Integer KIND_DATETIME = 2;
	private static final Integer KIND_ID = 3;
	private static final Integer KIND_LONG = 4;
	private static final Integer KIND_DECIMAL = 5;
	private static final Integer KIND_STRING = 6;
	private static final Integer KIND_TIME = 7;

	// Set kinds for IS_IN / NOT_IN, in the order they were historically checked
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

	private final SObjectFieldReader.FieldPath path;
	private final BinaryOperation relation;
	private final Object value;
	// text is compared case-insensitively unless this is set
	private final Boolean caseSensitive;

	// comparison kinds `value` matches, in compare() order; the first one the field value
	// also matches decides the comparison, exactly as in PrimitiveComparer.compare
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
		this.path = SObjectFieldReader.path(fieldPath);
		this.relation = relation;
		this.value = value;
		this.caseSensitive = caseSensitive == true;

		this.valueKinds = new List<Integer>();
		if (value != null && relation != BinaryOperation.IS_IN && relation != BinaryOperation.NOT_IN) {
			if (value instanceof Boolean) { this.valueKinds.add(KIND_BOOLEAN); }
			if (value instanceof Date) { this.valueKinds.add(KIND_DATE); }
			if (value instanceof Datetime) { this.valueKinds.add(KIND_DATETIME); }
			if (value instanceof Id) { this.valueKinds.add(KIND_ID); }
			if (value instanceof Long) { this.valueKinds.add(KIND_LONG); }
			if (value instanceof Decimal) { this.valueKinds.add(KIND_DECIMAL); }
			if (value instanceof String) { this.valueKinds.add(KIND_STRING); }
			if (value instanceof Time) { this.valueKinds.add(KIND_TIME); }
		}
		this.valueKindCount = this.valueKinds.size();

		Integer kind = SET_UNSUPPORTED;
		if (relation == BinaryOperation.IS_IN || relation == BinaryOperation.NOT_IN) {
			Object candidates = toSet(value);
			if (candidates instanceof Set<Boolean>) {
				kind = SET_BOOLEAN;
				this.booleanSet = (Set<Boolean>) candidates;
			} else if (candidates instanceof Set<Date>) {
				kind = SET_DATE;
				this.dateSet = (Set<Date>) candidates;
			} else if (candidates instanceof Set<Datetime>) {
				kind = SET_DATETIME;
				this.datetimeSet = (Set<Datetime>) candidates;
			} else if (candidates instanceof Set<Decimal>) {
				kind = SET_DECIMAL;
				this.decimalSet = (Set<Decimal>) candidates;
			} else if (candidates instanceof Set<Double>) {
				kind = SET_DOUBLE;
				this.doubleSet = (Set<Double>) candidates;
			} else if (candidates instanceof Set<Id>) {
				kind = SET_ID;
				this.idSet = (Set<Id>) candidates;
			} else if (candidates instanceof Set<Integer>) {
				kind = SET_INTEGER;
				this.integerSet = (Set<Integer>) candidates;
			} else if (candidates instanceof Set<Long>) {
				kind = SET_LONG;
				this.longSet = (Set<Long>) candidates;
			} else if (candidates instanceof Set<String>) {
				kind = SET_STRING;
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
	// Same result as primitiveComparer.compare(fieldValue, value) for a non-null value,
	// but only tests the kinds the value is known to match.
	private Integer compareToValue(Object fieldValue) {
		if (fieldValue == null) {
			return -1;
		}
		for (Integer i = 0; i < this.valueKindCount; i++) {
			switch on this.valueKinds[i] {
				when 0 {
					if (fieldValue instanceof Boolean) {
						return primitiveComparer.compareBooleans((Boolean) fieldValue, (Boolean) this.value);
					}
				}
				when 1 {
					if (fieldValue instanceof Date) {
						return primitiveComparer.compareDates((Date) fieldValue, (Date) this.value);
					}
				}
				when 2 {
					if (fieldValue instanceof Datetime) {
						return primitiveComparer.compareDatetimes((Datetime) fieldValue, (Datetime) this.value);
					}
				}
				when 3 {
					if (fieldValue instanceof Id) {
						return primitiveComparer.compareIds((Id) fieldValue, (Id) this.value);
					}
				}
				when 4 {
					if (fieldValue instanceof Long) {
						return primitiveComparer.compareLongs((Long) fieldValue, (Long) this.value);
					}
				}
				when 5 {
					if (fieldValue instanceof Decimal) {
						return primitiveComparer.compareDecimals((Decimal) fieldValue, (Decimal) this.value);
					}
				}
				when 6 {
					if (fieldValue instanceof String) {
						if (this.caseSensitive) {
							return ((String) fieldValue).compareTo((String) this.value);
						}
						return primitiveComparer.compareStrings((String) fieldValue, (String) this.value);
					}
				}
				when 7 {
					if (fieldValue instanceof Time) {
						return primitiveComparer.compareTimes((Time) fieldValue, (Time) this.value);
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
