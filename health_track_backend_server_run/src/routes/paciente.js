import express from "express";
import {
  registrarPaciente,
  obtenerPerfilPaciente,
  getProfile,
  actualizarPerfil,
} from "../controllers/pacienteController.js";

import { authMiddleware } from "../middlewares/authMiddleware.js"; 

const router = express.Router();

router.post("/registrar", registrarPaciente);
router.get("/perfil", authMiddleware, getProfile);
router.put("/editPerfil", authMiddleware, actualizarPerfil);


export default router;
