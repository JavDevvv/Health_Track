import { pool } from "../db.js";

export default class NivelPresion {
  static async registrar({
    Id_paciente,
    presion_sistolica,
    presion_diastolica,
  }) {
    const [result] = await pool.query(
      `INSERT INTO nivelesp (Id_paciente, presion_sistolica, presion_diastolica, hora_registro, fecha_registro)
       VALUES (?, ?, ?, CURRENT_TIME(), CURRENT_DATE())`,
      [Id_paciente, presion_sistolica, presion_diastolica]
    );
    return result.insertId;
  }

  // Obtener niveles de glucosa para pacientes de un responsable
  static async obtenerPorResponsable(Id_usuarioResponsable) {
    const [rows] = await pool.query(
      `SELECT ng.*
       FROM nivelesg ng
       JOIN paciente p ON ng.Id_paciente = p.Id_paciente
       JOIN responsable r ON p.Id_responsable = r.Id_responsable
       WHERE r.Id_usuario = ?`,
      [Id_usuarioResponsable]
    );
    return rows;
  }

  static async obtenerPorPaciente(Id_paciente) {
    const [rows] = await pool.query(
      `SELECT presion_sistolica, presion_diastolica, hora_registro, fecha_registro
       FROM nivelesp
       WHERE Id_paciente = ?
       ORDER BY fecha_registro DESC, hora_registro DESC`,
      [Id_paciente]
    );
    return rows;
  }
}
