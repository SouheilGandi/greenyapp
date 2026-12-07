import nodemailer from "nodemailer";

/**
 * Create a reusable email transporter
 */
function createTransporter() {
  return nodemailer.createTransport({
    host: process.env.SMTP_HOST,
    port: parseInt(process.env.SMTP_PORT),
    auth: {
      user: process.env.SMTP_USER,
      pass: process.env.SMTP_PASSWORD,
    },
  });
}

/**
 * Send welcome email to newly created user
 * @param {string} userEmail - User's email address
 * @param {string} userName - User's first name (optional)
 */
export async function sendWelcomeEmail(userEmail, userName) {
  const transporter = createTransporter();

  const displayName = userName || "there";

  // TODO: Update these with real contact information
  const SUPPORT_EMAIL = "support@greenyapp.com";
  const SUPPORT_PHONE = "+216 20 123 456";

  await transporter.sendMail({
    from: `"Greeny App" <${process.env.SMTP_USER}>`,
    to: userEmail,
    subject: "Welcome to GreenyApp - Account Created",
    html: `
    <!doctype html>
    <html>
      <head>
        <style>
          body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
          }
          .header {
            background: linear-gradient(135deg, #4CAF50 0%, #45a049 100%);
            color: white;
            padding: 30px;
            text-align: center;
            border-radius: 10px 10px 0 0;
          }
          .content {
            background: #f9f9f9;
            padding: 30px;
            border-radius: 0 0 10px 10px;
          }
          .contact-box {
            background: white;
            border-left: 4px solid #4CAF50;
            padding: 20px;
            margin: 20px 0;
            border-radius: 5px;
          }
          .contact-item {
            margin: 10px 0;
            font-size: 16px;
          }
          .icon {
            display: inline-block;
            width: 20px;
            margin-right: 10px;
          }
          .footer {
            text-align: center;
            margin-top: 30px;
            color: #666;
            font-size: 14px;
          }
        </style>
      </head>
      <body>
        <div class="header">
          <h1 style="margin: 0;">🌱 Welcome to GreenyApp!</h1>
        </div>
        
        <div class="content">
          <p style="font-size: 16px;">Hello <strong>${displayName}</strong>,</p>
          
          <p>Your GreenyApp account has been successfully created by our admin team.</p>
          
          <p>To get started with your account, please contact us to receive your password:</p>
          
          <div class="contact-box">
            <div class="contact-item">
              <span class="icon">📧</span>
              <strong>Email:</strong> <a href="mailto:${SUPPORT_EMAIL}">${SUPPORT_EMAIL}</a>
            </div>
            <div class="contact-item">
              <span class="icon">📞</span>
              <strong>Phone:</strong> <a href="tel:${SUPPORT_PHONE.replace(/\s/g, '')}">${SUPPORT_PHONE}</a>
            </div>
          </div>
          
          <p>Once you receive your password, you can log in to the GreenyApp mobile application and start managing your smart farming environment.</p>
          
          <p style="margin-top: 30px;">Best regards,<br><strong>The GreenyApp Team</strong></p>
        </div>
        
        <div class="footer">
          <p>This is an automated message. Please do not reply to this email.</p>
        </div>
      </body>
    </html>
    `,
  });

  return true;
}

/**
 * Send password reset OTP email
 * @param {string} userEmail - User's email address
 * @param {string} userName - User's first name (optional)
 * @param {string} otpCode - 6-digit OTP code
 */
export async function sendPasswordResetOTP(userEmail, userName, otpCode) {
  const transporter = createTransporter();

  const displayName = userName || "there";

  await transporter.sendMail({
    from: `"Greeny App" <${process.env.SMTP_USER}>`,
    to: userEmail,
    subject: "Your GreenyApp Password Reset Code",
    html: `
    <!doctype html>
    <html>
      <head>
        <style>
          body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
          }
          .header {
            background: linear-gradient(135deg, #4CAF50 0%, #45a049 100%);
            color: white;
            padding: 30px;
            text-align: center;
            border-radius: 10px 10px 0 0;
          }
          .content {
            background: #f9f9f9;
            padding: 30px;
            border-radius: 0 0 10px 10px;
          }
          .otp-box {
            background: white;
            border: 3px solid #4CAF50;
            padding: 30px;
            margin: 30px 0;
            border-radius: 10px;
            text-align: center;
          }
          .otp-code {
            font-size: 48px;
            font-weight: bold;
            color: #4CAF50;
            letter-spacing: 8px;
            font-family: 'Courier New', monospace;
          }
          .warning-box {
            background: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px;
            margin: 20px 0;
            border-radius: 5px;
          }
          .footer {
            text-align: center;
            margin-top: 30px;
            color: #666;
            font-size: 14px;
          }
        </style>
      </head>
      <body>
        <div class="header">
          <h1 style="margin: 0;">🔐 Password Reset Request</h1>
        </div>
        
        <div class="content">
          <p style="font-size: 16px;">Hello <strong>${displayName}</strong>,</p>
          
          <p>You requested to reset your password. Use the verification code below:</p>
          
          <div class="otp-box">
            <div class="otp-code">${otpCode}</div>
            <p style="margin: 10px 0 0 0; color: #666; font-size: 14px;">Enter this code in the app</p>
          </div>
          
          <div class="warning-box">
            <strong>⚠️ Important:</strong>
            <ul style="margin: 5px 0; padding-left: 20px;">
              <li>This code will expire in <strong>5 minutes</strong></li>
              <li>Don't share this code with anyone</li>
              <li>If you didn't request this, ignore this email</li>
            </ul>
          </div>
          
          <p style="margin-top: 30px;">Best regards,<br><strong>The GreenyApp Team</strong></p>
        </div>
        
        <div class="footer">
          <p>This is an automated message. Please do not reply to this email.</p>
        </div>
      </body>
    </html>
    `,
  });

  return true;
}

