---
sidebar_position: 3
---

# DecimalCollection

## of

Returns a collection of `values`, copied, or of the values at `field` or `relation` in `records`. Reading the records directly avoids building a list first. A relation path such as `Account.AnnualRevenue` reads as null when a related record is missing. The records are read, not kept.

**Signature**
```
static DecimalCollection of(Iterable<Decimal> values)
static DecimalCollection of(List<SObject> records, Schema.SObjectField field)
static DecimalCollection of(List<SObject> records, String relation)
```

**Example**
```
DecimalCollection amounts = DecimalCollection.of(opportunities, Opportunity.Amount);
```

## sum

**Signature**
```
Decimal sum()
```

Sums non-null `Decimal` values if they exist. Returns an empty optional if no such values exist.

**Example**
```
OptionalDecimal total = new DecimalCollection(new List<Decimal>){1, 2, 3}).sum(); // 6
```

## max

**Signature**
```
OptionalDecimal max()
```

Returns greatest non-null `Decimal` value if it exists. Returns an empty optional if no such values exist.

**Example**
```
OptionalDecimal max = new DecimalCollection(new List<Decimal>){1, 2, 3}).max(); // 3
```

## min

**Signature**
```
OptionalDecimal min()
```

Returns smallest non-null `Decimal` value if it exists. Returns an empty optional if no such values exist.

**Example**
```
OptionalDecimal min = new DecimalCollection(new List<Decimal>){1, 2, 3}).min(); // 1
```

## average

Averages non-null `Decimal` values if they exist. Returns an empty optional if no such values exist.

**Signature**
```
OptionalDecimal average(Integer scale)
OptionalDecimal average(Integer scale, System.RoundingMode roundingMode)
```

The result is rounded to `scale` decimal places, using `System.RoundingMode.HALF_EVEN` unless a rounding mode is provided.

**Example**
```
OptionalDecimal average = DecimalCollection.of(new List<Decimal>{1, null, 3}).average(2); // 2.00, nulls are ignored
```

## filter

Filters all values satisfying the `predicate` into a new `DecimalCollection` view

**Signature**

```
DecimalCollection filter(ObjectPredicate predicate)
```

## size, isEmpty

Return the number of values, nulls included, and whether there are none.

**Signature**
```
Integer size()
Boolean isEmpty()
```
