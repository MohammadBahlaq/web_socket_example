import 'package:flutter/material.dart';
import 'package:web_socket/web_socket.dart';

class WebSocketView extends StatefulWidget {
  const WebSocketView({super.key});

  @override
  State<WebSocketView> createState() => _WebSocketViewState();
}

class _WebSocketViewState extends State<WebSocketView> {
  late WebSocket webSocket;

  ScrollController scrollController = ScrollController();
  TextEditingController textEditingController = TextEditingController();

  List<String> messages = [];

  Future<void> _initWeSocket() async {
    isLoading = true;
    webSocket = await WebSocket.connect(
      Uri.parse('wss://ws.postman-echo.com/raw'),
    );
    isLoading = false;
    setState(() {});
  }

  bool isLoading = true;

  @override
  void initState() {
    _initWeSocket();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home page")),
      body: Column(
        children: [
          isLoading
              ? Center(child: CircularProgressIndicator())
              : Expanded(
                  child: StreamBuilder(
                    stream: webSocket.events,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text(snapshot.error.toString()));
                      }

                      if (snapshot.connectionState == ConnectionState.active) {
                        messages.add((snapshot.data as TextDataReceived).text);

                        return ListView.builder(
                          controller: scrollController,
                          itemCount: messages.length,
                          itemBuilder: (context, index) =>
                              ListTile(title: Text(messages[index])),
                        );
                      }

                      return SizedBox();
                    },
                  ),
                ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextFormField(
              controller: textEditingController,
              decoration: InputDecoration(border: OutlineInputBorder()),
              onFieldSubmitted: (text) {
                // webSocket.sink.add(text);
                webSocket.sendText(text);
                scrollController.jumpTo(
                  scrollController.position.maxScrollExtent,
                );
                textEditingController.clear();
              },
            ),
          ),
        ],
      ),
    );
  }
}
