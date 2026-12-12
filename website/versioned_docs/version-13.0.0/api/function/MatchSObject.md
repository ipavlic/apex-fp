# Fn.MatchSObject

`Fn.MatchSObject` is a factory class for building SObject matching predicates. It provides methods to create field-based and record-based matching functions.

## Usage

`Fn.MatchSObject` is available as a static instance on [`Fn`](Fn):

```apex
// Field-based matching
Fn.MatchFields highValue = Fn.Match.field(Opportunity.Amount).greaterThan(100000);

// Record-based matching
Fn.MatchRecordFields prototype = Fn.Match.recordFields(new Account(Status__c = 'Active'));
```

## recordFields()

Creates a [`Fn.MatchRecordFields`](MatchRecordFields) predicate that matches SObjects based on a prototype record. Only fields that are set on the prototype are compared.

**Signature**
```apex
Fn.MatchRecordFields recordFields(SObject prototype)
```

**Example**
```apex
// Match accounts with specific name
Fn.MatchRecordFields matcher = Fn.Match.recordFields(new Account(Name = 'Acme Corp'));
matcher.call(new Account(Name = 'Acme Corp', Industry = 'Tech')); // true
matcher.call(new Account(Name = 'Other Corp')); // false
```

## field()

Starts building a field criteria matching predicate. Returns an [`Fn.IncompleteMatchFields`](IncompleteMatchFields) that must be completed by specifying a comparison operation.

**Signature**
```apex
Fn.IncompleteMatchFields field(Schema.SObjectField field)
Fn.IncompleteMatchFields field(String fieldPath)
```

**Parameters**
- `field`: Schema field token (e.g., `Account.Name`)
- `fieldPath`: String field path, supports relationships (e.g., `'Parent.Name'`)

**Example**
```apex
// Using Schema.SObjectField
Fn.MatchFields largeDeals = Fn.Match.field(Opportunity.Amount).greaterThan(50000);

// Using string field path with relationships
Fn.MatchFields accountCheck = Fn.Match.field('Account.Industry').equals('Technology');

// Chaining multiple conditions
Fn.MatchFields complex = Fn.Match.field(Opportunity.Amount).greaterThan(10000)
    .also(Opportunity.StageName).equals('Closed Won');
```
