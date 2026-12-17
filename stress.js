const axios = require('axios');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

class APIStressTester {
    constructor(apiKey, serialNumber) {
        this.apiKey = apiKey;
        this.serialNumber = serialNumber;
        this.results = {
            singleAPI: {
                requests: [],
                stats: {}
            },
            streamingAPIs: {
                acceptSignature: { requests: [], stats: {} },
                merchantList: { requests: [], stats: {} },
                payment: { requests: [], stats: {} }
            }
        };
        this.startTime = null;
        this.endTime = null;
    }

    // Generate encrypted token for PayX API authentication
    generateEncryptedToken() {
        try {
            // Build dynamic secret (matching Postman logic)
            const now = new Date();
            const timestamp = `${now.toISOString().split('T')[0]}-${now.getUTCHours().toString().padStart(2, '0')}`;

            // Pad key and IV to match Dart logic (32 bytes for key, 16 bytes for IV)
            const keyString = timestamp.padEnd(32, '0');
            const ivString = timestamp.padEnd(16, '0');

            // Create cipher with AES-256-CBC
            const cipher = crypto.createCipheriv('aes-256-cbc', Buffer.from(keyString, 'utf8'), Buffer.from(ivString, 'utf8'));

            let encrypted = cipher.update(this.apiKey, 'utf8', 'base64');
            encrypted += cipher.final('base64');

            return encrypted;
        } catch (error) {
            console.error('Error generating encrypted token:', error);
            // Fallback to simple base64 encoding if crypto fails
            console.warn('Falling back to base64 encoding...');
            return Buffer.from(this.apiKey).toString('base64');
        }
    }

