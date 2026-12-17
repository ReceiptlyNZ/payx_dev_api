const WebSocket = require('ws');

const url = 'ws://35.213.228.55:2432'; // Replace with your WebSocket server URL
const apiKey = 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90';
const serialNumber = '2840215411'; // Replace with actual serial number

let socket;
let reconnectTimer;
let isConnected = false;

function connect() {
    console.log('Attempting to connect to WebSocket...');

    // Create WebSocket connection
    socket = new WebSocket(url, {
        headers: {
            'x-api-key': apiKey,
        }
    });

    socket.on('open', () => {
        console.log('Connected to WebSocket server.');
        isConnected = true;

        // Send system parameters request on connection
        sendMessage({
            command: 'getSystemParams',
            serialNumber: serialNumber,
            apiKey: apiKey
        });
    });

    socket.on('message', (message) => {
        try {
            const parsedMessage = JSON.parse(message);
            // console.log('Received message:', parsedMessage);

            if (parsedMessage.type === 'error') {
                console.error('Error received:', parsedMessage);
                isConnected = false;
                socket.close();
            } else if (parsedMessage.type === 'terminal') {
                console.log('Terminal parameters updated:', parsedMessage);
            }
        } catch (error) {
            console.error('Error parsing message:', error);
        }
    });

    socket.on('close', () => {
        console.log('Connection closed.');
        isConnected = false;
        attemptReconnect();
    });

    socket.on('error', (error) => {
        console.error('WebSocket error:', error);
        isConnected = false;
        attemptReconnect();
    });
}

function sendMessage(data) {
    if (socket && socket.readyState === WebSocket.OPEN) {
        socket.send(JSON.stringify(data));
    } else {
        console.log('Cannot send message, WebSocket is not open.');
    }
}

function attemptReconnect() {
    if (!isConnected) {
        console.log('Attempting to reconnect in 5 seconds...');
        reconnectTimer = setTimeout(() => {
            connect();
        }, 5000);
    }
}

// Start connection
connect();





// Avaliable commands:

// Process RKI(Remote Key Injection)
// sendMessage({
//     command: 'rki',
//     serialNumber: serialNumber,
//     id: 'rki_id_here',
//     pass: 'rki_password_here'
// });

// // Login Request
setTimeout(() => {
    sendMessage({
        command: 'login',
        serialNumber: serialNumber
    });
}
    , 5000);

// // Fetch Merchant List
// sendMessage({
//     command: 'merchantList',
//     serialNumber: serialNumber
// });

// // Process Payment
// setTimeout(() => {
//     sendMessage({
//         command: 'payment',
//         amount: "1000", // Amount in cents
//         id: "TRANSACTION_ID",
//         surcharge: "50", // Optional surcharge in cents
//         serialNumber: serialNumber
//     });
// }, 5000);


// // Process Refund
// sendMessage({
//     command: 'refund',
//     amount: "1000",
//     id: "TRANSACTION_ID",
//     serialNumber: serialNumber
// });