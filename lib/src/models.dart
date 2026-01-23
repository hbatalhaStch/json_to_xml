typedef TypeHandler = dynamic Function(dynamic data);

typedef SetEntities = String Function(String data);

typedef InputData = dynamic;

class DeclarationData {
  String? version; // "1.0" | "1.1"
  String? standalone; // "yes" | "no"
  String? encoding; // UTF-8, UTF-16, etc.

  DeclarationData({
    this.version,
    this.standalone,
    this.encoding,
  });
}

class InputProps {
  bool? beautify;
  InputData? entityMap;
  String? attrKey;
  String? contentKey;
  DeclarationData? declaration;
  TypeHandler? typeHandler;
  bool selfClosing;

  InputProps({
    this.beautify,
    this.entityMap,
    this.attrKey,
    this.contentKey,
    this.declaration,
    this.typeHandler,
    required this.selfClosing,
  });
}

class TagProps {
  String name;
  dynamic attributes;
  int level;
  bool hasChidTags;
  dynamic content;
  bool beautify;
  SetEntities setEntities;
  bool selfClosing;

  TagProps({
    required this.name,
    required this.attributes,
    required this.level,
    required this.hasChidTags,
    required this.content,
    required this.beautify,
    required this.setEntities,
    required this.selfClosing,
  });
}
