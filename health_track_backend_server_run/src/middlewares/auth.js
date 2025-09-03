const jwt = require("jsonwebtoken");
require("dotenv").config();

const auth = (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(" ")[1];

    if (!token) {
      return res.status(401).json({ message: "Autenticación requerida" });
    }

    const decodedToken = jwt.verify(token, process.env.JWT_SECRET);
    req.userId = decodedToken.userId;
    req.email = decodedToken.email;

    next();
  } catch (error) {
    console.error(error);
    res.status(401).json({ message: "Token inválido o expirado" });
  }
};

module.exports = auth;
