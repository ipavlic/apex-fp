---
sidebar_position: 1
---

# SObjectCollection

`SObjectCollection` is an eager collection of `SObject` instances.

## of

Constructs an `SObjectCollection` with the provided `Iterable<SObject>`.

**Signature**

```
static SObjectCollection of(Iterable<SObject> records)
```

**Example**

```
SObjectCollection.of([SELECT Id, Name, Amount FROM Opportunity WHERE Amount > 10000]);
SObjectCollection.of(Trigger.new);
```

## isEmpty

Returns true if the collection contains no elements, false otherwise.

**Signature**

```
Boolean isEmpty()
```

**Example**

```
SObjectCollection.of(new List<SObject>()).isEmpty(); // true
SObjectCollection.of(new List<Opportunity>{new Opportunity()}).isEmpty(); // false
```

## difference

Returns a collection view of those records that are not equal in the `other` collection, considering only `comparisonFields` in the comparison.

The record's ID is used to find the counterpart in the `other` collection. Records without counterpart are included in the returned collection. An exception is thrown if there are multiple records with the same ID in the `other` collection.

**Signature**

```
SObjectCollection difference(SObjectCollection other, Set<Schema.SObjectField> comparisonFields)
```
## filter

Returns a `SObjectCollection` view of records that satisfied `predicate`.

**Signature**

```
SObjectCollection filter(SObjectPredicate predicate)
```
Two predicates are provided out of the box, `FieldsMatch` and `RecordMatch`. They are instantiated through factory methods on `Match`.

**Example**

```
// List<Account> accounts = ...
SObjectCollection accountCollection = SObjectCollection.of(accounts);

Account prototype = new Account(Name = 'Foo');
SObjectCollection recordMatched = accountCollection.filter(Fn.Match.record(prototype));

SObjectCollection filtered = accountCollection.filter(Fn.Match.field(Account.Name).equals('Foo').also(Account.AnnualRevenue).greaterThan(100000));
```

## remove

`remove` works just like `filter`, but records which match a predicate are *removed* from the collection view instead of kept.

## any, all, none

Check whether any, every or no record satisfies `predicate`. Evaluation stops as soon as the result is known. On an empty collection, `any` returns `false`, while `all` and `none` return `true`.

**Signature**

```
Boolean any(SObjectPredicate predicate)
Boolean all(SObjectPredicate predicate)
Boolean none(SObjectPredicate predicate)
```

**Example**

```
SObjectCollection opportunities = SObjectCollection.of(Trigger.new);
Boolean hasLargeDeal = opportunities.any(Fn.Match.field(Opportunity.Amount).greaterThan(1000000));
Boolean allHaveOwners = opportunities.all(Fn.Match.field(Opportunity.OwnerId).hasValue());
```

## count

Returns the number of records satisfying `predicate`, without building a filtered collection.

**Signature**

```
Integer count(SObjectPredicate predicate)
```

**Example**

```
Integer closedWon = SObjectCollection.of(opportunities).count(Fn.Match.field(Opportunity.StageName).equals('Closed Won'));
```

## first

Returns the first record as an [`OptionalSObject`](../util/OptionalSObject), which is empty when the collection is empty.

**Signature**

```
OptionalSObject first()
```

## take

Returns a collection of the first `n` records, or all records if there are fewer than `n`. Throws an `IllegalArgumentException` when `n` is negative.

**Signature**

```
SObjectCollection take(Integer n)
```

## chunk

Splits the records into consecutive collections of `size` records each, keeping their order. The last collection holds the rest and can be smaller. An empty collection gives an empty list. Throws an `IllegalArgumentException` when `size` is less than one.

**Signature**

```
List<SObjectCollection> chunk(Integer size)
```

**Example**

```
for (SObjectCollection batch : SObjectCollection.of(accounts).chunk(200)) {
	callout(batch.asList());
}
```

## children

