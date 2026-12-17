# 🚀 PayX Cloud Quick Start Guide

**Welcome!** This guide will help you get up and running with PayX Cloud in minutes.

---

## 📱 Logging In

**Step 1:** Open PayX Cloud  
**Step 2:** Enter your email and password  
**Step 3:** Click **Sign In**  
**Step 4:** If prompted, enter your 6-digit authenticator code  

✅ **You're in!** The system will take you to your dashboard.

---

## 🎯 What Can You Do?

Your access depends on your role:

| Your Role | What You Can Do |
|-----------|-----------------|
| **Owner** 👑 | Everything! Manage providers, terminals, merchants, and view all reports |
| **Provider** 🏢 | Manage your company's terminals and merchants |
| **Merchant** 💼 | View your transaction history and download reports |

---

# 🔧 Common Tasks

## 1️⃣ Adding a New Provider Company

> **Who:** Owners only

```
NAVIGATION: Main Menu → Providers
```

**Fill in the form:**
- **Company Name:** Type the business name
- **Has RKI:** Turn ON if they need secure terminal setup
- **Active:** Turn ON to activate immediately

**Click:** Create Provider ✅

💡 **Tip:** The system creates a unique API key automatically!

---

## 2️⃣ Viewing Your Terminals

> **Who:** Owners and Providers

```
NAVIGATION: Main Menu → Terminals
```

**What you'll see:**

| Icon | Meaning |
|------|---------|
| 🟢 Green | Terminal is online (active in last 30 mins) |
| 🔵 Blue | Terminal is offline |

**Each terminal shows:**
- Device name and ID
- Last connection time
- Active/inactive status
- Assigned merchants
- IP address

**Filter by Provider:** Use the dropdown at the top if you manage multiple companies

---

## 3️⃣ Turning a Terminal On or Off

> **Who:** Owners only

```
NAVIGATION: Main Menu → Terminals → Click any terminal
```

**You'll see buttons at the top:**

| Button | What It Does |
|--------|--------------|
| **Activate / Deactivate** | Turn terminal on/off for processing |
| **Show Menu / Hide Menu** | Control if staff can see settings |
| **Enable / Disable Background** | Keep monitoring running |

**Just click the button** → Changes apply instantly! ⚡

---

## 4️⃣ Linking a Merchant to a Terminal

> **Who:** Owners only

```
NAVIGATION: Main Menu → Terminals
```

**Quick steps:**

1. Find the terminal in the list
2. Click the **👤⚙️ cog icon** on the right
3. Select merchant from dropdown
4. Click **Save**

✅ **Done!** The merchant can now see transactions from that terminal.

---

## 5️⃣ Setting Up a New Terminal

> **Who:** Owners only

```
NAVIGATION: Main Menu → Launchpad → QR Generator
```

**Follow the prompts:**

1. **Select Provider** → Choose from dropdown
2. **Enter Serial Number** → Type terminal ID
3. **Click Generate** → QR code appears
4. **Scan code with terminal** → Device configures automatically

📱 **Pro Tip:** Save the QR code as a PDF to reuse later!

---

## 6️⃣ Finding a Specific Terminal

> **Who:** Owners only

```
NAVIGATION: Main Menu → Launchpad → Terminal Checker
```

**Search by:**
- Serial number
- Device name  
- Terminal ID

🔍 **Shows ALL terminals** - even deleted ones!

---

## 7️⃣ Viewing Transaction History

> **Who:** Merchants (their own) | Owners (all)

```
NAVIGATION: Merchant Dashboard (automatic for merchants)
```

### 📊 Filter Your View:

**By Date:**
- Today, Yesterday, This Week, Last Week
- Custom range (pick your dates)

**By Status:**
- All Transactions
- Approved Only
- Declined Only

**By Amount:**
- Set min/max range
- Example: Show only transactions over $100

**By Search:**
- Type transaction ID, amount, or reference

### 💾 Export to Excel:

Look for **Download** or **Export** button → Opens in spreadsheet

---

## 8️⃣ Creating Reports

> **Who:** Owners and Providers

```
NAVIGATION: Main Menu → Reports
```

**Generate Terminal Report:**

1. Click **"Generate All Months Report"**
2. Wait while system fetches data
3. CSV file downloads automatically
4. Open in Excel or Google Sheets

**Report includes:**
- Terminal activity by month
- Device names and IDs
- Last seen timestamps
- Transaction counts
- Provider details

---

# 🎨 Understanding the Interface

## Color Coding

| Color | Meaning |
|-------|---------|
| 🟢 **Green** | Active, Online, Enabled |
| 🔵 **Blue** | Offline, Inactive |
| 🟠 **Orange** | Disabled, Hidden, Off |
| 🔴 **Red** | Error, Alert, Problem |

---

## Status Indicators

### Terminals:
- **🟢 Monitor Icon** = Device is healthy and communicating
- **⏰ Last Seen** = Shows when device last connected
- **✅ Activated: True** = Ready to process payments
- **📍 IP Address** = Device network location

### Transactions:
- **✅ Approved** = Payment successful
- **❌ Declined** = Payment rejected
- **⏳ Pending** = Processing in progress

---

# 📋 Quick Reference Cheat Sheet

## Most Common Actions

| I Want To... | Go To... | Look For... |
|--------------|----------|-------------|
| Add a company | Providers | Create Provider button |
| See terminals | Terminals | Main list view |
| Turn terminal on/off | Terminals → Click device | Activate button |
| Add merchant | Terminals | 👤⚙️ Cog icon |
| Make QR code | Launchpad | QR Generator tool |
| Find terminal | Launchpad | Terminal Checker tool |
| See payments | Merchant Dashboard | Transaction list |
| Export data | Reports | Generate button |
| Change password | Account Settings | Security section |

