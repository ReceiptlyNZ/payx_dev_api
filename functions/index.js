/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const functions = require('firebase-functions/v1').region("australia-southeast1");
const { onRequest, onCall } = require("firebase-functions/v2/https");
const NodeGeocoder = require('node-geocoder');
const crypto = require('crypto');
const OTPAuth = require('otpauth');
//  const { onDocumentWritten } = require("firebase-functions/v2/firestore");
// const logger = require("firebase-functions/logger");
const { db, admin, resend } = require('./db');

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });


/**
 * Trigger: Fires when a new user is created in Firebase Authentication.
 */
exports.welcomeUser = functions.auth.user().onCreate(async (user) => {
    try {
        const { uid, email, displayName } = user;

        // Store user details in Firestore
        await db.collection("Users").doc(uid).set({
            email,
            displayName: "No Name",
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            role: "Provider",
            is2FAEnabled: false,
        });

        console.log(`Provider ${uid} added to Firestore`);
    } catch (error) {
        console.error("Error adding user to Firestore:", error);
    }
});

/**
 * Trigger: Fires when a user is deleted from Firebase Authentication.
 */
exports.onUserDelete = functions.auth.user().onDelete(async (user) => {
    try {
        const { uid } = user;

        // Remove user from Firestore
        await db.collection("Users").doc(uid).delete();

        console.log(`User ${uid} deleted from Firestore`);
    } catch (error) {
        console.error("Error deleting user from Firestore:", error);
    }
});

// ====================================================================
// CUSTOM PASSWORD RESET SYSTEM
// ====================================================================
// 
// DEPLOYMENT INSTRUCTIONS:
// 1. Deploy functions: npm run deploy (from functions folder)
// 2. Update the reset link URL in sendCustomPasswordReset (line ~115)
//    - Development: http://localhost:PORT/reset-password?token=${resetToken}
//    - Production: https://your-domain.com/reset-password?token=${resetToken}
// 3. Update Resend "from" email address to your verified domain
// 4. Ensure Firestore security rules allow read/write to PasswordResets collection
//    (only via authenticated functions, not client-side)
//
// TESTING:
// 1. Call resetPassword() from login page
// 2. Check email for reset link
// 3. Click link to open password reset page
// 4. Enter new password and submit
// 5. Should redirect to login page
//
// SECURITY NOTES:
// - Tokens are hashed before storage in Firestore
// - Tokens expire after 1 hour
// - Tokens can only be used once
// - User existence is not revealed for security
// ====================================================================

/**
 * Custom Password Reset: Send reset email with custom token
 * Callable function from Flutter app
 */
exports.sendCustomPasswordReset = onCall({
    region: "australia-southeast1",
    timeoutSeconds: 60
}, async (request) => {
    try {
        const { email } = request.data;

        if (!email) {
            throw new functions.https.HttpsError(
                'invalid-argument',
                'Email is required'
            );
        }

        // Verify user exists in Firebase Auth
        let user;
        try {
            user = await admin.auth().getUserByEmail(email);
        } catch (error) {
            // Don't reveal if user exists or not for security
            console.log(`Password reset attempted for non-existent email: ${email}`);
            return {
                success: true,
                message: 'If an account exists with this email, a password reset link has been sent.'
            };
        }

        // Generate secure reset token
        const resetToken = crypto.randomBytes(32).toString('hex');
        const tokenHash = crypto.createHash('sha256').update(resetToken).digest('hex');

        // Store token in Firestore with 1-hour expiration
        const expiresAt = new Date(Date.now() + 60 * 60 * 1000); // 1 hour from now

        await db.collection('PasswordResets').doc(tokenHash).set({
            email: email,
            uid: user.uid,
            expiresAt: admin.firestore.Timestamp.fromDate(expiresAt),
            used: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp()
        });

        // Create reset link (adjust URL to your domain)
        const resetLink = `https://payx-cloud.web.app/reset-password?token=${resetToken}`;
        // For development: http://localhost:3000/reset-password?token=${resetToken}

        // Send email via Resend
        const emailResult = await resend.emails.send({
            from: 'PayX Cloud <noreply@payx-cloud.com>',
            to: email,
            subject: 'Reset Your PayX Cloud Password',
            html: `
                <!DOCTYPE html>
                <html>
                <head>
                    <style>
                        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); 
                                  color: white; padding: 30px; text-align: center; border-radius: 8px 8px 0 0; }
                        .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 8px 8px; }
                        .button { display: inline-block; background: #667eea; color: white; 
                                 padding: 12px 30px; text-decoration: none; border-radius: 5px; 
                                 margin: 20px 0; font-weight: bold; }
                        .footer { text-align: center; margin-top: 20px; font-size: 12px; color: #666; }
                        .warning { background: #fff3cd; border-left: 4px solid #ffc107; 
                                  padding: 12px; margin: 20px 0; }
                    </style>
                </head>
                <body>
                    <div class="container">
                        <div class="header">
                            <h1 style="margin: 0;">🔐 Password Reset Request</h1>
                        </div>
                        <div class="content">
                            <p>Hello,</p>
                            <p>We received a request to reset the password for your PayX Cloud account associated with <strong>${email}</strong>.</p>
                            <p>Click the button below to reset your password:</p>
                            <div style="text-align: center;">
                                <a href="${resetLink}" class="button">Reset Password</a>
                            </div>
                            <p>Or copy and paste this link into your browser:</p>
                            <p style="background: white; padding: 10px; border-radius: 4px; word-break: break-all;">
                                ${resetLink}
                            </p>
                            <div class="warning">
                                <strong>⚠️ Security Notice:</strong>
                                <ul style="margin: 10px 0;">
                                    <li>This link will expire in 1 hour</li>
                                    <li>If you didn't request this reset, please ignore this email</li>
                                    <li>Never share this link with anyone</li>
                                </ul>
                            </div>
                            <p>If you're having trouble, contact our support team.</p>
                            <p>Best regards,<br><strong>The PayX Cloud Team</strong></p>
                        </div>
                        <div class="footer">
                            <p>© ${new Date().getFullYear()} PayX Cloud. All rights reserved.</p>
                            <p>This is an automated email, please do not reply.</p>
                        </div>
                    </div>
                </body>
                </html>
            `
        });

        console.log(`Password reset email sent to ${email}. Email ID: ${emailResult.data.id}`);

        return {
            success: true,
            message: 'Password reset email sent successfully'
        };

    } catch (error) {
        console.error('Error in sendCustomPasswordReset:', error);

        if (error instanceof functions.https.HttpsError) {
            throw error;
        }

        throw new functions.https.HttpsError(
            'internal',
            'Failed to send password reset email'
        );
    }
});

