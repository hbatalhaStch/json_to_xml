// Equivalent to InputData - a map with string keys and dynamic values
typedef InputData = Map<String, dynamic>;

// DeclarationData class extending the concept of InputData
class DeclarationData {
  String? version; // "1.0" or "1.1"
  String? standalone; // "yes" or "no"
  String? encoding; // Various encoding options or any string

  // Additional dynamic properties (equivalent to [key: string]: any)
  Map<String, dynamic> additionalProperties = {};

  DeclarationData({
    this.version,
    this.standalone,
    this.encoding,
    Map<String, dynamic>? additionalProperties,
  }) : additionalProperties = additionalProperties ?? {};

  // Helper method to access additional properties
  dynamic operator [](String key) => additionalProperties[key];
  void operator []=(String key, dynamic value) => additionalProperties[key] = value;
}

// InputProps class
class InputProps {
  bool? beautify;
  InputData? entityMap;
  String? attrKey;
  String? contentKey;
  DeclarationData? declaration;
  TypeHandler typeHandler;

  InputProps({
    this.beautify,
    this.entityMap,
    this.attrKey,
    this.contentKey,
    this.declaration,
    required this.typeHandler,
  });
}

// TagProps class
class TagProps {
  String name;
  dynamic attributes;
  int level;
  bool hasChidTags;
  dynamic content;
  String Function(String) setEntities;
  bool beautify;

  TagProps({
    required this.name,
    required this.attributes,
    required this.level,
    required this.hasChidTags,
    required this.content,
    required this.setEntities,
    required this.beautify,
  });
}

// TypeHandler typedef - a function that takes any value and returns a list [bool, dynamic]
typedef TypeHandler = List<dynamic> Function(dynamic data);
