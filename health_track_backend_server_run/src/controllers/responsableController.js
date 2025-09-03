// controllers/responsableController.js
import {
  crearResponsable,
  obtenerIdUsuarioPorCorreo,
  actualizarPacienteConResponsable,
  obtenerResponsablePorIdUsuario,
  obtenerPacientePorResponsable,
} from "../models/responsableModel.js";
import { pool } from "../db.js";

export const registrarResponsable = async (req, res) => {
  try {
    const { correo, nombres, apellidoP, apellidoM, telefono } = req.body;

    // Get user ID from correo
    const Id_usuario = await obtenerIdUsuarioPorCorreo(correo);
    if (!Id_usuario) {
      return res.status(404).json({ message: "Usuario no encontrado." });
    }

    // Create responsable
    const result = await crearResponsable({
      correo,
      Id_usuario,
      nombres,
      apellidoP,
      apellidoM,
      telefono,
    });

    res.status(201).json({
      message: "Responsable registrado correctamente.",
      Id_responsable: result.insertId,
    });
  } catch (error) {
    console.error("Error registrando responsable:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};

export const asignarResponsableAPaciente = async (req, res) => {
  try {
    const pacienteIdUsuario = req.user.id; // paciente from token
    const { correo } = req.body;

    if (!correo) {
      return res
        .status(400)
        .json({ message: "Falta el correo del responsable." });
    }

    // 1. Find Id_usuario by correo
    const responsableUsuarioId = await obtenerIdUsuarioPorCorreo(correo);
    if (!responsableUsuarioId) {
      return res.status(404).json({ message: "Responsable no encontrado." });
    }

    // 2. Find Id_responsable by Id_usuario in responsable table
    const [rows] = await pool.query(
      "SELECT Id_responsable FROM responsable WHERE Id_usuario = ?",
      [responsableUsuarioId]
    );

    if (!rows.length) {
      return res.status(404).json({
        message: "Responsable no registrado en la tabla responsable.",
      });
    }

    const Id_responsable = rows[0].Id_responsable;

    // 3. Update paciente with Id_responsable
    await actualizarPacienteConResponsable(pacienteIdUsuario, Id_responsable);

    res.status(200).json({ message: "Responsable asignado correctamente." });
  } catch (error) {
    console.error("Error asignando responsable:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};



export const obtenerPerfilResponsable = async (req, res) => {
  try {
    const Id_usuario = req.user.id; // viene del token, gracias al authMiddleware

    const responsable = await obtenerResponsablePorIdUsuario(Id_usuario);

    if (!responsable) {
      return res.status(404).json({ message: "Responsable no encontrado." });
    }

    res.json(responsable);
  } catch (error) {
    console.error("Error obteniendo perfil responsable:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};


export const editarResponsable = async (req, res) => {
  try {
    const Id_usuario = req.user.id; // del token authMiddleware
    const { nombres, apellidoP, apellidoM, telefono, correo } = req.body;

    if (!nombres || !apellidoP || !correo) {
      return res.status(400).json({ message: "Faltan datos requeridos." });
    }

    const sql = `
      UPDATE responsable SET
        nombres = ?,
        apellidoP = ?,
        apellidoM = ?,
        telefono = ?,
        correo = ?
      WHERE Id_usuario = ?
    `;

    const [result] = await pool.execute(sql, [
      nombres,
      apellidoP,
      apellidoM || null,
      telefono || null,
      correo,
      Id_usuario,
    ]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Responsable no encontrado." });
    }

    res.status(200).json({ message: "Perfil actualizado correctamente." });
  } catch (error) {
    console.error("Error actualizando responsable:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};


export const obtenerPacienteAsignado = async (req, res) => {
  try {
    const Id_usuarioResponsable = req.user.id;

    // Obtener Id_responsable del responsable logueado
    const [rows] = await pool.execute(
      "SELECT Id_responsable FROM responsable WHERE Id_usuario = ?",
      [Id_usuarioResponsable]
    );

    if (!rows.length) {
      return res.status(404).json({ message: "Responsable no encontrado." });
    }

    const Id_responsable = rows[0].Id_responsable;

    // Obtener paciente asignado a ese responsable
    const paciente = await obtenerPacientePorResponsable(Id_responsable);

    if (!paciente) {
      return res
        .status(404)
        .json({ message: "No hay paciente asignado a este responsable." });
    }

    res.json(paciente);
  } catch (error) {
    console.error("Error obteniendo paciente asignado:", error);
    res.status(500).json({ message: "Error en el servidor." });
  }
};