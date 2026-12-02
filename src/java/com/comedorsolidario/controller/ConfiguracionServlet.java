package com.comedorsolidario.controller;
import com.comedorsolidario.dao.ConfiguracionDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import static com.comedorsolidario.util.ValidacionUtil.*;

@WebServlet("/admin/configuracion")
public class ConfiguracionServlet extends BaseServlet {
    protected void get(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        r.setAttribute("configuracion",new ConfiguracionDAO().listar());vista(r,s,"admin/configuracion.jsp");
    }
    protected void post(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        new ConfiguracionDAO().guardar(id(r.getParameter("activas")),id(r.getParameter("lote")),usuarioId(r));
        ir(r,s,"/admin/configuracion","Configuración guardada. Se aplica a nuevas operaciones; no borra donaciones existentes.");
    }
}
