public with sharing class MatchRecordFields implements SObjectPredicate {
	// prototype fields and values are captured once at construction, so call() does no allocation.
	// Changes to the prototype after construction are not seen.
	private final List<String> fieldNames;
	private final List<Object> fieldValues;
	private final Integer fieldCount;
	// set only by caseSensitive(): isText[i] is true when fieldValues[i] is text that must match exactly
	private List<Boolean> isText;

	public MatchRecordFields(SObject prototype) {
		Map<String, Object> populated = prototype.getPopulatedFieldsAsMap();
		this.fieldNames = new List<String>(populated.keySet());
		this.fieldCount = this.fieldNames.size();
		this.fieldValues = new Object[this.fieldCount];
		for (Integer i = 0; i < this.fieldCount; i++) {
			this.fieldValues[i] = populated.get(this.fieldNames[i]);
		}
	}

	private MatchRecordFields(List<String> fieldNames, List<Object> fieldValues) {
		this.fieldNames = fieldNames;
		this.fieldValues = fieldValues;
		this.fieldCount = fieldNames.size();
	}

	/**
	 * Returns a predicate matching the same fields, comparing text case-sensitively.
	 * Text is compared case-insensitively by default, as in SOQL.
	 */
	public MatchRecordFields caseSensitive() {
		MatchRecordFields sensitive = new MatchRecordFields(this.fieldNames, this.fieldValues);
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
			return true;
		}
		for (Integer i = 0; i < this.fieldCount; i++) {
			Object fieldValue = record.get(this.fieldNames[i]);
			// == ignores case for text, so text that passes it is also compared exactly
			if (fieldValue != this.fieldValues[i] || (this.isText[i] && !((String) fieldValue).equals((String) this.fieldValues[i]))) {
				return false;
			}
		}
		return true;
	}
}
