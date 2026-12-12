# OptionalSObject

A container object which may or may not contain a non-null `SObject` record. If a record is present, `isPresent()` will return true and `get()` will return the record. Additional methods that depend on the presence or absence of a contained record are provided, such as `orElse()` (return a default record if record not present) or `orElseThrow` (throw an exception if a record is not present).

## of

Builds an `OptionalSObject`.

## isPresent

Returns `true` if a record is present.

**Signature**
```
Boolean isPresent()
```

## get

Returns the record when it is present. Throws a `System.NoSuchElementException` when it is not.

**Signature**
```
SObject get()
```

## orElse

Returns a record when it is present, or `other` when it is not.
**Signature**
```
SObject orElse(SObject other)
```

## orElseThrow

Returns a record when it is present, or throws `e` when it is not.

**Signature**
```
SObject orElseThrow(Exception e)
```

## isEmpty

Returns `true` if there is no value.

```
Boolean isEmpty()
```

## orElseGet

Returns the value if present, otherwise the result of `supplier`. Unlike `orElse`, the alternative is only computed when it is needed. `OptionalSObject.Supplier` declares a single method, `SObject call()`.

```
SObject orElseGet(OptionalSObject.Supplier supplier)
```

## ifPresent

Calls `fn` with the value if it is present, and does nothing otherwise. `SObjectFunction` declares `void call(SObject record)`.

```
void ifPresent(SObjectFunction fn)
```
