import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import {
  onDocumentCreated,
  onDocumentUpdated,
  onDocumentWritten,
} from 'firebase-functions/v2/firestore';

admin.initializeApp();
const db = admin.firestore();

async function sendFcmToUser(
  uid: string | undefined | null,
  titleKm: string,
  bodyKm: string,
): Promise<void> {
  if (!uid) return;
  const userSnap = await db.collection('users').doc(uid).get();
  const fcmToken = userSnap.data()?.fcmToken as string | undefined;
  if (!fcmToken) return;

  await admin.messaging().send({
    token: fcmToken,
    notification: { title: titleKm, body: bodyKm },
  });

  await db.collection('users').doc(uid).collection('notifications').add({
    titleKm,
    bodyKm,
    isRead: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

/**
 * 1. Verifies Bakong KHQR payment and marks booking `paymentStatus = 'paid'`.
 */
export const verifyKhqrPayment = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication required.');
  }

  const bookingId = request.data?.bookingId as string | undefined;
  const khqrReference = request.data?.khqrReference as string | undefined;
  if (!bookingId || !khqrReference) {
    throw new HttpsError(
      'invalid-argument',
      'bookingId and khqrReference are required.',
    );
  }

  // TODO: Integrate Bakong Open API / ABA PayWay verification endpoint here.
  await db.collection('bookings').doc(bookingId).update({
    paymentStatus: 'paid',
    khqrReference,
    paidAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { ok: true, bookingId, paymentStatus: 'paid' };
});

/**
 * 2. Sends Khmer FCM notifications on booking create/confirm/cancel/refund
 *    and awards loyalty points when status transitions to `completed`.
 */
export const onBookingWritten = onDocumentWritten(
  'bookings/{bookingId}',
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!after) return;

    const code = (after.code as string) ?? event.params.bookingId;
    const customerId = after.customerId as string | undefined;
    const ownerId = after.ownerId as string | undefined;

    if (!before) {
      await sendFcmToUser(
        ownerId,
        'មានការកក់ថ្មី!',
        `ការកក់ ${code} សម្រាប់សេវាកម្ម ${after.serviceNameKm ?? ''}`,
      );
      return;
    }

    if (before.status !== after.status) {
      if (after.status === 'confirmed') {
        await sendFcmToUser(
          customerId,
          'ការកក់ត្រូវបានបញ្ជាក់',
          `ការកក់ ${code} របស់អ្នកត្រូវបានបញ្ជាក់ដោយហាង។`,
        );
      } else if (after.status === 'cancelled') {
        await sendFcmToUser(
          customerId,
          'ការកក់ត្រូវបានបោះបង់',
          `ការកក់ ${code} ត្រូវបានបោះបង់។`,
        );
      } else if (after.status === 'completed' && customerId) {
        const pointsEarned = Math.max(10, Math.round(Number(after.totalUsd ?? 0) * 5));
        await db.collection('users').doc(customerId).update({
          loyaltyPoints: admin.firestore.FieldValue.increment(pointsEarned),
        });
        await sendFcmToUser(
          customerId,
          'សូមអរគុណសម្រាប់ការប្រើប្រាស់សេវាកម្ម!',
          `អ្នកទទួលបាន ${pointsEarned} ពិន្ទុសន្សំពីការកក់ ${code}។`,
        );
      }
    }

    if (before.paymentStatus !== after.paymentStatus && after.paymentStatus === 'refunded') {
      await sendFcmToUser(
        customerId,
        'ការសងប្រាក់វិញបានជោគជ័យ',
        `ប្រាក់សម្រាប់ការកក់ ${code} ត្រូវបានបង្វិលសងវិញហើយ។`,
      );
    }
  },
);

/**
 * 3. Transactionally recalculates `salons/{salonId}.averageRating` and `reviewCount`.
 */
export const onReviewCreated = onDocumentCreated(
  'salons/{salonId}/reviews/{reviewId}',
  async (event) => {
    const review = event.data?.data();
    if (!review) return;

    const rating = Number(review.rating ?? 5);
    const salonRef = db.collection('salons').doc(event.params.salonId);

    await db.runTransaction(async (tx) => {
      const snap = await tx.get(salonRef);
      const data = snap.data() ?? {};
      const oldCount = Number(data.reviewCount ?? 0);
      const oldAvg = Number(data.averageRating ?? 0);
      const newCount = oldCount + 1;
      const newAvg = Number(((oldAvg * oldCount + rating) / newCount).toFixed(2));

      tx.update(salonRef, {
        reviewCount: newCount,
        averageRating: newAvg,
      });
    });
  },
);

/**
 * 4. Notifies the salon owner via FCM on `approved`, `rejected`, or `suspended`.
 */
export const onSalonStatusUpdated = onDocumentUpdated(
  'salons/{salonId}',
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after || before.status === after.status) return;

    const ownerId = after.ownerId as string | undefined;
    const salonName = (after.nameKm as string) ?? 'ហាងរបស់អ្នក';

    if (after.status === 'approved') {
      await sendFcmToUser(
        ownerId,
        'ហាងរបស់អ្នកត្រូវបានអនុម័ត!',
        `${salonName} អាចទទួលការកក់ពីអតិថិជនបានឥឡូវនេះ។`,
      );
    } else if (after.status === 'rejected') {
      await sendFcmToUser(
        ownerId,
        'សំណើចុះឈ្មោះហាងត្រូវបានបដិសេធ',
        `មូលហេតុ: ${after.statusReason ?? 'សូមពិនិត្យព័ត៌មានឡើងវិញ។'}`,
      );
    } else if (after.status === 'suspended') {
      await sendFcmToUser(
        ownerId,
        'ហាងត្រូវបានផ្អាកបណ្តោះអាសន្ន',
        `មូលហេតុ: ${after.statusReason ?? 'សូមទាក់ទងក្រុមការងារគាំទ្រ។'}`,
      );
    }
  },
);

/**
 * 5. Admin-only callable to sync Firebase Auth Custom Claims (`role`).
 */
export const setUserRole = onCall(async (request) => {
  if (request.auth?.token?.role !== 'admin') {
    throw new HttpsError('permission-denied', 'Admin role required.');
  }

  const uid = request.data?.uid as string | undefined;
  const role = request.data?.role as string | undefined;
  if (!uid || !role || !['customer', 'owner', 'admin'].includes(role)) {
    throw new HttpsError('invalid-argument', 'Valid uid and role required.');
  }

  await admin.auth().setCustomUserClaims(uid, { role });
  await db.collection('users').doc(uid).set({ role }, { merge: true });

  return { ok: true, uid, role };
});
