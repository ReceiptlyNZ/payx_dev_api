# PayX Cloud Application - Page Descriptions

This document provides a high-level overview of each page in the PayX Cloud application and its purpose.

---

## 🔐 **Authentication & Onboarding Pages**

### **Splash Page**
- **Purpose**: Application loading screen displayed when the app first starts
- **What it does**: Shows the PayX Cloud logo with a pulsing animation while the app initializes Firebase connections and loads user authentication state

### **Login Page**
- **Purpose**: User authentication entry point
- **What it does**: 
  - Allows users to sign in with email and password
  - Validates credentials against Firebase Authentication
  - Automatically redirects to the appropriate dashboard based on user role (Owner, Provider, or Merchant)
  - Provides link to password reset page

### **Two Factor Setup Page**
- **Purpose**: Enhanced security setup for user accounts
- **What it does**: 
  - Generates a QR code for authenticator app setup (Google Authenticator, Authy, etc.)
  - Allows users to enable two-factor authentication (2FA) on their account
  - Displays secret key for manual entry if QR scan is not available

### **Two Factor Verification Page**
- **Purpose**: Second authentication step for users with 2FA enabled
- **What it does**: 
  - Prompts for 6-digit verification code from authenticator app
  - Validates the code before allowing access to the application
  - Provides security against unauthorized access

### **Password Reset Page**
- **Purpose**: Account recovery for forgotten passwords
- **What it does**: 
  - Accepts user email address
  - Sends password reset link via Firebase Authentication
  - Displays confirmation message when reset email is sent

### **Onboarding Page**
- **Purpose**: First-time user introduction and configuration
- **What it does**: 
  - Guides new users through initial app setup
  - Explains key features and navigation
  - Collects any necessary initial preferences

---

## 🎛️ **Main Navigation & Dashboard Pages**

### **Launchpad Page**
- **Purpose**: Main navigation hub and admin control center
- **What it does**: 
  - Provides navigation to all major sections of the app (Dashboard, Terminals, Reports, etc.)
  - Displays quick-access tools for admin users:
    - **Terminal Checker**: Search for any terminal by serial number, device name, or ID (including deleted terminals)
    - **QR Generator**: Generate provisioning QR codes for new terminal setup by selecting a provider and entering serial number
  - Acts as the primary navigation frame for the entire application

### **Dashboard Page**
- **Purpose**: Main overview screen showing key metrics and system status
- **What it does**: 
  - Displays high-level overview of the PayX Cloud system
  - Shows key statistics and metrics for terminals and transactions
  - Provides quick access to common tasks
  - *Note: Currently in development with placeholder counter functionality*

---

## 💳 **Terminal Management Pages**

### **Terminals Page**
- **Purpose**: View and manage all payment terminals in the system
- **What it does**: 
  - Displays list of all terminals (filtered by provider access permissions)
  - Shows terminal status: online/offline, last seen timestamp, device name
  - Allows filtering terminals by provider
  - Provides access to terminal configuration and settings
  - Links to merchant accounts associated with each terminal

### **Terminals Map Page**
- **Purpose**: Geographical visualization of terminal locations
- **What it does**: 
  - Shows map view of where terminals are physically located
  - Displays terminal status on map markers
  - Allows quick geographical overview of terminal distribution
  - Useful for field service and support logistics

### **Emulator Page**
- **Purpose**: Test payment flows and terminal commands without physical hardware
- **What it does**: 
  - Simulates payment terminal operations for testing
  - Allows input of test parameters:
    - RKI (Remote Key Injection) credentials
    - Merchant lane selection
    - Transaction amounts and surcharges
    - Transaction IDs and STAN numbers
    - SoftPOS UID/SID for software-based terminals
  - Enables audio feedback testing
  - Useful for development, testing, and demonstration purposes

---

## 👥 **User & Merchant Management Pages**

### **Merchant Dashboard Page**
- **Purpose**: Transaction viewing and reporting for merchant users
- **What it does**: 
  - Displays all transactions from merchant's terminals
  - Provides advanced filtering options:
    - Date ranges (today, yesterday, this week, last week, custom)
    - Search by transaction details
    - Filter by status (All, Approved, Declined)
    - Filter by specific terminal
    - Amount range filtering
  - Allows exporting transaction data
  - Shows transaction summaries and analytics

### **Merchant Accounts Page**
- **Purpose**: View and manage merchant account profiles
- **What it does**: 
  - Lists all merchant accounts in the system
  - Displays merchant details, status, and associated terminals
  - Allows viewing merchant configuration and settings
  - Manages merchant account permissions and access

### **Merchant Register Page**
- **Purpose**: Create new merchant account
- **What it does**: 
  - Provides form for registering new merchant users
  - Collects merchant business information
  - Sets up initial merchant configuration
  - Links merchant to appropriate provider and terminals