    // Configuration for PayX APIs to test
    getAPIConfigs() {
        const encryptedToken = this.generateEncryptedToken();

        return {
            // Main API to test 100 times concurrently - Terminal Data
            mainAPI: {
                url: 'https://prod.v1.payx.nz/getTerminalData',
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'x-api-key': encryptedToken
                },
                data: {
                    serialNumber: this.serialNumber
                }
            },
            // Streaming APIs to test
            streamingAPIs: [
                {
                    name: 'acceptSignature',
                    url: 'https://prod.v1.payx.nz/acceptsignature',
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'x-api-key': encryptedToken
                    },
                    data: {
                        serialNumber: this.serialNumber,
                        transId: `stress-test-${Date.now()}`,
                        audio: true
                    }
                },
                {
                    name: 'merchantList',
                    url: 'https://prod.v1.payx.nz/merchantList',
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'x-api-key': encryptedToken
                    },
                    data: {
                        serialNumber: this.serialNumber
                    }
                },
                {
                    name: 'payment',
                    url: 'https://prod.v1.payx.nz/payment',
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'x-api-key': encryptedToken
                    },
                    data: {
                        serialNumber: this.serialNumber,
                        transId: `stress-test-${Date.now()}`,
                        amount: "100",
                        surcharge: "0",
                        merchant: "1",
                        audio: true
                    }
                }
            ]
        };
    }    // Make a single API request and measure performance
    async makeRequest(config, requestId) {
        const startTime = Date.now();
        const startMemory = process.memoryUsage();

        // Generate fresh encrypted token for each request
        const encryptedToken = this.generateEncryptedToken();

        try {
            const requestConfig = {
                method: config.method,
                url: config.url,
                headers: {
                    ...config.headers,
                    'x-api-key': encryptedToken
                },
                timeout: 10000 // 10 second timeout
            };

            // Add data for POST requests
            if (config.data) {
                // Create unique transaction IDs for each request
                const uniqueData = { ...config.data };
                if (uniqueData.transId) {
                    uniqueData.transId = `${uniqueData.transId}-${requestId}-${Date.now()}`;
                }
                requestConfig.data = uniqueData;
            }

            const response = await axios(requestConfig);

            const endTime = Date.now();
            const endMemory = process.memoryUsage();
            const responseTime = endTime - startTime;

            return {
                requestId,
                success: true,
                statusCode: response.status,
                responseTime,
                dataSize: JSON.stringify(response.data).length,
                memoryUsage: {
                    heapUsed: endMemory.heapUsed - startMemory.heapUsed,
                    heapTotal: endMemory.heapTotal - startMemory.heapTotal,
                    external: endMemory.external - startMemory.external
                },
                timestamp: new Date().toISOString(),
                responseData: response.data // Store response for analysis
            };
        } catch (error) {
            const endTime = Date.now();
            const responseTime = endTime - startTime;

            return {
                requestId,
                success: false,
                error: error.message,
                responseTime,
                statusCode: error.response ? error.response.status : null,
                timestamp: new Date().toISOString(),
                errorDetails: error.response ? error.response.data : null
            };
        }
    }

    // Test main API with 100 concurrent requests
    async testMainAPI() {
        console.log('🚀 Starting stress test on main API (100 concurrent requests)...');
        const config = this.getAPIConfigs().mainAPI;
        const promises = [];

        for (let i = 1; i <= 2000; i++) {
            promises.push(this.makeRequest(config, `main-${i}`));
        }

        const results = await Promise.all(promises);
        this.results.singleAPI.requests = results;
        this.calculateStats(results, this.results.singleAPI.stats);

        console.log(`✅ Main API test completed: ${results.filter(r => r.success).length}/100 successful`);
    }

    // Test streaming APIs continuously
    async testStreamingAPIs(duration = 30000) { // 30 seconds by default
        console.log('🌊 Starting streaming API tests...');
        const configs = this.getAPIConfigs().streamingAPIs;

        const streamingPromises = configs.map(config =>
            this.runStreamingTest(config, duration)
        );

        await Promise.all(streamingPromises);
        console.log('✅ All streaming API tests completed');
    }

    // Run streaming test for a specific API
    async runStreamingTest(config, duration) {
        const startTime = Date.now();
        const requests = [];
        let requestCounter = 1;

        console.log(`📡 Starting streaming test for ${config.name}...`);

        while (Date.now() - startTime < duration) {
            const result = await this.makeRequest(config, `${config.name}-${requestCounter++}`);
            requests.push(result);

            // Small delay to simulate streaming behavior
            await new Promise(resolve => setTimeout(resolve, 500));
        }

        this.results.streamingAPIs[config.name].requests = requests;
        this.calculateStats(requests, this.results.streamingAPIs[config.name].stats);

        console.log(`✅ ${config.name} streaming test completed: ${requests.length} requests made`);
    }

    // Calculate performance statistics
    calculateStats(requests, statsObject) {
        const successfulRequests = requests.filter(r => r.success);
        const failedRequests = requests.filter(r => !r.success);

        if (successfulRequests.length > 0) {
            const responseTimes = successfulRequests.map(r => r.responseTime);
            const dataSizes = successfulRequests.map(r => r.dataSize || 0);

            statsObject.totalRequests = requests.length;
            statsObject.successfulRequests = successfulRequests.length;
            statsObject.failedRequests = failedRequests.length;
            statsObject.successRate = (successfulRequests.length / requests.length * 100).toFixed(2);

            // Response time statistics
            statsObject.responseTime = {
                min: Math.min(...responseTimes),
                max: Math.max(...responseTimes),
                average: (responseTimes.reduce((a, b) => a + b, 0) / responseTimes.length).toFixed(2),
                median: this.calculateMedian(responseTimes),
                p95: this.calculatePercentile(responseTimes, 95),
                p99: this.calculatePercentile(responseTimes, 99)
            };

            // Data size statistics
            statsObject.dataSize = {
                min: Math.min(...dataSizes),
                max: Math.max(...dataSizes),
                average: (dataSizes.reduce((a, b) => a + b, 0) / dataSizes.length).toFixed(2),
                total: dataSizes.reduce((a, b) => a + b, 0)
            };

            // Memory usage statistics
            const memoryUsages = successfulRequests.map(r => r.memoryUsage?.heapUsed || 0);
            statsObject.memoryUsage = {
                averageHeapUsed: (memoryUsages.reduce((a, b) => a + b, 0) / memoryUsages.length).toFixed(2),
                maxHeapUsed: Math.max(...memoryUsages),
                minHeapUsed: Math.min(...memoryUsages)
            };
        }
    }

    // Calculate median value
    calculateMedian(values) {
        const sorted = values.slice().sort((a, b) => a - b);
        const middle = Math.floor(sorted.length / 2);

        if (sorted.length % 2 === 0) {
            return ((sorted[middle - 1] + sorted[middle]) / 2).toFixed(2);
        } else {
            return sorted[middle];
        }
    }

    // Calculate percentile
    calculatePercentile(values, percentile) {
        const sorted = values.slice().sort((a, b) => a - b);
        const index = Math.ceil((percentile / 100) * sorted.length) - 1;
        return sorted[index];
    }

    // Display comprehensive results
    displayResults() {
        console.log('\n' + '='.repeat(80));
        console.log('📊 STRESS TEST RESULTS');
        console.log('='.repeat(80));

        const totalDuration = this.endTime - this.startTime;
        console.log(`⏱️  Total Test Duration: ${(totalDuration / 1000).toFixed(2)} seconds`);

        // Main API Results
        console.log('\n🎯 TERMINAL DATA API RESULTS (100 Concurrent Requests)');
        console.log('-'.repeat(50));
        this.displayAPIStats(this.results.singleAPI.stats, 'Terminal Data');

        // Show sample response data
        const mainSuccessful = this.results.singleAPI.requests.filter(r => r.success);
        if (mainSuccessful.length > 0) {
            console.log(`📋 Sample Terminal Data Response: ${JSON.stringify(mainSuccessful[0].responseData, null, 2).substring(0, 200)}...`);
        }

        // Streaming API Results
        console.log('\n🌊 STREAMING API RESULTS (PayX CloudLink)');
        console.log('-'.repeat(50));

        Object.keys(this.results.streamingAPIs).forEach(apiName => {
            const apiData = this.results.streamingAPIs[apiName];
            if (apiData.requests.length > 0) {
                console.log(`\n📡 ${apiName.toUpperCase()}`);
                this.displayAPIStats(apiData.stats, apiName);

                // Show sample responses for PayX APIs
                const successfulRequests = apiData.requests.filter(r => r.success);
                if (successfulRequests.length > 0) {
                    console.log(`📋 Sample Response: ${JSON.stringify(successfulRequests[0].responseData, null, 2).substring(0, 200)}...`);
                }
            }
        });

        // System Resource Usage
        this.displaySystemUsage();
    }

    // Display statistics for a specific API
    displayAPIStats(stats, apiName) {
        if (!stats.totalRequests) {
            console.log(`❌ No data available for ${apiName}`);
            return;
        }

        console.log(`📈 Success Rate: ${stats.successRate}% (${stats.successfulRequests}/${stats.totalRequests})`);

        if (stats.responseTime) {
            console.log(`⚡ Response Times (ms):`);
            console.log(`   Min: ${stats.responseTime.min}ms`);
            console.log(`   Max: ${stats.responseTime.max}ms`);
            console.log(`   Avg: ${stats.responseTime.average}ms`);
            console.log(`   Median: ${stats.responseTime.median}ms`);
            console.log(`   95th percentile: ${stats.responseTime.p95}ms`);
            console.log(`   99th percentile: ${stats.responseTime.p99}ms`);
        }

        if (stats.dataSize) {
            console.log(`💾 Data Transfer:`);
            console.log(`   Total: ${(stats.dataSize.total / 1024).toFixed(2)} KB`);
            console.log(`   Average per request: ${(stats.dataSize.average / 1024).toFixed(2)} KB`);
        }

        if (stats.memoryUsage) {
            console.log(`🧠 Memory Usage:`);
            console.log(`   Average heap used: ${(stats.memoryUsage.averageHeapUsed / 1024 / 1024).toFixed(2)} MB`);
            console.log(`   Max heap used: ${(stats.memoryUsage.maxHeapUsed / 1024 / 1024).toFixed(2)} MB`);
        }
    }

    // Display system resource usage
    displaySystemUsage() {
        console.log('\n💻 SYSTEM RESOURCE USAGE');
        console.log('-'.repeat(50));

        const memUsage = process.memoryUsage();
        console.log(`🧠 Memory Usage:`);
        console.log(`   RSS: ${(memUsage.rss / 1024 / 1024).toFixed(2)} MB`);
        console.log(`   Heap Used: ${(memUsage.heapUsed / 1024 / 1024).toFixed(2)} MB`);
        console.log(`   Heap Total: ${(memUsage.heapTotal / 1024 / 1024).toFixed(2)} MB`);
        console.log(`   External: ${(memUsage.external / 1024 / 1024).toFixed(2)} MB`);

        const cpuUsage = process.cpuUsage();
        console.log(`⚙️  CPU Usage:`);
        console.log(`   User: ${(cpuUsage.user / 1000).toFixed(2)}ms`);
        console.log(`   System: ${(cpuUsage.system / 1000).toFixed(2)}ms`);
    }

    // Save results to JSON file
    async saveResults() {
        const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
        const filename = `stress-test-results-${timestamp}.json`;
        const filepath = path.join(__dirname, filename);

        const reportData = {
            testInfo: {
                timestamp: new Date().toISOString(),
                duration: this.endTime - this.startTime,
                nodeVersion: process.version,
                platform: process.platform
            },
            results: this.results,
            systemInfo: {
                memoryUsage: process.memoryUsage(),
                cpuUsage: process.cpuUsage()
            }
        };

        try {
            await fs.promises.writeFile(filepath, JSON.stringify(reportData, null, 2));
            console.log(`\n💾 Results saved to: ${filename}`);
        } catch (error) {
            console.error(`❌ Failed to save results: ${error.message}`);
        }
    }

    // Run the complete stress test
    async runStressTest() {
        console.log('🔥 API STRESS TESTER STARTING...\n');
        this.startTime = Date.now();

        try {
            // Run main API test and streaming tests in parallel
            await Promise.all([
                this.testMainAPI(),
                this.testStreamingAPIs(30000) // 30 seconds of streaming
            ]);

            this.endTime = Date.now();

            // Display and save results
            this.displayResults();
            await this.saveResults();

            console.log('\n🎉 Stress test completed successfully!');

        } catch (error) {
            console.error(`❌ Stress test failed: ${error.message}`);
            this.endTime = Date.now();
        }
    }
}

