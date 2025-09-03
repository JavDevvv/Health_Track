import { pool } from "../db.js";

export default class Consulta {
  static async agendar({ Id_medico, Id_paciente, fecha, hora, detalles }) {
    const [result] = await pool.query(
      `INSERT INTO consultas (Id_medico, Id_paciente, fecha, hora, detalles)
       VALUES (?, ?, ?, ?, ?)`,
      [Id_medico, Id_paciente, fecha, hora, detalles]
    );
    return result.insertId;
  }

  static async listarPorPaciente(Id_paciente) {
    const [rows] = await pool.query(
      `SELECT * FROM consultas WHERE Id_paciente = ? ORDER BY fecha DESC, hora DESC`,
      [Id_paciente]
    );
    return rows;
  }

  static async listarPorMedico(Id_medico) {
    const [rows] = await pool.query(
      `SELECT * FROM consultas WHERE Id_medico = ? ORDER BY fecha DESC, hora DESC`,
      [Id_medico]
    );
    return rows;
  }
}
