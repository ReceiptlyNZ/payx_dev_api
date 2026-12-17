import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

String apiKey = 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff901';

String id = '';
String pass = '';
String amount = '';
String surcharge = '';
String transid = '';
String serialNumber = '';
Map _systemParams = {};
Map _command = {};
bool isConnected = false;

String url = 'ws://35.213.228.55:2432';
WebSocket? socket;
Timer? reconnectTimer;

class MyWindowsApp extends StatefulWidget {
  const MyWindowsApp({super.key});

  @override
  _MyWindowsAppState createState() => _MyWindowsAppState();
}

class _MyWindowsAppState extends State<MyWindowsApp>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  // (WIP) Initializes animation controller for status indicator pulsing effect
  @override
  void initState() {
    super.initState();

    // Initialize the animation controller
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    );

    // Define the back-and-forth animation
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Start the animation with repeat
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });
    _controller.forward();
  }

  // (WIP) Disposes animation controller to free resources
  @override
  void dispose() {
    _controller.dispose();
    // _stringNotifier.dispose();
    super.dispose();
  }

  // (WIP) Builds the Windows terminal emulator interface with connection controls and status display
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Heartbeat Service',
      home: Scaffold(
        body: Row(
          children: [
            // Left side with buttons and input
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      initialValue: apiKey,
                      onChanged: (value) {
                        apiKey = value;
                      },
                      decoration: InputDecoration(
                        labelText: 'Enter Provider API Key',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      initialValue: serialNumber,
                      onChanged: (value) {
                        serialNumber = value;
                      },
                      decoration: InputDecoration(
                        labelText: 'Enter Terminal Serial Number',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            createTerminalSocket();
                          },
                          child: Text('Connect'),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            isConnected = false;
                            socket!.close();
                            _command = {};
                            _systemParams = {};
                          },
                          child: const Text('Disconnect'),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.circle,
                          color: isConnected
                              ? Colors.green
                              // : socket != null
                              //     ? Colors.yellow
                              : Colors.blue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_systemParams['provider'] != null &&
                        _systemParams['provider']['hasRKI'] != null &&
                        _systemParams['provider']['hasRKI'])
                      Column(
                        children: [
                          TextField(
                            onChanged: (value) {
                              id = value;
                            },
                            decoration: InputDecoration(
                              labelText: 'Enter RKI ID',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: (value) {
                              pass = value;
                            },
                            decoration: InputDecoration(
                              labelText: 'Enter RKI Password',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  // Process RKI logic via WebSocket
                                  socket!.add(
                                    jsonEncode({
                                      'command': 'rki',
                                      'serialNumber': serialNumber,
                                      'id': id,
                                      'pass': pass,
                                    }),
                                  );
                                },
                                child: const Text('RKI'),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  // Process login logic via WebSocket
                                  socket!.add(
                                    jsonEncode({
                                      'command': 'login',
                                      'serialNumber': serialNumber,
                                    }),
                                  );
                                },
                                child: const Text('Login'),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  // Process login logic via WebSocket
                                  socket!.add(
                                    jsonEncode({
                                      'command': 'merchantList',
                                      'serialNumber': serialNumber,
                                    }),
                                  );
                                },
                                child: const Text('Merchants'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: (value) {
                              amount = value;
                            },
                            decoration: InputDecoration(
                              labelText: 'Enter Amount (cents)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: (value) {
                              surcharge = value;
                            },
                            decoration: InputDecoration(
                              labelText: 'Enter Surcharge (cents)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: (value) {
                              transid = value;
                            },
                            decoration: InputDecoration(
                              labelText: 'Enter Transaction ID',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  // Process RKI logic via WebSocket
                                  socket!.add(
                                    jsonEncode({
                                      'command': 'payment',
                                      'amount': amount,
                                      'id': transid,
                                      'surcharge': surcharge,
                                      'serialNumber': serialNumber,
                                    }),
                                  );
                                },
                                child: const Text('Process Payment'),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  // Process RKI logic via WebSocket
                                  // socket!.add(jsonEncode({
                                  //   'command': 'payment',
                                  //   'amount': amount,
                                  //   'id': transid,
                                  //   'surcharge': surcharge,
                                  //   'serialNumber': serialNumber
                                  // }));
                                },
                                child: const Text('Process Refund'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (_systemParams['provider'] != null &&
                              _systemParams['provider']['hasPIN'] != null &&
                              _systemParams['provider']['hasPIN'])
                            ElevatedButton(
                              onPressed: () {
                                // Process RKI logic via WebSocket
                                socket!.add(
                                  jsonEncode({
                                    'command': 'payitnow',
                                    'amount': amount,
                                    'secret': transid,
                                    'serialNumber': serialNumber,
                                  }),
                                );
                              },
                              child: const Text('Process PIN'),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            // Right side with data feedback
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: _systemParams['provider'] == null
                            ? SelectableText(
                                'No system parameters available',
                                style: TextStyle(fontSize: 10),
                              )
                            : _systemParams['provider']['keys'] == null
                            ? SelectableText(
                                'No provider keys available',
                                style: TextStyle(fontSize: 10),
                              )
                            : Column(
                                children: [
                                  SelectableText(
                                    'PayItNow Service Enabled: ${_systemParams['provider']['hasPIN']}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _systemParams['provider']['hasPIN']
                                          ? Colors.green
                                          : Colors.blue,
                                    ),
                                  ),
                                  SelectableText(
                                    'Worldline Service Enabled ${_systemParams['provider']['hasRKI']}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _systemParams['provider']['hasRKI']
                                          ? Colors.green
                                          : Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: _systemParams['data'] == null
                            ? SelectableText(
                                'No system parameters available',
                                style: TextStyle(fontSize: 10),
                              )
                            : _systemParams['data']['merchantList'] == null
                            ? SelectableText(
                                'No merchant list available',
                                style: TextStyle(fontSize: 10),
                              )
                            : Column(
                                children: [
                                  ..._systemParams['data']['merchantList'].map(
                                    (value) => Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // SelectableText(
                                        //   ' ${value}',
                                        //   style: TextStyle(fontSize: 10),
                                        // ),
                                        SelectableText(
                                          ' ${value['Id']}',
                                          style: TextStyle(fontSize: 10),
                                        ),
                                        SelectableText(
                                          ' ${value['Name']}',
                                          style: TextStyle(fontSize: 10),
                                        ),
                                        SelectableText(
                                          ' ${value['Mode']}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: value['Mode'] == 'Online'
                                                ? Colors.green
                                                : Colors.blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: _systemParams['data'] == null
                            ? SelectableText(
                                'No System Errors',
                                style: TextStyle(fontSize: 18),
                              )
                            : SelectableText(
                                _systemParams['data']['error'] ??
                                    'No System Errors',
                                style: TextStyle(fontSize: 10),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: _systemParams['data'] == null
                            ? SelectableText(
                                'No async data available',
                                style: TextStyle(fontSize: 10),
                              )
                            : _systemParams['data']['async'] == null
                            ? SelectableText(
                                'No async data available',
                                style: TextStyle(fontSize: 10),
                              )
                            : _systemParams['data']['async']['asyncData'] ==
                                  null
                            ? SelectableText(
                                'No async data available',
                                style: TextStyle(fontSize: 10),
                              )
                            : jsonDecode(
                                    _systemParams['data']['async']['asyncData'],
                                  ) ==
                                  null
                            ? SelectableText(
                                'No async data available',
                                style: TextStyle(fontSize: 10),
                              )
                            : SelectableText(
                                jsonDecode(
                                      _systemParams['data']['async']['asyncData'],
                                    )['Response']['Transaction']['ReceiptData'] ??
                                    jsonDecode(
                                      _systemParams['data']['async']['asyncData'],
                                    )['Response'].toString(),
                                style: TextStyle(fontSize: 10),
                              ),

                        // SelectableText(
                        //   _systemParams.toString(),
                        //   style: TextStyle(fontSize: 18),
                        // ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: _systemParams['data'] == null
                            ? SelectableText(
                                'No Async Errors',
                                style: TextStyle(fontSize: 10),
                              )
                            : _systemParams['data']['async'] == null
                            ? SelectableText(
                                'No Async Errors',
                                style: TextStyle(fontSize: 10),
                              )
                            : SelectableText(
                                _systemParams['data']['async']['asyncError'] ??
                                    'No Async Errors',
                                style: TextStyle(fontSize: 10),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: SelectableText(
                          _command.toString(),
                          style: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return Container(
                          height: 10,
                          width: 200,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _animation.value,
                            child: Container(color: Colors.blue, height: 10),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: _systemParams['data'] == null
                            ? SelectableText(
                                'No system parameters available',
                                style: TextStyle(fontSize: 10),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ..._systemParams['data']
                                      .map(
                                        (key, value) => MapEntry(
                                          key,
                                          SelectableText(
                                            '$key: $value',
                                            style: TextStyle(fontSize: 10),
                                          ),
                                        ),
                                      )
                                      .values,
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                // breif how to conenct to a websocket and how to send data to it, also mention how this should be setup to auto reconnect if connection is lossed
                Container(
                  width: 400,
                  padding: const EdgeInsets.all(8.0),
                  margin: const EdgeInsets.all(8.0),
                  color: Colors.grey[200],
                  child: SelectableText(
                    '''1. Connect to a WebSocket
To connect to a WebSocket, you need to specify the WebSocket server’s URL. This URL can either be a regular WebSocket connection (ws://) or a secure WebSocket connection (wss:// for TLS/SSL).

WebSocket URL format:
    ws://35.213.194.98:2432 (insecure "Dev")
    wss://35.213.194.98:2432 (for secure connections "Prod")

With the API key header: 'x-api-key',

The connection itself is established through a WebSocket client object that connects to the URL provided.

2. Send Data to the WebSocket Server
Once connected, you can send data to the WebSocket server using the send() method. The data is usually sent as a string or binary data depending on your use case.

3. Automatic Reconnection
In case the WebSocket connection is lost (e.g., due to network issues), You will implement an automatic reconnection mechanism. This typically involves monitoring the onclose or onerror events and then attempting to reconnect after a delay.''',
                    style: TextStyle(fontSize: 10),
                  ),
                ),

                Container(
                  width: 400,
                  padding: const EdgeInsets.all(8.0),
                  margin: const EdgeInsets.all(8.0),
                  color: Colors.grey[200],
                  child: SelectableText('''''', style: TextStyle(fontSize: 10)),
                ),

                Container(
                  width: 400,
                  padding: const EdgeInsets.all(8.0),
                  margin: const EdgeInsets.all(8.0),
                  color: Colors.grey[200],
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SelectableText(
                            'Created: ',
                            style: TextStyle(fontSize: 10),
                          ),
                          SizedBox(width: 5),
                          SelectableText(
                            _systemParams['data'] == null
                                ? 'Unavailable'
                                : _systemParams['data']['createdAt'] == null
                                ? 'No createdAt'
                                : Timestamp(
                                    _systemParams['data']['createdAt']['_seconds'],
                                    _systemParams['data']['createdAt']['_nanoseconds'],
                                  ).toDate().toString(),
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SelectableText(
                            'LastSeen: ',
                            style: TextStyle(fontSize: 10),
                          ),
                          SizedBox(width: 5),
                          SelectableText(
                            _systemParams['data'] == null
                                ? 'Unavailable'
                                : _systemParams['data']['lastSeen'] == null
                                ? 'No lastSeen'
                                : Timestamp(
                                    _systemParams['data']['lastSeen']['_seconds'],
                                    _systemParams['data']['lastSeen']['_nanoseconds'],
                                  ).toDate().toString(),
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SelectableText(
                            'Local IP: ',
                            style: TextStyle(fontSize: 10),
                          ),
                          SizedBox(width: 5),
                          SelectableText(
                            _systemParams['data'] == null
                                ? 'Unavailable'
                                : _systemParams['data']['ip'] ?? 'No IP',
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // (WIP) Initiates WebSocket connection to terminal server
  void createTerminalSocket() {
    connect();
  }

  // (WIP) Establishes WebSocket connection, handles messages, and manages connection lifecycle
  void connect() {
    WebSocket.connect(url, headers: {'x-api-key': apiKey})
        .then((WebSocket ws) {
          socket = ws;
          print('Connected to WebSocket');

          ws.listen(
            (message) {
              print('Received message: $message');

              setState(() {
                if (jsonDecode(message)['type'] == 'error') {
                  _systemParams = jsonDecode(message);

                  _controller.reset();
                  _controller.forward();

                  _command = {};
                  ws.close();
                  isConnected = false;
                }

                if (jsonDecode(message)['type'] == 'terminal') {
                  _systemParams = jsonDecode(message);

                  _controller.reset();
                  _controller.forward();

                  isConnected = true;
                } else {
                  _command = jsonDecode(message);
                }
              });
            },
            onDone: () {
              print('Connection closed');

              setState(() {
                _systemParams = {
                  'type': 'Client',
                  'data': {'status': 'Connection closed'},
                };
                // isConnected = false;
              });

              if (isConnected) {
                attemptReconnect();
              }
            },
            onError: (error) {
              print('Error: $error');

              setState(() {
                _systemParams = {
                  'type': 'Client',
                  'data': {'status': 'Error: $error'},
                };
              });

              attemptReconnect();
            },
          );

          ws.add(
            jsonEncode({
              'command': 'getSystemParams',
              'serialNumber': serialNumber,
              'apiKey': apiKey,
            }),
          );
        })
        .catchError((error) {
          print('Error connecting to WebSocket: $error');

          setState(() {
            _systemParams = {
              'type': 'Client',
              'data': {'status': 'Error connecting to WebSocket: $error'},
            };
          });

          attemptReconnect();
        });
  }

  // (WIP) Attempts to reconnect to WebSocket server after 5-second delay
  void attemptReconnect() {
    if (reconnectTimer == null || !reconnectTimer!.isActive) {
      reconnectTimer = Timer(Duration(seconds: 5), () {
        print('Attempting to reconnect...');

        setState(() {
          _systemParams = {
            'type': 'Client',
            'data': {'status': 'Attempting to reconnect...'},
          };
        });

        connect();
      });
    }
  }
}
