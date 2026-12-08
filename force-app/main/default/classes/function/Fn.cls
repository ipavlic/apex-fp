public with sharing class Fn {

	public static final SObjectNotNull NotNull = new SObjectNotNull();
	public static final MatchSObject Match = new MatchSObject();

	public static ModifySObject Modify {
		get {
			return new ModifySObject();
		}
	}

	public static MapToSObject MapTo(Schema.SObjectType type) {
		return new MapToSObject(type);
	}

	public static MapToObject MapTo(Type type) {
		return new MapToObject(type);
	}
}