/**
 * Verify password reset token and update password
 */
exports.verifyPasswordResetToken = onCall({
    region: "australia-southeast1",
    timeoutSeconds: 60
}, async (request) => {
    try {
        const { token, newPassword } = request.data;

        if (!token || !newPassword) {
            throw new functions.https.HttpsError(
                'invalid-argument',
                'Token and new password are required'
            );
        }

        if (newPassword.length < 6) {
            throw new functions.https.HttpsError(
                'invalid-argument',
                'Password must be at least 6 characters'
            );
        }

        // Hash the token to look it up
        const tokenHash = crypto.createHash('sha256').update(token).digest('hex');

        // Get token document
        const tokenDoc = await db.collection('PasswordResets').doc(tokenHash).get();

        if (!tokenDoc.exists) {
            throw new functions.https.HttpsError(
                'not-found',
                'Invalid or expired reset token'
            );
        }

        const tokenData = tokenDoc.data();

        // Check if token is expired
        const now = new Date();
        if (tokenData.expiresAt.toDate() < now) {
            // Clean up expired token
            await tokenDoc.ref.delete();
            throw new functions.https.HttpsError(
                'deadline-exceeded',
                'Reset token has expired. Please request a new one.'
            );
        }

        // Check if token was already used
        if (tokenData.used) {
            throw new functions.https.HttpsError(
                'failed-precondition',
                'This reset token has already been used'
            );
        }

        // Update user password
        await admin.auth().updateUser(tokenData.uid, {
            password: newPassword
        });

        // Mark token as used
        await tokenDoc.ref.update({
            used: true,
            usedAt: admin.firestore.FieldValue.serverTimestamp()
        });

        console.log(`Password reset successful for user ${tokenData.uid}`);

        return {
            success: true,
            message: 'Password reset successfully'
        };

    } catch (error) {
        console.error('Error in verifyPasswordResetToken:', error);

        if (error instanceof functions.https.HttpsError) {
            throw error;
        }

        throw new functions.https.HttpsError(
            'internal',
            'Failed to reset password'
        );
    }
});






// exports.onTransaction = functions.firestore
//     .document('Terminals/{terminalId}')
//     .onUpdate(async (change, context) => {
//         try {


//             // response['Response']['Transaction']['Success'] == '1'









//             if (change.after.data().data['Response']['Transaction']['Date'] == undefined
//             ) {
//                 console.log(`Transaction: ${change.after.data().data['Transaction']}`);
//                 return;
//             }

//             var data = change.after.data().data['Response'];

//             await db.collection("Terminals")
//                 .doc(change.after.id)
//                 .collection('Transactions')
//                 .doc(change.after.data().data['SessionId'])
//                 .set({
//                     dateTime: admin.firestore.FieldValue.serverTimestamp(),
//                     ...data
//                 })
//                 .then(() => {
//                     console.log('Document successfully written!');

//                     setTimeout(() => {
//                         change.after.ref.update({
//                             "data": admin.firestore.FieldValue.delete()
//                         });
//                     }
//                         , 3000);






//                 });



//             // console.log(`User ${uid} deleted from Firestore`);
//         } catch (error) {
//             // console.error("Error deleting user from Firestore:", error);
//         }
//     });







// firestoreInstance
//     .collection("Terminals")
//     .doc(params.terminalSerialNumber)
//     .collection("Transactions")
//     .doc(simpId)
//     .set({
//         "hbai": "gfdhdfgnh65748inetrddsv7654eghdh",
//         "key": params.apiSecret,
//         ...response['Response']
//     }).catchError((onError) {
//         print(onError);
//     });














exports.getTerminalData = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber } = req.body;

        // if (!apiKey || !serialNumber) {
        //     return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        // }


        if (!apiKey || !serialNumber) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");


            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }






        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join(", ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        // Only return some fields
        const selectedFields = {
            createdAt: terminalsSnapshot.data().createdAt,
            data: terminalsSnapshot.data().data,
            deviceName: terminalsSnapshot.data().deviceName,
            hbVersion: terminalsSnapshot.data().hbVersion,
            lastSeen: terminalsSnapshot.data().lastSeen,
            merchantList: terminalsSnapshot.data().merchantList,
            merchantRemap: terminalsSnapshot.data().merchantRemap || {},
            paymentAPP: terminalsSnapshot.data().paymentAPP,
            providerLogo: terminalsSnapshot.data().providerLogo,
            providerWebAPP: terminalsSnapshot.data().providerWebAPP,
            status: terminalsSnapshot.data().status
        };


        return res.status(200).json(selectedFields);
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});





