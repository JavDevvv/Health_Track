import { pool } from "../db.js";

export const guardarNotificacion = async ({
  Id_medico,
  Id_paciente,
  cont_notificacion,
  hora,
  fecha,
}) => {
  await pool.execute(
    `INSERT INTO notificaciones 
     (Id_medico, Id_paciente, cont_notificacion, hora, fecha) 
     VALUES (?, ?, ?, ?, ?)`,
    [Id_medico, Id_paciente, cont_notificacion, hora, fecha]
  );
};


