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
