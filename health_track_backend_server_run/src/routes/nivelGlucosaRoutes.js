import express from "express";
import {
  registrarNivelGlucosa,
  obtenerHistorialGlucosa,
  obtenerHistorialGlucosaPaciente, // Add this new function
} from "../controllers/nivelGlucosaController.js";
import { authMiddleware } from "../middlewares/authMiddleware.js";

const router = express.Router();

router.post("/niveles-glucosa", authMiddleware, registrarNivelGlucosa);
router.get("/historial-glucosa", authMiddleware, obtenerHistorialGlucosa);
// Add this new route for patient-specific data
router.get(
  "/historial-glucosa/:patientId",
  authMiddleware,
  obtenerHistorialGlucosaPaciente
);

export default router;
