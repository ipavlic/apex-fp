# MatchFields

`MatchFields` implements [`SObjectPredicate`](SObjectPredicate) and returns `true` if a record satisfies all field matching conditions currently defined. `MatchFields` is constructed from an [`IncompleteMatchFields`](IncompleteMatchFields) with a fluent interface.

Additional conditions can be defined with `also()`, or its alias `field()`, to create complex matching functions.

Completing a condition returns a **new** `MatchFields`, and the one it was built from is left unchanged. A shared base predicate can therefore be extended in several directions without the branches affecting each other:

```apex
MatchFields customers = Fn.Match.field(Account.Type).equals('Customer');
MatchFields largeCustomers = customers.also(Account.AnnualRevenue).greaterThan(1000000);
MatchFields smallCustomers = customers.also(Account.AnnualRevenue).lessThan(10000);
// customers still only checks Type
```

## also() (alias: field())

Adds another field condition to the chain, returning an [`IncompleteMatchFields`](IncompleteMatchFields) to specify the comparison operation.

**Signature**
```apex
IncompleteMatchFields also(Schema.SObjectField field)
IncompleteMatchFields also(String fieldPath)
IncompleteMatchFields field(Schema.SObjectField field)
IncompleteMatchFields field(String fieldPath)
```

**Example**
```apex
// Chain multiple field conditions
MatchFields isHighValueTech = Fn.Match.field(Account.Name).equals('Acme')
    .also(Account.AnnualRevenue).greaterThan(100000)
    .field(Account.Industry).equals('Technology');

// Use in filtering
SObjectCollection filtered = accounts.filter(isHighValueTech);

// Use with call() from SObjectPredicate interface
Boolean matches = isHighValueTech.call(myAccount);
```
