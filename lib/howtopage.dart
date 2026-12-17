import 'package:flutter/material.dart';

String BASE_URL = 'https://link.flexpay.nz';

class WebSocketHowToPage extends StatelessWidget {
  final String nodeJsCode = """
const WebSocket = require('ws');

const url = 'ws://35.213.228.55:2432'; 
const apiKey = 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff901';
const serialNumber = 'YOUR_TERMINAL_SERIAL_NUMBER';

let socket;
let isConnected = false;

function connect() {
    console.log('Connecting...');
    socket = new WebSocket(url, { headers: { 'x-api-key': apiKey } });

    socket.on('open', () => {
        console.log('Connected.');
        isConnected = true;
        sendMessage({ command: 'getSystemParams', serialNumber, apiKey });
    });

    socket.on('message', (message) => {
        console.log('Received:', JSON.parse(message));
    });

    socket.on('close', () => {
        console.log('Disconnected. Reconnecting...');
        isConnected = false;
        setTimeout(connect, 5000);
    });

    socket.on('error', (error) => {
        console.error('Error:', error);
        isConnected = false;
    });
}

function sendMessage(data) {
    if (socket.readyState === WebSocket.OPEN) {
        socket.send(JSON.stringify(data));
    } else {
        console.log('WebSocket is not open.');
    }
}

connect();
  """;

  const WebSocketHowToPage({super.key});

  // (WIP) Builds the WebSocket API documentation page with step-by-step guide and code examples
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle("Introduction"),
          _sectionText(
            "This guide explains how to use the Heartbeat API with a Node.js backend to process payments and manage a cloud PAX terminal.",
          ),
          _sectionTitle("1. Setting Up Node.js"),
          _codeBlock("npm init -y\nnpm install express axios cors dotenv"),
          _sectionText("Create an Express server and install dependencies."),
          _sectionTitle("2. API Configuration"),
          _codeBlock(
            "const axios = require('axios');\nconst API_KEY = 'YOUR_API_KEY';\nconst BASE_URL = https://link.flexpay.nz';",
          ),
          _sectionText("Set up Axios for API requests."),
          _sectionTitle("3. Login Endpoint"),
          _codeBlock(
            "app.post('/login', async (req, res) => {\n  const { serialNumber } = req.body;\n  try {\n    const response = await axios.post(`$BASE_URL/login`, { serialNumber }, {\n      headers: { 'x-api-key': API_KEY }\n    });\n    res.json(response.data);\n  } catch (error) {\n    res.status(500).json({ error: error.message });\n  }\n});",
          ),
          _sectionText("Send a POST request to log in to the terminal."),
          _sectionTitle("4. Processing Payments"),
          _codeBlock(
            "app.post('/payment', async (req, res) => {\n  const { serialNumber, transId, amount, surcharge } = req.body;\n  try {\n    const response = await axios.post(`$BASE_URL/payment`, { serialNumber, transId, amount, surcharge }, {\n      headers: { 'x-api-key': API_KEY }\n    });\n    res.json(response.data);\n  } catch (error) {\n    res.status(500).json({ error: error.message });\n  }\n});",
          ),
          _sectionText("Send a POST request to process a payment."),
          _sectionTitle("5. Polling Terminal Data"),
          _codeBlock(
            "setInterval(async () => {\n  try {\n    const response = await axios.post(`$BASE_URL/getTerminalData`, { serialNumber }, {\n      headers: { 'x-api-key': API_KEY }\n    });\n    console.log(response.data);\n  } catch (error) {\n    console.error('Error fetching terminal data:', error);\n  }\n}, 200);",
          ),
          _sectionText(
            "Repeatedly call the terminal data API every 200ms to check transaction status and commands. (Far use applies, only poll when necessary. During transactions, etc.)",
          ),
          _sectionTitle("6. Running the Server"),
          _codeBlock("node server.js"),
          _sectionText("Start the Node.js server and test your API endpoints."),
          _sectionTitle("Live Terminal Data"),
        ],
      ),
    );
  }

  // (WIP) Builds a section title widget with bold text styling
  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        text,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  // (WIP) Builds a section text widget with standard paragraph styling
  Widget _sectionText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.0),
      child: Text(text, style: TextStyle(fontSize: 16)),
    );
  }

  // (WIP) Builds a code block widget with monospace font and dark background
  Widget _codeBlock(String code) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10.0),
      margin: EdgeInsets.symmetric(vertical: 5.0),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: Text(
        code,
        style: TextStyle(
          fontSize: 14,
          color: Colors.white,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

//     Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: ListView(
//         children: [
//           _buildStep(
//             stepTitle: "Step 1: Install Dependencies",
//             description:
//                 "First, install the 'ws' package in your Node.js project.",
//             codeSnippet: "npm install ws",
//           ),
//           _buildStep(
//             stepTitle: "Step 2: Setup WebSocket Client",
//             description:
//                 "Create a new Node.js file and set up a WebSocket connection to the server.",
//             codeSnippet: "const WebSocket = require('ws');",
//           ),
//           _buildStep(
//             stepTitle: "Step 3: Open WebSocket Connection",
//             description:
//                 "The function `connect()` initializes a WebSocket connection to the server.",
//             codeSnippet:
//                 "socket = new WebSocket(url, { headers: { 'x-api-key': apiKey } });",
//           ),
//           _buildStep(
//             stepTitle: "Step 4: Handle Incoming Messages",
//             description:
//                 "When a message is received, the `on('message')` event handles it and prints the response.",
//             codeSnippet:
//                 "socket.on('message', (message) => console.log('Received:', message));",
//           ),
//           _buildStep(
//             stepTitle: "Step 5: Handle Disconnections & Reconnect",
//             description:
//                 "If the connection is lost, the system will attempt to reconnect automatically after 5 seconds.",
//             codeSnippet: "socket.on('close', () => setTimeout(connect, 5000));",
//           ),
//           _buildStep(
//             stepTitle: "Step 6: Send Messages to Server",
//             description:
//                 "Use the `sendMessage()` function to send structured JSON messages to the WebSocket server.",
//             codeSnippet:
//                 "socket.send(JSON.stringify({ command: 'payment', amount: '1000' }));",
//           ),
//           SizedBox(height: 20),
//           Text(
//             "Full WebSocket Code (Node.js)",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 10),
//           _buildCodeBlock(nodeJsCode),
//         ],
//       ),
//     );
//   }

//   Widget _buildStep(
//       {required String stepTitle,
//       required String description,
//       required String codeSnippet}) {
//     return Card(
//       elevation: 3,
//       margin: EdgeInsets.only(bottom: 20),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               stepTitle,
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 10),
//             Text(description, style: TextStyle(fontSize: 16)),
//             SizedBox(height: 10),
//             _buildCodeBlock(codeSnippet),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCodeBlock(String code) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.black,
//         borderRadius: BorderRadius.circular(5),
//       ),
//       padding: EdgeInsets.all(10),
//       child: HighlightView(
//         code,
//         language: 'javascript',
//         theme: githubTheme,
//         padding: EdgeInsets.all(10),
//         textStyle: TextStyle(
//             fontSize: 14, fontFamily: 'monospace', color: Colors.white),
//       ),
//     );
//   }
// }
