import NivelPresion from "../models/NivelPresion.js";
import { pool } from "../db.js";

export const registrarNivelPresion = async (req, res) => {
  try {
    console.log("Headers:", req.headers); // Check if Authorization exists
    console.log("User object:", req.user); // Check what the middleware attached

    const { presion_sistolica, presion_diastolica } = req.body;
    const userId = req.user?.id; // The user ID from the decoded token

    if (!userId) {
      return res.status(401).json({ message: "No autenticado" });
    }

    // Verify the user exists
    const [userRows] = await pool.query(
      "SELECT Id_usuario FROM usuarios WHERE Id_usuario = ?",
      [userId]
    );

    if (!userRows.length) {
      return res.status(404).json({ message: "Usuario no encontrado" });
    }

    // Fetch patient data linked to the user
    const [pacienteRows] = await pool.query(
      "SELECT Id_paciente FROM paciente WHERE Id_usuario = ?",
      [userId]
    );

    if (!pacienteRows.length) {
      return res.status(404).json({ message: "Paciente no encontrado" });
    }

    const Id_paciente = pacienteRows[0].Id_paciente;

    await NivelPresion.registrar({
      Id_paciente,
      presion_sistolica,
      presion_diastolica,
    });

    res
      .status(201)
      .json({ message: "Nivel de presión registrado correctamente" });
  } catch (error) {
    console.error("Error al registrar nivel de presión:", error);
    res.status(500).json({ message: "Error del servidor" });
  }
};

export const obtenerHistorialPresion = async (req, res) => {
  try {
    const userId = req.user?.id;
    const userRole = req.user?.role;

    if (!userId || !userRole) {
      return res.status(401).json({ message: "No autenticado" });
    }

    if (userRole === "2") {
      // Paciente
      const [pacienteRows] = await pool.query(
        "SELECT Id_paciente FROM paciente WHERE Id_usuario = ?",
        [userId]
      );

      if (!pacienteRows.length) {
        return res.status(404).json({ message: "Paciente no encontrado" });
      }

      const Id_paciente = pacienteRows[0].Id_paciente;

      const [historial] = await pool.query(
        `SELECT presion_sistolica, presion_diastolica, hora_registro, fecha_registro
         FROM nivelesp
         WHERE Id_paciente = ?
         ORDER BY fecha_registro ASC, hora_registro ASC`,
        [Id_paciente]
      );

      return res.status(200).json(historial);
    }

    if (userRole === "3") {
      // Responsable
      const [rowsResponsable] = await pool.execute(
        "SELECT Id_responsable FROM responsable WHERE Id_usuario = ?",
        [userId]
      );

      if (!rowsResponsable.length) {
        return res.status(404).json({ message: "Responsable no encontrado." });
      }

      const Id_responsable = rowsResponsable[0].Id_responsable;

      const [pacientes] = await pool.query(
        "SELECT Id_paciente, nombres FROM paciente WHERE Id_responsable = ?",
        [Id_responsable]
      );

      if (!pacientes.length) {
        return res
          .status(403)
          .json({ message: "No tienes pacientes asignados" });
      }

      const historiales = [];

      for (const paciente of pacientes) {
        const [niveles] = await pool.query(
          `SELECT presion_sistolica, presion_diastolica, hora_registro, fecha_registro
           FROM nivelesp
           WHERE Id_paciente = ?
           ORDER BY fecha_registro ASC, hora_registro ASC`,
          [paciente.Id_paciente]
        );

        historiales.push({
          paciente: paciente.nombres,
          Id_paciente: paciente.Id_paciente,
          historial: niveles,
        });
      }

      return res.status(200).json(historiales);
    }

    if (userRole === "4") {
      // Doctor
      const [rowsMedico] = await pool.execute(
        "SELECT Id_medico FROM medico WHERE Id_usuario = ?",
        [userId]
      );

      if (!rowsMedico.length) {
        return res.status(404).json({ message: "Médico no encontrado." });
      }

      const Id_medico = rowsMedico[0].Id_medico;

      const [pacientes] = await pool.query(
        "SELECT Id_paciente, nombres FROM paciente WHERE Id_medico = ?",
        [Id_medico]
      );

      if (!pacientes.length) {
        return res
          .status(403)
          .json({ message: "No tienes pacientes asignados" });
      }

      const historiales = [];

      for (const paciente of pacientes) {
        const [niveles] = await pool.query(
          `SELECT presion_sistolica, presion_diastolica, hora_registro, fecha_registro
           FROM nivelesp
           WHERE Id_paciente = ?
           ORDER BY fecha_registro ASC, hora_registro ASC`,
          [paciente.Id_paciente]
        );

        historiales.push({
          paciente: paciente.nombres,
          Id_paciente: paciente.Id_paciente,
          historial: niveles,
        });
      }

      return res.status(200).json(historiales);
    }

    return res.status(403).json({ message: "Rol no autorizado" });
  } catch (error) {
    console.error("Error al obtener historial de presión:", error);
    return res.status(500).json({ message: "Error del servidor" });
  }
};


export const obtenerHistorialPresionPaciente = async (req, res) => {
  try {
    const { patientId } = req.params;
    const userId = req.user?.id;
    const userRole = req.user?.role;

    if (!userId || !userRole) {
      return res.status(401).json({ message: "No autenticado" });
    }

    // Verify access
    if (userRole === "4") {
      // Doctor
      const [hasAccess] = await pool.query(
        `SELECT 1 FROM paciente p
         JOIN medico m ON p.Id_medico = m.Id_medico
         WHERE m.Id_usuario = ? AND p.Id_paciente = ?`,
        [userId, patientId]
      );

      if (!hasAccess.length) {
        return res
          .status(403)
          .json({ message: "No tienes acceso a este paciente" });
      }
    } else if (userRole === "3") {
      // Responsable
      const [hasAccess] = await pool.query(
        `SELECT 1 FROM paciente p
         JOIN responsable r ON p.Id_responsable = r.Id_responsable
         WHERE r.Id_usuario = ? AND p.Id_paciente = ?`,
        [userId, patientId]
      );

      if (!hasAccess.length) {
        return res
          .status(403)
          .json({ message: "No tienes acceso a este paciente" });
      }
    } else if (userRole === "2") {
      // Patient
      const [isOwnData] = await pool.query(
        `SELECT 1 FROM paciente WHERE Id_usuario = ? AND Id_paciente = ?`,
        [userId, patientId]
      );

      if (!isOwnData.length) {
        return res.status(403).json({ message: "No autorizado" });
      }
    } else {
      return res.status(403).json({ message: "Rol no autorizado" });
    }

    // Get blood pressure history
    const [historial] = await pool.query(
      `SELECT presion_sistolica, presion_diastolica, hora_registro, fecha_registro
       FROM nivelesp
       WHERE Id_paciente = ?
       ORDER BY fecha_registro DESC, hora_registro DESC`,
      [patientId]
    );

    return res.status(200).json(historial);
  } catch (error) {
    console.error("Error al obtener historial de presión del paciente:", error);
    return res.status(500).json({ message: "Error del servidor" });
  }
};