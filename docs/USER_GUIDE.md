# PayX Cloud User Guide

Welcome to PayX Cloud! This guide will walk you through the most common tasks you'll perform in the system.

---

## 📋 Table of Contents

1. [Getting Started](#getting-started)
2. [How to Create a Provider](#how-to-create-a-provider)
3. [How to View and Monitor Terminals](#how-to-view-and-monitor-terminals)
4. [How to Update Terminal Settings](#how-to-update-terminal-settings)
5. [How to Assign Merchants to Terminals](#how-to-assign-merchants-to-terminals)
6. [How to Search for a Specific Terminal](#how-to-search-for-a-specific-terminal)
7. [How to Generate Provisioning QR Codes](#how-to-generate-provisioning-qr-codes)
8. [How to View Merchant Accounts](#how-to-view-merchant-accounts)
9. [How to View Transaction History](#how-to-view-transaction-history)
10. [How to Generate Reports](#how-to-generate-reports)

---

## 🚀 Getting Started

### Logging In

1. Open the PayX Cloud application
2. Enter your email address and password
3. Click "Sign In"
4. If you have two-factor authentication enabled, enter the 6-digit code from your authenticator app
5. You'll be automatically directed to your dashboard based on your role

---

## 🏢 How to Create a Provider

**Who can do this:** Owner users only

A provider is a company or organization that uses PayX Cloud services. Here's how to create one:

1. From the main menu, click on **"Providers"**
2. You'll see a form with the following fields:
   - **Muster Company**: Enter the company name (e.g., "ABC Retail Solutions")
   - **Has RKI**: Toggle this ON if the provider needs Remote Key Injection capability (for secure payment terminal configuration)
   - **Active**: Toggle this ON to activate the provider account immediately
3. Click **"Create Provider"**
4. You'll see a confirmation message "Provider Created"
5. The system automatically generates a unique API key for the provider

**What happens next:**
- The new provider will appear in your Providers List
- You can now assign terminals to this provider
- Staff members can be added to access this provider's terminals

---

## 📱 How to View and Monitor Terminals

**Who can do this:** Owner and Provider users

Terminals are the physical payment devices (PAX machines) that process transactions. Here's how to view them:

1. From the main menu, click on **"Terminals"**
2. You'll see a list of all terminals you have access to, showing:
   - **Device Name and ID** (e.g., "NMF26X-IM30")
   - **Status Indicator**:
     - 🟢 Green monitor icon = Online (seen within last 30 minutes)
     - 🔵 Blue monitor icon = Offline
   - **Version Information** (Link and Payment App versions)
   - **Last Seen Time** (when the device last connected)
   - **Activated Status** (whether the terminal is active)
   - **IP Address**
   - **Assigned Merchants** (if any)

### Filtering Terminals by Provider

If you have access to multiple providers:

1. At the top of the Terminals page, you'll see a **"Filter by Provider"** dropdown
2. Click the dropdown and select a specific provider
3. The list will update to show only that provider's terminals
4. Select **"All Providers"** to see all terminals again

---

## ⚙️ How to Update Terminal Settings

**Who can do this:** Owner users

To change settings for a specific terminal:

1. Go to **"Terminals"** from the main menu
2. Find the terminal you want to configure
3. Click on the terminal card to open its control panel
4. You'll see several toggle buttons at the top:

### Available Settings:

- **Activate/Deactivate**
  - Click to turn the terminal on or off
  - Green = Active, Orange = Inactive
  - Inactive terminals cannot process payments

- **Show Menu / Hide Menu**
  - Controls whether the terminal displays its settings menu
  - Green = Menu visible, Orange = Menu hidden
  - Hide the menu to simplify the interface for staff

- **Enable/Disable Background Service**
  - Controls whether the terminal runs background processes
  - Green = Enabled, Orange = Disabled
  - Keep this enabled for continuous monitoring

- **Audio Settings**
  - Toggle audio feedback on or off
  - Useful for controlling beep sounds on transactions

### Changing Payment Settings:

You can also configure:
- **Transaction amounts**
- **Surcharge settings**
- **Merchant selection**
- **Payment app version**

**Tip:** Changes take effect immediately and sync with the terminal in real-time.

---

## 👤 How to Assign Merchants to Terminals

**Who can do this:** Owner users only

Merchants are the business users who process transactions. Here's how to link them to terminals:

1. Go to **"Terminals"** from the main menu
2. Find the terminal you want to assign
3. Look for the **user cog icon** (👤⚙️) on the right side of the terminal card
4. Click the cog icon
5. A dialog will appear showing:
   - Currently assigned merchants (if any)
   - Available merchants to assign
6. Select the merchant(s) from the dropdown or list
7. Click **"Save"** or **"Assign"**
8. The terminal card will now show: "Merchant: [Name]" or "Merchants: X assigned"

**Why assign merchants?**
- Merchants can only see transactions from their assigned terminals
- This keeps transaction data secure and organized
- You can assign multiple merchants to one terminal if needed

---

## 🔍 How to Search for a Specific Terminal

**Who can do this:** Owner users

If you need to find a terminal quickly (even deleted ones):

1. From the main menu, go to **"Launchpad"** or **"Dashboard"**
2. Look for the **"Terminal Checker"** tool
3. Click to open the Terminal Checker
4. Enter any of the following:
   - Terminal serial number
   - Device name
   - Terminal ID
5. Click **"Search"**
6. The system will display the terminal information if found
7. You'll see full details including:
   - Current status
   - Last seen time
   - Configuration settings
   - Provider association

**Note:** This tool searches ALL terminals in the system, including those that have been removed or deleted.

---

## 📲 How to Generate Provisioning QR Codes

**Who can do this:** Owner users

When setting up a new terminal, you can generate a QR code for easy configuration:

1. From the main menu, go to **"Launchpad"**
2. Look for the **"QR Generator"** tool
3. Click to open the QR Generator
4. Follow these steps:
   - **Step 1:** Search for and select the provider company from the dropdown
   - **Step 2:** Enter the terminal's serial number
   - **Step 3:** Click **"Generate QR Code"**
5. A QR code will appear on screen
6. Scan this QR code with the terminal device during setup
7. The terminal will automatically configure itself with the correct settings

**What the QR code contains:**
- Provider authentication key
- Terminal serial number
- Configuration parameters

**Tip:** Print or save the QR code if you need to provision multiple terminals later.

---

## 👥 How to View Merchant Accounts

**Who can do this:** Owner and Provider users

To see all merchant accounts in the system:

1. From the main menu, click on **"Merchant Accounts"**
2. You'll see a list of all merchants with:
   - Business name
   - Email address
   - Account creation date
   - Associated provider
   - Number of assigned terminals

### Searching for Merchants:

1. Use the search box at the top of the page
2. Type any part of the merchant's name or email
3. The list updates automatically as you type

### Filtering by Provider:

1. Click the **"Filter by Provider"** dropdown
2. Select a specific provider
3. View only merchants associated with that provider
4. Select **"All Providers"** to see everyone

---

## 💰 How to View Transaction History

**Who can do this:**
- **Merchants:** See their own transactions only
- **Owners:** See all transactions

### For Merchants:

1. Log in with your merchant account
2. You'll automatically see your **Merchant Dashboard**
3. Your transaction history is displayed with columns:
   - Date and time
   - Transaction ID
   - Amount
   - Status (Approved, Declined, etc.)
   - Terminal used
   - Transaction type (Payment, Refund)

### Filtering Transactions:

Use the filters at the top of the dashboard:

**By Date Range:**
- Click the date filter dropdown
- Select: Today, Yesterday, This Week, Last Week, or Custom
- For custom dates, select your start and end dates

**By Status:**
- Select "All", "Approved", or "Declined"

**By Amount:**
- Set minimum and maximum amounts
- Only transactions within that range will show

**By Terminal:**
- Select a specific terminal from the dropdown
- View transactions from that device only

**By Search:**
- Type in the search box to find:
  - Transaction IDs
  - Amounts
  - Card numbers (partial)
  - Reference numbers

### Exporting Transaction Data:

1. Apply your desired filters
2. Look for an **"Export"** or **"Download"** button
3. Click to download transactions as a CSV file
4. Open in Excel or Google Sheets for further analysis

---

## 📊 How to Generate Reports

**Who can do this:** Owner and Provider users

To generate system-wide reports:

1. From the main menu, click on **"Reports"**
2. You'll see the Reports page with available report types

### Generating a Terminal Report:

1. Click **"Generate All Months Report"** (or similar button)
2. The system will display: "Fetching terminal reports..."
3. Then: "Processing X reports..."
4. When complete, a CSV file will automatically download
5. Open the file to see comprehensive data including:
   - Year and month
   - Provider information
   - Terminal IDs and device names
   - Last seen timestamps
   - Transaction counts
   - Status information

**What you can do with reports:**
- Track terminal usage over time
- Identify inactive terminals
- Analyze transaction volumes
- Monitor provider performance
- Create custom charts in Excel

**Report Details:**
- Reports are ordered by date (newest first)
- Data comes from the TerminalReports collection
- All historical data is included
- Files are in standard CSV format

---

## 💡 Quick Tips

### Terminal Status Colors
- **🟢 Green icon** = Terminal is online and communicating
- **🔵 Blue icon** = Terminal is offline or hasn't been seen in 30+ minutes

### Keyboard Shortcuts
- Use the search boxes to quickly filter lists
- Press Enter after typing to search
- Clear search boxes to see all results again

### Best Practices
1. **Regular Monitoring:** Check the Terminals page daily to ensure devices are online
2. **Merchant Assignment:** Always assign merchants before they start processing transactions
3. **Report Generation:** Download reports weekly for record-keeping
4. **Terminal Activation:** Only activate terminals once they're physically installed
5. **Provider Setup:** Create providers before adding terminals to ensure proper organization

### Common Actions at a Glance

| Task | Location | User Role Required |
|------|----------|-------------------|
| Create Provider | Providers → Create | Owner |
| View Terminals | Terminals | Owner, Provider |
| Edit Terminal Settings | Terminals → Click terminal | Owner |
| Assign Merchant | Terminals → Cog icon | Owner |
| Search Terminal | Launchpad → Terminal Checker | Owner |
| Generate QR Code | Launchpad → QR Generator | Owner |
| View Transactions | Merchant Dashboard | Merchant, Owner |
| Download Reports | Reports | Owner, Provider |
| Manage Account | Account Settings | All users |

---

## ❓ Frequently Asked Questions

**Q: Why can't I see all terminals?**
A: Your access is based on your user role and provider assignments. Contact your administrator if you need access to additional terminals.

**Q: How often do terminals update their status?**
A: Terminals send heartbeat signals continuously. The "last seen" time updates in real-time when the device is communicating.

**Q: Can I delete a provider?**
A: Contact your system administrator for provider deletion. This action affects all associated terminals and should be done carefully.

**Q: What if a terminal is offline?**
A: Check the physical device's internet connection, ensure it's powered on, and verify the Heartbeat app is running. Contact support if issues persist.

**Q: How do I reset my password?**
A: Click "Forgot Password" on the login page, enter your email, and follow the instructions in the reset email.

**Q: Can merchants edit terminal settings?**
A: No, only Owner users can modify terminal configuration. Merchants can only view their transaction data.

---

## 📞 Need Help?

If you encounter any issues or have questions not covered in this guide:

- Contact your system administrator
- Email: support@payx-cloud.com
- Check the Page Descriptions document for detailed information about each page

---

*Last Updated: May 1, 2026*
*Guide Version: 1.0*
