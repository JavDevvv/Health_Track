import { pool } from "../db.js";
import bcrypt from "bcryptjs";

export default class User {
  static async create({ correo, password, Id_rol }) {
    const hashedPassword = await bcrypt.hash(password, 10);
    const [result] = await pool.query(
      "INSERT INTO usuarios (correo, password, Id_rol) VALUES (?, ?, ?)",
      [correo, hashedPassword, Id_rol]
    );
    return result.insertId;
  }

  static async findByEmail(correo) {
    const [rows] = await pool.query("SELECT * FROM usuarios WHERE correo = ?", [
      correo,
    ]);
    return rows[0];
  }

  static async findById(id) {
    const [rows] = await pool.query(
      "SELECT * FROM usuarios WHERE Id_usuario = ?",
      [id]
    );
    return rows[0];
  }

  static async updatePassword(id, newPassword) {
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    await pool.query("UPDATE usuarios SET password = ? WHERE Id_usuario = ?", [
      hashedPassword,
      id,
    ]);
  }

  static async setResetToken(id, token) {
    await pool.query(
      "UPDATE usuarios SET reset_token = ?, reset_token_expires = DATE_ADD(NOW(), INTERVAL 1 HOUR) WHERE Id_usuario = ?",
      [token, id]
    );
  }

  static async findByResetToken(token) {
    const [rows] = await pool.query(
      "SELECT * FROM usuarios WHERE reset_token = ? AND reset_token_expires > NOW()",
      [token]
    );
    return rows[0];
  }

  static async clearResetToken(id) {
    await pool.query(
      "UPDATE usuarios SET reset_token = NULL, reset_token_expires = NULL WHERE Id_usuario = ?",
      [id]
    );
  }

  static async updateEmail(id, correo) {
    await pool.query("UPDATE usuarios SET correo = ? WHERE Id_usuario = ?", [
      correo,
      id,
    ]);
  }
}


