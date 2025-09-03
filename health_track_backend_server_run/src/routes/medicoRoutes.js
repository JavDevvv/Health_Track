import express from "express";
import {
  registrarMedico,
  obtenerPerfilMedico,
  obtenerMedicoPorPaciente,
  obtenerPacientesAsignados,
  obtenerInfoPaciente,
  actualizarPerfilMedico,
  asignarMedicoAPaciente,
} from "../controllers/medicoController.js";
import { authMiddleware } from "../middlewares/authMiddleware.js";

const router = express.Router();

router.post("/registrar-medico", registrarMedico);
router.get("/perfil", authMiddleware, obtenerPerfilMedico);
router.get("/medico-por-paciente", authMiddleware, obtenerMedicoPorPaciente);
router.get("/pacientes", authMiddleware, obtenerPacientesAsignados);
router.get("/paciente/:id_paciente", authMiddleware, obtenerInfoPaciente);
router.put("/perfil", authMiddleware, actualizarPerfilMedico);
router.post("/asignar-medico", authMiddleware, asignarMedicoAPaciente);

export default router;
