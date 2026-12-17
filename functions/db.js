const admin = require('firebase-admin');
const { Resend } = require('resend');
admin.initializeApp({
    // storageBucket: "gs://maxordering.appspot.com"
})
exports.db = admin.firestore();
exports.admin = admin;
exports.resend = new Resend('re_6xDFg5Wm_NB5WZvQR6xBSGTRgFgcz1HGs');