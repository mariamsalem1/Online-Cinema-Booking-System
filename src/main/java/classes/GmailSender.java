package classes;

import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;

public class GmailSender {

    private static final String EMAIL_FROM_ENV = "CINEMA_GMAIL_ADDRESS";
    private static final String EMAIL_PASSWORD_ENV = "CINEMA_GMAIL_APP_PASSWORD";

    public static void send(String to, String subject, String content) {
        String emailFrom = System.getenv(EMAIL_FROM_ENV);
        String appPassword = System.getenv(EMAIL_PASSWORD_ENV);
        if (emailFrom == null || emailFrom.isBlank()
                || appPassword == null || appPassword.isBlank()) {
            System.out.println("Confirmation email skipped: mail is not configured.");
            return;
        }

        // Configure Gmail SMTP settings
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.starttls.required", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        // Create a mail session with authentication
        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(emailFrom, appPassword);
            }
        });

        try {
            // Create the message
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(emailFrom));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setText(content); // Use setContent(...) if you want HTML

            // Send the message
            Transport.send(message);
            System.out.println("✅ Email sent to: " + to);

        } catch (MessagingException e) {
            System.out.println("Confirmation email could not be sent.");
        }
    }
}
