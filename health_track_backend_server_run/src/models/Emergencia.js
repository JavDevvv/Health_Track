import { pool } from "../db.js";

export default class Emergencia {
  static async registrar({
    Id_medico,
    Id_paciente,
    Id_responsable,
    cont_emergencia,
  }) {
    const [result] = await pool.query(
      `INSERT INTO emergencia (Id_medico, Id_paciente, Id_responsable, cont_emergencia, hora, fecha)
       VALUES (?, ?, ?, ?, CURRENT_TIME(), CURRENT_DATE())`,
      [Id_medico, Id_paciente, Id_responsable, cont_emergencia]
    );

    return result.insertId;
  }
}
