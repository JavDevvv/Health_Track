import express from "express";
import {
  registrarNotificacion,
  obtenerNotificacionesPorMedico,
} from "../controllers/notificacionesController.js";

const router = express.Router();

router.post("/notificaciones", registrarNotificacion);
router.get("/notificaciones", obtenerNotificacionesPorMedico);

export default router;
