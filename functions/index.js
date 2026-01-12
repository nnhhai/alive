/**
 * Cloud Functions cho Safety Check-in App
 * 
 * Function này sẽ chạy hàng ngày để kiểm tra các user chưa check-in > 3 ngày
 * và gửi cảnh báo SMS/Email đến người thân của họ.
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');
const twilio = require('twilio');
const nodemailer = require('nodemailer');

admin.initializeApp();

// Cấu hình Twilio (cần setup trong Firebase Functions config)
// firebase functions:config:set twilio.account_sid="YOUR_ACCOUNT_SID" twilio.auth_token="YOUR_AUTH_TOKEN" twilio.phone_number="YOUR_PHONE_NUMBER"
const twilioClient = twilio(
  functions.config().twilio?.account_sid,
  functions.config().twilio?.auth_token
);

// Cấu hình Email (Gmail SMTP hoặc SendGrid)
// firebase functions:config:set email.user="YOUR_EMAIL" email.password="YOUR_PASSWORD"
const emailTransporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: functions.config().email?.user,
    pass: functions.config().email?.password,
  },
});

// Số ngày không check-in trước khi cảnh báo
const MAX_DAYS_WITHOUT_CHECKIN = 3;

/**
 * Scheduled function chạy mỗi ngày lúc 9h sáng (UTC)
 * Kiểm tra tất cả users và gửi cảnh báo nếu cần
 */
exports.checkMissedCheckins = functions.pubsub
  .schedule('0 9 * * *') // 9h sáng UTC mỗi ngày
  .timeZone('Asia/Ho_Chi_Minh')
  .onRun(async (context) => {
    console.log('Bắt đầu kiểm tra missed check-ins...');

    const db = admin.firestore();
    const now = admin.firestore.Timestamp.now();
    const threeDaysAgo = new Date(now.toDate().getTime() - MAX_DAYS_WITHOUT_CHECKIN * 24 * 60 * 60 * 1000);
    const threeDaysAgoTimestamp = admin.firestore.Timestamp.fromDate(threeDaysAgo);

    try {
      // Lấy tất cả users
      const usersSnapshot = await db.collection('users').get();

      const alerts = [];

      for (const userDoc of usersSnapshot.docs) {
        const userId = userDoc.id;

        // Lấy last check-in
        const checkinsSnapshot = await db
          .collection('users')
          .doc(userId)
          .collection('checkins')
          .orderBy('checkinTime', 'desc')
          .limit(1)
          .get();

        let lastCheckinTime = null;
        if (!checkinsSnapshot.empty) {
          lastCheckinTime = checkinsSnapshot.docs[0].data().checkinTime;
        }

        // Kiểm tra nếu chưa check-in hoặc check-in > 3 ngày trước
        const shouldAlert = !lastCheckinTime || 
          lastCheckinTime.toMillis() < threeDaysAgoTimestamp.toMillis();

        if (shouldAlert) {
          // Lấy thông tin user và contacts
          const profileDoc = await db
            .collection('users')
            .doc(userId)
            .collection('profile')
            .doc('data')
            .get();

          const contactsSnapshot = await db
            .collection('users')
            .doc(userId)
            .collection('contacts')
            .get();

          if (!profileDoc.exists || contactsSnapshot.empty) {
            console.log(`User ${userId} không có profile hoặc contacts, bỏ qua.`);
            continue;
          }

          const profile = profileDoc.data();
          const contacts = contactsSnapshot.docs.map(doc => doc.data());

          // Tính số ngày không check-in
          const daysWithoutCheckin = lastCheckinTime
            ? Math.floor((now.toMillis() - lastCheckinTime.toMillis()) / (24 * 60 * 60 * 1000))
            : null;

          // Lấy thông tin check-in cuối cùng (nếu có)
          let lastCheckinInfo = null;
          if (!checkinsSnapshot.empty) {
            const lastCheckin = checkinsSnapshot.docs[0].data();
            lastCheckinInfo = {
              time: lastCheckin.checkinTime.toDate().toLocaleString('vi-VN'),
              address: lastCheckin.address || 'Không có thông tin',
              location: lastCheckin.latitude && lastCheckin.longitude
                ? `https://www.google.com/maps?q=${lastCheckin.latitude},${lastCheckin.longitude}`
                : null,
            };
          }

          // Gửi cảnh báo đến tất cả contacts
          for (const contact of contacts) {
            const alertPromises = [];

            // Gửi SMS nếu có số điện thoại
            if (contact.phoneNumber) {
              alertPromises.push(sendSMSAlert(contact, profile, daysWithoutCheckin, lastCheckinInfo));
            }

            // Gửi Email nếu có email
            if (contact.email) {
              alertPromises.push(sendEmailAlert(contact, profile, daysWithoutCheckin, lastCheckinInfo));
            }

            await Promise.all(alertPromises);
          }

          alerts.push({
            userId,
            userName: profile.name,
            daysWithoutCheckin,
          });
        }
      }

      console.log(`Đã gửi cảnh báo cho ${alerts.length} users.`);
      return { success: true, alertsCount: alerts.length, alerts };
    } catch (error) {
      console.error('Lỗi khi kiểm tra missed check-ins:', error);
      throw error;
    }
  });

