import express from "express";
import { createServer as createViteServer } from "vite";
import dotenv from "dotenv";

dotenv.config();

async function startServer() {
  const app = express();
  const PORT = 3000;

  app.use(express.json());

  // API Route for sending tracker number via SMS/WhatsApp
  app.post("/api/send-tracker", async (req, res) => {
    const { aadhaar } = req.body;

    if (!aadhaar || aadhaar.length !== 12) {
      return res.status(400).json({ error: "Invalid Aadhaar number" });
    }

    console.log(`[SMS Service] Sending tracker number for Aadhaar: ${aadhaar}`);

    // Real Twilio Integration (if keys provided)
    const accountSid = process.env.TWILIO_ACCOUNT_SID;
    const authToken = process.env.TWILIO_AUTH_TOKEN;
    const fromNumber = process.env.TWILIO_PHONE_NUMBER;

    if (accountSid && authToken && fromNumber) {
      try {
        // Dynamic import to avoid issues if twilio not installed yet
        const twilio = await import('twilio');
        const client = twilio.default(accountSid, authToken);
        
        // In a real scenario, we'd look up the phone number associated with the Aadhaar
        // For this demo, we'll assume a test number or use a placeholder
        const testToNumber = "+1234567890"; 
        
        await client.messages.create({
          body: `Soteria Arete: Your Claim Tracker Number is SA-882341. Use this with your Aadhaar to track your status.`,
          from: fromNumber,
          to: testToNumber
        });
        
        return res.json({ success: true, message: "Tracker number sent via SMS" });
      } catch (err) {
        console.error("Twilio Error:", err);
        return res.status(500).json({ error: "Failed to send SMS via Twilio" });
      }
    }

    // Fallback for demo/missing keys
    setTimeout(() => {
      res.json({ 
        success: true, 
        message: "Tracker number sent via SMS (Simulated)",
        trackerNumber: "SA-882341" 
      });
    }, 1000);
  });

  // Vite middleware for development
  if (process.env.NODE_ENV !== "production") {
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa",
    });
    app.use(vite.middlewares);
  } else {
    app.use(express.static("dist"));
    app.get("*", (req, res) => {
      res.sendFile("dist/index.html", { root: "." });
    });
  }

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`Server running on http://localhost:${PORT}`);
  });
}

startServer();
