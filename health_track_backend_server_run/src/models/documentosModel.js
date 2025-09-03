// src/models/documentosModel.js
import { pool } from "../db.js";

export const crearDocumentosMedico = async (documentoData) => {
  const { Id_medico, cedula, curp } = documentoData;

  const [result] = await pool.execute(
    `
    INSERT INTO documentos (Id_medico, cedula, curp)
    VALUES (?, ?, ?)
    `,
    [Id_medico, cedula, curp]
  );

  return { Id_documentos: result.insertId };
};
