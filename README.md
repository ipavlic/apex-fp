# Apex FP

![CI workflow](https://github.com/ipavlic/apex-fp/actions/workflows/ci.yml/badge.svg)
[![codecov](https://codecov.io/gh/ipavlic/apex-fp/branch/main/graph/badge.svg)](https://codecov.io/gh/ipavlic/apex-fp)

Apex FP provides functional constructs for `SObject` collections!

## Read the documentation

<a href="https://www.apexfp.org">Apex FP documentation</a>

## Deploy to Salesforce

<a href="https://githubsfdeploy.herokuapp.com?owner=ipavlic&repo=apex-fp&ref=main">
  <img alt="Deploy to Salesforce"
       src="https://raw.githubusercontent.com/afawcett/githubsfdeploy/master/deploy.png">
</a>

## Examples

### Filter

```apex
List<Opportunity> largeOpportunities = SObjectCollection.of(opportunities)
	.filter(Fn.Match
		.field(Opportunity.Amount).greaterThan(150000)
		.also(Opportunity.AccountId).equals(accountId))
	.asList();
```

### Map

```apex
List<Task> prospectingOpportunityTasks = SObjectCollection.of(Trigger.new)
	.filter(Fn.Match.recordFields(new Opportunity(StageName = 'Prospecting')))
	.mapAll(Fn.MapTo(Task.SObjectType)
		.setField(Task.Subject, 'Follow up')
		.mapField(Task.WhatId, Opportunity.Id))
	.asList();
```

```apex
List<Task> largeProspectingOpportunityFollowUpTasks = SObjectCollection.of(Trigger.new)
	.filter(Fn.Match.recordFields(new Opportunity(StageName = 'Prospecting')))
	.mapSome(
		Fn.Match.field(Opportunity.Amount).greaterThan(100000),
		Fn.MapTo(Task.SObjectType)
			.setField(Task.Subject, 'Follow up')
			.mapField(Task.WhatId, Opportunity.Id)
	)
	.asList();
```

### Modify

```apex
List<Opportunity> largeOpportunities = SObjectCollection.of(opportunities)
	.forEach(Fn.Modify
		.setField(Opportunity.Rank__c, 'Excellent')
	)
	.asList();
```

### Group

```apex
Map<Id, List<Account>> accountsByParentId = SObjectCollection.of(accounts).groupByIds(Account.ParentId);
```

### Index

```apex
Map<String, SObject> accountsByExternalId = SObjectCollection.of(accounts).indexByStrings(Account.External_Id__c);
```

### Partition

```apex
SObjectCollection.Partition byStatus = SObjectCollection.of(opportunities).partition(Fn.Match.field(Opportunity.IsClosed).equals(true));
List<Opportunity> closed = byStatus.matching.asList();
List<Opportunity> open = byStatus.rest.asList();
```

### Check

```apex
Boolean hasLargeDeal = SObjectCollection.of(opportunities).any(Fn.Match.field(Opportunity.Amount).greaterThan(1000000));
Integer closedWon = SObjectCollection.of(opportunities).count(Fn.Match.field(Opportunity.StageName).equals('Closed Won'));
```

### Combine conditions

```apex
List<Account> customersAndPartners = SObjectCollection.of(accounts)
	.filter(Fn.Match.anyOf(
		Fn.Match.field(Account.Type).equals('Customer'),
		Fn.Match.field(Account.Type).equals('Partner')
	))
	.asList();
```

### Detect changes in triggers

```apex
List<Account> renamedAccounts = SObjectCollection.of(Trigger.new)
	.filter(Fn.Match.changed(Account.Name, Trigger.oldMap))
	.asList();
```

### Pick

```apex
List<Opportunity> idAndAmountOpportunities = SObjectCollection.of(opportunities)
	.pick(new Set<Schema.SObjectField>{Opportunity.Id, Opportunity.Amount})
	.asList();
```

### Pluck

```apex
List<Decimal> amounts = SObjectCollection.of(opportunities).pluckDecimals(Opportunity.Amount);
``` 

### Average

```apex
OptionalDecimal average = SObjectCollection.of(opportunities).mapToDecimal(Opportunity.Amount).average(2);
```

### Sum

```apex
OptionalDecimal sum = SObjectCollection.of(opportunities).mapToDecimal(Opportunity.Amount).sum();
```

### Min

```apex
OptionalDecimal min = SObjectCollection.of(opportunities).mapToDecimal(Opportunity.Amount).min();
```

### Max

```apex
OptionalDecimal max = SObjectCollection.of(opportunities).mapToDecimal(Opportunity.Amount).max();
```