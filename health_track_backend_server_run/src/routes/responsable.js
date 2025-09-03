// src/routes/responsable.js
import express from "express";
import {
  registrarResponsable,
  asignarResponsableAPaciente,
  obtenerPerfilResponsable,
  editarResponsable,
  obtenerPacienteAsignado,
} from "../controllers/responsableController.js";
import { authMiddleware } from "../middlewares/authMiddleware.js";

const router = express.Router();

router.post("/registrar", registrarResponsable);
router.post(
  "/registrar-responsable",
  authMiddleware,
  asignarResponsableAPaciente
);

router.get("/perfil", authMiddleware, obtenerPerfilResponsable);
router.put("/editar", authMiddleware, editarResponsable);
router.get("/paciente-asignado", authMiddleware, obtenerPacienteAsignado);
export default router;