exports.updateTerminalEntry = functions.https.onRequest(async (req, res) => {
    try {
        // Check for correct HTTP method
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        // Get the Authorization header
        const authHeader = req.headers.authorization;
        if (!authHeader || !authHeader.startsWith("Bearer ")) {
            return res.status(401).json({ error: "Unauthorized: Missing token" });
        }

        // Extract token
        const idToken = authHeader.split("Bearer ")[1];

        // Verify the token
        if (idToken != "sdfgksdfghvno9sd54ftvyund988diyg") {
            return res.status(401).json({ error: "Unauthorized: Invalid token" });
        }

        // Extract data from request body
        const { uniqueId, merchantList } = req.body;

        if (!uniqueId || !Array.isArray(merchantList)) {
            return res.status(400).json({ error: "Invalid request data" });
        }

        // Firestore reference to the terminal entry
        const terminalRef = db.collection("PayX");
        // .doc(uniqueId);

        // Update Firestore document
        await terminalRef.add({
            uniqueId: uniqueId,
            lastSeen: admin.firestore.FieldValue.serverTimestamp(),
            paidFor: false,
            ...merchantList
        }, { merge: true });

        return res.status(200).json({
            message: "Terminal entry updated successfully",
            terminalId: uniqueId,
        });
    } catch (error) {
        console.error("Error updating terminal:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});



exports.querytransaction = onRequest({
    // minInstances: 1,
    timeoutSeconds: 10,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, transId } = req.body;

        // if (!apiKey || !serialNumber || !transId) {
        //     return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        // }

        if (!apiKey || !serialNumber || !transId) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!transId) missingFields.push("transId");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        // if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join(", ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).collection('Transactions').doc(transId).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Transaction not found" });
        }




        return res.status(200).json(terminalsSnapshot.data());
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});




// ====================================================================
// AUTHENTICATOR-APP (TOTP) MULTI-FACTOR AUTHENTICATION
// ====================================================================

function requireAuthenticatedUser(request) {
    if (!request.auth || !request.auth.uid) {
        throw new functions.https.HttpsError(
            'unauthenticated',
            'Authentication is required'
        );
    }
    return request.auth.uid;
}

function createTotp(secret) {
    return new OTPAuth.TOTP({
        issuer: 'PayX Portal',
        label: 'PayX',
        algorithm: 'SHA1',
        digits: 6,
        period: 30,
        secret: OTPAuth.Secret.fromBase32(secret),
    });
}

function validateTotpCode(secret, code) {
    if (typeof code !== 'string' || !/^\d{6}$/.test(code)) {
        throw new functions.https.HttpsError(
            'invalid-argument',
            'A 6-digit authenticator code is required'
        );
    }

    const totp = createTotp(secret);
    return totp.validate({ token: code, window: 1 }) !== null;
}

async function checkTotpAttempts(uid) {
    const attemptRef = db.collection('TotpAttempts').doc(uid);
    const attemptDoc = await attemptRef.get();
    if (!attemptDoc.exists) return attemptRef;

    const attempt = attemptDoc.data();
    if (attempt.lockedUntil) {
        const lockedUntil = attempt.lockedUntil.toDate
            ? attempt.lockedUntil.toDate()
            : new Date(attempt.lockedUntil);
        if (lockedUntil.getTime() > Date.now()) {
            throw new functions.https.HttpsError(
                'resource-exhausted',
                'Too many failed attempts. Please wait before trying again.'
            );
        }
    }
    return attemptRef;
}

async function recordTotpFailure(attemptRef) {
    const attemptDoc = await attemptRef.get();
    const count = attemptDoc.exists ? (attemptDoc.data().count || 0) + 1 : 1;
    const lockedUntil = count >= 5
        ? admin.firestore.Timestamp.fromDate(new Date(Date.now() + 15 * 60 * 1000))
        : null;

    await attemptRef.set({
        count,
        lockedUntil,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });
}

async function clearTotpAttempts(attemptRef) {
    await attemptRef.delete();
}

exports.setupTotp = onCall({
    region: 'australia-southeast1',
    timeoutSeconds: 30,
}, async (request) => {
    const uid = requireAuthenticatedUser(request);
    const secret = new OTPAuth.Secret({ buffer: crypto.randomBytes(20) });
    const totp = new OTPAuth.TOTP({
        issuer: 'PayX Portal',
        label: request.auth.token.email || uid,
        algorithm: 'SHA1',
        digits: 6,
        period: 30,
        secret,
    });

    await db.collection('TotpSecrets').doc(uid).set({
        pendingSecret: secret.base32,
        pendingExpiresAt: admin.firestore.Timestamp.fromDate(
            new Date(Date.now() + 10 * 60 * 1000)
        ),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });

    return {
        success: true,
        otpauthUri: totp.toString(),
    };
});

exports.verifyTotpSetup = onCall({
    region: 'australia-southeast1',
    timeoutSeconds: 30,
}, async (request) => {
    const uid = requireAuthenticatedUser(request);
    const code = request.data && request.data.code;
    const secretRef = db.collection('TotpSecrets').doc(uid);
    const attemptRef = await checkTotpAttempts(uid);
    const secretDoc = await secretRef.get();

    if (!secretDoc.exists) {
        throw new functions.https.HttpsError(
            'failed-precondition',
            'Authenticator setup has not been started'
        );
    }

    const data = secretDoc.data();
    const expiresAt = data.pendingExpiresAt
        ? data.pendingExpiresAt.toDate()
        : new Date(0);
    if (!data.pendingSecret || expiresAt.getTime() <= Date.now()) {
        throw new functions.https.HttpsError(
            'failed-precondition',
            'Authenticator setup has expired. Please start setup again.'
        );
    }

    if (!validateTotpCode(data.pendingSecret, code)) {
        await recordTotpFailure(attemptRef);
        throw new functions.https.HttpsError(
            'unauthenticated',
            'The authenticator code is incorrect'
        );
    }

    await db.runTransaction(async (transaction) => {
        const current = await transaction.get(secretRef);
        const currentData = current.data() || {};
        transaction.set(secretRef, {
            enabledSecret: currentData.pendingSecret,
            pendingSecret: admin.firestore.FieldValue.delete(),
            pendingExpiresAt: admin.firestore.FieldValue.delete(),
            enabledAt: admin.firestore.FieldValue.serverTimestamp(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        }, { merge: true });
        transaction.set(db.collection('Users').doc(uid), {
            is2FAEnabled: true,
            twoFactorSecret: admin.firestore.FieldValue.delete(),
        }, { merge: true });
    });
    await clearTotpAttempts(attemptRef);

    return { success: true };
});

exports.verifyTotpLogin = onCall({
    region: 'australia-southeast1',
    timeoutSeconds: 30,
}, async (request) => {
    const uid = requireAuthenticatedUser(request);
    const code = request.data && request.data.code;
    const attemptRef = await checkTotpAttempts(uid);
    const secretDoc = await db.collection('TotpSecrets').doc(uid).get();

    if (!secretDoc.exists || !secretDoc.data().enabledSecret) {
        throw new functions.https.HttpsError(
            'failed-precondition',
            'Authenticator two-factor authentication is not enabled'
        );
    }

    if (!validateTotpCode(secretDoc.data().enabledSecret, code)) {
        await recordTotpFailure(attemptRef);
        throw new functions.https.HttpsError(
            'unauthenticated',
            'The authenticator code is incorrect'
        );
    }

    await clearTotpAttempts(attemptRef);
    await db.collection('TotpAudit').add({
        uid,
        action: 'login_verified',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return { success: true };
});

exports.disableTotp = onCall({
    region: 'australia-southeast1',
    timeoutSeconds: 30,
}, async (request) => {
    const uid = requireAuthenticatedUser(request);
    await db.collection('TotpSecrets').doc(uid).delete();
    await db.collection('TotpAttempts').doc(uid).delete();
    await db.collection('Users').doc(uid).set({
        is2FAEnabled: false,
        twoFactorSecret: admin.firestore.FieldValue.delete(),
    }, { merge: true });
    await db.collection('TotpAudit').add({
        uid,
        action: 'disabled',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return { success: true };
});

exports.email = onRequest({
    // minInstances: 1,
    timeoutSeconds: 10,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, transId, emailAdr } = req.body;

        // if (!apiKey || !serialNumber || !transId) {
        //     return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        // }

        if (!apiKey || !serialNumber || !transId || !emailAdr) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!transId) missingFields.push("transId");
            if (!emailAdr) missingFields.push("emailAdr");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        if (typeof emailAdr !== "string") typeErrors.push("emailAdr must be a string");
        // if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join(", ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).collection('Transactions').doc(transId).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Transaction not found" });
        }

        // email receipt
        const transactionData = terminalsSnapshot.data();

        if (transactionData['Transaction'] === undefined || transactionData['Transaction']['ReceiptData'] === undefined) {
            return res.status(400).json({ error: "Transaction Unavailable" });
        }

        try {
            await resend.emails.send({
                from: "'Reciept' <noreply@payx.nz>",
                replyTo: "noreply@payx.nz",
                to: emailAdr,
                subject: "Transaction Receipt - " + transactionData['Transaction']['szCardHolderName'],
                html:
                    transactionData['Transaction']['ReceiptData'],
            });
            return res.status(200);
        } catch (error) {
            console.error("Error sending email:", error);
            return res.status(500).json({ error: "Failed to send email" });
        }
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});





exports.merchantList = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber } = req.body;

        // if (!apiKey || !serialNumber) {
        //     return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        // }

        if (!apiKey || !serialNumber) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");


            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }



        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join(", ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "getMerchants": true,
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.login = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, merchant } = req.body;

        if (!apiKey || !serialNumber || !merchant) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!merchant) missingFields.push("merchant");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join(", ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "merchant": merchant,
            "login": true
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.persistent = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, showMenu, manualPayments, merchantRemap } = req.body;

        if (!apiKey || !serialNumber) {
            let missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!serialNumber) missingFields.push("serialNumber");
            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof showMenu !== "undefined" && typeof showMenu !== "boolean") typeErrors.push("showMenu must be a boolean");
        if (typeof manualPayments !== "undefined" && typeof manualPayments !== "boolean") typeErrors.push("manualPayments must be a boolean");

        // merchantRemap is optional, but if provided, is a array of {String, String} pairs
        if (typeof merchantRemap !== "undefined") {
            if (
                typeof merchantRemap !== "object" ||
                Array.isArray(merchantRemap) ||
                merchantRemap === null
            ) {
                typeErrors.push("merchantRemap must be an object/map");
            } else {
                Object.entries(merchantRemap).forEach(([key, value]) => {
                    if (typeof key !== "string" || typeof value !== "string") {
                        typeErrors.push(`merchantRemap key and value must be strings (found key: ${typeof key}, value: ${typeof value})`);
                    }
                });
            }
        }

        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch terminal document
        const terminalDoc = await db.collection("Terminals").doc(serialNumber).get();

        if (!terminalDoc.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        if (terminalDoc.data().key !== apiKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        // Only update allowed fields if they are present in the request
        const updateFields = {};
        if (typeof showMenu !== "undefined") updateFields.showMenu = showMenu;
        if (typeof manualPayments !== "undefined") updateFields.manual = manualPayments;
        if (typeof merchantRemap !== "undefined") updateFields.merchantRemap = merchantRemap;

        if (Object.keys(updateFields).length === 0) {
            return res.status(400).json({ error: "No valid fields to update" });
        }

        await terminalDoc.ref.update(updateFields);

        return res.status(200).send();
    } catch (error) {
        console.error("Error updating terminal settings:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.rki = onRequest({

    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, id, pass, merchant } = req.body;

        if (!apiKey || !serialNumber || !id || !pass || !merchant) {

            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!id) missingFields.push("id");
            if (!pass) missingFields.push("pass");
            if (!merchant) missingFields.push("merchant");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof id !== "string") typeErrors.push("id must be a string");
        if (typeof pass !== "string") typeErrors.push("pass must be a string");
        if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "merchant": merchant,
            "id": id,
            "pass": pass,
            "rki": true,
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.print = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, printData } = req.body;

        if (!apiKey || !serialNumber || !printData) {

            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!printData) missingFields.push("printData");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof printData !== "string") typeErrors.push("printData must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "print": true,
            "printData": printData
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});


