import { pool } from "../db.js";

// Obtener ID de usuario por correo
export const obtenerIdUsuarioPorCorreo = async (correo) => {
  const [rows] = await pool.execute(
    "SELECT Id_usuario FROM usuarios WHERE correo = ?",
    [correo]
  );
  return rows[0]?.Id_usuario;
};

// Actualizar rol de usuario a 'Paciente'
export const actualizarRolUsuarioAPaciente = async (Id_usuario) => {
  await pool.execute("UPDATE usuarios SET Id_rol = 2 WHERE Id_usuario = ?", [
    Id_usuario,
  ]);
};

// Verificar si el responsable existe
export const verificarResponsableExistente = async (Id_responsable) => {
  const [rows] = await pool.execute(
    "SELECT Id_responsable FROM responsable WHERE Id_responsable = ?",
    [Id_responsable]
  );
  return rows.length > 0; // Si existe, devuelve true, de lo contrario false.
};

// Crear un nuevo paciente
export const crearPaciente = async (pacienteData) => {
  const {
    Id_usuario,
    nombres,
    apellidoP,
    apellidoM,
    sexo,
    curp,
    telefono,
    Id_responsable,
    Id_medico,
  } = pacienteData;

  const Id_paciente = curp;

  const [result] = await pool.execute(
    `
    INSERT INTO paciente (
      Id_paciente, Id_usuario, nombres, apellidoP, apellidoM,
      sexo, curp, telefono, Id_responsable, Id_medico
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `,
    [
      Id_paciente,
      Id_usuario,
      nombres,
      apellidoP,
      apellidoM || null,
      sexo,
      curp,
      telefono || null,
      Id_responsable || null,
      Id_medico || null,
    ]
  );

  return { Id_paciente, insertId: result.insertId };
};

export const verificarMedicoExistente = async (Id_medico) => {
  const [rows] = await pool.execute(
    "SELECT Id_medico FROM medico WHERE Id_medico = ?",
    [Id_medico]
  );
  return rows.length > 0;
};

export const obtenerPacientePorIdUsuario = async (Id_usuario) => {
  const [rows] = await pool.execute(
    "SELECT * FROM paciente WHERE Id_usuario = ?",
    [Id_usuario]
  );
  return rows[0];
};


export const actualizarPaciente = async (Id_usuario, datos) => {
  const { nombres, apellidoP, apellidoM, telefono, curp, sexo } = datos;

  await pool.query(
    `UPDATE paciente 
     SET nombres = ?, apellidoP = ?, apellidoM = ?, telefono = ?, curp = ?, sexo = ?
     WHERE Id_usuario = ?`,
    [nombres, apellidoP, apellidoM, telefono, curp, sexo, Id_usuario]
  );
};