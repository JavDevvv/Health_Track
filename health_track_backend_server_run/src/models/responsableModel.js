// src/models/responsableModel.js
import { pool } from "../db.js";

// Obtener ID de usuario por correo
export const obtenerIdUsuarioPorCorreo = async (correo) => {
  const [rows] = await pool.execute(
    "SELECT Id_usuario FROM usuarios WHERE correo = ?",
    [correo]
  );
  return rows[0]?.Id_usuario;
};

// Actualizar el rol del usuario a responsable
export const actualizarRolUsuarioAResponsable = async (Id_usuario) => {
  await pool.execute("UPDATE usuarios SET Id_rol = 3 WHERE Id_usuario = ?", [
    Id_usuario,
  ]);
};

// Crear responsable y actualizar el rol
export const crearResponsable = async (responsableData) => {
  const { correo, Id_usuario, nombres, apellidoP, apellidoM, telefono } =
    responsableData;

  const sql = `
    INSERT INTO responsable (correo, Id_usuario, nombres, apellidoP, apellidoM, telefono)
    VALUES (?, ?, ?, ?, ?, ?)
  `;

  const [result] = await pool.execute(sql, [
    correo,
    Id_usuario,
    nombres,
    apellidoP,
    apellidoM || null,
    telefono || null,
  ]);

  // Actualizar el rol del usuario a responsable
  await actualizarRolUsuarioAResponsable(Id_usuario);

  return result; // result.insertId tendrá el Id_responsable generado
};

export const actualizarPacienteConResponsable = async (
  Id_usuarioPaciente,
  Id_responsable
) => {
  // Actualiza el paciente cuyo Id_usuario es Id_usuarioPaciente, poniendo el Id_responsable
  await pool.execute(
    "UPDATE paciente SET Id_responsable = ? WHERE Id_usuario = ?",
    [Id_responsable, Id_usuarioPaciente]
  );
};


export const obtenerResponsablePorIdUsuario = async (Id_usuario) => {
  const [rows] = await pool.execute(
    `SELECT correo, Id_usuario, nombres, apellidoP, apellidoM, telefono 
     FROM responsable WHERE Id_usuario = ?`,
    [Id_usuario]
  );
  return rows[0] || null;
};


export const obtenerPacientePorResponsable = async (Id_responsable) => {
  const [rows] = await pool.execute(
    `SELECT p.Id_paciente, p.nombres, p.apellidoP, p.apellidoM, p.telefono, p.curp, p.sexo, u.correo
     FROM paciente p
     JOIN usuarios u ON p.Id_usuario = u.Id_usuario
     WHERE p.Id_responsable = ?`,
    [Id_responsable]
  );
  return rows[0] || null;
};