// Triggers a current-day Terminal Service Report (all payment methods / transaction types,
// SUMMARY) on the terminal. The terminal writes the PJS response into `data`, which can be
// retrieved via getTerminalData once `status` reports "Service Report Request Updated".
exports.report = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, merchant } = req.body;

        if (!apiKey || !serialNumber || !merchant) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!merchant) missingFields.push("merchant");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();

        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        if (terminalsSnapshot.data().key != apiKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "serviceReport": true,
            "merchant": merchant,
            "data": ""
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error triggering service report:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});



exports.payment = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {


    try {
        if (req.method !== "POST") {
            console.error("Method Not Allowed");
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, amount, surcharge, transId, merchant, audio } = req.body;

        if (!apiKey || !serialNumber || !amount || !surcharge || !transId || !merchant || typeof audio === "undefined") {

            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!amount) missingFields.push("amount");
            if (!surcharge) missingFields.push("surcharge");
            if (!transId) missingFields.push("transId");
            if (!merchant) missingFields.push("merchant");
            if (typeof audio === "undefined") missingFields.push("audio");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });

        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof amount !== "string") typeErrors.push("amount must be a string (cents)");
        if (typeof surcharge !== "string") typeErrors.push("surcharge must be a string (cents)");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeof audio !== "boolean") typeErrors.push("audio must be a boolean");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            console.error("Terminal not found");
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            console.error("Invalid API Key");
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "merchant": merchant,
            "transId": transId,
            "amount": amount,
            "surcharge": surcharge,
            "audio": audio,
            "payment": true,
        });

        // terminalsSnapshot.ref.update({
        //     // "transId": transId,
        //     // "amount": amount,
        //     // "surcharge": surcharge,
        //     "payment": true,
        // });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.refund = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, amount, transId, merchant, audio } = req.body;

        if (!apiKey || !serialNumber || !amount || !transId || !merchant || typeof audio === "undefined") {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!amount) missingFields.push("amount");
            if (!transId) missingFields.push("transId");
            if (!merchant) missingFields.push("merchant");
            if (typeof audio === "undefined") missingFields.push("audio");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        if (typeof merchant !== "string") typeErrors.push("merchant must be a string");
        if (typeof amount !== "string") typeErrors.push("amount must be a string (cents)");
        if (typeof audio !== "boolean") typeErrors.push("audio must be a boolean");

        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "merchant": merchant,
            'amount': amount,
            'transId': transId,
            "audio": audio,
            'refund': true,
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});


