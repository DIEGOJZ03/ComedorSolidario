package com.comedorsolidario.controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import com.comedorsolidario.dao.*;
import com.comedorsolidario.model.*;
import com.comedorsolidario.util.*;
import com.comedorsolidario.service.ResumenProductosService;
import java.util.List;
import static com.comedorsolidario.util.ValidacionUtil.*;

@WebServlet({"/admin/necesidades", "/admin/necesidades/formulario", "/admin/necesidades/detalle"})
public class NecesidadServlet extends BaseServlet {
    @Override
    protected void get(HttpServletRequest r, HttpServletResponse s)
            throws ServletException, IOException, SQLException {
        NecesidadDAO dao = new NecesidadDAO();
        if (r.getServletPath().endsWith("/detalle")) {
            Necesidad n = dao.buscar(id(r.getParameter("id")));
            if (n == null) { s.sendError(404); return; }
            r.setAttribute("necesidad", n);
            vista(r, s, "admin/necesidades/detalle.jsp");
            return;
        }
        if (r.getServletPath().endsWith("/formulario")) {
            Necesidad n = new Necesidad();
            n.setEstado("ACTIVA");
            n.setPrioridad("MEDIA");
            if (r.getParameter("id") != null) n = dao.buscar(id(r.getParameter("id")));
            if (n == null) {
                s.sendError(404);
                return;
            }
            r.setAttribute("necesidad", n);
            formulario(r, s);
        } else {
            if (r.getParameter("editarProducto") != null) {
                Producto editando = new ProductoDAO().buscar(id(r.getParameter("editarProducto")));
                if (editando != null) r.setAttribute("productoForm", editando);
            }
            prepararListado(r);
            vista(r, s, "admin/necesidades/listar.jsp");
        }
    }

    /**
     * Página única "Necesidades y productos": necesidades por comedor y catálogo de productos
     * con el total solicitado. También la usa AdminProductoServlet al mostrar errores del catálogo.
     */
    static void prepararListado(HttpServletRequest r) throws SQLException {
        NecesidadDAO dao = new NecesidadDAO();
        String comedorId = r.getParameter("comedorId");
        r.setAttribute("necesidades",
                dao.listar(comedorId == null || comedorId.isBlank() ? null : id(comedorId), false));
        r.setAttribute("comedores", new ComedorDAO().listar(false, null, null, null));
        List<Producto> productos = new ProductoDAO().listar();
        ResumenProductosService servicio = new ResumenProductosService();
        List<ResumenProducto> resumen = servicio.resumir(dao.listar(null, true));
        r.setAttribute("productos", productos);
        r.setAttribute("totalesProducto", servicio.porProducto(productos, resumen));
        r.setAttribute("solicitadosSinCatalogo", servicio.sinCatalogo(productos, resumen));
    }

    private void formulario(HttpServletRequest r, HttpServletResponse s)
            throws ServletException, IOException, SQLException {
        r.setAttribute("comedores", new ComedorDAO().listar(false, null, null, null));
        r.setAttribute("productos", new ProductoDAO().listar());
        vista(r, s, "admin/necesidades/formulario.jsp");
    }

    @Override
    protected void post(HttpServletRequest r, HttpServletResponse s)
            throws ServletException, IOException, SQLException {
        NecesidadDAO dao = new NecesidadDAO();
        String accion = opcion(r.getParameter("accion"), "guardar", "estado", "eliminar");
        if ("eliminar".equals(accion)) {
            try {
                dao.eliminar(id(r.getParameter("id")));
                ir(r, s, "/admin/necesidades", "Registro eliminado definitivamente.");
            } catch (IllegalArgumentException e) {
                r.getSession().setAttribute("errorAccion", e.getMessage());
                ir(r, s, "/admin/necesidades", null);
            }
            return;
        }
        if ("estado".equals(accion)) {
            dao.cambiarEstado(
                    id(r.getParameter("id")),
                    opcion(r.getParameter("estado"), "ACTIVA", "INACTIVA"));
            ir(r, s, "/admin/necesidades", "Estado de la necesidad actualizado.");
            return;
        }
        Necesidad n = new Necesidad();
        try {
            String ident = r.getParameter("id");
            if (ident != null && !ident.isBlank() && !"0".equals(ident)) n.setId(id(ident));
            n.setComedorId(id(r.getParameter("comedorId")));
            if (new ComedorDAO().buscar(n.getComedorId()) == null)
                throw new IllegalArgumentException("El comedor no existe.");
            String producto = r.getParameter("productoId");
            if(producto != null && !producto.isBlank()) {
                n.setProductoId(id(producto));
                Producto p = new ProductoDAO().buscar(n.getProductoId());
                if(p == null) throw new IllegalArgumentException("El producto no existe.");
            }
            n.setNombre(texto(r, "nombre", 100, true));
            n.setDescripcion(texto(r, "descripcion", 1000, true));
            n.setUnidad(
                    opcion(r.getParameter("unidad"), "kg", "litros", "unidades", "cajas", "soles"));
            n.setCantidadNecesaria(cantidad(r.getParameter("cantidadNecesaria"), n.getUnidad()));
            n.setPrioridad(opcion(r.getParameter("prioridad"), "ALTA", "MEDIA", "BAJA"));
            n.setEstado(opcion(r.getParameter("estado"), "ACTIVA", "INACTIVA"));
            dao.guardar(n);
            ir(r, s, "/admin/necesidades", "Necesidad guardada.");
        } catch (IllegalArgumentException e) {
            s.setStatus(400);
            r.setAttribute("error", e.getMessage());
            r.setAttribute("necesidad", n);
            formulario(r, s);
        }
    }
}
