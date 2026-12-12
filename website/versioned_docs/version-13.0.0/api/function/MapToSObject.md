# Fn.MapToSObject

Implements [`SObjectToSObjectFunction`](SObjectToSObjectFunction) and maps values from a source record to an output record. Mappings and values of the output record can be defined through a a fluent interface. It is meant to be used in `mapAll` and `mapSome` functions of [`SObjectCollection`](../collection/SObjectCollection) and [`SObjectStream`](../stream/SObjectStream).

## Fn.MapToSObject

Constructor. `type` defines the type of the `SObject` the function will map to.

**Signature**
```
Fn.MapToSObject(Schema.SObjectType type)
```

**Example**
```
Fn.MapToSObject mapToTask = new Fn.MapToSObject(Task.SObjectType);
```

## mapField

Defines a `target field ← source field` mapping for the function. The value of target field is set to value of source field when source record is mapped to target.

**Signature**
```
Fn.MapToSObject mapField(String targetFieldName, String sourceFieldRelation)
Fn.MapToSObject mapField(Schema.SObjectField targetField, String sourceFieldRelation)
Fn.MapToSObject mapField(Schema.SObjectField targetField, Schema.SObjectField sourceField)
```
**Example**
```
//Opportunity opp = ...
Task task = (Task) new Fn.MapToSObject(Task.SObjectType) // Record will be mapped into a Task
	.mapField(Task.WhatId, Opportunity.Id) // Task will have WhatId set to Opportunity Id
	.call(opp);
```
## mapFields
Defines `target field ← source field` mappings for the function. The values of target fields are set to values of source fields when source record is mapped to target.

```
Fn.MapToSObject mapFields(Map<Schema.SObjectField, Schema.SObjectField> fieldMappings)
```

## setField

Defines field values for the target record.

```
Fn.MapToSObject setField(String fieldName, Object value)
Fn.MapToSObject setField(Schema.SObjectField field, Object value)
```

**Example**
```
//Opportunity opp = ...
Task task = (Task) new Fn.MapToSObject(Task.SObjectType) // Record will be mapped into a Task
	.setField(Task.Subject, 'Follow up') // Task will have Subject set to 'Follow up'
	.mapField(Task.WhatId, Opportunity.Id) // Task will have WhatId set to Opportunity Id
	.call(opp);
```

## setFields

Defines field values on the target record either through a map, or through a `prototype` record.

```
Fn.MapToSObject setFields(Map<Schema.SObjectField, Object> fieldValues)
Fn.MapToSObject setFields(SObject prototype)
```

**Example**
```
//Opportunity opp = ...
Task task = (Task) new Fn.MapToSObject(Task.SObjectType) // Record will be mapped into a Task
	.setFields(
		new Task(
			Subject = 'Follow up', 
			ActivityDate = Date.today().addDays(1)
		)
	) // Task will have Subject set to 'Follow up', and Activity Date set to tomorrow
	.mapField(Task.WhatId, Opportunity.Id) // Task will have WhatId set to Opportunity Id
	.call(opp);
```

## call
```
SObject call(SObject record)
```

Creates a new `SObject` of the defined `type` with the defined field values, then copies the mapped field values from the source record to it. A mapped field overrides a field value defined for the same field.

The defined field values are set once, on a template record, and each call clones that template. This is a shallow clone: a related record set as a field value (for example `Account` on a `Contact`) is shared by every mapped record, not copied. An `Id` among the field values is kept.