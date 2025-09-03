import express from "express";
import {
  agendarConsulta,
  obtenerConsultasDePaciente,
  obtenerConsultasDeMedico,
} from "../controllers/consultaController.js";

const router = express.Router();

// Rutas
router.post("/agendar", agendarConsulta);
router.get("/paciente/:id", obtenerConsultasDePaciente);
router.get("/medico/:id", obtenerConsultasDeMedico);

export default router;
