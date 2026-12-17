// Script to verify Provider staff memberships before deploying new Firestore rules
// Run this in Firebase console or as a Node.js script with Firebase Admin SDK

const admin = require('firebase-admin');

// Initialize Firebase Admin (you'll need to set up your service account)
// const serviceAccount = require('./path/to/serviceAccountKey.json');
// admin.initializeApp({
//   credential: admin.credential.cert(serviceAccount)
// });

const db = admin.firestore();

async function verifyStaffMemberships() {
    console.log('🔍 Verifying Provider staff memberships...\n');

    try {
        // Get all Users with Provider role
        const usersSnapshot = await db.collection('Users').get();
        const providerUsers = [];

        usersSnapshot.forEach(doc => {
            const userData = doc.data();
            if (userData.role === 'Provider') {
                providerUsers.push({
                    uid: doc.id,
                    email: userData.email,
                    displayName: userData.displayName,
                    role: userData.role
                });
            }
        });

        console.log(`Found ${providerUsers.length} users with Provider role:`);
        providerUsers.forEach(user => {
            console.log(`  - ${user.displayName} (${user.email}) - UID: ${user.uid}`);
        });
        console.log('');

        // Get all Providers and check staff arrays
        const providersSnapshot = await db.collection('Providers').get();
        const providers = [];

        providersSnapshot.forEach(doc => {
            const providerData = doc.data();
            providers.push({
                id: doc.id,
                companyName: providerData.companyName,
                staff: providerData.staff || [],
                active: providerData.active
            });
        });

        console.log(`Found ${providers.length} Provider companies:`);
        providers.forEach(provider => {
            console.log(`\n📋 ${provider.companyName} (ID: ${provider.id})`);
            console.log(`   Active: ${provider.active}`);
            console.log(`   Staff UIDs: [${provider.staff.join(', ')}]`);
        });

        // Check access matrix
        console.log('\n🔐 ACCESS VERIFICATION:');
        console.log('Checking which Provider users can access which Providers...\n');

        let hasIssues = false;

        providerUsers.forEach(user => {
            console.log(`👤 ${user.displayName} (${user.uid}):`);

            const accessibleProviders = providers.filter(provider =>
                provider.staff.includes(user.uid)
            );

            if (accessibleProviders.length === 0) {
                console.log(`   ❌ NO ACCESS - Not in any Provider's staff list!`);
                hasIssues = true;
            } else {
                accessibleProviders.forEach(provider => {
                    console.log(`   ✅ Can access: ${provider.companyName}`);
                });
            }
        });

        // Summary
        console.log('\n📊 SUMMARY:');
        if (hasIssues) {
            console.log('⚠️  ISSUES FOUND - Some Provider users lack staff membership');
            console.log('   These users will lose access when new rules are deployed!');
            console.log('   Add their UIDs to appropriate Provider.staff arrays first.');
        } else {
            console.log('✅ All Provider users have proper staff memberships');
            console.log('   New Firestore rules can be deployed safely.');
        }

    } catch (error) {
        console.error('❌ Error verifying staff memberships:', error);
    }
}

// Run the verification
verifyStaffMemberships();

// Export for use in other scripts
module.exports = { verifyStaffMemberships };