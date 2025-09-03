// src/routes/medicoRoutes.js
import express from "express";
import { subirDocumentos } from "../controllers/medicoDocs.js";

const router = express.Router();

// Ruta para subir cédula y CURP del médico
router.post("/documentos", subirDocumentos);

export default router;
