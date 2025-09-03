import express from "express";
import {
  registrarNivelPresion,
  obtenerHistorialPresion,
  obtenerHistorialPresionPaciente,
} from "../controllers/nivelPresionController.js";
import { authMiddleware } from "../middlewares/authMiddleware.js";

const router = express.Router();

router.post("/niveles-presion", authMiddleware, registrarNivelPresion);
router.get("/historial-presion", authMiddleware, obtenerHistorialPresion);
router.get(
  "/historial-presion/:patientId",
  authMiddleware,
  obtenerHistorialPresionPaciente
);

export default router;
