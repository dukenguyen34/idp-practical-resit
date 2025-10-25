import 'dart:html';
import 'dart:convert';

TableSectionElement tableBody = querySelector('#orderTable tbody') as TableSectionElement;
final String baseUrl = 'http://localhost:8080';

void main() {
  // Load all orders when page starts
  loadOrders();

  // Button events
  querySelector('#addBtn')!.onClick.listen((_) => addOrder());
  querySelector('#searchBtn')!.onClick.listen((_) => searchOrder());
  querySelector('#showAllBtn')!.onClick.listen((_) => loadOrders());
}

Future<void> loadOrders() async {
  try {
    final response = await HttpRequest.getString('$baseUrl/orders');
    List<dynamic> data = jsonDecode(response);
    renderTable(data);
  } catch (e) {
    print('Error loading orders: $e');
  }
}

void renderTable(List<dynamic> orders) {
  tableBody.children.clear();
  for (var o in orders) {
    var row = TableRowElement();
    row.children.addAll([
      TableCellElement()..text = o['Item'],
      TableCellElement()..text = o['ItemName'],
      TableCellElement()..text = o['Quantity'].toString(),
      TableCellElement()..text = o['Price'].toString(),
      TableCellElement()..text = o['Currency'],
    ]);
    tableBody.children.add(row);
  }
}

Future<void> addOrder() async {
  var item = (querySelector('#item') as InputElement).value!.trim();
  var itemName = (querySelector('#itemName') as InputElement).value!.trim();
  var price = double.tryParse((querySelector('#price') as InputElement).value!.trim()) ?? 0;
  var quantity = int.tryParse((querySelector('#quantity') as InputElement).value!.trim()) ?? 0;
  var currency = (querySelector('#currency') as InputElement).value!.trim();

  if (item.isEmpty || itemName.isEmpty) return;

  var newOrder = {
    "Item": item,
    "ItemName": itemName,
    "Price": price,
    "Currency": currency,
    "Quantity": quantity
  };

  await HttpRequest.request(
    '$baseUrl/orders',
    method: 'POST',
    sendData: jsonEncode(newOrder),
    requestHeaders: {'Content-Type': 'application/json'},
  );

  await loadOrders();
}

Future<void> searchOrder() async {
  var name = (querySelector('#search') as InputElement).value!.trim();
  if (name.isEmpty) return;
  final response = await HttpRequest.getString('$baseUrl/search?name=$name');
  List<dynamic> data = jsonDecode(response);
  renderTable(data);
}
