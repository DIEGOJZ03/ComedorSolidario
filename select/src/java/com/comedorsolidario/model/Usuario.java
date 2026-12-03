package com.comedorsolidario.model;

import java.time.LocalDateTime;

/** JavaBean: representa datos; no ejecuta consultas SQL. */
public class Usuario {
    private int id;
    private String nombre;
    private String apellido;
    private String email;
    private String passwordHash;
    private String telefono;
    private String rol;
    private Integer comedorId;
    private Integer comedorResponsableId;

    public Integer getComedorResponsableId() { return comedorResponsableId; }
    public void setComedorResponsableId(Integer id) { comedorResponsableId = id; }
    /** La responsabilidad amplía el acceso del donador; no cambia su rol ni su contraseña. */
    public Integer getComedorGestionId() {
        return "COMEDOR".equals(rol) ? comedorId : "DONADOR".equals(rol) ? comedorResponsableId : null;
    }
    public boolean isEncargadoComedor() { return getComedorGestionId() != null; }
    public String getRolVisible() { return "COMEDOR".equals(rol) ? "Encargado del comedor" : rol; }

    public Integer getComedorId() { return comedorId; }
    public void setComedorId(Integer comedorId) { this.comedorId = comedorId; }
    private String estado;
    private LocalDateTime fechaRegistro;

    public Usuario() {}

    public Usuario(int id) {
        this.id = id;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getApellido() {
        return apellido;
    }

    public void setApellido(String apellido) {
        this.apellido = apellido;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getRol() {
        return rol;
    }

    public void setRol(String rol) {
        this.rol = rol;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public LocalDateTime getFechaRegistro() {
        return fechaRegistro;
    }

    public void setFechaRegistro(LocalDateTime fechaRegistro) {
        this.fechaRegistro = fechaRegistro;
    }
}
