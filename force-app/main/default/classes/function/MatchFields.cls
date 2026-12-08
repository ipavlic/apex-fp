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