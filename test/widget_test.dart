// Widget test for the email list row.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:processity_mail/models/email.dart';
import 'package:processity_mail/ui/widgets/email_tile.dart';

void main() {
  testWidgets('EmailTile renders sender, subject, and preview', (tester) async {
    const email = EmailSummary(
      id: '1',
      threadId: 't',
      fromName: 'Sarah',
      fromEmail: 'sarah@example.com',
      to: 'me@example.com',
      subject: 'Project update',
      preview: 'Here is the latest update',
      date: null,
      unread: true,
      labels: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmailTile(email: email, onTap: () {}),
        ),
      ),
    );

    expect(find.text('Sarah'), findsOneWidget);
    expect(find.text('Project update'), findsOneWidget);
    expect(find.text('Here is the latest update'), findsOneWidget);
  });
}