// exports.login = onRequest({
//     timeoutSeconds: 20,
//     region: ["australia-southeast1"]
// }, async (req, res) => {
//     try {
//         if (req.method !== "POST") {
//             return res.status(405).json({ error: "Method Not Allowed" });
//         }

//         const apiKey = req.headers["x-api-key"];
//         const { serialNumber } = req.body;

//         if (!apiKey || !serialNumber) {
//             return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
//         }

//         // Fetch all terminal documents
//         const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


//         if (!terminalsSnapshot.exists) {
//             return res.status(404).json({ error: "Terminal not found" });
//         }

//         let validKey = false;

//         // terminalsSnapshot.forEach(doc => {
//         // const terminalData = doc.data();
//         if (terminalsSnapshot.data().key == apiKey) {
//             validKey = true;
//         }
//         // });

//         if (!validKey) {
//             return res.status(403).json({ error: "Invalid API Key" });
//         }

//         terminalsSnapshot.ref.update({
//             "login": true
//         });

//         return res.status(200).send();
//     } catch (error) {
//         console.error("Error fetching terminal data:", error);
//         return res.status(500).json({ error: "Internal Server Error" });
//     }
// });


exports.cancel = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, transId } = req.body;









        if (!apiKey || !serialNumber || !transId) {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!transId) missingFields.push("transId");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }


        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "cancel": true,
            "transId": transId
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});


