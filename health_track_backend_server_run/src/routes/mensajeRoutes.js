import express from "express";
import {
  enviarMensaje,
  obtenerMensajes,
} from "../controllers/mensajeController.js";
import { authMiddleware } from "../middlewares/authMiddleware.js"; 

const router = express.Router();

router.post("/mensajes",authMiddleware, enviarMensaje); // enviar mensaje
router.get("/mensajes",authMiddleware, obtenerMensajes); // obtener historial

export default router;
