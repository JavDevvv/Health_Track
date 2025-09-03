import "dotenv/config";
import express from "express";
import authRouter from "./routes/auth.js"; // or "./routes/Auth.js" depending on your filename
import pacienteRoutes from "./routes/paciente.js";
import responsableRoutes from "./routes/responsable.js";
import nivelPresionRoutes from "./routes/nivelPresionRoutes.js";
import nivelGlucosaRoutes from "./routes/nivelGlucosaRoutes.js";
import mensajeRoutes from "./routes/mensajeRoutes.js";
import medicoRoutes from "./routes/medicoRoutes.js";
import consultaRoutes from "./routes/consulta.js";
import medicoDocs from "./routes/medicoDocs.js";
import notificacionesRoutes from "./routes/notificaciones.js"; // importa la ruta
import emergenciaRoutes from "./routes/emergenciaRoutes.js";
import cors from "cors";

const app = express();

app.use(cors());
app.use(express.json());

// Use either /api/auth or /api/usuarios, but be consistent
app.use("/api/auth", authRouter);
app.use("/api/responsable", responsableRoutes);
app.use("/api/paciente", pacienteRoutes);
app.use("/api/nivelesP", nivelPresionRoutes);
app.use("/api/nivelesG", nivelGlucosaRoutes);
app.use("/api/mensajes", mensajeRoutes);
app.use("/api/medico", medicoRoutes);
app.use("/api/consultas", consultaRoutes);
app.use("/api/medico", medicoDocs);
app.use("/api/notificaciones", notificacionesRoutes);  
app.use("/api/emergencia", emergenciaRoutes);


app.use((req, res) => {
  res.status(404).json({
    message: "Endpoint not found",
  });
});

export default app;