// Example usage and configuration
async function main() {
    let apiKey = process.argv[2] || process.env.PAYX_API_KEY;
    let serialNumber = process.argv[3] || process.env.PAYX_SERIAL_NUMBER;

    // Try to load from config file if no command line args or env vars
    if (!apiKey || !serialNumber) {
        try {
            const config = JSON.parse(fs.readFileSync(path.join(__dirname, 'config.json'), 'utf8'));
            apiKey = apiKey || config.apiKey;
            serialNumber = serialNumber || config.serialNumber;
        } catch (error) {
            // Config file doesn't exist or is invalid, continue with manual setup
        }
    }

    if (!apiKey || !serialNumber || apiKey === 'YOUR_API_KEY_HERE' || serialNumber === 'YOUR_SERIAL_NUMBER_HERE') {
        console.error('❌ Error: API key and serial number are required!');
        console.log('\nUsage:');
        console.log('  node stress.js <API_KEY> <SERIAL_NUMBER>');
        console.log('\nOr set environment variables:');
        console.log('  PAYX_API_KEY=your_api_key');
        console.log('  PAYX_SERIAL_NUMBER=your_serial_number');
        console.log('\nOr edit config.json with your credentials');
        process.exit(1);
    }

    const tester = new APIStressTester(apiKey, serialNumber);

    console.log('📝 PayX API Stress Test Configuration:');
    console.log(`- Serial Number: ${serialNumber}`);
    console.log('- Main API: Terminal Data (100 concurrent requests)');
    console.log('- Streaming APIs: Accept Signature, Merchant List, Payment (30 seconds each)');
    console.log('- Timeout: 10 seconds per request');
    console.log('- Authentication: Encrypted API key with timestamp\n');

    await tester.runStressTest();
}

// Export for use as module
module.exports = APIStressTester;

// Run if called directly
if (require.main === module) {
    main().catch(console.error);
}