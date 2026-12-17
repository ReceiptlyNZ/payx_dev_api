const https = require('https');
const { db, admin, resend } = require('./functions/db');


// Configuration
const config = {
    // Replace with your actual Firebase function URL
    url: 'https://australia-southeast1-your-project-id.cloudfunctions.net/testMonthlyTerminalReport',
    // Simple auth token for testing
    authToken: 'Bearer test-key-12345'
};

// Test function
async function monthlyReport(dryRun = false) {
    const now = admin.firestore.Timestamp.now().toDate();
    const year = now.getFullYear();
    const month = now.getMonth(); // 0-indexed

    // Start and end of the current month
    const startOfMonth = new Date(year, month, 1, 0, 0, 0);
    const endOfMonth = new Date(year, month + 1, 0, 23, 59, 59);

    const terminalsSnapshot = await db.collection("Terminals")
        .where("key", "!=", 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90')
        .get();

    console.log(`📊 Total terminals fetched: ${terminalsSnapshot.size}`);

    // Group terminals by key
    const groupedByKey = {};

    terminalsSnapshot.forEach(doc => {
        const data = doc.data();
        if (data.lastSeen && data.paymentAPP && data.paymentAPP.includes("R_1")) {
            const lastSeenDate = data.lastSeen.toDate ? data.lastSeen.toDate() : new Date(data.lastSeen);
            if (lastSeenDate >= startOfMonth && lastSeenDate <= endOfMonth) {
                const key = data.key || "unknown";
                if (!groupedByKey[key]) groupedByKey[key] = [];
                groupedByKey[key].push({
                    id: data.id || doc.id,
                    deviceName: data.deviceName || "",
                    lastSeen: lastSeenDate,
                    paymentAPP: data.paymentAPP || "",
                    // Add any other fields you want to include
                });
            }
        }
    });

    // Fetch company/provider names for each key
    // (Assuming you have a Providers or Users collection with {key, companyName})
    const report = {};
    for (const key of Object.keys(groupedByKey)) {
        // Try to find provider by key
        let companyName = "Unknown Provider";
        const providerSnap = await db.collection("Providers").where("keys", "array-contains", key).limit(1).get();
        if (!providerSnap.empty) {
            companyName = providerSnap.docs[0].data().displayName || providerSnap.docs[0].data().companyName || "Unnamed Provider";
        }
        report[companyName] = groupedByKey[key];
    }

    // Save the report in Firestore
    await db.collection("TerminalReports").doc(`${year}-${month + 1}`).set({
        year,
        month: month + 1,
        generatedAt: admin.firestore.Timestamp.now(),
        report,
        totalActiveTerminals: Object.values(groupedByKey).reduce((sum, arr) => sum + arr.length, 0),
    });

    // --- CSV Generation ---
    function escapeCsv(val) {
        if (typeof val === 'string' && (val.includes(',') || val.includes('"') || val.includes('\n'))) {
            return '"' + val.replace(/"/g, '""') + '"';
        }
        return val;
    }
    let csvRows = [];
    for (const [provider, terminals] of Object.entries(report)) {
        if (csvRows.length > 0) csvRows.push(''); // blank line between providers
        csvRows.push(`Provider: ${escapeCsv(provider)}`);
        csvRows.push('Terminal ID,Device Name,Last Seen');
        for (const terminal of terminals) {
            csvRows.push([
                escapeCsv(terminal.id),
                escapeCsv(terminal.deviceName),
                escapeCsv(terminal.lastSeen ? terminal.lastSeen.toISOString() : '')
            ].join(','));
        }
    }
    const csvContent = csvRows.join('\n');

    // Debug CSV content
    console.log(`📋 CSV Content Length: ${csvContent.length} characters`);
    console.log(`📋 First 200 chars of CSV: "${csvContent.substring(0, 200)}"`);

    // --- Invoice Calculation ---
    const basePrice = 2.50;
    const gstRate = 0.15; // 15% GST for New Zealand
    // const priceIncGst = basePrice * (1 + gstRate); // $2.88 including GST

    const invoiceSummary = [];
    for (const [provider, terminals] of Object.entries(report)) {
        let subtotal = 0;
        let count = 0;
        for (const terminal of terminals) {
            subtotal += basePrice;
            count++;
        }
        const gstAmount = subtotal * gstRate;
        const total = subtotal + gstAmount;
        invoiceSummary.push({ provider, count, subtotal, gstAmount, total });
    }

    // --- HTML Invoice Generation ---
    let html = `
        <html>
        <head>
        <style>
            body { font-family: Arial, sans-serif; background: #f8faff; }
            .invoice-box { max-width: 800px; margin: auto; padding: 30px; border: 1px solid #1976d2; box-shadow: 0 0 10px rgba(25,118,210,0.15); background: #fff; }
            .payx-header { color: #fff; background: #1976d2; padding: 20px 0; text-align: center; border-radius: 6px 6px 0 0; margin-bottom: 20px; }
            .payx-header h1 { margin: 0; font-size: 2.5em; letter-spacing: 2px; }
            h2, h3 { color: #1976d2; }
            table { width: 100%; line-height: inherit; text-align: left; border-collapse: collapse; }
            table th, table td { border: 1px solid #1976d2; padding: 8px; }
            table th { background: #e3f0fb; color: #1976d2; }
        </style>
        </head>
        <body>
        <div class="invoice-box">
            <div class="payx-header">
                <h1>PayX</h1>
                <span>Monthly Terminal Report</span>
            </div>
            <p><strong>Month:</strong> ${year}-${(month + 1).toString().padStart(2, '0')}</p>
            <p><strong>Total Active Terminals:</strong> ${Object.values(groupedByKey).reduce((sum, arr) => sum + arr.length, 0)}</p>
            <p><strong>GST Number:</strong> 134-898-208</p>
            <h3>Invoice Summary</h3>
            <table>
                <thead>
                    <tr>
                        <th>Provider</th>
                        <th>Terminals</th>
                        <th>Subtotal (NZD)</th>
                        <th>GST (15%)</th>
                        <th>Total Inc. GST (NZD)</th>
                    </tr>
                </thead>
                <tbody>
        `;
    for (const inv of invoiceSummary) {
        html += `
                <tr>
                    <td>${inv.provider}</td>
                    <td>${inv.count}</td>
                    <td>$${inv.subtotal.toFixed(2)}</td>
                    <td>$${inv.gstAmount.toFixed(2)}</td>
                    <td>$${inv.total.toFixed(2)}</td>
                </tr>
            `;
    }
    html += `
                </tbody>
            </table>
            <br/>
            <h3>Terminal Details</h3>
            <table>
                <thead>
                    <tr>
                        <th>Provider</th>
                        <th>Terminal ID</th>
                        <th>Device Name</th>
                        <th>Last Seen</th>
                    </tr>
                </thead>
                <tbody>
        `;
    for (const [provider, terminals] of Object.entries(report)) {
        for (const terminal of terminals) {
            html += `
                    <tr>
                        <td>${provider}</td>
                        <td>${terminal.id}</td>
                        <td>${terminal.deviceName}</td>
                        <td>${terminal.lastSeen ? new Date(terminal.lastSeen).toLocaleString('en-NZ', { timeZone: 'Pacific/Auckland' }) : ''}</td>
                    </tr>
                `;
        }
    }
    html += `
                </tbody>
            </table>
        </div>
        </body>
        </html>
        `;

    // --- Email Sending ---
    const emailRecipients = "lewis@posanywhere.co.nz"; // Test mode - just Lewis

    console.log(`Attempting to send email to: ${JSON.stringify(emailRecipients)} (TEST MODE)`);

    // Ensure CSV content exists
    const finalCsvContent = csvContent || "No terminal data for this month\n";
    const csvBase64 = Buffer.from(finalCsvContent, 'utf8').toString('base64');

    console.log(`📋 Final CSV length: ${finalCsvContent.length}, Base64 length: ${csvBase64.length}`);

    try {
        const emailResult = await resend.emails.send({
            from: "'PayX Reports' <noreply@posanywhere.co.nz>",
            to: emailRecipients,
            subject: `Monthly Terminal Report - ${year}-${month + 1}`,
            html: html,
            attachments: [
                {
                    filename: `terminal-report-${year}-${month + 1}.csv`,
                    content: csvBase64,
                    type: 'text/csv',
                    disposition: 'attachment'
                }
            ]
        });

        console.log('📤 Full Resend API Response:', JSON.stringify(emailResult, null, 2));

        if (emailResult.data && emailResult.data.id) {
            console.log(`✅ Monthly terminal report emailed successfully for ${year}-${month + 1}`);
            console.log(`📧 Email ID: ${emailResult.data.id}`);
        } else if (emailResult.error) {
            console.error(`❌ Email API Error: ${emailResult.error.message}`);
            return null;
        } else {
            console.log(`⚠️ Unexpected response format:`, emailResult);
        }
    } catch (err) {
        console.error('❌ Failed to send monthly terminal report email:');
        console.error('Error details:', err);
        if (err.message) console.error('Error message:', err.message);
        return null;
    }

    console.log(`Monthly terminal report generated for ${year}-${month + 1}`);
    return null;
}


monthlyReport(
);
