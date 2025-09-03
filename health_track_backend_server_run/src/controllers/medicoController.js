import {
  crearMedico,
  obtenerIdUsuarioPorCorreo,
  actualizarRolUsuarioAMedico,
  obtenerMedicoPorIdUsuario,
} from "../models/Medico.js";
import { pool } from "../db.js";

export const registrarMedico = async (req, res) => {
  try {
    const { correo, nombres, apellidoP, apellidoM, telefono } = req.body;

    if (!correo || !nombres || !apellidoP) {
      return res.status(400).json({
        message: "Faltan campos obligatorios: correo, nombres o apellidoP.",
      });
    }

    const id_usuario = await obtenerIdUsuarioPorCorreo(correo);
    if (!id_usuario) {
      return res.status(404).json({
        message: "No se encontró un usuario con ese correo.",
      });
    }

    // Cambiar el rol a 4 (médico)
    await actualizarRolUsuarioAMedico(id_usuario);

    const nuevoMedico = await crearMedico({
      id_usuario,
      nombres,
      apellidoP,
      apellidoM,
      telefono,
    });

    res.status(201).json({
      message: "Médico registrado exitosamente.",
      medico: nuevoMedico,
    });
  } catch (error) {
    console.error("Error al registrar médico:", error);
    res
      .status(500)
      .json({ message: "Error del servidor al registrar médico." });
  }
};

export const actualizarPerfilMedico = async (req, res) => {
  try {
    const Id_usuario = req.user.id;
    const { nombres, apellidoP, apellidoM, telefono, cedula, curp } = req.body;

    // Get medico ID
    const [medicoRows] = await pool.query(
      "SELECT Id_medico FROM medico WHERE Id_usuario = ?",
      [Id_usuario]
    );
    if (!medicoRows.length) {
      return res.status(404).json({ message: "Médico no encontrado." });
    }
    const Id_medico = medicoRows[0].Id_medico;

    // Update medico table
    await pool.query(
      `UPDATE medico
       SET nombres = ?, apellidoP = ?, apellidoM = ?, telefono = ?
       WHERE Id_usuario = ?`,
      [nombres, apellidoP, apellidoM, telefono, Id_usuario]
    );

    // Update or insert documentos
    const [docRows] = await pool.query(
      "SELECT 1 FROM documentos WHERE Id_medico = ?",
      [Id_medico]
    );
    if (docRows.length) {
      await pool.query(
        `UPDATE documentos SET cedula = ?, curp = ? WHERE Id_medico = ?`,
        [cedula, curp, Id_medico]
      );
    } else {
      await pool.query(
        `INSERT INTO documentos (Id_medico, cedula, curp) VALUES (?, ?, ?)`,
        [Id_medico, cedula, curp]
      );
    }

    res.json({ message: "Perfil actualizado correctamente" });
  } catch (error) {
    console.error("Error al actualizar el perfil del médico:", error);
    res.status(500).json({ message: "Error al actualizar el perfil" });
  }
};

