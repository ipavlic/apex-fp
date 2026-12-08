---
sidebar_position: 4
---

# SObjectStream

`SObjectStream` is a lazy collection of `SObject` instances which implements `Iterator<SObject>`.

Consecutive `filter`, `remove` and `mapAll` calls are combined into a single stage, which reads each record once and applies the steps in order. A chain of steps costs about the same as the equivalent `SObjectCollection` calls. These methods throw an `IllegalArgumentException` when the predicate or function is `null`.

## of

Constructs an `SObjectStream` with the provided `Iterable<SObject>`. 

**Signature**

```
static SObjectStream of(Iterable<SObject> records)
```

**Example**

```
// List<Accounts> accounts = [...]
SObjectStream.of(accounts);
SObjectStream.of(Trigger.old);
```

## hasNext

**Signature**

```
virtual Boolean hasNext()
```
**Example**

```
SObjectStream accountStream = SObjectStream.of(Trigger.new);
while (accountStream.hasNext()) {
	Account acc = (Account) accountStream.next();
}
```

## next

**Signature**

```
virtual SObject next()
```

**Example**

```
SObjectStream largeOpportunities = SObjectStream.of(Trigger.new).filter(Fn.Match.field(Opportunity.Amount).gt(100000));
while (largeOpportunities.hasNext()) {
	Opportunity opp = (Opportunity) largeOpportunities.next();
}
```

## filter

Returns a stream consisting of the elements of this stream that match the given `predicate`.

**Signature**

```
SObjectStream filter(SObjectPredicate predicate)
```

## find

Returns an [`OptionalSObject`](../util/OptionalSObject) wrapping the first record `predicate` returns `true` for, or an empty `OptionalSObject` if no element is found. This consumes the stream.

**Signature**

```
OptionalSObject find(SObjectPredicate predicate)
```

## forEach

Iterates through the stream and invokes a function for each record. This consumes the stream.

**Signature**

```
void forEach(SObjectFunction fn)
```

## mapAll

Returns a stream of the results of applying `fn` to each record of this stream. A `null` result stays in the stream.

**Signature**

```
SObjectStream mapAll(SObjectToSObjectFunction fn)
```

## remove

Returns a stream consisting of the elements of this stream that do not match the given `predicate`.

**Signature**

```
SObjectStream remove(SObjectPredicate predicate)
```
**Example**

## take

Limits the stream to its first `n` records. Records past the limit are never read from upstream stages, so earlier `mapAll` functions do not run on them. Throws an `IllegalArgumentException` when `n` is negative.

**Signature**
```
SObjectStream take(Integer n)
```

## takeWhile

Passes records through while they satisfy `predicate`, and ends the stream at the first record that does not.

**Signature**
```
SObjectStream takeWhile(SObjectPredicate predicate)
```

**Example**
```
List<SObject> leading = SObjectStream.of(sortedOpportunities)
	.takeWhile(Fn.Match.field(Opportunity.Amount).greaterThan(100000))
	.toList();
```

## iterator

`SObjectStream` is `Iterable<SObject>`, so it can be used directly in a `for` loop or passed to `SObjectCollection.of`. A stream can be consumed only once.

**Example**
```
for (SObject record : SObjectStream.of(accounts).filter(Fn.Match.field(Account.Type).equals('Customer'))) {
	// ...
}
```

## toList

Collects the stream into a `List`. This consumes the stream.

**Signature**
```
List<SObject> toList()
```
