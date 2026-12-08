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
	private List<SObjectFieldReader.FieldPath> mappingSources;
	private Integer mappingCount;

	public MapToObject(Type type) {
		this.type = type;
	}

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

	public MapToObject setField(String targetFieldPath, Object value) {
		String[] parts = targetFieldPath.split('\\.');
		containerFor(this.fieldValues, parts, targetFieldPath).put(parts[parts.size() - 1], value);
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
		this.mappingSources = new SObjectFieldReader.FieldPath[this.mappingCount];
		for (Integer i = 0; i < this.mappingCount; i++) {
			String target = targets[i];
			String[] parts = target.split('\\.');
			this.mappingContainers.add(containerFor(this.fieldValues, parts, target));
			this.mappingKeys[i] = parts[parts.size() - 1];
			this.mappingSources[i] = SObjectFieldReader.path(this.fieldMappings.get(target));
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
