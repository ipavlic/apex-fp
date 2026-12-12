# ObjectCollection

## of

Returns a collection of `objects`, copied, or of the results of `fn` for each of `records`, in order. Mapping the records directly avoids building a list first. The records are read, not kept. `SObjectCollection.mapAll` with an `SObjectToObjectFunction` returns the same collection.

**Signature**
```
static ObjectCollection of(Iterable<Object> objects)
static ObjectCollection of(List<SObject> records, SObjectToObjectFunction fn)
```

## asList

Returns objects in the collection as a list.

**Signature**

```
List<Object> asList(Type listType)
```

**Example**
```apex title="Mapping to objects with MapTo function factory"
List<OpportunityAction> actions = (List<OpportunityAction>) SObjectCollection.of(opps)
    .mapAll(
        Fn.MapTo(OpportunityAction.class)
            .mapField('oppId', Opportunity.Id)
            .setField('action', 'follow up')
            .setField('createdAt', Datetime.now())
    ).asList(List<OpportunityAction>.class);
```

## asSet

Returns objects in the collection as a set.

**Signature**

```
Set<Object> asSet(Type listType)
```

## size, isEmpty

Return the number of values, nulls included, and whether there are none.

**Signature**
```
Integer size()
Boolean isEmpty()
```
