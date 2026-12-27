import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/features/tickets/domain/models/ticket_models.dart';

void main() {
  test('parses nested event object and prefers qr_payload over ticket_code', () {
    final ticket = EventTicket.fromJson({
      'id': 't1',
      'event_id': 'ev-1',
      'ticket_code': 'PAR-AB23CD',
      'qr_payload': 'v1.payload.sig',
      'status': 'checked_in',
      'checked_in_at': '2026-12-28T02:30:00Z',
      'event': {
        'title': 'DET Symposium 2026',
        'event_date': '2026-12-28',
        'start_time': '09:00',
        'end_time': '17:00',
        'venue': 'KLCC',
      },
      'group': {'name': 'VIP'},
    });

    expect(ticket.eventTitle, 'DET Symposium 2026');
    expect(ticket.venue, 'KLCC');
    expect(ticket.groupName, 'VIP');
    expect(ticket.isCheckedIn, isTrue);
    expect(ticket.qrData, 'v1.payload.sig');
  });

  test('falls back to ticket_code when qr_payload is absent and reads flat fields', () {
    final ticket = EventTicket.fromJson({
      'id': 't2',
      'event_title': 'ILCKL Workshop',
      'event_date': '2027-01-10',
      'venue': 'Gombak Hall',
      'ticket_code': 'PAR-XY78ZW',
      'status': 'registered',
    });

    expect(ticket.eventTitle, 'ILCKL Workshop');
    expect(ticket.venue, 'Gombak Hall');
    expect(ticket.isCheckedIn, isFalse);
    expect(ticket.qrData, 'PAR-XY78ZW');
  });
}
