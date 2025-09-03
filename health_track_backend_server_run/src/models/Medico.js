import { pool } from "../db.js";

export const obtenerIdUsuarioPorCorreo = async (correo) => {
  const [rows] = await pool.execute(
    "SELECT Id_usuario FROM usuarios WHERE correo = ?",
    [correo]
  );
  return rows[0]?.Id_usuario;
};

export const actualizarRolUsuarioAMedico = async (id_usuario) => {
  await pool.execute("UPDATE usuarios SET Id_rol = 4 WHERE Id_usuario = ?", [
    id_usuario,
  ]);
};

export const crearMedico = async (medicoData) => {
  const { id_usuario, nombres, apellidoP, apellidoM, telefono } = medicoData;

  const [result] = await pool.execute(
    `
    INSERT INTO medico (Id_usuario, nombres, apellidoP, apellidoM, telefono)
    VALUES (?, ?, ?, ?, ?)
    `,
    [id_usuario, nombres, apellidoP, apellidoM || null, telefono || null]
  );

  return { insertId: result.insertId };
};

export const obtenerMedicoPorIdUsuario = async (Id_usuario) => {
  const [rows] = await pool.query("SELECT * FROM medico WHERE Id_usuario = ?", [
    Id_usuario,
  ]);
  return rows.length > 0 ? rows[0] : null;
};

export const obtenerPacientesPorMedico = async (Id_medico) => {
  const [rows] = await pool.query(
    `SELECT 
      p.Id_paciente, 
      p.nombres, 
      p.apellidoP, 
      p.apellidoM, 
      p.sexo,
      u.correo
    FROM paciente p
    JOIN usuarios u ON p.Id_usuario = u.Id_usuario
    WHERE p.Id_medico = ?`,
    [Id_medico]
  );
  return rows;
};
