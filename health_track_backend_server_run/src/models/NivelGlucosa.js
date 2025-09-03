import { pool } from "../db.js";

export default class NivelGlucosa {
  static async registrar({ Id_paciente, nivel_glucosa }) {
    const [result] = await pool.query(
      `INSERT INTO nivelesg (Id_paciente, nivel_glucosa, hora_registro, fecha_registro)
       VALUES (?, ?, CURRENT_TIME(), CURRENT_DATE())`,
      [Id_paciente, nivel_glucosa]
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
      `SELECT nivel_glucosa, hora_registro, fecha_registro
       FROM nivelesg
       WHERE Id_paciente = ?
       ORDER BY fecha_registro DESC, hora_registro DESC`,
      [Id_paciente]
    );
    return rows;
  }
}
