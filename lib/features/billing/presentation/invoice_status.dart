import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';

String invoiceStatusLabel(String state) => switch (state) {
  'Issued' => 'Emitida',
  'Paid' => 'Pagada',
  'InDebt' => 'En deuda',
  'PendingVerification' => 'Pendiente de verificación',
  'Cancelled' => 'Anulada',
  'NotDelivered' => 'No entregada',
  'Confirmed' => 'Confirmado',
  'Registered' => 'Registrado',
  'Rejected' => 'Rechazado',
  _ => state,
};

StandardStatusTone invoiceStatusTone(String state) => switch (state) {
  'Paid' || 'Confirmed' => StandardStatusTone.success,
  'InDebt' || 'PendingVerification' => StandardStatusTone.warning,
  'Cancelled' || 'NotDelivered' || 'Rejected' => StandardStatusTone.danger,
  _ => StandardStatusTone.neutral,
};
