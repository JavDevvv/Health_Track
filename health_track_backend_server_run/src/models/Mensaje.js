import { pool } from "../db.js";

export default class Mensaje {
static async enviar({ Id_medico, Id_paciente, contenido_mensaje, enviado_por }) {
  try {
    console.log('Insert message with:', { Id_medico, Id_paciente, contenido_mensaje, enviado_por });
    const [result] = await pool.query(
      `INSERT INTO mensajes 
      (Id_medico, Id_paciente, contenido_mensaje, hora, fecha, Id_estatus, enviado_por)
      VALUES (?, ?, ?, CURRENT_TIME(), CURRENT_DATE(), 1, ?)`,
      [Id_medico, Id_paciente, contenido_mensaje, enviado_por]
    );
    console.log('Insert result:', result);
    return result.insertId;
  } catch (error) {
    console.error('DB insert error:', error);
    throw error; // rethrow to catch upstream
  }
}


  static async obtenerHistorial(Id_medico, Id_paciente) {
    const [rows] = await pool.query(
      `SELECT * FROM mensajes
       WHERE Id_medico = ? AND Id_paciente = ?
       ORDER BY fecha ASC, hora ASC`,
      [Id_medico, Id_paciente]
    );
    return rows;
  }
}
