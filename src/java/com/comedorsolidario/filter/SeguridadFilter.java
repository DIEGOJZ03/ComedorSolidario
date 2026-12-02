package com.comedorsolidario.filter;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.UUID;

/** Registrado en web.xml: protege peticiones externas, no forwards internos a vistas. */
public class SeguridadFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest r = (HttpServletRequest) request;
        HttpServletResponse s = (HttpServletResponse) response;
        r.setCharacterEncoding("UTF-8");
        s.setCharacterEncoding("UTF-8");
        s.setHeader("X-Content-Type-Options", "nosniff");
        s.setHeader("X-Frame-Options", "DENY");
        s.setHeader("Referrer-Policy", "same-origin");
        String ruta = r.getServletPath();
        if (ruta.startsWith("/assets/")) {
            chain.doFilter(r, s);
            return;
        }
        s.setHeader("Cache-Control", "no-store");
        if (ruta.startsWith("/views/")) {
            s.sendError(404);
            return;
        }
        HttpSession session = r.getSession();
        if (session.getAttribute("csrf") == null)
            session.setAttribute("csrf", UUID.randomUUID().toString());
        boolean admin = ruta.startsWith("/admin/");
        boolean donador = ruta.startsWith("/donante/");
        boolean comedor = ruta.startsWith("/comedor/");
        r.setAttribute("esGestionComedor", comedor);
        if ((admin || donador || comedor) && session.getAttribute("usuarioId") == null) {
            if (ruta.equals("/donante/donaciones/nueva")) {
                try {
                    int id = Integer.parseInt(r.getParameter("comedorId"));
                    if (id > 0) session.setAttribute("retornoDonacion", id);
                } catch (RuntimeException ignored) {
                }
            }
            s.sendRedirect(r.getContextPath() + "/login");
            return;
        }
        if (session.getAttribute("usuarioId") != null) {
            try {
                com.comedorsolidario.model.Usuario u = new com.comedorsolidario.dao.UsuarioDAO().buscar((Integer)session.getAttribute("usuarioId"));
                if(u == null || !"ACTIVO".equals(u.getEstado())) {session.invalidate();s.sendRedirect(r.getContextPath()+"/login");return;}
                session.setAttribute("usuarioRol",u.getRol());
                session.setAttribute("usuarioComedorId",u.getComedorGestionId());
                session.setAttribute("usuarioEncargadoComedor",u.isEncargadoComedor());
                com.comedorsolidario.model.Comedor asignado = comedor && u.getComedorGestionId()!=null
                        ? new com.comedorsolidario.dao.ComedorDAO().buscar(u.getComedorGestionId()) : null;
                if(comedor && (asignado==null || !"ACTIVO".equals(asignado.getEstado()))) {
                    s.sendError(403);return;
                }
            } catch(java.sql.SQLException e) {throw new ServletException("No se pudo verificar la cuenta.",e);}
        }
        String rol = (String) session.getAttribute("usuarioRol");
        if ((admin && !"ADMIN".equals(rol)) || (donador && !"DONADOR".equals(rol)) || (comedor && !Boolean.TRUE.equals(session.getAttribute("usuarioEncargadoComedor")))) {
            s.sendError(403);
            return;
        }
        if ("POST".equals(r.getMethod())) {
            try {
                if (!session.getAttribute("csrf").equals(r.getParameter("csrf"))) {
                    s.sendError(403);
                    return;
                }
            } catch (IllegalStateException e) {
                // Tomcat analiza multipart al leer el token: el límite también se atiende aquí.
                if (ruta.startsWith("/admin/comedores") && r.getContentType() != null
                        && r.getContentType().startsWith("multipart/form-data")) {
                    session.setAttribute("errorAccion", "No se guardó el formulario: la foto supera el límite de 5 MB o la carga excede el tamaño permitido.");
                    s.sendRedirect(r.getContextPath() + "/admin/comedores");
                    return;
                }
                throw e;
            }
        }
        chain.doFilter(r, s);
    }
}
