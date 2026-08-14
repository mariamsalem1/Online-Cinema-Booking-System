package classes;

import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;

public class GmailSender {

    private static final String EMAIL_FROM = "farouktamer80@gmail.com";
    private static final String EMAIL_PASSWORD = "qdwl fimn snyw amrd"; // App-specific password

    public static void send(String to, String subject, String content) {
        // Configure Gmail SMTP settings
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        // Create a mail session with authentication
        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_FROM, EMAIL_PASSWORD);
            }
        });

        try {
            // Create the message
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_FROM));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setText(content); // Use setContent(...) if you want HTML

            // Send the message
            Transport.send(message);
            System.out.println("✅ Email sent to: " + to);

        } catch (MessagingException e) {
            System.out.println("Email sending failed: " + e.getMessage());
        }
    }
}
