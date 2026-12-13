# Fn.IncompleteMatchFields

`Fn.IncompleteMatchFields` starts the fluent interface for building a [`Fn.MatchFields`](MatchFields). Adding a condition through methods on the `Fn.IncompleteMatchFields` yields a `Fn.MatchFields`, which is an [`SObjectPredicate`](SObjectPredicate). The process can be continued to add more field conditions.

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
Fn.IncompleteMatchFields caseSensitive()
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
Fn.MatchFields equals(Object value)
```

**Signature**
```
Fn.MatchFields eq(Object value)
```
## notEquals (alias neq)

Defines an inequality comparison condition for the current field.

**Signature**
```
Fn.MatchFields notEquals(Object value)
```

## lessThan (alias lt)

Defines a less than comparison condition for the current field.

**Signature**
```
Fn.MatchFields lessThan(Object value)
```

## lessThanOrEquals (alias leq)

Defines a less than or equals condition for the current field.

**Signature**
```
Fn.MatchFields lessThanOrEquals(Object value)
```

## greaterThan (alias gt)

Defines a greater than condition for the current field.

**Signature**
```
Fn.MatchFields greaterThan(Object value)
```

## greaterThanOrEquals (alias geq)

Defines a greater than or equals condition for the current field.

**Signature**
```
Fn.MatchFields greaterThanOrEquals(Object value)
```

## hasValue

Defines a non-null condition for the current field.

**Signature**
```
Fn.MatchFields hasValue()
```

## isIn

Defines a set membership condition for the current field. `value` has to be a `Set<T>` or a `List<T>`, where `T` is a `Boolean`, `Date`, `Datetime`, `Decimal`, `Double`, `Id`, `Integer`, `Long` or `String`. A list is converted to a set once, when the condition is built. A 15-character Id in a set of strings matches the Id field value with the same Id, which is always 18 characters long. **Other types are not supported and will throw an exception**.

String values are compared case-insensitively.

Numbers are compared by value, as in [`equals`](#equals-alias-eq), whatever their type or scale: `100`, `100.0` and `100L` in a set of `Decimal`, `Double`, `Integer` or `Long` all match a field value of `100.00`, and a `Set<Integer>` can be used with a `Decimal` field such as `Opportunity.Amount`.

**Signature**
```
Fn.MatchFields isIn(Object value)
```

## isNotIn (alias `notIn`)

**Signature**
```
Fn.MatchFields isNotIn(Object value)
```

## contains, startsWith, endsWith

Defines a text condition for the current field: the field's text contains, starts with or ends with `text`. Text is compared case-insensitively, as SOQL `LIKE` does, unless [`caseSensitive`](#casesensitive) was called first. A null field value never matches. Throws an `IllegalArgumentException` when `text` is null, or when the field does not hold text.

**Signature**
```
Fn.MatchFields contains(String text)
Fn.MatchFields startsWith(String text)
Fn.MatchFields endsWith(String text)
```

**Example**
```apex
SObjectCollection.of(accounts).filter(Fn.Match.field(Account.Name).contains('corp'));
SObjectCollection.of(contacts).filter(Fn.Match.field(Contact.Email).endsWith('@example.com'));
SObjectCollection.of(opportunities).filter(Fn.Match.field('Account.Name').caseSensitive().startsWith('ACME'));
```