exports.acceptsignature = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, transId, audio } = req.body;


        if (!apiKey || !serialNumber || !transId || typeof audio === "undefined") {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!transId) missingFields.push("transId");
            if (typeof audio === "undefined") missingFields.push("audio");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }


        // if (!apiKey || !serialNumber || !transId || !audio ) {
        //     return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        // }

        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        if (typeof audio !== "boolean") typeErrors.push("audio must be a boolean");
        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "transId": transId,
            "audio": audio,
            "acceptSignature": true,
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.declinesignature = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, transId, audio } = req.body;


        if (!apiKey || !serialNumber || !transId || typeof audio === "undefined") {
            var missingFields = [];
            if (!apiKey) missingFields.push("x-api-key");
            if (!apiKey) return res.status(401);
            if (!serialNumber) missingFields.push("serialNumber");
            if (!transId) missingFields.push("transId");
            if (typeof audio === "undefined") missingFields.push("audio");

            return res.status(400).json({
                error: "Missing fields: " + missingFields.join(", ")
            });
        }



        // Type checks
        let typeErrors = [];
        if (typeof serialNumber !== "string") typeErrors.push("serialNumber must be a string");
        if (typeof transId !== "string") typeErrors.push("transId must be a string");
        if (typeof audio !== "boolean") typeErrors.push("audio must be a boolean");

        if (typeErrors.length > 0) {
            return res.status(400).json({
                error: typeErrors.join("; ")
            });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "transId": transId,
            "audio": audio,
            "declineSignature": true,
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.pushCart = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber, cart } = req.body;

        if (!apiKey || !serialNumber) {
            return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "cart": cart,
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});

exports.locationChecker = functions.https.onCall(async (data, context) => {

    const options = {
        provider: 'google',

        // Optional depending on the providers
        apiKey: 'AIzaSyDhT4K26ArOEjZEAHi-Y-lFX6ZTntQS6F4', // for Mapquest, OpenCage, Google Premier
        httpAdapter: 'https',
        formatter: null // 'gpx', 'string', ...
    };

    var geocoder = NodeGeocoder(options);

    return await geocoder.geocode(data.to);

});

exports.loyalty = onRequest({
    timeoutSeconds: 20,
    region: ["australia-southeast1"]
}, async (req, res) => {
    try {
        if (req.method !== "POST") {
            return res.status(405).json({ error: "Method Not Allowed" });
        }

        const apiKey = req.headers["x-api-key"];
        const { serialNumber } = req.body;

        if (!apiKey || !serialNumber) {
            return res.status(400).json({ error: "Missing x-api-key header or serialNumber" });
        }

        // Fetch all terminal documents
        const terminalsSnapshot = await db.collection("Terminals").doc(serialNumber).get();


        if (!terminalsSnapshot.exists) {
            return res.status(404).json({ error: "Terminal not found" });
        }

        let validKey = false;

        // terminalsSnapshot.forEach(doc => {
        // const terminalData = doc.data();
        if (terminalsSnapshot.data().key == apiKey) {
            validKey = true;
        }
        // });

        if (!validKey) {
            return res.status(403).json({ error: "Invalid API Key" });
        }

        await terminalsSnapshot.ref.update({
            "loyalty": true
        });

        return res.status(200).send();
    } catch (error) {
        console.error("Error fetching terminal data:", error);
        return res.status(500).json({ error: "Internal Server Error" });
    }
});