/**
 * Gửi SMS cảnh báo qua Twilio
 */
async function sendSMSAlert(contact, profile, daysWithoutCheckin, lastCheckinInfo) {
  try {
    const daysText = daysWithoutCheckin !== null
      ? `${daysWithoutCheckin} ngày`
      : 'chưa từng check-in';

    let message = `🚨 CẢNH BÁO: ${profile.name} chưa check-in từ ${daysText}. `;
    message += `Vui lòng liên hệ khẩn cấp để đảm bảo an toàn.`;

    if (lastCheckinInfo) {
      message += `\n\nCheck-in cuối cùng: ${lastCheckinInfo.time}`;
      message += `\nĐịa chỉ: ${lastCheckinInfo.address}`;
      if (lastCheckinInfo.location) {
        message += `\nVị trí: ${lastCheckinInfo.location}`;
      }
    }

    await twilioClient.messages.create({
      body: message,
      from: functions.config().twilio.phone_number,
      to: contact.phoneNumber,
    });

    console.log(`Đã gửi SMS đến ${contact.phoneNumber}`);
  } catch (error) {
    console.error(`Lỗi khi gửi SMS đến ${contact.phoneNumber}:`, error);
  }
}

/**
 * Gửi Email cảnh báo
 */
async function sendEmailAlert(contact, profile, daysWithoutCheckin, lastCheckinInfo) {
  try {
    const daysText = daysWithoutCheckin !== null
      ? `${daysWithoutCheckin} ngày`
      : 'chưa từng check-in';

    const subject = `🚨 Cảnh báo: ${profile.name} chưa check-in từ ${daysText}`;

    let htmlBody = `
      <h2>Cảnh báo Safety Check-in</h2>
      <p><strong>${profile.name}</strong> chưa check-in từ <strong>${daysText}</strong>.</p>
      <p>Vui lòng liên hệ khẩn cấp để đảm bảo an toàn.</p>
    `;

    if (lastCheckinInfo) {
      htmlBody += `
        <h3>Thông tin check-in cuối cùng:</h3>
        <ul>
          <li><strong>Thời gian:</strong> ${lastCheckinInfo.time}</li>
          <li><strong>Địa chỉ:</strong> ${lastCheckinInfo.address}</li>
          ${lastCheckinInfo.location ? `<li><strong>Vị trí:</strong> <a href="${lastCheckinInfo.location}">Xem trên bản đồ</a></li>` : ''}
        </ul>
      `;
    }

    htmlBody += `
      <hr>
      <p style="color: #666; font-size: 12px;">
        Email này được gửi tự động từ ứng dụng Safety Check-in.
      </p>
    `;

    await emailTransporter.sendMail({
      from: functions.config().email.user,
      to: contact.email,
      subject: subject,
      html: htmlBody,
    });

    console.log(`Đã gửi Email đến ${contact.email}`);
  } catch (error) {
    console.error(`Lỗi khi gửi Email đến ${contact.email}:`, error);
  }
}
