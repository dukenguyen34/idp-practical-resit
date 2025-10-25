import 'dart:html';
import 'dart:convert';

TableSectionElement tableBody = querySelector('#orderTable tbody') as TableSectionElement;
final String baseUrl = 'http://localhost:8080';

void main() {
  loadOrders();

  querySelector('#addBtn')!.onClick.listen((_) => addOrder());
  querySelector('#searchBtn')!.onClick.listen((_) => searchOrder());
  querySelector('#showAllBtn')!.onClick.listen((_) => loadOrders());
}

Future<void> loadOrders() async {
  final response = await HttpRequest.getString('$baseUrl/orders');
  List<dynamic> data = jsonDecode(response);
  renderTable(data);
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
  var price = double.parse((querySelector('#price') as InputElement).value!.trim());
  var quantity = int.parse((querySelector('#quantity') as InputElement).value!.trim());
  var currency = (querySelector('#currency') as InputElement).value!.trim();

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

  await loadOrders(); // ✅ Works now because loadOrders() returns Future<void>
}

Future<void> searchOrder() async {
  var name = (querySelector('#search') as InputElement).value!.trim();
  final response = await HttpRequest.getString('$baseUrl/search?name=$name');
  List<dynamic> data = jsonDecode(response);
  renderTable(data);
}
