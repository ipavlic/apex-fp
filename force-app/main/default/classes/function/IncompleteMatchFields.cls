public with sharing class IncompleteMatchFields {
	private final MatchFields baseMatch;
	private final String fieldPath;
	private Boolean isCaseSensitive = false;

	public IncompleteMatchFields(MatchFields baseMatch, Schema.SObjectField field) {
		this.baseMatch = baseMatch;
		this.fieldPath = field.getDescribe().getName();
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
		sensitive.isCaseSensitive = true;
		return sensitive;
	}

	// helper for all other methods
	private MatchFields filterWith(Fn.BinaryOperation relation, Object value) {
		return this.baseMatch.withCondition(new Fn.MatchFieldCondition(this.fieldPath, relation, value, this.isCaseSensitive));
	}

	public MatchFields equals(Object value) {
		return filterWith(Fn.BinaryOperation.EQUALS, value);
	}

	public MatchFields eq(Object value) {
		return equals(value);
	}

	public MatchFields notEquals(Object value) {
		return filterWith(Fn.BinaryOperation.NOT_EQUALS, value);
	}

	public MatchFields neq(Object value) {
		return notEquals(value);
	}

	public MatchFields lessThan(Object value) {
		return filterWith(Fn.BinaryOperation.LESS_THAN, value);
	}

	public MatchFields lt(Object value) {
		return lessThan(value);
	}

	public MatchFields lessThanOrEquals(Object value) {
		return filterWith(Fn.BinaryOperation.LESS_THAN_OR_EQUALS, value);
	}

	public MatchFields leq(Object value) {
		return lessThanOrEquals(value);
	}

	public MatchFields greaterThan(Object value) {
		return filterWith(Fn.BinaryOperation.GREATER_THAN, value);
	}

	public MatchFields gt(Object value) {
		return greaterThan(value);
	}

	public MatchFields greaterThanOrEquals(Object value) {
		return filterWith(Fn.BinaryOperation.GREATER_THAN_OR_EQUALS, value);
	}

	public MatchFields geq(Object value) {
		return greaterThanOrEquals(value);
	}

	public MatchFields hasValue() {
		return notEquals(null);
	}

	public MatchFields isIn(Object value) {
		return filterWith(Fn.BinaryOperation.IS_IN, value);
	}

	public MatchFields notIn(Object value) {
		return filterWith(Fn.BinaryOperation.NOT_IN, value);
	}

	public MatchFields isNotIn(Object value) {
		return notIn(value);
	}
}
