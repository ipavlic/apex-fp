/**
 * Entry point for the functions and predicates of Apex FP, and the home of their implementations.
 * Implementation classes are inner classes of Fn, so the library adds few top-level names to an org.
 * Apex does not allow static members in inner classes, so their constants, caches and helpers live here.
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

		/**
		 * Returns the field name when the path is a single field such as `Name`, and null for a relation path
		 * such as `Account.Name` or a blank path. Record loops use it to read the field with `get` directly,
		 * and fall back to `read` to report errors.
		 */
		public String fieldName() {
			return (this.isBlank || this.lastIndex > 0) ? null : this.lastPart;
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
					// a missing parent record has no field values to read: the path reads as null
					return null;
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
	private static final Integer SET_NUMBER = 3;
	private static final Integer SET_ID = 5;
	private static final Integer SET_STRING = 8;

	// Lists are accepted for IS_IN / NOT_IN and converted once to a Set of the same element type.
	// Lists and sets of numbers are handled by numbersOf instead.
	private static Object toSet(Object value) {
		if (value instanceof List<Boolean>) {
			return new Set<Boolean>((List<Boolean>) value);
		} else if (value instanceof List<Date>) {
			return new Set<Date>((List<Date>) value);
		} else if (value instanceof List<Datetime>) {
			return new Set<Datetime>((List<Datetime>) value);
		} else if (value instanceof List<String>) {
			// Apex reports a List<String> as instanceof List<Id> (unlike sets), so strings are checked first.
			// A List<Id> also lands here; its elements are 18-character Ids, the same form as Id field values.
			return new Set<String>((List<String>) value);
		} else if (value instanceof List<Id>) {
			return new Set<Id>((List<Id>) value);
		}
		return value;
	}

	/**
	 * Numbers in IS_IN / NOT_IN match by value, whatever their type or scale, as in equals():
	 * 100, 100.0 and 100L all match a field value of 100.00. A Set<Decimal> alone would not, as it tells
	 * 100 and 100.0 apart, and casting a Decimal field value to match a Set<Integer> throws.
	 * Candidates are keyed by their Double value, which equal numbers share, so a record costs one lookup.
	 * Numbers past about 15 significant digits can share a Double without being equal, so a hit is
	 * confirmed against the exact Decimal values under that key.
	 * Returns null when `value` is not a list or set of numbers.
	 */
	private static Map<Double, List<Decimal>> numbersOf(Object value) {
		Map<Double, List<Decimal>> numbers = new Map<Double, List<Decimal>>();
		if (value instanceof List<Decimal>) {
			// a List<Integer>, List<Long> or List<Double> is also a List<Decimal>; sets are not
			for (Object candidate : (List<Object>) value) {
				addNumber(numbers, candidate);
			}
		} else if (value instanceof Set<Decimal>) {
			for (Decimal candidate : (Set<Decimal>) value) {
				addNumber(numbers, candidate);
			}
		} else if (value instanceof Set<Double>) {
			for (Double candidate : (Set<Double>) value) {
				addNumber(numbers, candidate);
			}
		} else if (value instanceof Set<Integer>) {
			for (Integer candidate : (Set<Integer>) value) {
				addNumber(numbers, candidate);
			}
		} else if (value instanceof Set<Long>) {
			for (Long candidate : (Set<Long>) value) {
				addNumber(numbers, candidate);
			}
		} else {
			return null;
		}
		return numbers;
	}

	private static void addNumber(Map<Double, List<Decimal>> numbers, Object candidate) {
		Decimal exact;
		try {
			exact = (Decimal) candidate;
		} catch (MathException e) {
			// a NaN or infinite Double has no Decimal form, and no field value equals it
			return;
		}
		Double key = (Double) candidate;
		List<Decimal> sameDouble = numbers.get(key);
		if (sameDouble == null) {
			sameDouble = new List<Decimal>();
			numbers.put(key, sameDouble);
		}
		sameDouble.add(exact);
	}

	// Converts the 15-character Ids among candidates to their 18-character form, once per condition.
	// Returns null when there are none, so conditions without them pay nothing per record.
	private static Set<String> longIdsOf(Set<String> candidates) {
		Set<String> longIds;
		for (String candidate : candidates) {
			if (candidate == null || candidate.length() != 15) {
				continue;
			}
			Id converted;
			try {
				converted = Id.valueOf(candidate);
			} catch (StringException e) {
				continue;
			}
			if (longIds == null) {
				longIds = new Set<String>();
			}
			longIds.add((String) converted);
		}
		return longIds;
	}

	// ---- Helpers used by MatchSObject ----

	private static List<SObjectPredicate> copyOf(List<SObjectPredicate> predicates) {
		if (predicates == null) {
			throw new IllegalArgumentException('Predicates must not be null');
		}
		return new List<SObjectPredicate>(predicates);
	}

	// ---- Helpers used by MapToObject ----

	// returns the (possibly nested) map holding the last segment of path, creating intermediate maps
	private static Map<String, Object> containerFor(Map<String, Object> root, String[] parts, String path) {
		Map<String, Object> container = root;
		for (Integer i = 0; i < parts.size() - 1; i++) {
			Object child = container.get(parts[i]);
			if (child == null) {
				child = new Map<String, Object>();
				container.put(parts[i], child);
			} else if (!(child instanceof Map<String, Object>)) {
				throw new IllegalArgumentException('Target path "' + path + '" conflicts with a value set at "' + parts[i] + '"');
			}
			container = (Map<String, Object>) child;
		}
		return container;
	}

	// ---- Predicates ----

	public with sharing class SObjectNotNull implements SObjectPredicate {
		public Boolean call(SObject record) {
			return record != null;
		}
	}

	public enum BinaryOperation {
		LESS_THAN, GREATER_THAN, EQUALS, NOT_EQUALS, LESS_THAN_OR_EQUALS, GREATER_THAN_OR_EQUALS, IS_IN, NOT_IN,
		CONTAINS, STARTS_WITH, ENDS_WITH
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

		/**
		 * True when `field` changed, as in changed(), and its new value equals `value`.
		 * Values are compared as in equals(): text ignores case, and a 15-character Id matches its 18-character form.
		 * Records without a counterpart (for example on insert) match when their value equals `value`.
		 */
		public SObjectPredicate changedTo(Schema.SObjectField field, Object value, Map<Id, SObject> oldRecords) {
			return new AllOf(new List<SObjectPredicate>{
				new Changed(new List<Schema.SObjectField>{field}, oldRecords),
				new MatchFields().withCondition(new MatchFieldCondition(field.getDescribe().getName(), field, BinaryOperation.EQUALS, value, false))
			});
		}

		/**
		 * True when `field` changed, as in changed(), and its old value equals `value`.
		 * Values are compared as in equals(). Records without a counterpart never match, as they had no old value.
		 */
		public SObjectPredicate changedFrom(Schema.SObjectField field, Object value, Map<Id, SObject> oldRecords) {
			return new AllOf(new List<SObjectPredicate>{
				new Changed(new List<Schema.SObjectField>{field}, oldRecords),
				new OldRecordMatches(new MatchFieldCondition(field.getDescribe().getName(), field, BinaryOperation.EQUALS, value, false), oldRecords)
			});
		}
	}

	// true when the record's counterpart in oldRecords satisfies the condition
	private with sharing class OldRecordMatches implements SObjectPredicate {
		private final MatchFieldCondition condition;
		private final Map<Id, SObject> oldRecords;

		public OldRecordMatches(MatchFieldCondition condition, Map<Id, SObject> oldRecords) {
			this.condition = condition;
			this.oldRecords = oldRecords;
		}

		public Boolean call(SObject record) {
			SObject oldRecord = this.oldRecords == null ? null : this.oldRecords.get(record.Id);
			return oldRecord != null && this.condition.isSatisfied(oldRecord);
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

	public with sharing class MatchFields implements SObjectPredicate {

		private final List<MatchFieldCondition> conditions;

		public MatchFields() {
			this.conditions = new List<MatchFieldCondition>();
		}

		private MatchFields(List<MatchFieldCondition> conditions) {
			this.conditions = conditions;
		}

		/**
		 * Adds a condition to this predicate, modifying it.
		 */
		public MatchFields addCondition(MatchFieldCondition condition) {
			conditions.add(condition);
			return this;
		}

		/**
		 * Returns a new predicate with this predicate's conditions and `condition`, leaving this one unchanged.
		 * Used by field() and also(), so a predicate can be extended in several directions without
		 * the branches affecting each other. Copying happens while building, never per record.
		 */
		public MatchFields withCondition(MatchFieldCondition condition) {
			List<MatchFieldCondition> extended = new List<MatchFieldCondition>(this.conditions);
			extended.add(condition);
			return new MatchFields(extended);
		}

		public IncompleteMatchFields also(Schema.SObjectField field) {
			return field(field);
		}

		public IncompleteMatchFields also(String fieldPath) {
			return field(fieldPath);
		}

		public IncompleteMatchFields field(Schema.SObjectField field) {
			return new IncompleteMatchFields(this, field);
		}

		public IncompleteMatchFields field(String fieldPath) {
			return new IncompleteMatchFields(this, fieldPath);
		}

		public Boolean call(SObject record) {
			for (Integer i = 0, size = this.conditions.size(); i < size; i++) {
				if (!this.conditions[i].isSatisfied(record)) {
					return false;
				}
			}
			return true;
		}
	}

	public with sharing class IncompleteMatchFields {
		private final MatchFields baseMatch;
		private final String fieldPath;
		// kept when the field was given as a token, so conditions can read it with the cheaper get(token)
		private Schema.SObjectField field;
		private Boolean isCaseSensitive = false;

		public IncompleteMatchFields(MatchFields baseMatch, Schema.SObjectField field) {
			this.baseMatch = baseMatch;
			this.fieldPath = field.getDescribe().getName();
			this.field = field;
		}

		public IncompleteMatchFields(MatchFields baseMatch, String fieldPath) {
			this.baseMatch = baseMatch;
			this.fieldPath = fieldPath;
		}

		/**
		 * Makes the next condition compare text case-sensitively. Text is compared case-insensitively by default, as in SOQL.
		 * Applies to this field's condition only.
		 */
		public IncompleteMatchFields caseSensitive() {
			IncompleteMatchFields sensitive = new IncompleteMatchFields(this.baseMatch, this.fieldPath);
			sensitive.field = this.field;
			sensitive.isCaseSensitive = true;
			return sensitive;
		}

		// helper for all other methods
		private MatchFields filterWith(BinaryOperation relation, Object value) {
			return this.baseMatch.withCondition(new MatchFieldCondition(this.fieldPath, this.field, relation, value, this.isCaseSensitive));
		}

		public MatchFields equals(Object value) {
			return filterWith(BinaryOperation.EQUALS, value);
		}

		public MatchFields eq(Object value) {
			return equals(value);
		}

		public MatchFields notEquals(Object value) {
			return filterWith(BinaryOperation.NOT_EQUALS, value);
		}

		public MatchFields neq(Object value) {
			return notEquals(value);
		}

		public MatchFields lessThan(Object value) {
			return filterWith(BinaryOperation.LESS_THAN, value);
		}

		public MatchFields lt(Object value) {
			return lessThan(value);
		}

		public MatchFields lessThanOrEquals(Object value) {
			return filterWith(BinaryOperation.LESS_THAN_OR_EQUALS, value);
		}

		public MatchFields leq(Object value) {
			return lessThanOrEquals(value);
		}

		public MatchFields greaterThan(Object value) {
			return filterWith(BinaryOperation.GREATER_THAN, value);
		}

		public MatchFields gt(Object value) {
			return greaterThan(value);
		}

		public MatchFields greaterThanOrEquals(Object value) {
			return filterWith(BinaryOperation.GREATER_THAN_OR_EQUALS, value);
		}

		public MatchFields geq(Object value) {
			return greaterThanOrEquals(value);
		}

		public MatchFields hasValue() {
			return notEquals(null);
		}

		public MatchFields isIn(Object value) {
			return filterWith(BinaryOperation.IS_IN, value);
		}

		public MatchFields notIn(Object value) {
			return filterWith(BinaryOperation.NOT_IN, value);
		}

		public MatchFields isNotIn(Object value) {
			return notIn(value);
		}

		/**
		 * True when the field's text contains `text`. Ignores case unless caseSensitive() was called.
		 * A null field value never matches. Throws if `text` is null or the field does not hold text.
		 */
		public MatchFields contains(String text) {
			return filterWith(BinaryOperation.CONTAINS, text);
		}

		/**
		 * True when the field's text starts with `text`. Ignores case unless caseSensitive() was called.
		 */
		public MatchFields startsWith(String text) {
			return filterWith(BinaryOperation.STARTS_WITH, text);
		}

		/**
		 * True when the field's text ends with `text`. Ignores case unless caseSensitive() was called.
		 */
		public MatchFields endsWith(String text) {
			return filterWith(BinaryOperation.ENDS_WITH, text);
		}
	}

	public with sharing class MatchFieldCondition {

		private final FieldPath path;
		// a single field is read with get() directly, by token when one was given, else by name;
		// both are null for a relation path, which is read through `path`
		private final Schema.SObjectField field;
		private final String fieldName;
		private final BinaryOperation relation;
		private final Object value;
		// text is compared case-insensitively unless this is set
		private final Boolean caseSensitive;

		// comparison kinds `value` matches, in compare() order; the first one the field value
		// also matches decides the comparison, in the order of the kinds above
		private final List<Integer> valueKinds;
		private final Integer valueKindCount;
		// the kind that decided the last comparison, tried first on the next record; see compareToValue
		private Integer decidedKind;

		// typed view of the IS_IN / NOT_IN set; only the one matching setKind is assigned
		private final Integer setKind;
		private Set<Boolean> booleanSet;
		private Set<Date> dateSet;
		private Set<Datetime> datetimeSet;
		// numbers keyed by their Double value; see Fn.numbersOf
		private Map<Double, List<Decimal>> numberSet;
		private Set<Id> idSet;
		private Set<String> stringSet;
		// 18-character forms of the 15-character Ids in a string set; null when there are none
		private Set<String> longIdSet;

		public MatchFieldCondition(String fieldPath, BinaryOperation relation, Object value) {
			this(fieldPath, relation, value, false);
		}

		public MatchFieldCondition(String fieldPath, BinaryOperation relation, Object value, Boolean caseSensitive) {
			this(fieldPath, null, relation, value, caseSensitive);
		}

		private MatchFieldCondition(String fieldPath, Schema.SObjectField field, BinaryOperation relation, Object value, Boolean caseSensitive) {
			this.path = Fn.path(fieldPath);
			this.fieldName = this.path.fieldName();
			this.field = this.fieldName == null ? null : field;
			this.relation = relation;
			this.value = value;
			this.caseSensitive = caseSensitive == true;

			if (relation == BinaryOperation.CONTAINS || relation == BinaryOperation.STARTS_WITH || relation == BinaryOperation.ENDS_WITH) {
				if (!(value instanceof String)) {
					throw new IllegalArgumentException('Text to match must be a non-null String');
				}
			}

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
				Map<Double, List<Decimal>> numbers = Fn.numbersOf(value);
				Object candidates = numbers == null ? Fn.toSet(value) : null;
				if (numbers != null) {
					kind = Fn.SET_NUMBER;
					this.numberSet = numbers;
				} else if (candidates instanceof Set<Boolean>) {
					kind = Fn.SET_BOOLEAN;
					this.booleanSet = (Set<Boolean>) candidates;
				} else if (candidates instanceof Set<Date>) {
					kind = Fn.SET_DATE;
					this.dateSet = (Set<Date>) candidates;
				} else if (candidates instanceof Set<Datetime>) {
					kind = Fn.SET_DATETIME;
					this.datetimeSet = (Set<Datetime>) candidates;
				} else if (candidates instanceof Set<Id>) {
					kind = Fn.SET_ID;
					this.idSet = (Set<Id>) candidates;
				} else if (candidates instanceof Set<String>) {
					kind = Fn.SET_STRING;
					this.longIdSet = Fn.longIdsOf((Set<String>) candidates);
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
			Object fieldValue;
			if (this.fieldName != null && record != null) {
				// one try instead of FieldPath.read's checks and try; read() reports a field that cannot be
				// resolved, and reads by name a token that belongs to another SObject type
				try {
					fieldValue = this.field != null ? record.get(this.field) : record.get(this.fieldName);
				} catch (SObjectException e) {
					fieldValue = this.path.read(record);
				}
			} else {
				fieldValue = this.path.read(record);
			}
			// the most common relations come first
			switch on this.relation {
				when EQUALS {
					return this.value == null ? fieldValue == null : compareToValue(fieldValue) == 0;
				}
				when NOT_EQUALS {
					return this.value == null ? fieldValue != null : compareToValue(fieldValue) != 0;
				}
				when IS_IN {
					return contains(fieldValue);
				}
				when NOT_IN {
					return !contains(fieldValue);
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
				when CONTAINS {
					return fieldValue != null && (this.caseSensitive
						? textOf(fieldValue).contains((String) this.value)
						: textOf(fieldValue).containsIgnoreCase((String) this.value));
				}
				when STARTS_WITH {
					return fieldValue != null && (this.caseSensitive
						? textOf(fieldValue).startsWith((String) this.value)
						: textOf(fieldValue).startsWithIgnoreCase((String) this.value));
				}
				when ENDS_WITH {
					return fieldValue != null && (this.caseSensitive
						? textOf(fieldValue).endsWith((String) this.value)
						: textOf(fieldValue).endsWithIgnoreCase((String) this.value));
				}
				when else {
					throw new IllegalArgumentException('Relation not recognized: ' + this.relation);
				}
			}
		}

		private String textOf(Object fieldValue) {
			if (fieldValue instanceof String) {
				return (String) fieldValue;
			}
			throw new IllegalArgumentException('Text matching is only supported for text fields');
		}

		// Inequalities are never satisfied by a null field value, matching SOQL.
		// Same result as Fn.compare(fieldValue, value) for a non-null value,
		// but only tests the kinds the value is known to match.
		// The values of one field share a type, so the kind that decided one record usually decides the next,
		// and is tried first. It is remembered only when no kind before it could decide differently: text that
		// looks like an Id compares as an Id, so String is not remembered when Id comes before it. Long before
		// Decimal and Date before Datetime give the same result, so those are safe to skip.
		private Integer compareToValue(Object fieldValue) {
			if (fieldValue == null) {
				return -1;
			}
			// i is -1 while the remembered kind is tried, then walks the value's kinds in order
			Integer i = this.decidedKind == null ? 0 : -1;
			while (i < this.valueKindCount) {
				Integer kind = i < 0 ? this.decidedKind : this.valueKinds[i];
				Integer result;
				switch on kind {
					when 0 {
						if (fieldValue instanceof Boolean) {
							result = Fn.compareBooleans((Boolean) fieldValue, (Boolean) this.value);
						}
					}
					when 1 {
						if (fieldValue instanceof Date) {
							result = Fn.compareDates((Date) fieldValue, (Date) this.value);
						}
					}
					when 2 {
						if (fieldValue instanceof Datetime) {
							result = Fn.compareDatetimes((Datetime) fieldValue, (Datetime) this.value);
						}
					}
					when 3 {
						if (fieldValue instanceof Id) {
							result = Fn.compareIds((Id) fieldValue, (Id) this.value);
						}
					}
					when 4 {
						if (fieldValue instanceof Long) {
							result = Fn.compareLongs((Long) fieldValue, (Long) this.value);
						}
					}
					when 5 {
						if (fieldValue instanceof Decimal) {
							result = Fn.compareDecimals((Decimal) fieldValue, (Decimal) this.value);
						}
					}
					when 6 {
						if (fieldValue instanceof String) {
							result = this.caseSensitive
								? ((String) fieldValue).compareTo((String) this.value)
								: Fn.compareStrings((String) fieldValue, (String) this.value);
						}
					}
					when 7 {
						if (fieldValue instanceof Time) {
							result = Fn.compareTimes((Time) fieldValue, (Time) this.value);
						}
					}
				}
				if (result != null) {
					if (i == 0 || (i > 0 && kind != Fn.KIND_STRING)) {
						this.decidedKind = kind;
					}
					return result;
				}
				i++;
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
					// one lookup by Double value, then an exact check of the few numbers sharing it; see Fn.numbersOf
					List<Decimal> sameDouble = this.numberSet.get((Double) fieldValue);
					if (sameDouble != null) {
						Decimal exact = (Decimal) fieldValue;
						for (Integer i = 0, size = sameDouble.size(); i < size; i++) {
							if (sameDouble[i] == exact) {
								return true;
							}
						}
					}
					return false;
				}
				when 5 {
					return this.idSet.contains((Id) fieldValue);
				}
				when 8 {
					if (fieldValue == null) {
						return this.stringSet.contains(null);
					}
					String text = (String) fieldValue;
					if (this.stringSet.contains(this.caseSensitive ? text : text.toLowerCase())) {
						return true;
					}
					// an Id field value is always 18 characters, so it also matches the 15-character form of its Id
					return this.longIdSet != null && text.length() == 18 && this.longIdSet.contains(text);
				}
			}
			throw new IllegalArgumentException('Provided set type is not supported');
		}
	}

	public with sharing class MatchRecordFields implements SObjectPredicate {
		// prototype fields and values are captured once at construction, so call() does no allocation.
		// Changes to the prototype after construction are not seen.
		private final List<String> fieldNames;
		private final List<Object> fieldValues;
		private final Integer fieldCount;
		// related records on the prototype, such as Account on a Contact, which get() cannot read.
		// A record's related record must match the prototype's by its populated fields; a null entry in
		// relationshipMatches stands for a related record set to null, which the record's must be too.
		private final List<String> relationshipNames;
		private final List<MatchRecordFields> relationshipMatches;
		private final Integer relationshipCount;
		// set only by caseSensitive(): isText[i] is true when fieldValues[i] is text that must match exactly
		private List<Boolean> isText;

		public MatchRecordFields(SObject prototype) {
			Map<String, Object> populated = prototype.getPopulatedFieldsAsMap();
			this.fieldNames = new List<String>();
			this.fieldValues = new List<Object>();
			this.relationshipNames = new List<String>();
			this.relationshipMatches = new List<MatchRecordFields>();
			for (String name : populated.keySet()) {
				Object value = populated.get(name);
				if (value instanceof SObject) {
					this.relationshipNames.add(name);
					this.relationshipMatches.add(new MatchRecordFields((SObject) value));
				} else if (value == null && isRelationship(prototype, name)) {
					this.relationshipNames.add(name);
					this.relationshipMatches.add(null);
				} else {
					this.fieldNames.add(name);
					this.fieldValues.add(value);
				}
			}
			this.fieldCount = this.fieldNames.size();
			this.relationshipCount = this.relationshipNames.size();
		}

		private MatchRecordFields(List<String> fieldNames, List<Object> fieldValues, List<String> relationshipNames, List<MatchRecordFields> relationshipMatches) {
			this.fieldNames = fieldNames;
			this.fieldValues = fieldValues;
			this.fieldCount = fieldNames.size();
			this.relationshipNames = relationshipNames;
			this.relationshipMatches = relationshipMatches;
			this.relationshipCount = relationshipNames.size();
		}

		// a populated null is a field set to null, or a related record set to null, which get() rejects
		private Boolean isRelationship(SObject prototype, String name) {
			try {
				prototype.get(name);
				return false;
			} catch (SObjectException e) {
				return true;
			}
		}

		/**
		 * Returns a predicate matching the same fields, comparing text case-sensitively, also on related records.
		 * Text is compared case-insensitively by default, as in SOQL.
		 */
		public MatchRecordFields caseSensitive() {
			List<MatchRecordFields> sensitiveMatches = new List<MatchRecordFields>();
			for (MatchRecordFields relationshipMatch : this.relationshipMatches) {
				sensitiveMatches.add(relationshipMatch == null ? null : relationshipMatch.caseSensitive());
			}
			MatchRecordFields sensitive = new MatchRecordFields(this.fieldNames, this.fieldValues, this.relationshipNames, sensitiveMatches);
			sensitive.isText = new Boolean[this.fieldCount];
			for (Integer i = 0; i < this.fieldCount; i++) {
				sensitive.isText[i] = this.fieldValues[i] instanceof String;
			}
			return sensitive;
		}

		public Boolean call(SObject record) {
			if (this.isText == null) {
				for (Integer i = 0; i < this.fieldCount; i++) {
					if (record.get(this.fieldNames[i]) != this.fieldValues[i]) {
						return false;
					}
				}
			} else {
				for (Integer i = 0; i < this.fieldCount; i++) {
					Object fieldValue = record.get(this.fieldNames[i]);
					// == ignores case for text, so text that passes it is also compared exactly
					if (fieldValue != this.fieldValues[i] || (this.isText[i] && !((String) fieldValue).equals((String) this.fieldValues[i]))) {
						return false;
					}
				}
			}
			for (Integer i = 0; i < this.relationshipCount; i++) {
				SObject related = record.getSObject(this.relationshipNames[i]);
				MatchRecordFields relationshipMatch = this.relationshipMatches[i];
				if (relationshipMatch == null ? related != null : (related == null || !relationshipMatch.call(related))) {
					return false;
				}
			}
			return true;
		}
	}

	// ---- Functions ----

	public with sharing class ModifySObject implements SObjectFunction {
		private final Map<String, Object> fieldValues = new Map<String, Object>();

		// frozen view of fieldValues for call(); rebuilt lazily after any builder change
		// related records (e.g. Account on a Contact) must be set with putSObject, so they are kept apart
		private List<String> names;
		private List<Object> values;
		private Integer count;
		private List<String> relationshipNames;
		private List<SObject> relatedRecords;
		private Integer relationshipCount;

		public ModifySObject setField(String targetFieldName, Object value) {
			this.fieldValues.put(targetFieldName, value);
			this.names = null;
			return this;
		}

		public ModifySObject setField(Schema.SObjectField field, Object value) {
			this.fieldValues.put(field.getDescribe().getName(), value);
			this.names = null;
			return this;
		}

		public ModifySObject setFields(Map<Schema.SObjectField, Object> newFieldValues) {
			for (Schema.SObjectField field : newFieldValues.keySet()) {
				this.fieldValues.put(field.getDescribe().getName(), newFieldValues.get(field));
			}
			this.names = null;
			return this;
		}

		public ModifySObject setFields(SObject prototype) {
			this.fieldValues.putAll(prototype.getPopulatedFieldsAsMap());
			this.names = null;
			return this;
		}

		private void freeze() {
			List<String> names = new List<String>();
			List<Object> values = new List<Object>();
			List<String> relationshipNames = new List<String>();
			List<SObject> relatedRecords = new List<SObject>();
			for (String name : this.fieldValues.keySet()) {
				Object value = this.fieldValues.get(name);
				if (value instanceof SObject) {
					relationshipNames.add(name);
					relatedRecords.add((SObject) value);
				} else {
					names.add(name);
					values.add(value);
				}
			}
			this.values = values;
			this.count = names.size();
			this.relationshipNames = relationshipNames;
			this.relatedRecords = relatedRecords;
			this.relationshipCount = relationshipNames.size();
			this.names = names;
		}

		public void call(SObject record) {
			if (record == null) {
				throw new IllegalArgumentException('Record is null');
			}
			if (this.names == null) {
				freeze();
			}
			for (Integer i = 0; i < this.count; i++) {
				record.put(this.names[i], this.values[i]);
			}
			for (Integer i = 0; i < this.relationshipCount; i++) {
				record.putSObject(this.relationshipNames[i], this.relatedRecords[i]);
			}
		}
	}

	public with sharing class MapToSObject implements SObjectToSObjectFunction {
		private final Schema.SObjectType type;
		private final Map<String, Object> fieldValues = new Map<String, Object>();
		private final Map<String, String> fieldMappings = new Map<String, String>();

		// frozen views of fieldValues and fieldMappings for call(); rebuilt lazily after any builder change
		private Boolean frozen = false;
		// record holding every constant value; call() clones it, which is cheaper than a put per constant
		private SObject prototype;
		private List<String> mappingTargets;
		private List<FieldPath> mappingSources;
		private Integer mappingCount;

		public MapToSObject(Schema.SObjectType type) {
			this.type = type;
		}

		public MapToSObject mapField(String targetFieldName, String sourceFieldRelation) {
			this.fieldMappings.put(targetFieldName, sourceFieldRelation);
			this.frozen = false;
			return this;
		}

		public MapToSObject mapField(Schema.SObjectField targetField, String sourceFieldRelation) {
			return mapField(targetField.getDescribe().getName(), sourceFieldRelation);
		}

		public MapToSObject mapField(Schema.SObjectField targetField, Schema.SObjectField sourceField) {
			return mapField(targetField.getDescribe().getName(), sourceField.getDescribe().getName());
		}

		public MapToSObject mapFields(Map<Schema.SObjectField, Schema.SObjectField> fieldMappings) {
			for (Schema.SObjectField targetField : fieldMappings.keySet()) {
				Schema.SObjectField sourceField = fieldMappings.get(targetField);
				mapField(targetField, sourceField);
			}
			return this;
		}

		public MapToSObject mapFields(Map<Schema.SObjectField, String> fieldMappings) {
			for (Schema.SObjectField targetField : fieldMappings.keySet()) {
				String sourceFieldRelation = fieldMappings.get(targetField);
				mapField(targetField, sourceFieldRelation);
			}
			return this;
		}

		public MapToSObject setField(String fieldName, Object value) {
			this.fieldValues.put(fieldName, value);
			this.frozen = false;
			return this;
		}

		public MapToSObject setField(Schema.SObjectField field, Object value) {
			return setField(field.getDescribe().getName(), value);
		}

		public MapToSObject setFields(Map<Schema.SObjectField, Object> fieldValues) {
			for (Schema.SObjectField field : fieldValues.keySet()) {
				this.fieldValues.put(field.getDescribe().getName(), fieldValues.get(field));
			}
			this.frozen = false;
			return this;
		}

		public MapToSObject setFields(SObject prototype) {
			this.fieldValues.putAll(prototype.getPopulatedFieldsAsMap());
			this.frozen = false;
			return this;
		}

		private void freeze() {
			this.prototype = null;
			if (!this.fieldValues.isEmpty()) {
				this.prototype = this.type.newSObject();
				for (String name : this.fieldValues.keySet()) {
					Object value = this.fieldValues.get(name);
					// related records (e.g. Account on a Contact) must be set with putSObject
					if (value instanceof SObject) {
						this.prototype.putSObject(name, (SObject) value);
					} else {
						this.prototype.put(name, value);
					}
				}
			}

			this.mappingTargets = new List<String>(this.fieldMappings.keySet());
			this.mappingCount = this.mappingTargets.size();
			this.mappingSources = new FieldPath[this.mappingCount];
			for (Integer i = 0; i < this.mappingCount; i++) {
				this.mappingSources[i] = Fn.path(this.fieldMappings.get(this.mappingTargets[i]));
			}
			this.frozen = true;
		}

		public SObject call(SObject record) {
			if (!this.frozen) {
				freeze();
			}
			// shallow clone keeping the Id: related records are shared, as they were when set directly
			SObject mapped = this.prototype == null ? this.type.newSObject() : this.prototype.clone(true, false);
			for (Integer i = 0; i < this.mappingCount; i++) {
				mapped.put(this.mappingTargets[i], this.mappingSources[i].read(record));
			}
			return mapped;
		}
	}

	public with sharing class MapToObject implements SObjectToObjectFunction {
		private final Type type;
		private final Map<String, String> fieldMappings = new Map<String, String>();
		private final Map<String, Object> fieldValues = new Map<String, Object>();

		// Frozen view of the mappings for call(), rebuilt lazily after any builder change.
		// For each mapping, the nested map that holds its target key is resolved once, so call()
		// writes values without parsing or walking target paths.
		private Boolean frozen = false;
		private List<Map<String, Object>> mappingContainers;
		private List<String> mappingKeys;
		private List<FieldPath> mappingSources;
		private Integer mappingCount;

		public MapToObject(Type type) {
			this.type = type;
		}

		public MapToObject setField(String targetFieldPath, Object value) {
			String[] parts = targetFieldPath.split('\\.');
			Fn.containerFor(this.fieldValues, parts, targetFieldPath).put(parts[parts.size() - 1], value);
			this.frozen = false;
			return this;
		}

		public MapToObject setFields(Map<String, Object> fieldValues) {
			for (String targetFieldPath : fieldValues.keySet()) {
				setField(targetFieldPath, fieldValues.get(targetFieldPath));
			}
			return this;
		}

		public MapToObject mapField(String targetFieldPath, String sourceFieldRelation) {
			this.fieldMappings.put(targetFieldPath, sourceFieldRelation);
			this.frozen = false;
			return this;
		}

		public MapToObject mapField(String targetFieldPath, Schema.SObjectField sourceField) {
			return mapField(targetFieldPath, sourceField.getDescribe().getName());
		}

		public MapToObject mapFields(Map<String, Schema.SObjectField> fieldMappings) {
			for (String targetFieldPath : fieldMappings.keySet()) {
				Schema.SObjectField sourceField = fieldMappings.get(targetFieldPath);
				mapField(targetFieldPath, sourceField);
			}
			return this;
		}

		public MapToObject mapFields(Map<String, String> fieldMappings) {
			for (String targetFieldPath : fieldMappings.keySet()) {
				String sourceFieldRelation = fieldMappings.get(targetFieldPath);
				mapField(targetFieldPath, sourceFieldRelation);
			}
			return this;
		}

		private void freeze() {
			List<String> targets = new List<String>(this.fieldMappings.keySet());
			this.mappingCount = targets.size();
			this.mappingContainers = new List<Map<String, Object>>();
			this.mappingKeys = new String[this.mappingCount];
			this.mappingSources = new FieldPath[this.mappingCount];
			for (Integer i = 0; i < this.mappingCount; i++) {
				String target = targets[i];
				String[] parts = target.split('\\.');
				this.mappingContainers.add(Fn.containerFor(this.fieldValues, parts, target));
				this.mappingKeys[i] = parts[parts.size() - 1];
				this.mappingSources[i] = Fn.path(this.fieldMappings.get(target));
			}
			// a mapping whose target holds nested values would overwrite them and detach other mappings
			for (Integer i = 0; i < this.mappingCount; i++) {
				if (this.mappingContainers[i].get(this.mappingKeys[i]) instanceof Map<String, Object>) {
					throw new IllegalArgumentException('Target path "' + targets[i] + '" conflicts with a nested target path');
				}
			}
			this.frozen = true;
		}

		/**
		 * Note: each call serializes the collected values to JSON and deserializes them into `type`.
		 * This is the most CPU and heap expensive function in the library; prefer MapToSObject
		 * or a custom SObjectToObjectFunction on large collections.
		 */
		public Object call(SObject record) {
			if (!this.frozen) {
				freeze();
			}
			for (Integer i = 0; i < this.mappingCount; i++) {
				this.mappingContainers[i].put(this.mappingKeys[i], this.mappingSources[i].read(record));
			}
			return JSON.deserialize(JSON.serialize(this.fieldValues), this.type);
		}
	}
}
