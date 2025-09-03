import { crearDocumentosMedico } from "../models/documentosModel.js";
import { pool } from "../db.js"; // to verify medico existence (optional)

export const subirDocumentos = async (req, res) => {
  try {
    const { Id_medico, cedula, curp } = req.body;

    // Validate required fields
    if (!Id_medico || !cedula || !curp) {
      return res.status(400).json({ message: "Faltan datos obligatorios." });
    }

    // Optional: Verify that the medico exists
    const [medicoRows] = await pool.execute(
      "SELECT 1 FROM medico WHERE Id_medico = ?",
      [Id_medico]
    );
    if (medicoRows.length === 0) {
      return res.status(404).json({ message: "Médico no encontrado." });
    }

    // Insert documentos into DB
    const resultado = await crearDocumentosMedico({ Id_medico, cedula, curp });

    res.status(201).json({
      message: "Documentos guardados correctamente",
      idDocumento: resultado.insertId || null,
    });
  } catch (error) {
    console.error("Error al guardar documentos:", error);
    res.status(500).json({ message: "Error del servidor" });
  }
};
