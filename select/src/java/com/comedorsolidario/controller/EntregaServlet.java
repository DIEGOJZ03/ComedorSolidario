package com.comedorsolidario.controller;

import com.comedorsolidario.dao.*;
import com.comedorsolidario.service.ResumenEntregasService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.math.BigDecimal;
import static com.comedorsolidario.util.ValidacionUtil.*;

@WebServlet({ "/admin/entregas", "/comedor/donaciones", "/comedor/recepciones", "/comedor/incidencias",
        "/donante/seguimiento" })
public class EntregaServlet extends BaseServlet {
    protected void get(HttpServletRequest r, HttpServletResponse s) throws ServletException, IOException, SQLException {
        if (r.getServletPath().equals("/comedor/recepciones") || r.getServletPath().equals("/comedor/incidencias")) {
            ir(r, s, "/comedor/donaciones?filtro="
                    + (r.getServletPath().endsWith("recepciones") ? "recibidas" : "problemas"), null);
            return;
        }
        EntregaDAO dao = new EntregaDAO();
        int uid = usuarioId(r);
        boolean gestionComedor = r.getServletPath().startsWith("/comedor/");
        var incidencias = dao.incidencias(uid, gestionComedor);
        var datos = new ResumenEntregasService().preparar(dao.donaciones(uid, gestionComedor), incidencias);
        datos.forEach(r::setAttribute);
        String seccion = r.getServletPath().endsWith("/recepciones") ? "recepciones"
                : r.getServletPath().endsWith("/incidencias") ? "incidencias" : "donaciones";
        String filtro = "recepciones".equals(seccion) ? "recibidas" : r.getParameter("filtro");
        if (filtro == null || filtro.isBlank())
            filtro = "todas";
        filtro = opcion(filtro, "todas", "revisar", "espera", "recibir", "recibidas", "cerradas", "enCurso",
                "problemas");
        r.setAttribute("seccion", seccion);
        r.setAttribute("filtro", filtro);
        r.setAttribute("rutaEntregas", r.getServletPath());
        r.setAttribute("esGestionComedor", gestionComedor);
        r.setAttribute("eventos", dao.eventos(uid, gestionComedor));
        r.setAttribute("incidencias", incidencias);
        vista(r, s, "entregas/listar.jsp");
    }

    protected void post(HttpServletRequest r, HttpServletResponse s)
            throws ServletException, IOException, SQLException {
        EntregaDAO dao = new EntregaDAO();
        int uid = usuarioId(r), ident = id(r.getParameter("id"));
        String accion = texto(r, "accion", 30, true), nota = texto(r, "observaciones", 1000, true);
        String rol = (String) r.getSession().getAttribute("usuarioRol");
        boolean gestionComedor = r.getServletPath().startsWith("/comedor/");
        if (gestionComedor) {
            switch (accion) {
                case "aceptar", "rechazar" -> dao.decidir(ident, uid, "aceptar".equals(accion), nota);
                case "recibir" -> {
                    BigDecimal recibida;
                    try {
                        recibida = new BigDecimal(r.getParameter("cantidadRecibida"));
                    } catch (RuntimeException e) {
                        throw new IllegalArgumentException("Escribe una cantidad recibida válida.");
                    }
                    if (!"on".equals(r.getParameter("confirmacionFisica")))
                        throw new IllegalArgumentException("Confirma que recibiste físicamente el aporte.");
                    dao.recepcion(ident, uid, recibida, texto(r, "constancia", 150, true), nota);
                }
                case "incidencia" -> dao.incidencia(ident, uid, nota);
                default -> {
                    s.sendError(403);
                    return;
                }
            }
        } else if ("ADMIN".equals(rol)) {
            switch (accion) {
                case "ingreso", "salida" -> dao.acopio(ident, uid, "salida".equals(accion), nota);
                case "resolver" -> dao.resolver(ident, uid, nota);
                default -> {
                    s.sendError(403);
                    return;
                }
            }
        } else if ("DONADOR".equals(rol) && "cancelar".equals(accion))
            dao.cancelar(ident, uid, nota);
        else {
            s.sendError(403);
            return;
        }
        String mensaje = switch (accion) {
            case "aceptar" -> "Donación aceptada. El siguiente paso es coordinar su llegada y confirmar lo recibido.";
            case "rechazar" -> "Donación rechazada. Se guardó el motivo para informar al donador.";
            case "recibir" -> "Recepción guardada. La cantidad y la constancia aparecen en esta donación.";
            case "incidencia" -> "Problema reportado al administrador. Su respuesta aparecerá dentro de esta donación.";
            case "resolver" -> "Incidencia resuelta. La respuesta quedó disponible para el comedor y el donador.";
            case "ingreso" -> "Se registró el ingreso al acopio. Falta coordinar la salida hacia el comedor.";
            case "salida" ->
                "Se registró la salida del acopio. El comedor confirmará la recepción cuando llegue el aporte.";
            default -> "Donación cancelada. Se guardó el motivo.";
        };
        ir(r, s, gestionComedor ? "/comedor/donaciones#donacion-" + ident : r.getServletPath(), mensaje);
    }
}
