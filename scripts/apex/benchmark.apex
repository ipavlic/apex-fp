// Apex FP benchmark. Prints one "BENCH <operation>: <cpu ms> ms cpu, <bytes> B retained" line per operation:
//   sf apex run --target-org <org> --file scripts/apex/benchmark.apex | grep BENCH
// Timings vary between runs and orgs: run it several times, and compare releases in the same org.
// Uses only APIs available since 12.0, so the same script can compare releases.
// CPU is Limits.getCpuTime() around each operation. "Retained" is the growth in Limits.getHeapSize()
// while the result is kept alive: Apex reports live heap only, so temporary allocations are not visible.
Integer n = 10000;
List<Opportunity> opps = new List<Opportunity>();
for (Integer k = 0; k < n; k++) {
	opps.add(new Opportunity(
		Name = 'Opp ' + Math.mod(k, 100),
		Amount = Math.mod(k, 1000),
		StageName = Math.mod(k, 2) == 0 ? 'Prospecting' : 'Closed Won',
		Account = new Account(Name = 'Acc ' + Math.mod(k, 50))
	));
}
SObjectCollection c = SObjectCollection.of(opps);
List<Opportunity> firstThousand = new List<Opportunity>();
for (Integer k = 0; k < 1000; k++) {
	firstThousand.add(opps[k]);
}
SObjectCollection thousand = SObjectCollection.of(firstThousand);
List<Object> keep = new List<Object>();
Map<String, String> results = new Map<String, String>();
Integer cpu;
Integer heap;
Object result;

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.filter(Fn.Match.field(Opportunity.Amount).greaterThan(500).also(Opportunity.StageName).equals('Prospecting')).filter(Fn.NotNull);
keep.add(result);
results.put('filter chain', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = SObjectStream.of(opps).filter(Fn.Match.field(Opportunity.Amount).greaterThan(500)).remove(Fn.Match.field(Opportunity.StageName).equals('Closed Won')).filter(Fn.NotNull).toList();
keep.add(result);
results.put('stream pipeline', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.filter(Fn.Match.field(Opportunity.StageName).isIn(new Set<String>{'Prospecting'}));
keep.add(result);
results.put('isIn', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.filter(Fn.Match.recordFields(new Opportunity(StageName = 'Prospecting')));
keep.add(result);
results.put('recordFields', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.pluckStrings(Opportunity.Name);
keep.add(result);
results.put('pluck token', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.pluckStrings('Account.Name');
keep.add(result);
results.put('pluck path', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.groupByStrings(Opportunity.Name);
keep.add(result);
results.put('groupBy', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.pick(new Set<String>{'Name', 'Amount'});
keep.add(result);
results.put('pick', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.mapAll(Fn.MapTo(Task.SObjectType).setField(Task.Subject, 'Follow up').mapField(Task.Description, 'Account.Name'));
keep.add(result);
results.put('mapTo SObject', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = thousand.mapAll(Fn.MapTo(Map<String, String>.class).setField('kind', 'opportunity').mapField('accountName', 'Account.Name'));
keep.add(result);
results.put('mapTo Object (1k records)', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
c.forEach(Fn.Modify.setField(Opportunity.Description, 'x').setField(Opportunity.Probability, 10));
results.put('modify', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

cpu = Limits.getCpuTime(); heap = Limits.getHeapSize();
result = c.mapToDecimal(Opportunity.Amount).average(2);
keep.add(result);
results.put('mapToDecimal + average', (Limits.getCpuTime() - cpu) + ' ms cpu, ' + (Limits.getHeapSize() - heap) + ' B retained');

for (String key : results.keySet()) {
	System.debug('BENCH ' + key + ': ' + results.get(key));
}