Returns the child records of every record under `relationshipName`, such as `Contacts` on Accounts queried with a subquery, as one collection: the first record's children in order, then the next record's. Records without children for the relationship add nothing. Throws an `IllegalArgumentException` when the name is blank or is not a child relationship of the records.

**Signature**

```
SObjectCollection children(String relationshipName)
```

**Example**

```
List<Account> accounts = [SELECT Id, (SELECT Id, Email FROM Contacts) FROM Account];
List<String> emails = SObjectCollection.of(accounts)
	.children('Contacts')
	.pluckStrings(Contact.Email);
```

## partition

Splits the collection in a single pass into records that satisfy `predicate` (`matching`) and records that do not (`rest`). Both keep the original order.

**Signature**

```
SObjectCollection.Partition partition(SObjectPredicate predicate)
```

**Example**

```
SObjectCollection.Partition byStage = SObjectCollection.of(opportunities)
	.partition(Fn.Match.field(Opportunity.IsClosed).equals(true));
List<Opportunity> closed = byStage.matching.asList();
List<Opportunity> open = byStage.rest.asList();
```

## find

Returns an [`OptionalSObject`](../util/OptionalSObject) wrapping the first record `predicate` returns `true` for, or an empty `OptionalSObject` if no element is found.

**Signature**

```
OptionalSObject find(SObjectPredicate predicate)
```

## forEach

Invokes provided `SObjectFunction` on each element of the collection and returns the current collection.

**Signature**
```
SObjectCollection forEach(SObjectFunction fn)
```

**Example**
```
SObjectCollection.of(accounts).forEach(Fn.Debug);
```

## pluck

### pluckBooleans

Plucks `Boolean` values at `field` or `relation`.

**Signature**

```
List<Boolean> pluckBooleans(Schema.SObjectField field)
List<Boolean> pluckBooleans(String relation)
```

### pluckDates

Plucks `Date` values at `field` or `relation`.

**Signature**

```
List<Date> pluckDates(Schema.SObjectField field)
List<Date> pluckDates(String relation)
```

### pluckDatetimes

Plucks `Datetime` values at `field` or `relation`.

**Signature**

```
List<Datetime> pluckDatetimes(Schema.SObjectField field)
List<Datetime> pluckDatetimes(String relation)
```

### pluckDecimals

Plucks numerical values at `field` or `relation`.

**Signature**

```
List<Decimal> pluckDecimals(Schema.SObjectField field)
List<Decimal> pluckDecimals(String relation)
```

### pluckIds

Plucks `Id` values at `field` or `relation` or `Id` field.

**Signature**

```
List<Id> pluckIds(Schema.SObjectField field)
List<Id> pluckIds(String relation)
List<Id> pluckIds()
```

### pluckStrings

Plucks `String` values at `field` or `relation`.

**Signature**

```
List<String> pluckStrings(Schema.SObjectField field)
List<String> pluckStrings(String relation)
```

**Example**

```
List<Opportunity> opportunities = new List<Opportunity>{
	new Opportunity(Name = 'Opp1', Account = new Account(Name = 'Acc1')),
	new Opportunity(Name = 'Opp2', Account = new Account(Name = 'Acc2'))
};
List<String> opportunityFieldNames = SObjectCollection.of(opportunities).pluckStrings(Opportunity.Name); // ['Opp1', 'Opp2']
List<String> opportunityRelationNames = SObjectCollection.of(opportunities).pluckStrings('Name'); // ['Opp1' 'Opp2']
List<String> accountRelationNames = SObjectCollection.of(opportunities).pluckStrings('Account.Name'); // ['Acc1', 'Acc2']
```

## groupBy

Every `groupBy` method accepts either a field token or a relation path such as `'Account.OwnerId'`. When a related record along the path is missing, the value is null, so the record goes under the `null` key.

:::caution
Apex allows assignment of `SObject` lists and sets to its “subclass”, and the other way around. An `SObject` list is an instance of any `SObject` “subclass” list!

