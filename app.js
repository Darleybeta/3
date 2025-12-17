import express from "express";
import cors from "cors";
import mysql from "mysql2";

const app = express();
app.use(cors());
app.use(express.json());

// 🔹 CONEXIÓN MYSQL
const pool = mysql.createPool({
  host: "localhost",
  user: "root",
  password: "",
  database: "servibarrio",
});

// 🔹 TEST
app.get("/", (req, res) => {
  res.json({ message: "API Servibarrio funcionando 🚀" });
});

// SERVICIOS (Cliente)

// Crear solicitud
app.post("/api/solicitudes", (req, res) => {
  const { servicio, trabajo, fecha, hora, direccion, usuario_id } = req.body;
  const sql = `INSERT INTO servicios (servicio, trabajo, fecha, hora, direccion, usuario_id, estado) 
               VALUES (?, ?, ?, ?, ?, ?, 'pendiente')`;
  
  pool.query(sql, [servicio, trabajo, fecha, hora, direccion, usuario_id], (err, result) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true, id: result.insertId });
  });
});

// Ver mis solicitudes (por usuario)
app.get("/api/servicios/usuario/:id", (req, res) => {
  const sql = `SELECT s.*, u.nombre as tecnico_nombre 
               FROM servicios s
               LEFT JOIN usuarios u ON s.tecnico_id = u.id
               WHERE s.usuario_id = ?
               ORDER BY s.fecha DESC, s.hora DESC`;
  
  pool.query(sql, [req.params.id], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// PANEL ADMIN

// Ver todas las solicitudes
app.get("/api/admin/servicios", (req, res) => {
  const { estado } = req.query;
  let sql = `SELECT s.*, 
             u1.nombre as cliente_nombre, u1.telefono as cliente_telefono,
             u2.nombre as tecnico_nombre
             FROM servicios s
             LEFT JOIN usuarios u1 ON s.usuario_id = u1.id
             LEFT JOIN usuarios u2 ON s.tecnico_id = u2.id
             WHERE 1=1`;
  const params = [];

  if (estado) {
    sql += " AND s.estado = ?";
    params.push(estado);
  }

  sql += " ORDER BY s.fecha DESC, s.hora DESC";
  pool.query(sql, params, (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// Asignar técnico
app.put("/api/admin/asignar-tecnico/:id", (req, res) => {
  const { tecnico_id } = req.body;
  const sql = `UPDATE servicios SET tecnico_id = ?, estado = 'asignado' WHERE id = ?`;
  
  pool.query(sql, [tecnico_id, req.params.id], (err) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true });
  });
});

// Cambiar estado
app.put("/api/admin/estado/:id", (req, res) => {
  const { estado } = req.body;
  const sql = `UPDATE servicios SET estado = ? WHERE id = ?`;
  
  pool.query(sql, [estado, req.params.id], (err) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true });
  });
});

// Eliminar servicio
app.delete("/api/admin/servicio/:id", (req, res) => {
  const sql = "DELETE FROM servicios WHERE id = ?";
  pool.query(sql, [req.params.id], (err) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true });
  });
});

// Ver técnicos
app.get("/api/admin/tecnicos", (req, res) => {
  const sql = `SELECT id, nombre, correo, telefono, especialidad FROM usuarios 
               WHERE rol = 'tecnico' AND activo = TRUE ORDER BY nombre`;
  
  pool.query(sql, (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// Ver todos los usuarios
app.get("/api/admin/usuarios", (req, res) => {
  const { rol } = req.query;
  let sql = "SELECT id, nombre, correo, telefono, rol, especialidad FROM usuarios WHERE 1=1";
  const params = [];
  
  if (rol) {
    sql += " AND rol = ?";
    params.push(rol);
  }
  
  sql += " ORDER BY created_at DESC";
  pool.query(sql, params, (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// Actualizar usuario
app.put("/api/admin/usuario/:id", (req, res) => {
  const { nombre, telefono, rol, especialidad } = req.body;
  const sql = `UPDATE usuarios SET nombre = ?, telefono = ?, rol = ?, especialidad = ? WHERE id = ?`;
  
  pool.query(sql, [nombre, telefono, rol, especialidad || null, req.params.id], (err, result) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ success: false, error: "Usuario no encontrado" });
    res.json({ success: true });
  });
});

// Eliminar usuario
app.delete("/api/admin/usuario/:id", (req, res) => {
  const sql = "DELETE FROM usuarios WHERE id = ?";
  
  pool.query(sql, [req.params.id], (err, result) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ success: false, error: "Usuario no encontrado" });
    res.json({ success: true });
  });
});

// ==========================================
// 👨‍🔧 PANEL TÉCNICO
// ==========================================

// Ver servicios asignados
app.get("/api/tecnico/servicios/:tecnico_id", (req, res) => {
  const { estado } = req.query;
  let sql = `SELECT s.*, u.nombre as cliente_nombre, u.telefono as cliente_telefono
             FROM servicios s
             LEFT JOIN usuarios u ON s.usuario_id = u.id
             WHERE s.tecnico_id = ?`;
  const params = [req.params.tecnico_id];

  if (estado) {
    sql += " AND s.estado = ?";
    params.push(estado);
  }

  sql += " ORDER BY s.fecha ASC, s.hora ASC";
  pool.query(sql, params, (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// Iniciar servicio
app.put("/api/tecnico/iniciar/:id", (req, res) => {
  const sql = `UPDATE servicios SET estado = 'en_proceso' WHERE id = ?`;
  
  pool.query(sql, [req.params.id], (err) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true });
  });
});

// Completar servicio
app.put("/api/tecnico/completar/:id", (req, res) => {
  const { comentario_tecnico } = req.body;
  const sql = `UPDATE servicios SET estado = 'completado', comentario_tecnico = ? WHERE id = ?`;
  
  pool.query(sql, [comentario_tecnico || null, req.params.id], (err) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true });
  });
});

// Estadísticas del técnico
app.get("/api/tecnico/estadisticas/:tecnico_id", (req, res) => {
  const sql = `SELECT 
      COUNT(*) as total_asignados,
      SUM(CASE WHEN estado = 'asignado' THEN 1 ELSE 0 END) as pendientes,
      SUM(CASE WHEN estado = 'en_proceso' THEN 1 ELSE 0 END) as en_proceso,
      SUM(CASE WHEN estado = 'completado' THEN 1 ELSE 0 END) as completados
      FROM servicios WHERE tecnico_id = ?`;
  
  pool.query(sql, [req.params.tecnico_id], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows[0]);
  });
});

// ==========================================
// 👤 USUARIOS
// ==========================================

// Ver datos de usuario
app.get("/api/usuario/:id", (req, res) => {
  const sql = "SELECT id, nombre, correo, telefono, rol, especialidad FROM usuarios WHERE id = ?";
  pool.query(sql, [req.params.id], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    if (rows.length === 0) return res.status(404).json({ error: "Usuario no encontrado" });
    res.json(rows[0]);
  });
});

// ==========================================
// 🚀 SERVIDOR
// ==========================================

app.listen(3001, () => {
  console.log("🚀 Servidor corriendo en http://localhost:3001");
});