# JSON to XML Parser (Dart)

A Dart port of the TypeScript library [json-xml-parse](https://github.com/dlvlj/json-xml-parse).

## About

This is a direct port of the original TypeScript `json-xml-parse` library to Dart. All code was converted using Claude AI assistant, maintaining the same functionality and structure as the original library.

## Features

- Convert JSON objects to XML format
- Support for XML attributes using the `@` key (customizable)
- Support for text content using the `#` key (customizable)
- Handle arrays and nested objects
- Custom XML declaration options
- Beautify/formatting support with indentation
- XML entity encoding for special characters
- Custom entity mapping
- Type handler for data filtering and transformation

## Usage

### Basic Example

```dart
import 'package:json_xml_parser/json_xml_parser.dart';

void main() {
  final json = {
    'root': {
      'child': 'value'
    }
  };

  final xml = jsonToXml(json);
  print(xml);
  // Output:
  // <?xml version="1.0"?>
  // <root><child>value</child></root>
}
```

### With Attributes

```dart
final json = {
  'person': {
    '@': {'id': '123', 'type': 'user'},
    '#': 'John Doe'
  }
};

final xml = jsonToXml(json);
// Output: <person id="123" type="user">John Doe</person>
```

### With Beautify

```dart
final json = {
  'root': {
    'child1': 'value1',
    'child2': 'value2'
  }
};

final xml = jsonToXml(json, beautify: true);
// Output with indentation and newlines
```

### With Arrays

```dart
final json = {
  'catalog': {
    'item': ['Item 1', 'Item 2', 'Item 3']
  }
};

final xml = jsonToXml(json);
// Output:
// <catalog>
//   <item>Item 1</item>
//   <item>Item 2</item>
//   <item>Item 3</item>
// </catalog>
```

### Custom Declaration

```dart
final declaration = DeclarationData(
  version: '1.1',
  encoding: 'UTF-8',
  standalone: 'yes',
);

final xml = jsonToXml(json, declaration: declaration);
// Output: <?xml version="1.1" encoding="UTF-8" standalone="yes"?>...
```

### Custom Attribute and Content Keys

```dart
final json = {
  'element': {
    'attributes': {'id': '1'},
    'text': 'Content here'
  }
};

final xml = jsonToXml(
  json,
  attrKey: 'attributes',
  contentKey: 'text',
);
```

### Custom Entity Map

```dart
final customEntityMap = {
  '©': '&copy;',
  '™': '&trade;',
};

final xml = jsonToXml(json, entityMap: customEntityMap);
```

### Type Handler

```dart
List<dynamic> customTypeHandler(dynamic data) {
  // Return [shouldCreateTag, filteredData]
  if (data is Map && data.containsKey('ignore')) {
    return [false, data]; // Skip this element
  }
  return [true, data];
}

final xml = jsonToXml(json, typeHandler: customTypeHandler);
```

## API Reference

### `jsonToXml(InputData jsonData, {...})`

Convert JSON data to XML string.

**Parameters:**

- `jsonData` (required): The JSON data to convert (Map or List)
- `beautify`: Enable formatted output with indentation (default: `false`)
- `entityMap`: Custom entity mapping for character encoding
- `attrKey`: Custom key for attributes (default: `'@'`)
- `contentKey`: Custom key for text content (default: `'#'`)
- `declaration`: Custom XML declaration settings
- `typeHandler`: Custom function to filter/transform data

**Returns:** XML string

## Type Definitions

### `InputData`

```dart
typedef InputData = Map<String, dynamic>;
```

### `DeclarationData`

```dart
class DeclarationData {
  String? version;       // e.g., '1.0', '1.1'
  String? standalone;    // 'yes' or 'no'
  String? encoding;      // e.g., 'UTF-8', 'UTF-16'
}
```

### `TypeHandler`

```dart
typedef TypeHandler = List<dynamic> Function(dynamic data);
```

## Credits

- Original TypeScript library: [json-xml-parse](https://github.com/dlvlj/json-xml-parse) by [dlvlj](https://github.com/dlvlj)
- Dart port conversion: Performed using Claude AI assistant

## License

[Same as original library]

## Contributing

This is a direct port of the original library. For feature requests or bug reports related to the core functionality, please refer to the [original repository](https://github.com/dlvlj/json-xml-parse).

For Dart-specific issues or improvements, please open an issue or pull request in this repository.
