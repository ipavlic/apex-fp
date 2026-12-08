# IncompleteMatchFields

`IncompleteMatchFields` starts the fluent interface for building a [`MatchFields`](MatchFields). Adding a condition through methods on the `IncompleteMatchFields` yields a `MatchFields`, which is an [`SObjectPredicate`](SObjectPredicate). The process can be continued to add more field conditions.

:::note Text case
As in SOQL, text is compared case-insensitively by every condition: `equals('acme')` matches `Acme`, and so does `isIn(new Set<String>{ 'ACME' })`. Use [`caseSensitive`](#casesensitive) to compare a field's text exactly.
:::

:::note Null values
As in SOQL, a record whose field is `null` never satisfies `lessThan`, `lessThanOrEquals`, `greaterThan` or `greaterThanOrEquals`, and does satisfy `notEquals` with a non-null value.
:::

## caseSensitive

Makes the next condition compare text case-sensitively, with `String.equals` and `String.compareTo`. It applies to this field's condition only; later conditions added with `also` are case-insensitive again unless they call `caseSensitive` too.

**Signature**

```
IncompleteMatchFields caseSensitive()
```

**Example**

```
SObjectPredicate exactName = Fn.Match.field(Account.Name).caseSensitive().equals('Acme')
	.also(Account.Industry).equals('technology'); // Industry is still case-insensitive
exactName.call(new Account(Name = 'Acme', Industry = 'Technology')); // true
exactName.call(new Account(Name = 'ACME', Industry = 'Technology')); // false
```

## equals (alias eq)

Defines an equality comparison condition for the current field.

**Signature**
```
MatchFields equals(Object value)
```

**Signature**
```
MatchFields eq(Object value)
```
## notEquals (alias neq)

Defines an inequality comparison condition for the current field.

**Signature**
```
MatchFields notEquals(Object value)
```

## lessThan (alias lt)

Defines a less than comparison condition for the current field.

**Signature**
```
MatchFields lessThan(Object value)
```

## lessThanOrEquals (alias leq)

Defines a less than or equals condition for the current field.

**Signature**
```
MatchFields lessThanOrEquals(Object value)
```

## greaterThan (alias gt)

Defines a greater than condition for the current field.

**Signature**
```
MatchFields greaterThan(Object value)
```

## greaterThanOrEquals (alias geq)

Defines a greater than or equals condition for the current field.

**Signature**
```
MatchFields greaterThanOrEquals(Object value)
```

## hasValue

Defines a non-null condition for the current field.

**Signature**
```
MatchFields hasValue()
```

## isIn

Defines a set membership condition for the current field. `value` has to be a `Set<T>` or a `List<T>`, where `T` is a `Boolean`, `Date`, `Datetime`, `Decimal`, `Double`, `Id`, `Integer`, `Long` or `String`. A list is converted to a set once, when the condition is built. **Other types are not supported and will throw an exception**.

String values are compared case-insensitively. A `Set<String>` or `List<String>` of 15-character Ids does not match 18-character Id field values, so use a `Set<Id>` for those.

**Signature**
```
MatchFields isIn(Object value)
```

## isNotIn (alias `ntIn)

**Signature**
```
MatchFields isNotIn(Object value)
```