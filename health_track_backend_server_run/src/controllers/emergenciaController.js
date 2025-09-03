import Emergencia from "../models/Emergencia.js";
import { pool } from "../db.js";

export const registrarEmergencia = async (req, res) => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      return res.status(401).json({ message: "No autenticado" });
    }

    // Obtener el paciente vinculado al usuario
    const [pacienteRows] = await pool.query(
      "SELECT Id_paciente, Id_medico, Id_responsable FROM paciente WHERE Id_usuario = ?",
      [userId]
    );

    if (pacienteRows.length === 0) {
      return res.status(404).json({ message: "Paciente no encontrado" });
    }

    const { Id_paciente, Id_medico, Id_responsable } = pacienteRows[0];

    const cont_emergencia =
      "¡Emergencia! El paciente ha solicitado ayuda inmediata.";

    const idEmergencia = await Emergencia.registrar({
      Id_medico,
      Id_paciente,
      Id_responsable,
      cont_emergencia,
    });

    res.status(201).json({
      message: "Emergencia registrada y notificación enviada",
      idEmergencia,
    });
  } catch (error) {
    console.error("Error al registrar emergencia:", error);
    res.status(500).json({ message: "Error del servidor" });
  }
};
