import 'dart:io';
import 'dart:convert';

void main() async {
  var server = await HttpServer.bind('localhost', 8080);
  print('✅ Server running at http://localhost:8080');

  await for (HttpRequest request in server) {
    final path = request.uri.path;
    request.response.headers.add('Access-Control-Allow-Origin', '*');

    if (path == '/' || path == '/index.html') {
      request.response.headers.contentType = ContentType.html;
      await request.response.addStream(File('web/index.html').openRead());
    }

    else if (path == '/main.dart.js') {
      request.response.headers.contentType = ContentType('application', 'javascript');
      await request.response.addStream(File('web/main.dart.js').openRead());
    }

    else if (path == '/orders' && request.method == 'GET') {
      var file = File('order.json');
      if (!await file.exists()) {
        await file.writeAsString('[]');
      }
      var jsonStr = await file.readAsString();
      request.response
        ..headers.contentType = ContentType.json
        ..write(jsonStr);
    }

    else if (path == '/orders' && request.method == 'POST') {
      var body = await utf8.decoder.bind(request).join();
      var newOrder = jsonDecode(body);
      var file = File('order.json');
      var orders = jsonDecode(await file.readAsString());
      orders.add(newOrder);
      await file.writeAsString(jsonEncode(orders));
      request.response.write('Added successfully');
    }

    else if (path == '/search') {
      var name = request.uri.queryParameters['name'] ?? '';
      var file = File('order.json');
      var orders = jsonDecode(await file.readAsString());
      var filtered = orders.where((o) =>
          o['ItemName'].toString().toLowerCase().contains(name.toLowerCase())).toList();
      request.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(filtered));
    }

    else {
      request.response.statusCode = HttpStatus.notFound;
      request.response.write('404 Not Found');
    }

    await request.response.close();
  }
}
