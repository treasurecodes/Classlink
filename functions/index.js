const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendMessageNotification = onDocumentCreated(
  "chats/{chatId}/messages/{messageId}",
  async (event) => {
    const message = event.data.data();
    const chatId = event.params.chatId;

    const senderId = message.senderId;
    const participants = chatId.split("_"); // matches your chatId scheme

    const recipientId = participants.find((id) => id !== senderId);
    if (!recipientId) return;

    const recipientDoc = await admin
      .firestore()
      .collection("users")
      .doc(recipientId)
      .get();

    const fcmToken = recipientDoc.data()?.fcm_token;
    if (!fcmToken) return;

    const senderDoc = await admin
      .firestore()
      .collection("users")
      .doc(senderId)
      .get();
    const senderName = senderDoc.data()?.full_name || "New message";

    let body;
    if (message.type === "post") {
      body = "📷 Shared a post";
    } else {
      body = message.text || "Sent a message";
    }

    await admin.messaging().send({
      token: fcmToken,
      notification: {
        title: senderName,
        body: body,
      },
      data: {
        chatId: chatId,
      },
      android: {
        priority: "high",
        notification: {
          channelId: "chat_messages",
        },
      },
      apns: {
        payload: {
          aps: { sound: "default" },
        },
      },
    });
  }
);


exports.sendActivityNotification = onDocumentCreated(
  "users/{userId}/notifications/{notificationId}",
  async (event) => {
    const notif = event.data.data();
    const userId = event.params.userId;

    const userDoc = await admin.firestore().collection("users").doc(userId).get();
    const fcmToken = userDoc.data()?.fcm_token;
    if (!fcmToken) return;

    const title = notif.from_user_name || "New notification";
    let body;

    switch (notif.type) {
      case "tag":
        body = "tagged you in a post";
        break;
      case "like":
        body = "liked your post";
        break;
      case "comment":
        body = notif.preview_text
          ? `commented: "${notif.preview_text}"`
          : "commented on your post";
        break;
      default:
        return; // unknown type, skip
    }

    await admin.messaging().send({
      token: fcmToken,
      notification: { title, body },
      data: {
        type: notif.type,
        postId: notif.post_id || "",
      },
      android: {
        priority: "high",
        notification: { channelId: "general_notifications" },
      },
      apns: {
        payload: { aps: { sound: "default" } },
      },
    });
  }
);