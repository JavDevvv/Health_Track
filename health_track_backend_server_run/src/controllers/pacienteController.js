import {
  crearPaciente,
  obtenerIdUsuarioPorCorreo,
  actualizarRolUsuarioAPaciente,
  verificarResponsableExistente,
  verificarMedicoExistente,
  obtenerPacientePorIdUsuario,
} from "../models/Paciente.js";

import User from "../models/User.js";
import { pool } from "../db.js"; // También asegúrate de tener esto

export const registrarPaciente = async (req, res) => {
  try {
    const {
      correo,
      nombres,
      apellidoP,
      apellidoM,
      sexo,
      curp,
      telefono,
      Id_responsable,
      Id_medico, // nuevo campo
    } = req.body;

    if (!correo || !nombres || !apellidoP || !sexo || !curp) {
      return res.status(400).json({
        message:
          "Faltan campos obligatorios: correo, nombres, apellidoP, sexo o curp.",
      });
    }

    const Id_usuario = await obtenerIdUsuarioPorCorreo(correo);
    if (!Id_usuario) {
      return res.status(404).json({ message: "No se encontró el usuario." });
    }

    await actualizarRolUsuarioAPaciente(Id_usuario);

    if (
      Id_responsable &&
      !(await verificarResponsableExistente(Id_responsable))
    ) {
      return res.status(400).json({ message: "Responsable no encontrado." });
    }

    if (Id_medico && !(await verificarMedicoExistente(Id_medico))) {
      return res.status(400).json({ message: "Médico no encontrado." });
    }

    const nuevoPaciente = await crearPaciente({
      Id_usuario,
      nombres,
      apellidoP,
      apellidoM,
      sexo,
      curp,
      telefono,
      Id_responsable,
      Id_medico, // nuevo
    });

    res.status(201).json({
      message: "Paciente registrado exitosamente.",
      paciente: nuevoPaciente,
    });
  } catch (error) {
    console.error("Error al registrar paciente:", error);
    res
      .status(500)
      .json({ message: "Error del servidor al registrar paciente." });
  }
};

export const obtenerPerfilPaciente = async (req, res) => {
  try {
    const Id_usuario = req.user.id; // Assumes auth middleware sets req.user

    const paciente = await obtenerPacientePorIdUsuario(Id_usuario);
    if (!paciente) {
      return res.status(404).json({ message: "Paciente no encontrado." });
    }

    res.json({
      nombres: paciente.nombres,
      apellidoP: paciente.apellidoP,
      apellidoM: paciente.apellidoM,
      sexo: paciente.sexo,
      curp: paciente.curp,
      telefono: paciente.telefono,
    });
  } catch (error) {
    console.error("Error al obtener perfil del paciente:", error);
    res.status(500).json({ message: "Error del servidor." });
  }
};

export const getProfile = async (req, res) => {
  try {
    const userId = req.user.id; // Assuming authMiddleware adds `req.user`

    // Fetch patient data (from paciente table, your current behavior)
    const [pacienteRows] = await pool.query(
      "SELECT * FROM paciente WHERE Id_usuario = ?",
      [userId]
    );
    const paciente = pacienteRows[0];

    // Fetch user data (from usuarios table)
    const user = await User.findById(userId);

    if (!paciente || !user) {
      return res.status(404).json({ message: "Perfil no encontrado" });
    }

    res.json({
      ...paciente,
      correo: user.correo,
      rol: user.Id_rol,
    });
  } catch (error) {
    console.error("Error al obtener perfil:", error);
    res.status(500).json({ message: "Error interno del servidor" });
  }
};



export const actualizarPerfil = async (req, res) => {
  try {
    const Id_usuario = req.user.id;
    const { nombres, apellidoP, apellidoM, telefono, curp, sexo, correo } =
      req.body;

    if (!nombres || !apellidoP || !curp || !sexo || !correo) {
      return res.status(400).json({ message: "Faltan campos obligatorios" });
    }

    // Actualizar tabla paciente
    await pool.query(
      `UPDATE paciente 
       SET nombres = ?, apellidoP = ?, apellidoM = ?, telefono = ?, curp = ?, sexo = ?
       WHERE Id_usuario = ?`,
      [nombres, apellidoP, apellidoM, telefono, curp, sexo, Id_usuario]
    );

    // Actualizar tabla usuarios
    await pool.query(`UPDATE usuarios SET correo = ? WHERE Id_usuario = ?`, [
      correo,
      Id_usuario,
    ]);

    res.json({ message: "Perfil actualizado correctamente" });
  } catch (error) {
    console.error("❌ Error al actualizar perfil:", error);
    res
      .status(500)
      .json({ message: "Error del servidor al actualizar perfil" });
  }
};

