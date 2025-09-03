import Mensaje from "../models/Mensaje.js";

export const enviarMensaje = async (req, res) => {
  try {
    const { Id_medico, Id_paciente, contenido_mensaje } = req.body;
    const roleId = Number(req.user.role);
    let enviado_por = null;
    if (roleId === 4) {
      enviado_por = "medico";
    } else if (roleId === 2) {
      enviado_por = "paciente";
    } else {
      return res.status(400).json({ message: "Usuario no autorizado" });
    }

    const idMensaje = await Mensaje.enviar({
      Id_medico,
      Id_paciente,
      contenido_mensaje,
      enviado_por,
    });
    res.status(201).json({ message: "Mensaje enviado", idMensaje });
  } catch (error) {
    console.error("Error al enviar mensaje:", error);
    res.status(500).json({ message: "Error del servidor" });
  }
};

export const obtenerMensajes = async (req, res) => {
  try {
    const { Id_medico, Id_paciente } = req.query;

    if (!Id_medico || !Id_paciente) {
      return res.status(400).json({ message: "Datos insuficientes" });
    }

    const mensajes = await Mensaje.obtenerHistorial(Id_medico, Id_paciente);
    res.json(mensajes);
  } catch (error) {
    console.error("Error al obtener historial:", error);
    res.status(500).json({ message: "Error del servidor" });
  }
};