### **Merchant Signup Page**
- **Purpose**: Self-service merchant registration portal
- **What it does**: 
  - Allows merchants to register themselves for PayX Cloud services
  - Collects required business and contact information
  - Initiates approval workflow for new merchant accounts

### **Merchant Approval Page**
- **Purpose**: Review and approve pending merchant registrations
- **What it does**: 
  - Displays list of merchants awaiting approval
  - Shows merchant application details for review
  - Allows administrators to approve or reject merchant applications
  - Enables communication with pending merchants

### **Merchant Pending Page**
- **Purpose**: Status page for merchants awaiting approval
- **What it does**: 
  - Displays "pending approval" message to newly registered merchants
  - Shows estimated approval timeline
  - Provides contact information for inquiries

---

## 🏢 **Provider Management Pages**

### **Providers Page**
- **Purpose**: Manage provider organizations (companies using PayX Cloud services)
- **What it does**: 
  - Lists all provider companies in the system
  - Displays provider details:
    - Company name
    - Active/inactive status
    - API keys for integration
    - Staff members with access
    - RKI (Remote Key Injection) capability
  - Allows adding/editing provider information
  - Manages provider-level settings and permissions

### **Providers List Page**
- **Purpose**: Simplified list view of all providers
- **What it does**: 
  - Shows quick overview of all provider organizations
  - Provides search and filtering capabilities
  - Allows quick navigation to provider details
  - Displays provider count and status summary

---

## 📊 **Reporting & Analytics Pages**

### **Reports Page**
- **Purpose**: Generate and export system reports
- **What it does**: 
  - Generates comprehensive CSV reports from TerminalReports collection
  - Exports data for all months with detailed fields:
    - Year, month, provider information
    - Terminal ID, device name, last seen timestamp
    - Transaction counts and status
  - Orders reports by date (newest first)
  - Downloads reports as CSV files for analysis in Excel/spreadsheet tools
  - Shows processing status while generating reports

---

## ⚙️ **Settings & Configuration Pages**

### **Account Settings Page**
- **Purpose**: User profile and account management
- **What it does**: 
  - Allows users to update their profile information
  - Change password
  - Configure notification preferences
  - Manage two-factor authentication settings
  - View account details (email, role, creation date)

---

## 🔑 **Permission & Access Control**

The application implements a role-based access control system with three main roles:

### **Owner Role**
- Full administrative access to all providers, terminals, and users
- Can create and manage provider organizations
- Access to all terminals across all providers
- Can approve merchant registrations
- Access to all reporting and analytics

### **Provider Role**
- Scoped access to specific provider's terminals and data
- Can only view terminals linked to their provider organization
- Must have their user ID listed in the provider's staff array
- Can manage merchants linked to their provider
- Access to provider-specific reports

### **Merchant Role**
- Access only to their own merchant dashboard
- Can view transactions from their assigned terminals
- Can download their own transaction reports
- Cannot access administrative functions or other merchants' data

---

## 📱 **Application Architecture**

### **Technology Stack**
- **Frontend**: Flutter (cross-platform: Android, iOS, Web, Desktop)
- **Backend**: Firebase Firestore (NoSQL database)
- **Authentication**: Firebase Authentication
- **Cloud Functions**: Firebase Functions for serverless operations
- **Real-time Communication**: WebSocket for terminal heartbeat monitoring

### **Core Collections**
- **Providers**: Company organizations using the service
- **Terminals**: Payment terminal devices (PAX hardware)
- **Users**: User accounts with role-based permissions
- **Transactions**: Payment transaction records
- **TerminalReports**: Aggregated monthly terminal statistics

### **Key Features**
- Real-time terminal status monitoring
- Role-based access control with granular permissions
- Two-factor authentication for enhanced security
- Comprehensive transaction filtering and reporting
- Terminal provisioning with QR code generation
- Payment terminal emulation for testing
- Geographic terminal mapping
- CSV export capabilities for external analysis

---

## 🚀 **Getting Started**

1. **Login**: Start at the Login Page with your credentials
2. **Two-Factor Authentication**: If enabled, complete 2FA verification
3. **Navigation**: Use the Launchpad Page to navigate to different sections
4. **Dashboard**: View system overview on the Dashboard Page
5. **Manage Terminals**: Access Terminals Page to view and configure devices
6. **View Transactions**: Merchants use Merchant Dashboard for transaction history
7. **Generate Reports**: Use Reports Page to export data for analysis
8. **Settings**: Configure your account via Account Settings Page

---

## 📞 **Support**

For questions about specific page functionality or access issues, contact your system administrator or PayX Cloud support team.

---

*Last Updated: April 30, 2026*
*Version: 1.0*
