import Consulta from "../models/Consulta.js";

export const agendarConsulta = async (req, res) => {
  try {
    const { Id_medico, Id_paciente, fecha, hora, detalles } = req.body;

    if (!Id_medico || !Id_paciente || !fecha || !hora) {
      return res.status(400).json({ message: "Faltan campos obligatorios." });
    }

    const consultaId = await Consulta.agendar({
      Id_medico,
      Id_paciente,
      fecha,
      hora,
      detalles,
    });

    res.status(201).json({
      message: "Consulta agendada exitosamente.",
      Id_consulta: consultaId,
    });
  } catch (error) {
    console.error("Error al agendar consulta:", error);
    res.status(500).json({ message: "Error del servidor." });
  }
};

export const obtenerConsultasDePaciente = async (req, res) => {
  try {
    const Id_paciente = req.params.id;

    const consultas = await Consulta.listarPorPaciente(Id_paciente);
    res.json(consultas);
  } catch (error) {
    console.error("Error al obtener consultas:", error);
    res.status(500).json({ message: "Error del servidor." });
  }
};

export const obtenerConsultasDeMedico = async (req, res) => {
  try {
    const Id_medico = req.params.id;

    const consultas = await Consulta.listarPorMedico(Id_medico);
    res.json(consultas);
  } catch (error) {
    console.error("Error al obtener consultas:", error);
    res.status(500).json({ message: "Error del servidor." });
  }
};
