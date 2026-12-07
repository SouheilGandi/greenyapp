import dotenv from "dotenv";
dotenv.config({ override: true });

import mongoose from "mongoose";
import express from "express";
import cors from "cors";

import authRoutes from "#routes/auth/auth_routes.js";
import monitoringRoutes from "#routes/monitoring/monitoring_routes.js";
import roomRoutes from "#routes/room/room_routes.js";
import alertRoutes from "#routes/alerts/alert_routes.js";
import thresholdRoutes from "#routes/threshold/threshold_routes.js";
import actionRoutes from "#routes/actions/action_routes.js";
import diseaseRoutes from "#routes/disease/disease_routes.js";
import { startAllRealtimeAlertListeners } from "#services/alerts/alert_realtime.js";

const PORT = process.env.PORT || 3000;
const app = express();

app.use(cors());
app.use(express.json());

//Public
app.use("/api/auth", authRoutes);

//Private
app.use("/api/monitoring", monitoringRoutes);
app.use("/api/rooms", roomRoutes);
app.use("/api/alerts", alertRoutes);
app.use("/api/thresholds", thresholdRoutes);
app.use("/api/actions", actionRoutes);
app.use("/api/green-ai", diseaseRoutes);

mongoose
  .connect(process.env.MONGO_URI)
  .then(async () => {
    console.log("✅ Connected to MongoDB Atlas");
    //startAlertScanning();
    //console.log("✅ Alert scanning service started");

    //Start RTDB realtime alerts listeners
    await startAllRealtimeAlertListeners();
    app.listen(PORT, "0.0.0.0", () => {
      console.log(`🚀 Server is running on port ${PORT}`);
    });
  })
  .catch((err) => {
    console.error("❌ MongoDB Atlas connection error:", err.message);
  });
