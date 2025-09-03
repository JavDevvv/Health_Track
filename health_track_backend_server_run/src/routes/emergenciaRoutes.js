import express from "express";
import { authMiddleware } from "../middlewares/authMiddleware.js";
import { registrarEmergencia } from "../controllers/emergenciaController.js";

const router = express.Router();

router.post("/emergencia", authMiddleware, registrarEmergencia);

export default router;
