import { pool } from "../db.js";

export default class Role {
  static async findById(id) {
    const [rows] = await pool.query(
      "SELECT Id_rol FROM roles WHERE Id_rol = ?",
      [id]
    );
    return rows[0];
  }
}
