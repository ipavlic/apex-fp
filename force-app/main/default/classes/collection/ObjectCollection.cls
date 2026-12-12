public with sharing class ObjectCollection {
	private final List<Object> objects;

	public static ObjectCollection of(Iterable<Object> objects) {
		Object source = objects;
		if (source instanceof List<Object>) {
			// native copy, much cheaper than adding element by element
			return new ObjectCollection(new List<Object>((List<Object>) source));
		}
		List<Object> copied = new List<Object>();
		Iterator<Object> iter = objects.iterator();
		while (iter.hasNext()) {
			copied.add(iter.next());
		}
		return new ObjectCollection(copied);
	}

	/**
	 * Returns an ObjectCollection of the results of `fn` for each of `records`, in record order,
	 * without an intermediate list. `records` is read, not kept.
	 */
	public static ObjectCollection of(List<SObject> records, SObjectToObjectFunction fn) {
		Integer size = records.size();
		List<Object> mapped = new Object[size];
		for (Integer i = 0; i < size; i++) {
			mapped[i] = fn.call(records[i]);
		}
		return new ObjectCollection(mapped);
	}

	/**
	 * Takes ownership of `objects` without copying. Only pass lists built inside this class
	 * that nothing else holds a reference to.
	 */
	private ObjectCollection(List<Object> objects) {
		this.objects = objects;
	}

	public Integer size() {
		return this.objects.size();
	}

	public Boolean isEmpty() {
		return this.objects.isEmpty();
	}

	public List<Object> asList(Type listType) {
		List<Object> typedObjects = (List<Object>) listType.newInstance();
		typedObjects.addAll(this.objects);
		return typedObjects;
	}
}
