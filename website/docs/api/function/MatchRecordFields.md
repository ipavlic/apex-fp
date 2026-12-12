# Fn.MatchRecordFields

`Fn.MatchRecordFields` implements [`SObjectPredicate`](SObjectPredicate) and returns `true` when a record matches all populated fields on a prototype SObject.

Fields that are not populated on the `prototype` are not checked for equality, allowing partial matching. Text is compared case-insensitively, as in SOQL; use [`caseSensitive`](#casesensitive) to compare it exactly.

A related record on the `prototype`, such as `Account` on a `Contact`, matches when the record's related record matches its populated fields in the same way. A record without that related record does not match. A related record set to `null` on the prototype, with `putSObject`, matches only records without one.

```apex
Fn.MatchRecordFields acmeContact = Fn.Match.recordFields(new Contact(Account = new Account(Name = 'Acme')));
acmeContact.call(new Contact(Account = new Account(Name = 'Acme', Industry = 'Technology'))); // true
acmeContact.call(new Contact(Account = new Account(Name = 'Globex'))); // false
acmeContact.call(new Contact()); // false
```

## Constructor

Constructs a `Fn.MatchRecordFields` for a given `prototype`.

**Signature**
```apex
public Fn.MatchRecordFields(SObject prototype)
```

**Example**
```apex
// Create matcher from prototype
Fn.MatchRecordFields isTechAcme = new Fn.MatchRecordFields(new Account(
    Name = 'Acme Corp',
    Industry = 'Technology'
));

// Or use via Fn.Match
Fn.MatchRecordFields isActive = Fn.Match.recordFields(new Account(Status__c = 'Active'));

// Test records
isTechAcme.call(new Account(Name = 'Acme Corp', Industry = 'Technology')); // true
isTechAcme.call(new Account(Name = 'Acme Corp', Industry = 'Technology', AnnualRevenue = 1000000)); // true (extra fields ignored)
isTechAcme.call(new Account(Name = 'Other Corp', Industry = 'Technology')); // false
```

## caseSensitive

Returns a new `Fn.MatchRecordFields` for the same prototype that compares text case-sensitively. The original is not changed.

**Signature**
```apex
public Fn.MatchRecordFields caseSensitive()
```

**Example**
```apex
Fn.MatchRecordFields exactName = Fn.Match.recordFields(new Account(Name = 'Acme Corp')).caseSensitive();
exactName.call(new Account(Name = 'Acme Corp')); // true
exactName.call(new Account(Name = 'ACME CORP')); // false
```