---

# ⚡ Power User Tips

### 🎯 Stay Organized
- **Create providers first** before adding terminals
- **Name terminals clearly** with location or merchant name
- **Check terminals daily** to catch offline devices

### 🔍 Search Like a Pro
- Use search boxes to filter long lists
- Combine filters (date + status + amount) for precise results
- Clear filters to see everything again

### 📊 Better Reports
- Download weekly for consistent records
- Filter before exporting for smaller, focused files
- Open in Excel for charts and analysis

### 🔐 Security Best Practices
- **Enable 2FA** (Two-Factor Authentication) on your account
- **Change passwords** every 90 days
- **Log out** when finished, especially on shared computers

---

# ❓ Quick Troubleshooting

## "I can't see any terminals"
✅ **Check:** Are you assigned to a provider?  
✅ **Check:** Is the provider filter set correctly?  
✅ **Ask:** Your administrator to grant access

## "Terminal shows offline"
✅ **Check:** Is device powered on?  
✅ **Check:** Is WiFi/internet connected?  
✅ **Check:** Is Heartbeat app running on device?  
⏰ **Wait:** 5 minutes, then refresh the page

## "Can't update terminal settings"
✅ **Check:** Do you have Owner role?  
📞 **Contact:** Administrator for permission upgrade

## "QR code not working"
✅ **Check:** Did you select the correct provider?  
✅ **Check:** Is serial number typed correctly?  
🔄 **Try:** Generating a new QR code

## "Merchant not showing transactions"
✅ **Check:** Is merchant assigned to the terminal?  
✅ **Check:** Date filter set to correct range?  
✅ **Check:** Terminal is actually processing payments?

---

# 🎓 Training Checklist

**New User Setup:**
- [ ] Received login credentials
- [ ] Logged in successfully
- [ ] Completed 2FA setup (if required)
- [ ] Explored main navigation menu
- [ ] Found your dashboard

**For Owners:**
- [ ] Created a test provider
- [ ] Viewed terminals list
- [ ] Clicked on a terminal to see settings
- [ ] Generated a provisioning QR code
- [ ] Assigned a merchant to a terminal
- [ ] Ran a report and exported CSV

**For Providers:**
- [ ] Viewed terminals for your company
- [ ] Filtered terminals by provider
- [ ] Checked terminal online/offline status
- [ ] Viewed merchant accounts
- [ ] Generated a monthly report

**For Merchants:**
- [ ] Accessed merchant dashboard
- [ ] Filtered transactions by date
- [ ] Searched for a specific transaction
- [ ] Exported transaction data
- [ ] Updated account settings

---

# 📞 Getting Help

### Before You Call Support:

1. **Check this guide** for step-by-step instructions
2. **Try refreshing the page** (Ctrl+R or Cmd+R)
3. **Clear your browser cache** if things look wrong
4. **Check your internet connection**
5. **Try logging out and back in**

### Contact Information:

**Email:** support@payx-cloud.com  
**Phone:** [Your support number]  
**Hours:** Monday-Friday, 9am-5pm

**Include when reporting issues:**
- What you were trying to do
- What actually happened
- Your user role (Owner/Provider/Merchant)
- Screenshots if possible
- Terminal ID or merchant name (if relevant)

---

# 📚 Additional Resources

**Full Documentation:**
- `PAGE_DESCRIPTIONS.md` - Detailed explanation of every page
- `USER_GUIDE.md` - Comprehensive task-by-task instructions
- `PROJECT_BRIEF.md` - Technical overview (for admins)

**Video Tutorials:** [Coming Soon]

**Release Notes:** Check with your administrator for latest updates

---

# ⌨️ Keyboard Shortcuts

| Press | Action |
|-------|--------|
| **Ctrl+F** (Cmd+F) | Search current page |
| **Ctrl+R** (Cmd+R) | Refresh page |
| **Tab** | Move to next field |
| **Enter** | Submit/Confirm |
| **Esc** | Close dialog/Cancel |

---

# 🎯 Your First Day Goals

**Hour 1:** Explore the interface
- Log in successfully
- Navigate through main menu items
- Identify your role and permissions

**Hour 2:** Learn your main tools
- Owners: Create a provider and view terminals
- Providers: View and filter terminals
- Merchants: Filter and export transactions

**Hour 3:** Practice common tasks
- Perform your most frequent action 3 times
- Try using filters and search
- Generate and download a report

**By End of Day:**
- Feel comfortable navigating
- Know where to find key information
- Understand your role's permissions
- Know how to get help if stuck

---

# 🌟 Success Tips

### For Owners:
✨ Set up all providers before configuring terminals  
✨ Establish naming conventions early  
✨ Document which merchants use which terminals  
✨ Schedule weekly terminal health checks  

### For Providers:
✨ Monitor terminals daily for offline devices  
✨ Keep merchant assignments up to date  
✨ Generate weekly reports for accounting  
✨ Maintain communication with merchants  

### For Merchants:
✨ Check transactions daily for accuracy  
✨ Save filters you use frequently  
✨ Export data weekly for your records  
✨ Report terminal issues immediately  

---

# 🎉 You're Ready!

You now have everything you need to use PayX Cloud effectively. 

**Remember:**
- Start with the basics
- Use the search and filter tools
- Export reports regularly
- Ask for help when needed
- Check this guide anytime

**Happy processing! 💳**

---

*Last Updated: May 1, 2026*  
*Quick Start Guide Version: 1.0*  
*Print this guide for easy reference at your desk!*