```
List<SObject> objects = new List<SObject>();
System.debug(objects instanceof List<Account>); // true
System.debug(objects instanceof List<Opportunity>); // true
```

`groupByT` methods return a raw `Map<T, List<SObject>>` when `listType` is not provided. This is more convenient and a cast is not required, but `instanceof` can provide unexpected results.

```apex title="Grouping without providing a listType"
Map<String, List<Account>> accountsByName = c.groupByStrings(Account.Name);
List<Account> fooAccounts = accountsByName.get('Foo');
List<SObject> objects = fooAccounts;
// since fooAccounts points to a returned list of SObjects, it can be anything!
System.assert(objects instanceof List<Opportunity>);
```
When `listType` is provided, map values are properly typed lists, and there are no unexpected results with `instanceof`.
```apex title="Grouping with a listType provided"
accountsByName = c.groupByStrings(Account.Name, List<Account>.class);
fooAccounts = accountsByName.get('Foo');
objects = fooAccounts;
// this time around, it works fine!
System.assert(!(objects instanceof List<Opportunity>));
System.assert(objects instanceof List<Account>);
```
:::

### groupByBooleans

Groups records by `Boolean` values at `field` or `apiFieldName`, with an optional strong `listType`.

**Signature**
```
Map<Boolean, List<SObject>> groupByBooleans(String apiFieldName, Type listType)
Map<Boolean, List<SObject>> groupByBooleans(String apiFieldName)
Map<Boolean, List<SObject>> groupByBooleans(Schema.SObjectField field, Type listType)
Map<Boolean, List<SObject>> groupByBooleans(Schema.SObjectField field)
```

### groupByDates

Groups records by `Date` values at `field` or `apiFieldName`, with an optional strong `listType`.

**Signature**
```
Map<Date, List<SObject>> groupByDates(String apiFieldName, Type listType)
Map<Date, List<SObject>> groupByDates(String apiFieldName)
Map<Date, List<SObject>> groupByDates(Schema.SObjectField field, Type listType)
Map<Date, List<SObject>> groupByBooleans(Schema.SObjectField field)
```

### groupByDatetimes

Groups records by `Datetime` values at `field` or `apiFieldName`, with an optional strong `listType`.

**Signature**
```
Map<Datetime, List<SObject>> groupByDatetimes(String apiFieldName, Type listType)
Map<Datetime, List<SObject>> groupByDatetimes(String apiFieldName)
Map<Datetime, List<SObject>> groupByDatetimes(Schema.SObjectField field, Type listType)
Map<Datetime, List<SObject>> groupByDatetimes(Schema.SObjectField field)
```

### groupByDecimals

Groups records by numeric values at `field` or `apiFieldName`, with an optional strong `listType`.

**Signature**
```
Map<Decimal, List<SObject>> groupByDecimals(String apiFieldName, Type listType)
Map<Decimal, List<SObject>> groupByDecimals(String apiFieldName)
Map<Decimal, List<SObject>> groupByDecimals(Schema.SObjectField field, Type listType)
Map<Decimal, List<SObject>> groupByDecimals(Schema.SObjectField field)
```

### groupByIds

Groups records by `Id` values at `field` or `apiFieldName`, with an optional strong `listType`.

**Signature**
```
Map<Id, List<SObject>> groupByIds(String apiFieldName, Type listType)
Map<Id, List<SObject>> groupByIds(String apiFieldName)
Map<Id, List<SObject>> groupByIds(Schema.SObjectField field, Type listType)
Map<Id, List<SObject>> groupByIds(Schema.SObjectField field)
```

### groupByStrings

Groups records by `String` values at `field` or `apiFieldName`, with an optional strong `listType`.

**Signature**
```
Map<String, List<SObject>> groupByStrings(String apiFieldName, Type listType)
Map<String, List<SObject>> groupByStrings(String apiFieldName)
Map<String, List<SObject>> groupByStrings(Schema.SObjectField field, Type listType)
Map<String, List<SObject>> groupByStrings(Schema.SObjectField field)
```

