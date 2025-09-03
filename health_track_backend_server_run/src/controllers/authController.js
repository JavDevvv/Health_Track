import jwt from "jsonwebtoken";
import crypto from "crypto";
import bcrypt from "bcryptjs";
import nodemailer from "nodemailer";
import User from "../models/User.js";
import Role from "../models/Role.js";

// Email transporter
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: process.env.EMAIL_USERNAME,
    pass: process.env.EMAIL_PASSWORD,
  },
});

export const register = async (req, res) => {
  try {
    const { correo, password, Id_rol = "1" } = req.body;

    // Check role exists
    const role = await Role.findById(Id_rol);
    if (!role) {
      return res.status(400).json({
        message: `El rol ${Id_rol} no existe`,
      });
    }

    // Check existing user
    const existingUser = await User.findByEmail(correo);
    if (existingUser) {
      return res.status(400).json({
        message: "Ya existe un usuario con este correo electrónico",
      });
    }

    // Create user
    await User.create({ correo, password, Id_rol });
    res.status(201).json({ message: "Registro exitoso" });
  } catch (error) {
    console.error("Register error:", error);
    res.status(500).json({ message: "Error del servidor" });
  }
};

export const login = async (req, res) => {
  try {
    // Add this temporary debug code to BOTH your login and authMiddleware:
    console.log("ACTUAL JWT_SECRET BEING USED:", process.env.JWT_SECRET);
    const { correo, password } = req.body;

    const user = await User.findByEmail(correo);
    if (!user) {
      return res.status(401).json({ message: "Credenciales inválidas" });
    }

    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      return res.status(401).json({ message: "Credenciales inválidas" });
    }

    const token = jwt.sign(
      {
        id: user.Id_usuario,
        correo: user.correo,
        role: user.Id_rol,
      },
      process.env.JWT_SECRET || "your-secret-key",
      { expiresIn: "1h" }
    );

    res.json({
      message: "Inicio de sesión exitoso",
      token, // Return the token to the client
      user: {
        id: user.Id_usuario,
        correo: user.correo,
        role: user.Id_rol,
      },
    });
  } catch (error) {
    console.error("Login error:", error);
    res.status(500).json({ message: "Error interno del servidor" });
  }
};

export const forgotPassword = async (req, res) => {
  try {
    const { correo } = req.body;

    const user = await User.findByEmail(correo);
    if (!user) {
      return res.status(404).json({
        message: "No existe un usuario con este correo",
      });
    }

    const resetToken = crypto.randomBytes(32).toString("hex");
    await User.setResetToken(user.Id_usuario, resetToken);

    const resetUrl = `yourapp://reset-password?token=${resetToken}`;

    await transporter.sendMail({
      from: process.env.EMAIL_USERNAME,
      to: user.correo,
      subject: "Restablecimiento de contraseña",
      html: `
        <p>Hemos recibido una solicitud para restablecer tu contraseña.</p>
        <a href="${resetUrl}">${resetUrl}</a>
        <p>Este enlace expirará en 1 hora.</p>
      `,
    });

    res.status(200).json({
      message: "Enlace de restablecimiento enviado",
      token: process.env.NODE_ENV === "development" ? resetToken : undefined,
    });
  } catch (error) {
    console.error("Forgot password error:", error);
    res.status(500).json({ message: "Error interno del servidor" });
  }
};

export const resetPassword = async (req, res) => {
  try {
    const { token, newPassword } = req.body;

    const user = await User.findByResetToken(token);
    if (!user) {
      return res.status(400).json({
        message: "Token inválido o expirado",
      });
    }

    await User.updatePassword(user.Id_usuario, newPassword);
    await User.clearResetToken(user.Id_usuario);

    res.status(200).json({ message: "Contraseña actualizada exitosamente" });
  } catch (error) {
    console.error("Reset password error:", error);
    res.status(500).json({ message: "Error interno del servidor" });
  }
};
