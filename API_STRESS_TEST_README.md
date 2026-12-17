# PayX API Stress Tester

A comprehensive stress testing tool for PayX CloudLink APIs with concurrent requests and performance monitoring.

## Features

- Tests Terminal Data API with 100 concurrent requests
- Streams tests on Accept Signature, Merchant List, and Payment APIs
- Real-time performance metrics (response times, memory usage, success rates)
- Encrypted API authentication matching PayX security requirements
- Detailed reporting with JSON export

## Setup

1. Install dependencies:
```bash
npm install
```

2. Configure your API credentials in one of these ways:

### Option 1: Command Line
```bash
node stress.js YOUR_API_KEY YOUR_SERIAL_NUMBER
```

### Option 2: Environment Variables
```bash
set PAYX_API_KEY=your_api_key
set PAYX_SERIAL_NUMBER=your_serial_number
node stress.js
```

### Option 3: Config File
Edit `config.json` and add your credentials, then:
```bash
node stress.js
```

## API Endpoints Tested

- **Main API (100 concurrent)**: Terminal Data (`/getTerminalData`)
- **Streaming APIs (30 seconds each)**:
  - Accept Signature (`/acceptsignature`)
  - Merchant List (`/merchantList`)
  - Payment (`/payment`)

## Output

The tool provides:
- Real-time console output with progress
- Detailed performance statistics
- Memory and CPU usage metrics
- JSON report file with timestamp
- Success/failure rates
- Response time percentiles (95th, 99th)

## Security

- Uses AES-256-CBC encryption for API authentication
- Timestamps are generated per PayX CloudLink requirements
- Unique transaction IDs for each test request
- No sensitive data stored in logs

## Configuration Options

Edit the test settings in `config.json`:
- `concurrentRequests`: Number of simultaneous requests for main API
- `streamingDuration`: How long to run streaming tests (milliseconds)
- `requestTimeout`: Timeout for individual requests (milliseconds)