export const obtenerPerfilMedico = async (req, res) => {
  try {
    const Id_usuario = req.user.id;

    const [rows] = await pool.query(
      `SELECT 
        m.Id_medico,
        m.Id_usuario,
        m.nombres,
        m.apellidoP,
        m.apellidoM,
        m.telefono,
        u.correo,
        d.cedula,
        d.curp
       FROM medico m
       JOIN usuarios u ON m.Id_usuario = u.Id_usuario
       LEFT JOIN documentos d ON m.Id_medico = d.Id_medico
       WHERE m.Id_usuario = ?`,
      [Id_usuario]
    );

    if (rows.length === 0) {
      return res.status(404).json({ message: "Médico no encontrado." });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error("Error al obtener el perfil del médico:", error);
    res.status(500).json({ message: "Error al obtener el perfil del médico." });
  }
};

export const obtenerMedicoPorPaciente = async (req, res) => {
  try {
    const Id_usuario = req.user.id; // from patient token

    // Get the patient row by user ID to find linked doctor
    const [pacienteRows] = await pool.query(
      "SELECT Id_medico FROM paciente WHERE Id_usuario = ? LIMIT 1",
      [Id_usuario]
    );

    if (pacienteRows.length === 0 || !pacienteRows[0].Id_medico) {
      return res
        .status(404)
        .json({ message: "Paciente o médico no encontrado." });
    }

    const Id_medico = pacienteRows[0].Id_medico;

    // Get doctor info
    const [medicoRows] = await pool.query(
      "SELECT Id_medico, nombres, apellidoP, apellidoM, telefono FROM medico WHERE Id_medico = ?",
      [Id_medico]
    );

    if (medicoRows.length === 0) {
      return res.status(404).json({ message: "Médico no encontrado." });
    }

    const medico = medicoRows[0];

    res.json(medico);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error en el servidor" });
  }
};

// Get all patients assigned to a doctor
export const obtenerPacientesAsignados = async (req, res) => {
  try {
    const Id_usuario = req.user.id; // Doctor's user ID from token

    // 1. Get doctor's ID from medico table
    const [doctorRows] = await pool.query(
      "SELECT Id_medico FROM medico WHERE Id_usuario = ?",
      [Id_usuario]
    );

    if (!doctorRows.length) {
      return res.status(404).json({ message: "Médico no encontrado." });
    }

    const Id_medico = doctorRows[0].Id_medico;

    // 2. Get all patients assigned to this doctor
    const [pacientes] = await pool.query(
      `SELECT 
        p.Id_paciente,
        p.nombres,
        p.apellidoP,
        p.apellidoM,
        p.telefono, 
        p.sexo,
        u.correo
      FROM paciente p
      JOIN usuarios u ON p.Id_usuario = u.Id_usuario
      WHERE p.Id_medico = ?`,
      [Id_medico]
    );

    res.json(pacientes);
  } catch (error) {
    console.error("Error obteniendo pacientes asignados:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};

// Get detailed info for a specific patient
export const obtenerInfoPaciente = async (req, res) => {
  try {
    const { id_paciente } = req.params;

    const [paciente] = await pool.query(
      `SELECT 
        p.Id_paciente,
        p.nombres,
        p.apellidoP,
        p.apellidoM,
        p.telefono, 
        p.sexo,
        p.curp, 
        u.correo
      FROM paciente p
      JOIN usuarios u ON p.Id_usuario = u.Id_usuario
      WHERE p.Id_paciente = ?`,
      [id_paciente]
    );

    if (!paciente.length) {
      return res.status(404).json({ message: "Paciente no encontrado." });
    }

    res.json(paciente[0]);
  } catch (error) {
    console.error("Error obteniendo información del paciente:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};

export const asignarMedicoAPaciente = async (req, res) => {
  try {
    const pacienteIdUsuario = req.user.id; // paciente from token
    const { correo } = req.body;

    if (!correo) {
      return res.status(400).json({ message: "Falta el correo del médico." });
    }

    // 1. Find Id_usuario by correo
    const medicoUsuarioId = await obtenerIdUsuarioPorCorreo(correo);
    if (!medicoUsuarioId) {
      return res.status(404).json({ message: "Médico no encontrado." });
    }

    // 2. Find Id_medico by Id_usuario in medico table
    const [rows] = await pool.query(
      "SELECT Id_medico FROM medico WHERE Id_usuario = ?",
      [medicoUsuarioId]
    );

    if (!rows.length) {
      return res.status(404).json({
        message: "Médico no registrado en la tabla médico.",
      });
    }

    const Id_medico = rows[0].Id_medico;

    // 3. Update paciente with Id_medico
    await pool.execute(
      "UPDATE paciente SET Id_medico = ? WHERE Id_usuario = ?",
      [Id_medico, pacienteIdUsuario]
    );

    res.status(200).json({ message: "Médico asignado correctamente." });
  } catch (error) {
    console.error("Error asignando médico:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};