## indexBy

Maps each key to a single record: `Map<T, SObject>`. Use it when the key is unique, such as an external Id. Use [`groupBy`](#groupby) when several records share a key. **When several records share a key, the last one wins.** Records whose key is `null` are indexed under `null`.

Every `indexBy` method accepts either a field token or a relation path such as `'Account.External_Id__c'`. For indexing by record Id, [`asMap`](#asmap) is faster.

**Signature**

```
Map<Boolean, SObject> indexByBooleans(Schema.SObjectField field)
Map<Boolean, SObject> indexByBooleans(String relation)
Map<Date, SObject> indexByDates(Schema.SObjectField field)
Map<Date, SObject> indexByDates(String relation)
Map<Datetime, SObject> indexByDatetimes(Schema.SObjectField field)
Map<Datetime, SObject> indexByDatetimes(String relation)
Map<Decimal, SObject> indexByDecimals(Schema.SObjectField field)
Map<Decimal, SObject> indexByDecimals(String relation)
Map<Id, SObject> indexByIds(Schema.SObjectField field)
Map<Id, SObject> indexByIds(String relation)
Map<String, SObject> indexByStrings(Schema.SObjectField field)
Map<String, SObject> indexByStrings(String relation)
```

**Example**

```
Map<String, SObject> accountsByExternalId = SObjectCollection.of(accounts).indexByStrings(Account.External_Id__c);
Account match = (Account) accountsByExternalId.get(row.externalId);
```

## distinctBy

Returns a new collection with the first record for each distinct value of a field, or of a relation path such as `Account.Name`. Records keep their original order. Records with a null value count as one value. Text is compared case-sensitively, as in `groupBy` and `indexBy`.

To get the distinct values themselves, put the plucked values in a set: `new Set<String>(collection.pluckStrings(Account.Name))`.

**Signature**

```
SObjectCollection distinctBy(Schema.SObjectField field)
SObjectCollection distinctBy(String relation)
```

**Example**

```
// one opportunity per account, the first one in the list
List<Opportunity> onePerAccount = SObjectCollection.of(opportunities)
	.distinctBy(Opportunity.AccountId)
	.asList();
```

## sortBy

Returns a new collection with the records sorted by a field, or by a relation path such as `Account.Name`. The original collection is not changed.

- The default order is ascending with null values first, as in SOQL. In descending order, null values come last unless `NullsOrder.FIRST` is given.
- Text is compared case-insensitively, as in SOQL `ORDER BY`. Id values are compared the same way.
- The sort is stable: records with equal values keep their original order.
- Boolean, Date, Datetime, Time, number, text and Id fields are supported. Other types throw an `IllegalArgumentException`.

Each record's value is read once, so sorting 10,000 records takes roughly 130–200 ms of CPU.

**Signature**

```
SObjectCollection sortBy(Schema.SObjectField field)
SObjectCollection sortBy(Schema.SObjectField field, SObjectCollection.SortOrder order)
SObjectCollection sortBy(Schema.SObjectField field, SObjectCollection.SortOrder order, SObjectCollection.NullsOrder nullsPosition)
SObjectCollection sortBy(String relation)
SObjectCollection sortBy(String relation, SObjectCollection.SortOrder order)
SObjectCollection sortBy(String relation, SObjectCollection.SortOrder order, SObjectCollection.NullsOrder nullsPosition)
```

`SortOrder` is `ASCENDING` or `DESCENDING`. `NullsOrder` is `FIRST` or `LAST`.

**Example**

```
SObjectCollection opportunities = SObjectCollection.of(Trigger.new);
List<Opportunity> smallestFirst = opportunities.sortBy(Opportunity.Amount).asList();
List<Opportunity> largestFirst = opportunities
	.sortBy(Opportunity.Amount, SObjectCollection.SortOrder.DESCENDING)
	.asList();
List<Opportunity> byAccountName = opportunities
	.sortBy('Account.Name', SObjectCollection.SortOrder.ASCENDING, SObjectCollection.NullsOrder.LAST)
	.asList();
```

## pick

Returns a new `SObjectCollection` view of the collection which keeps just the specified `fields`, discarding others. Helps reduce overwriting potential for concurrent updates when locking is not an option.

**Signature**
```
SObjectCollection pick(List<Schema.SObjectField> fields)
SObjectCollection pick(Set<Schema.SObjectField> fields)
SObjectCollection pick(List<String> apiFieldNames)
SObjectCollection pick(Set<String> apiFieldNames)
```

**Example**

```
List<Opportunity> opportunities = new List<Opportunity>{
	new Opportunity(Name = 'Foo', Amount = 10000, Description = 'Bar')
}
// Picked contains just Name and Amount fields. Description is not present.
SObjectCollection picked = SObjectCollection.of(opportunities).pick(new Set<String>{'Name', 'Amount'});
```

## mapAll

Maps all elements of `SObjectCollection` view into another `SObjectCollection` or `ObjectCollection` view with the provided function `fn`.

:::caution
For large data volumes, consider streaming implementations or custom written functions instead. Custom written functions can be over 10x faster than those generated by the `MapTo` factory.
:::

**Signature**
```
SObjectCollection mapAll(SObjectToSObjectFunction fn)
ObjectCollection mapAll(ObjectToSObjectFunction fn)
```

**Example**
```apex title="Mapping to records with MapTo function factory"
List<Task> followUpTasks = SObjectCollection.of(opps)
    .mapAll(
        Fn.MapTo(Task.SObjectType)
            .mapField(Task.WhatId, Opportunity.Id)
            .setField(Task.Subject, 'Follow up')
            .setField(Task.ActivityDate, Date.today())
    ).asList();
```

```apex title="Mapping to objects with MapTo function factory"
List<OpportunityAction> actions = (List<OpportunityAction>) SObjectCollection.of(opps)
    .mapAll(
        Fn.MapTo(OpportunityAction.class)
            .mapField('oppId', Opportunity.Id)
            .setField('action', 'follow up')
            .setField('createdAt', Datetime.now())
    ).asList(List<OpportunityAction>.class);
```

```apex title="Mapping to objects with a custom written function"
private class MapOpportunityToOpportunityAction implements SObjectToObjectFunction {
    public Object call(SObject obj) {
        Opportunity opp = (Opportunity) obj;
        OpportunityAction action = new OpportunityAction();
        action.oppId = opp.Id;
        action.action = 'follow up';
        action.createdAt = Datetime.now();
        return action;
    }
}

List<OpportunityAction> actions = (List<OpportunityAction>) SObjectCollection.of(opps)
    .mapAll(new MapOpportunityToOpportunityAction())
    .asList(List<OpportunityAction>.class);
```

## mapSome

Returns a new `SObjectCollection` view formed by mapping those view elements that satisfy `predicate` with function `fn`, and keeping those that do not unchanged.

**Signature**
```
SObjectCollection mapSome(SObjectPredicate predicate, SObjectToSObjectFunction fn)
```

**Example**

```
private class DoubleAmount implements SObjectToSObjectFunction {
    public SObject call(SObject record) {
        record.put('Amount', 2 * (Decimal) record.get('Amount'));
        return record;
    }
}

List<Opportunity> opps = new List<Opportunity>{
    new Opportunity(Amount = 100),
    new Opportunity(Amount = 150)
};

SObjectCollection.of(opps).mapSome(Fn.Match.field('Amount').gt(120), new DoubleAmount()); // 100 remains, but 150 has been doubled to 300
```

## mapTo

### mapToDecimal

Maps a numeric field at `field` or `relation` to a `DecimalCollection`. This is similar to `pluckDecimals`, but unlike a raw `List<Decimal>` returns a `DecimalCollection` which provides further functions.

**Signature**
```
DecimalCollection mapToDecimal(Schema.SObjectField field)
DecimalCollection mapToDecimal(String relation)
```

### mapToDouble

Maps a numeric field at `field` or `relation` to a `DoubleCollection`. This is similar to `pluckDoubles`, but unlike a raw `List<Double>` returns a `DoubleCollection` which provides further functions.

**Signature**

```
DoubleCollection mapToDouble(Schema.SObjectField field)
DoubleCollection mapToDouble(String relation)
```


**Example**
```
List<Opportunity> opps = new List<Opportunity>{
    new Opportunity(Amount = 100),
    new Opportunity(Amount = 150)
};

Double average = SObjectCollection.of(opps).mapToDouble(Opportunity.Amount).average();
```

## asList

Returns a `List` of records in the collection, either as a raw `List<SObject>`, or as a `List<T>` where `T` is a “subclass“ of `SObject`.

Each call returns a new copy of the list. Store the result in a variable instead of calling `asList()` repeatedly, for example inside a loop.

:::caution
Apex allows assignment of `SObject` lists and sets to its “subclass”, and the other way around:

```
List<SObject> objects = new List<SObject>();
List<Account> accounts = objects; // compiles!

List<Account> accounts = new List<Account>();
List<SObject> objects = accounts; // compiles as well!
```

An `SObject` list is an instance of any `SObject` “subclass” list!

```
List<SObject> objects = new List<SObject>();
System.debug(objects instanceof List<Account>); // true
System.debug(objects instanceof List<Opportunity>); // true
```

`asList()` on `SObjectCollection` returns a raw `List<SObject>`. This is more convenient because the type does not need to be provided, and a cast is not required in either case, but `instanceof` can provide unexpected results.
A concrete type of the list can be passed in as well. When this is done, the returned `List` is of the correct concrete type instead of generic `SObject` collection type:

```
List<Account> filteredAccounts = accountCollection.asList();
// List<SObject> returned!

List<Account> filteredAccounts = accountCollection.asList(List<Account>.class);
// List<Account> returned!
```
:::

**Signature**
```
List<SObject> asList()
List<SObject> asList(Type listType)
```

**Example**
```
List<Opportunity> largeOpportunities = SObjectCollection.of(opportunities).asList(); // works, but instanceof can provide unexpected results
List<Opportunity> largeOpportunities = SObjectCollection.of(opportunities).asList(List<Opportunity>.class); // always works
```

## asMap

Returns a grouping of records by their `Id`s, either as a raw `Map<Id, SObject>`, or as a `Map<Id, List<T>>`, where `T` is a “subclasses“ of `SObject`.

:::caution
We can assign to a raw `Map<Id, SObject>` directly:
```
Map<Id, SObject> recordMap = SObjectCollection.of(accounts).asMap(); // Works!
```
However, to assign to a `Map<Id, T>`, where `T` is a “subclass“ of `SObject`, we have to both cast and provide the correct concrete `mapType`.

```
Map<Id, Account> recordMap = (Map<Id, Account>) SObjectCollection.of(accounts).asMap(Map<Id, Account>.class);
```
That’s because unlike `List<SObject>` and `Set<SObject>` which can be assigned to a `List<T>` and a `Set<T>` respectively, a `Map<Id, SObject>` cannot be directly assigned to a `Map<Id, T>`, where `T` is a “subclass“ of `SObject`.

```
List<Account> accountList = SObjectCollection.of(accounts).asList() // works!
Set<Account> accountSet = SObjectCollection.of(accounts).asSet() // works!
Map<Id, Account> accountsById = SObjectCollection.of(accounts).asMap() // DOES NOT WORK!!!
```
:::

**Signature**
```
Map<Id, SObject> asMap()
Map<Id, SObject> asMap(Type mapType)
```
