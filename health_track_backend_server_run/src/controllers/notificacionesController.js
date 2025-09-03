import { guardarNotificacion } from "../models/Notificacion.js";
import { pool } from "../db.js";


export const registrarNotificacion = async (req, res) => {
  try {
    const { Id_medico, Id_paciente, cont_notificacion } = req.body;

    if (!Id_medico || !Id_paciente || !cont_notificacion) {
      return res.status(400).json({ message: "Campos obligatorios faltantes" });
    }

    const fechaActual = new Date();
    const hora = fechaActual.toTimeString().split(" ")[0];
    const fecha = fechaActual.toISOString().split("T")[0];

    await guardarNotificacion({
      Id_medico,
      Id_paciente,
      cont_notificacion,
      hora,
      fecha,
    });

    res.status(201).json({ message: "Notificación registrada correctamente." });
  } catch (error) {
    console.error("Error al registrar notificación:", error);
    res.status(500).json({ message: "Error del servidor." });
  }
};

export const obtenerNotificacionesPorMedico = async (req, res) => {
  try {
    const { idMedico } = req.query;
    if (!idMedico) {
      return res.status(400).json({ message: "Id_medico es requerido" });
    }

    // Query notifications for this doctor, order by most recent
    const [rows] = await pool.execute(
      `SELECT cont_notificacion as mensaje, fecha, hora
       FROM notificaciones
       WHERE Id_medico = ?
       ORDER BY fecha DESC, hora DESC
       LIMIT 20`,
      [idMedico]
    );

    res.json(rows);
  } catch (error) {
    console.error("Error fetching notifications:", error);
    res.status(500).json({ message: "Error del servidor." });
  }
};