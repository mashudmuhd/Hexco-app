const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Send notification when a new message is added
exports.sendMessageNotification = functions.firestore
    .document('conversations/{conversationId}/messages/{messageId}')
    .onCreate(async (snapshot, context) => {
        try {
            const message = snapshot.data();
            const { senderId, receiverId, content } = message;

            // Get sender's name
            const senderDoc = await admin.firestore().collection('users').doc(senderId).get();
            const senderName = senderDoc.data()?.fullName || 'Someone';

            // Get receiver's FCM token
            const receiverDoc = await admin.firestore().collection('users').doc(receiverId).get();
            const fcmToken = receiverDoc.data()?.fcmToken;

            if (!fcmToken) {
                console.log('No FCM token found for receiver:', receiverId);
                return null;
            }

            // Create notification payload
            const payload = {
                notification: {
                    title: senderName,
                    body: content.length > 100 ? content.substring(0, 100) + '...' : content,
                    sound: 'default',
                },
                data: {
                    type: 'message',
                    senderId: senderId,
                    conversationId: context.params.conversationId,
                    click_action: 'FLUTTER_NOTIFICATION_CLICK',
                },
            };

            // Send notification
            const response = await admin.messaging().sendToDevice(fcmToken, payload, {
                priority: 'high',
                timeToLive: 60 * 60 * 24, // 24 hours
            });

            console.log('Notification sent successfully:', response);
            return response;
        } catch (error) {
            console.error('Error sending notification:', error);
            return null;
        }
    });

// Optional: Clean up old tokens
exports.cleanupOldTokens = functions.pubsub
    .schedule('every 24 hours')
    .onRun(async (context) => {
        const usersSnapshot = await admin.firestore().collection('users').get();

        const batch = admin.firestore().batch();
        let count = 0;

        for (const doc of usersSnapshot.docs) {
            const userData = doc.data();
            if (userData.fcmToken) {
                // Test if token is still valid
                try {
                    await admin.messaging().send({
                        token: userData.fcmToken,
                        data: { test: 'true' },
                    }, true); // dryRun = true
                } catch (error) {
                    // Token is invalid, remove it
                    batch.update(doc.ref, { fcmToken: admin.firestore.FieldValue.delete() });
                    count++;
                }
            }
        }

        if (count > 0) {
            await batch.commit();
            console.log(`Cleaned up ${count} invalid tokens`);
        }

        return null;
    });
