package com.finz.identity.internal;

import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

@Component
class VerificationMail {
    private final JavaMailSender sender;
    private final AuthProperties properties;
    VerificationMail(JavaMailSender sender, AuthProperties properties) { this.sender=sender; this.properties=properties; }
    void send(String email, String token) {
        var message=new SimpleMailMessage();
        message.setFrom(properties.mailFrom()); message.setTo(email);
        message.setSubject("FinZ — verify your email");
        message.setText("Your one-time FinZ verification token:\n"+token+"\nExpires in "+properties.verificationTtl().toMinutes()+" minutes. Enter it in the FinZ app. If you did not request this, ignore this email.");
        sender.send(message);
    }
    void sendReset(String email, String token, java.time.Duration ttl) {
        var message=new SimpleMailMessage();
        message.setFrom(properties.mailFrom());message.setTo(email);
        message.setSubject("FinZ — reset your password");
        message.setText("Your one-time FinZ password reset token:\n"+token+"\nExpires in "+ttl.toMinutes()+" minutes. Enter it in the FinZ app. If you did not request this, ignore this email.");
        sender.send(message);
    }
}