exports.generateMonthlyTerminalReport = functions.pubsub
    .schedule('55 13 * * *')



    // test run in the next 20 mins
    // .schedule('every 10 minutes') // Adjust the schedule as needed


    .timeZone(
        // New Zealand Standard Time (NZST) is UTC+12:00
        'Pacific/Auckland' // Adjust to your timezone

    ) // Adjust to your timezone
    .onRun(async (context) => {
        const now = admin.firestore.Timestamp.now().toDate();
        const year = now.getFullYear();
        const month = now.getMonth(); // 0-indexed

        // Start and end of the current month
        const startOfMonth = new Date(year, month, 1, 0, 0, 0);
        const endOfMonth = new Date(year, month + 1, 0, 23, 59, 59);

        const terminalsSnapshot = await db.collection("Terminals")
            .where("key", "!=", 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90')
            .get();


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

        // Calculate totals
        const grandTotals = invoiceSummary.reduce((totals, inv) => ({
            terminals: totals.terminals + inv.count,
            subtotal: totals.subtotal + inv.subtotal,
            gst: totals.gst + inv.gstAmount,
            total: totals.total + inv.total
        }), { terminals: 0, subtotal: 0, gst: 0, total: 0 });

        html += `
                </tbody>
            </table>
            <br/>
            <h3>TOTAL SUMMARY</h3>
            <table style="background: #f8faff; font-weight: bold;">
                <tbody>
                    <tr>
                        <td style="background: #1976d2; color: white; padding: 12px;">Total Terminals:</td>
                        <td style="padding: 12px;">${grandTotals.terminals}</td>
                    </tr>
                    <tr>
                        <td style="background: #1976d2; color: white; padding: 12px;">Total Subtotal (NZD):</td>
                        <td style="padding: 12px;">$${grandTotals.subtotal.toFixed(2)}</td>
                    </tr>
                    <tr>
                        <td style="background: #1976d2; color: white; padding: 12px;">Total GST (15%):</td>
                        <td style="padding: 12px;">$${grandTotals.gst.toFixed(2)}</td>
                    </tr>
                    <tr>
                        <td style="background: #1976d2; color: white; padding: 12px; font-size: 1.1em;">GRAND TOTAL (NZD):</td>
                        <td style="padding: 12px; font-size: 1.1em; color: #1976d2;">$${grandTotals.total.toFixed(2)}</td>
                    </tr>
                </tbody>
            </table>
        </div>
        </body>
        </html>
        `;

        // --- Email Sending ---
        try {
            await resend.emails.send({
                from: "'PayX Reports' <noreply@posanywhere.co.nz>",
                to: ["lewis@posanywhere.co.nz",
                    // "JonathanS@sektor.co.nz",
                ], // Change to your desired recipient(s)
                subject: `Monthly Terminal Report - ${year}-${month + 1}`,
                html: html,
                attachments: [
                    {
                        filename: `terminal-report-${year}-${month + 1}.csv`,
                        content: Buffer.from(csvContent).toString('base64'),
                        type: 'text/csv',
                        disposition: 'attachment',
                        content_id: 'terminal-report-csv'
                    }
                ]
            });
            console.log(`Monthly terminal report emailed for ${year}-${month + 1}`);
        } catch (err) {
            console.error('Failed to send monthly terminal report email:', err);
        }

        console.log(`Monthly terminal report generated for ${year}-${month + 1}`);
        return null;
    });

// Monthly Terminal Rental Cost Report - $3.50 per terminal - Individual Provider Emails
exports.generateMonthlyRentalCostReport = functions.pubsub
    .schedule('0 13 * * *')
    .timeZone('Pacific/Auckland')
    .onRun(async (context) => {
        const now = admin.firestore.Timestamp.now().toDate();
        const year = now.getFullYear();
        const month = now.getMonth(); // 0-indexed

        // Start and end of the current month
        const startOfMonth = new Date(year, month, 1, 0, 0, 0);
        const endOfMonth = new Date(year, month + 1, 0, 23, 59, 59);

        const terminalsSnapshot = await db.collection("Terminals")
            .where("key", "!=", 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90')
            .get();

        // Group terminals by key, exclude QA terminals
        const groupedByKey = {};

        terminalsSnapshot.forEach(doc => {
            const data = doc.data();
            const key = data.key || "unknown";

            // Exclude QA terminals (same logic as dashboard UI)
            const isQATerminal = data.paymentAPP &&
                data.paymentAPP.toUpperCase().includes('QA');

            if (!isQATerminal && key !== 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90') {
                if (!groupedByKey[key]) groupedByKey[key] = [];
                groupedByKey[key].push({
                    id: data.id || doc.id,
                    deviceName: data.deviceName || "Unknown Device",
                    paymentAPP: data.paymentAPP || "Unknown Version",
                    lastSeen: data.lastSeen ?
                        (data.lastSeen.toDate ? data.lastSeen.toDate() : new Date(data.lastSeen))
                        : null,
                });
            }
        });

        // Fetch provider details (name and email) for each key
        const providerDetails = [];
        for (const key of Object.keys(groupedByKey)) {
            let providerInfo = {
                companyName: "Unknown Provider",
                email: null,
                terminals: groupedByKey[key]
            };

            const providerSnap = await db.collection("Providers")
                .where("keys", "array-contains", key)
                .limit(1)
                .get();

            if (!providerSnap.empty) {
                const providerData = providerSnap.docs[0].data();
                providerInfo.companyName = providerData.displayName ||
                    providerData.companyName ||
                    "Unnamed Provider";
                providerInfo.email = providerData.email || null;
            }

            providerDetails.push(providerInfo);
        }

        // Pricing constants
        const pricePerTerminal = 3.50;
        const gstRate = 0.15;

        // CSV helper function
        function escapeCsv(val) {
            if (typeof val === 'string' && (val.includes(',') || val.includes('"') || val.includes('\n'))) {
                return '"' + val.replace(/"/g, '""') + '"';
            }
            return val;
        }

        // Send individual emails to each provider
        let emailsSent = 0;
        let emailsFailed = 0;

        for (const providerInfo of providerDetails) {
            const count = providerInfo.terminals.length;
            const subtotal = count * pricePerTerminal;
            const gstAmount = subtotal * gstRate;
            const total = subtotal + gstAmount;

            if (providerInfo.email) {
                try {
                    // Generate CSV content for this provider
                    let csvRows = [];
                    csvRows.push(`PayX Monthly Terminal Rental Invoice`);
                    csvRows.push(`Provider: ${escapeCsv(providerInfo.companyName)}`);
                    csvRows.push(`Invoice Period: ${year}-${(month + 1).toString().padStart(2, '0')}`);
                    csvRows.push(`Rental Rate: $${pricePerTerminal.toFixed(2)} NZD per terminal per month`);
                    csvRows.push(`GST Rate: 15%`);
                    csvRows.push('');
                    csvRows.push('Terminal ID,Device Name,Version');
                    for (const terminal of providerInfo.terminals) {
                        csvRows.push([
                            escapeCsv(terminal.id),
                            escapeCsv(terminal.deviceName),
                            escapeCsv(terminal.paymentAPP)
                        ].join(','));
                    }
                    csvRows.push('');
                    csvRows.push(`Total Terminals,${count}`);
                    csvRows.push(`Subtotal,$${subtotal.toFixed(2)} NZD`);
                    csvRows.push(`GST (15%),$${gstAmount.toFixed(2)} NZD`);
                    csvRows.push(`Total Amount Due,$${total.toFixed(2)} NZD`);
                    const csvContent = csvRows.join('\n');

                    // Generate terminal details table HTML
                    let terminalRows = '';
                    providerInfo.terminals.forEach((terminal, index) => {
                        const bgColor = index % 2 === 0 ? '#f8faff' : '#ffffff';
                        terminalRows += `
                            <tr style="background: ${bgColor};">
                                <td style="padding: 8px; border: 1px solid #e0e0e0;">${terminal.id}</td>
                                <td style="padding: 8px; border: 1px solid #e0e0e0;">${terminal.deviceName}</td>
                                <td style="padding: 8px; border: 1px solid #e0e0e0;">${terminal.paymentAPP}</td>
                            </tr>
                        `;
                    });

                    await resend.emails.send({
                        from: "'PayX Billing' <noreply@posanywhere.co.nz>",
                        to: [providerInfo.email],
                        subject: `PayX Monthly Terminal Rental Invoice - ${year}-${(month + 1).toString().padStart(2, '0')}`,
                        html: `
                        <html>
                        <body style="font-family: Arial, sans-serif; padding: 20px; background: #f8faff;">
                            <div style="max-width: 800px; margin: auto; background: white; padding: 30px; border-radius: 8px; border: 1px solid #1976d2;">
                                <div style="background: #1976d2; color: white; padding: 20px; text-align: center; border-radius: 6px; margin-bottom: 20px;">
                                    <h1 style="margin: 0; font-size: 2em;">PayX</h1>
                                    <p style="margin: 5px 0 0 0;">Monthly Terminal Rental Invoice</p>
                                </div>
                                
                                <p>Dear ${providerInfo.companyName},</p>
                                <p>Your monthly terminal rental invoice for <strong>${year}-${(month + 1).toString().padStart(2, '0')}</strong>.</p>
                                
                                <div style="background: #e3f0fb; padding: 15px; border-radius: 6px; margin: 20px 0;">
                                    <p style="margin: 5px 0;"><strong>Invoice Period:</strong> ${year}-${(month + 1).toString().padStart(2, '0')}</p>
                                    <p style="margin: 5px 0;"><strong>Total Terminals:</strong> ${count}</p>
                                    <p style="margin: 5px 0;"><strong>Rental Rate:</strong> $${pricePerTerminal.toFixed(2)} NZD per terminal per month</p>
                                    <p style="margin: 5px 0;"><strong>Subtotal:</strong> $${subtotal.toFixed(2)} NZD</p>
                                    <p style="margin: 5px 0;"><strong>GST (15%):</strong> $${gstAmount.toFixed(2)} NZD</p>
                                    <p style="margin: 15px 0 5px 0;"><strong>Amount Due:</strong> <span style="color: #1976d2; font-size: 1.3em; font-weight: bold;">$${total.toFixed(2)} NZD</span></p>
                                </div>
                                
                                <h3 style="color: #1976d2; margin-top: 30px;">Terminal Details</h3>
                                <table style="width: 100%; border-collapse: collapse; margin: 20px 0;">
                                    <thead>
                                        <tr style="background: #1976d2; color: white;">
                                            <th style="padding: 10px; text-align: left; border: 1px solid #1976d2;">Terminal ID</th>
                                            <th style="padding: 10px; text-align: left; border: 1px solid #1976d2;">Device Name</th>
                                            <th style="padding: 10px; text-align: left; border: 1px solid #1976d2;">Version</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        ${terminalRows}
                                    </tbody>
                                </table>
                                
                                <p style="margin-top: 30px;"><strong>Payment terms:</strong> Net 30 days from invoice date</p>
                                <p style="color: #666; font-size: 0.9em; margin-top: 30px; border-top: 1px solid #ddd; padding-top: 15px;">
                                    <strong>GST Number:</strong> 134-898-208<br>
                                    <strong>Questions?</strong> Contact: lewis@posanywhere.co.nz
                                </p>
                            </div>
                        </body>
                        </html>
                        `,
                        attachments: [
                            {
                                filename: `PayX-Invoice-${year}-${(month + 1).toString().padStart(2, '0')}-${providerInfo.companyName.replace(/[^a-zA-Z0-9]/g, '-')}.csv`,
                                content: Buffer.from(csvContent).toString('base64'),
                                type: 'text/csv',
                                disposition: 'attachment',
                            }
                        ]
                    });

                    console.log(`Invoice sent to ${providerInfo.companyName} (${providerInfo.email})`);
                    emailsSent++;
                } catch (err) {
                    console.error(`Failed to send invoice to ${providerInfo.companyName}:`, err);
                    emailsFailed++;
                }
            } else {
                console.log(`No email address for ${providerInfo.companyName}, skipping`);
                emailsFailed++;
            }
        }

        // Save report to Firestore
        await db.collection("RentalCostReports").doc(`${year}-${month + 1}`).set({
            year,
            month: month + 1,
            generatedAt: admin.firestore.Timestamp.now(),
            pricePerTerminal,
            gstRate,
            totalProviders: providerDetails.length,
            emailsSent,
            emailsFailed,
        });

        console.log(`Monthly rental cost report completed: ${emailsSent} sent, ${emailsFailed} failed`);
        return null;
    });

// function to handle key validation
// function validateApiKey(apiKey, terminalData, encode) {

//     // Check if keyIsEncoded is set to true in Firestore
//     if (encode) {
//         // Decode the incoming API key and compare to stored key
//         let decodedKey = "";
//         try {
//             decodedKey = Buffer.from(apiKey, 'base64').toString('utf-8');
//         } catch (e) {
//             // If decoding fails, treat as invalid
//             decodedKey = "";
//         }
//         if (terminalData.key === decodedKey) {
//             validKey = true;
//         }
//     } else {
//         // Compare as plain text
//         if (terminalData.key === apiKey) {
//             validKey = true;
//         }
//     }
// }