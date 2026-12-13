# Fn

`Fn` is the main function factory providing access to function builders and predicates for working with SObjects.

The functions and predicates are inner classes of `Fn`, such as `Fn.MatchFields`, `Fn.MapToSObject` and `Fn.ModifySObject`, so the library adds few class names to an org. Most code reaches them through `Fn.Match`, `Fn.MapTo` and `Fn.Modify` and never names them.

:::note Upgrading from 12.x
Code that goes through `Fn.Match`, `Fn.MapTo`, `Fn.Modify` and `Fn.NotNull` keeps working unchanged. The types behind them were top-level classes before 13.0.0, so code that names them needs the `Fn.` prefix: `MatchFields` becomes `Fn.MatchFields`, and the same goes for `IncompleteMatchFields`, `MatchRecordFields`, `MatchSObject`, `MatchFieldCondition`, `BinaryOperation`, `MapToSObject`, `MapToObject`, `ModifySObject` and `SObjectNotNull`. `SObjectFieldReader` is replaced by [`Fn.path`](#path), and `PrimitiveComparer`, `SObjectStreamFilter`, `SObjectStreamMap` and `SObjectStreamRemove` are removed.
:::

## NotNull

A static instance of [`Fn.SObjectNotNull`](SObjectNotNull) predicate that returns `true` when an SObject is not null.

**Example**
```apex
List<Account> accounts = new List<Account>{acc1, null, acc2};
SObjectCollection nonNull = SObjectCollection.of(accounts).filter(Fn.NotNull);
```

## Match

A static instance of [`Fn.MatchSObject`](MatchSObject) providing methods to build field matching predicates.

### Match.recordFields()

Builds a [`Fn.MatchRecordFields`](MatchRecordFields) predicate that returns `true` when applied to a record which matches all fields defined on the `prototype` record. Fields that are not defined on the `prototype` are not checked for equality.

**Signature**
```apex
Fn.MatchRecordFields recordFields(SObject prototype)
```

**Example**
```apex
Fn.MatchRecordFields isMatch = Fn.Match.recordFields(new Account(Name = 'Foo'));
isMatch.call(new Account(Name = 'Foo', Description = 'Some description')); // true
isMatch.call(new Account(Name = 'Bar')); // false
```

### Match.field()

Starts the construction of a field criteria matching function by defining a field. The field can be defined as a `Schema.SObjectField` or given as a `String` relation. Returns an [`Fn.IncompleteMatchFields`](IncompleteMatchFields) which can be completed into a [`Fn.MatchFields`](MatchFields) by invoking comparison methods on it.

**Signature**
```apex
Fn.IncompleteMatchFields field(Schema.SObjectField field)
Fn.IncompleteMatchFields field(String fieldPath)
```

**Example**
```apex
Fn.MatchFields amountCheck = Fn.Match.field(Opportunity.Amount).lessThan(10000);
Fn.MatchFields parentCheck = Fn.Match.field('Parent.Id').equals(accountId);
```

### Match.anyOf(), Match.allOf(), Match.noneOf()

Combine predicates. `anyOf` is true when at least one predicate is true, `allOf` when all are, and `noneOf` when none are. `noneOf` with a single predicate negates it. Each accepts two or three predicates, or a `List<SObjectPredicate>`. Evaluation stops as soon as the result is known.

**Signature**
```apex
SObjectPredicate anyOf(SObjectPredicate first, SObjectPredicate second)
SObjectPredicate anyOf(SObjectPredicate first, SObjectPredicate second, SObjectPredicate third)
SObjectPredicate anyOf(List<SObjectPredicate> predicates)
// allOf has the same overloads
SObjectPredicate noneOf(SObjectPredicate predicate)
// noneOf also has the two, three and List overloads
```

**Example**
```apex
SObjectPredicate customerOrPartner = Fn.Match.anyOf(
	Fn.Match.field(Account.Type).equals('Customer'),
	Fn.Match.field(Account.Type).equals('Partner')
);
SObjectPredicate notProspect = Fn.Match.noneOf(Fn.Match.field(Account.Type).equals('Prospect'));
```

### Match.changed()

Builds a predicate that is true when a field differs between a record and its counterpart in `oldRecords`, found by Id. With a set of fields, it is true when any of them differs. Records without a counterpart count as changed, so on insert, where `Trigger.oldMap` is `null`, every record matches. Text values are compared exactly, so a change in case alone counts as a change.

**Signature**
```apex
SObjectPredicate changed(Schema.SObjectField field, Map<Id, SObject> oldRecords)
SObjectPredicate changed(Set<Schema.SObjectField> fields, Map<Id, SObject> oldRecords)
```

**Example**
```apex
List<Account> renamed = SObjectCollection.of(Trigger.new)
	.filter(Fn.Match.changed(Account.Name, Trigger.oldMap))
	.asList();
```

### Match.changedTo(), Match.changedFrom()

Builds a predicate that is true when a field changed, as in `changed()`, and its new value (`changedTo`) or its old value (`changedFrom`) equals `value`. Values are compared as in [`equals`](IncompleteMatchFields#equals-alias-eq): text ignores case, and a 15-character Id matches its 18-character form. Records without a counterpart in `oldRecords`, such as on insert, match `changedTo` when their value equals `value`, and never match `changedFrom`, as they had no old value. Combine both with `allOf` to match a change from one value to another.

**Signature**
```apex
SObjectPredicate changedTo(Schema.SObjectField field, Object value, Map<Id, SObject> oldRecords)
SObjectPredicate changedFrom(Schema.SObjectField field, Object value, Map<Id, SObject> oldRecords)
```

**Example**
```apex
List<Opportunity> justWon = SObjectCollection.of(Trigger.new)
	.filter(Fn.Match.changedTo(Opportunity.StageName, 'Closed Won', Trigger.oldMap))
	.asList();

SObjectPredicate coldToHot = Fn.Match.allOf(
	Fn.Match.changedFrom(Account.Rating, 'Cold', Trigger.oldMap),
	Fn.Match.changedTo(Account.Rating, 'Hot', Trigger.oldMap)
);
```

## Modify

Returns a new [`Fn.ModifySObject`](ModifySObject) function builder for modifying SObject fields.

**Example**
```apex
Fn.ModifySObject updateStatus = Fn.Modify.setField(Account.Status__c, 'Active');
updateStatus.call(myAccount);
```

## MapTo

Returns a new mapping function to transform SObjects.

### MapTo(Schema.SObjectType)

Returns a new [`Fn.MapToSObject`](MapToSObject) function for mapping SObjects to a different SObject type.

**Signature**
```apex
Fn.MapToSObject MapTo(Schema.SObjectType type)
```

### MapTo(Type)

Returns a new [`Fn.MapToObject`](MapToObject) function for mapping SObjects to custom Apex objects.

**Signature**
```apex
Fn.MapToObject MapTo(Type type)
```

## path

Returns a reader for a field or relation path, such as `Name` or `Account.Owner.Name`. The path is parsed once and cached, so reading it for many records costs no string parsing. When a related record along the path is missing, `read` returns null, as SOQL does. `read` throws an `IllegalArgumentException` when the record is null, the path is blank, or a field or relationship in the path does not exist.

**Signature**

```
static Fn.FieldPath path(String relation)
Object Fn.FieldPath.read(SObject record)
String Fn.FieldPath.fieldName()
```

`fieldName()` returns the field name when the path is a single field such as `Name`, and `null` for a relation path or a blank path. Code that reads many records can use it to call `record.get(fieldName)` directly, and fall back to `read` for relation paths and for error messages.

**Example**

```
Fn.FieldPath ownerName = Fn.path('Account.Owner.Name');
for (Opportunity opp : opportunities) {
	String name = (String) ownerName.read(opp);
}
```
