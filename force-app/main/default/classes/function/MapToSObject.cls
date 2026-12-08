public with sharing class MapToSObject implements SObjectToSObjectFunction {
	private final Schema.SObjectType type;
	private final Map<String, Object> fieldValues = new Map<String, Object>();
	private final Map<String, String> fieldMappings = new Map<String, String>();

	// frozen views of fieldValues and fieldMappings for call(); rebuilt lazily after any builder change
	private Boolean frozen = false;
	private List<String> valueNames;
	private List<Object> values;
	private Integer valueCount;
	// related records (e.g. Account on a Contact) must be set with putSObject, so they are kept apart
	private List<String> relationshipNames;
	private List<SObject> relatedRecords;
	private Integer relationshipCount;
	private List<String> mappingTargets;
	private List<SObjectFieldReader.FieldPath> mappingSources;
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
		this.valueNames = new List<String>();
		this.values = new List<Object>();
		this.relationshipNames = new List<String>();
		this.relatedRecords = new List<SObject>();
		for (String name : this.fieldValues.keySet()) {
			Object value = this.fieldValues.get(name);
			if (value instanceof SObject) {
				this.relationshipNames.add(name);
				this.relatedRecords.add((SObject) value);
			} else {
				this.valueNames.add(name);
				this.values.add(value);
			}
		}
		this.valueCount = this.valueNames.size();
		this.relationshipCount = this.relationshipNames.size();

		this.mappingTargets = new List<String>(this.fieldMappings.keySet());
		this.mappingCount = this.mappingTargets.size();
		this.mappingSources = new SObjectFieldReader.FieldPath[this.mappingCount];
		for (Integer i = 0; i < this.mappingCount; i++) {
			this.mappingSources[i] = SObjectFieldReader.path(this.fieldMappings.get(this.mappingTargets[i]));
		}
		this.frozen = true;
	}

	public SObject call(SObject record) {
		if (!this.frozen) {
			freeze();
		}
		SObject mapped = this.type.newSObject();
		for (Integer i = 0; i < this.valueCount; i++) {
			mapped.put(this.valueNames[i], this.values[i]);
		}
		for (Integer i = 0; i < this.relationshipCount; i++) {
			mapped.putSObject(this.relationshipNames[i], this.relatedRecords[i]);
		}
		for (Integer i = 0; i < this.mappingCount; i++) {
			mapped.put(this.mappingTargets[i], this.mappingSources[i].read(record));
		}
		return mapped;
	}
}
