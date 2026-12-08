# MatchRecordFields

`MatchRecordFields` implements [`SObjectPredicate`](SObjectPredicate) and returns `true` when a record matches all populated fields on a prototype SObject.

Fields that are not populated on the `prototype` are not checked for equality, allowing partial matching. Text is compared case-insensitively, as in SOQL; use [`caseSensitive`](#casesensitive) to compare it exactly.

## Constructor

Constructs a `MatchRecordFields` for a given `prototype`.

**Signature**
```apex
public MatchRecordFields(SObject prototype)
```

**Example**
```apex
// Create matcher from prototype
MatchRecordFields isTechAcme = new MatchRecordFields(new Account(
    Name = 'Acme Corp',
    Industry = 'Technology'
));

// Or use via Fn.Match
MatchRecordFields isActive = Fn.Match.recordFields(new Account(Status__c = 'Active'));

// Test records
isTechAcme.call(new Account(Name = 'Acme Corp', Industry = 'Technology')); // true
isTechAcme.call(new Account(Name = 'Acme Corp', Industry = 'Technology', AnnualRevenue = 1000000)); // true (extra fields ignored)
isTechAcme.call(new Account(Name = 'Other Corp', Industry = 'Technology')); // false
```

## caseSensitive

Returns a new `MatchRecordFields` for the same prototype that compares text case-sensitively. The original is not changed.

**Signature**
```apex
public MatchRecordFields caseSensitive()
```

**Example**
```apex
MatchRecordFields exactName = Fn.Match.recordFields(new Account(Name = 'Acme Corp')).caseSensitive();
exactName.call(new Account(Name = 'Acme Corp')); // true
exactName.call(new Account(Name = 'ACME CORP')); // false
```
