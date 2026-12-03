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

@WebServlet({"/admin/productos","/admin/productos/formulario","/admin/productos/detalle","/admin/productos/distribucion"})
public class AdminProductoServlet extends BaseServlet {
    protected void get(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        ProductoDAO dao=new ProductoDAO();
        if(r.getServletPath().equals("/admin/productos/distribucion")) {
            String nombre = texto(r, "nombre", 100, true);
            String unidad = texto(r, "unidad", 30, true);
            ResumenProducto producto = new ResumenProductosService().buscar(
                    new NecesidadDAO().listar(null, true), nombre, unidad);
            if (producto == null) { s.sendError(404); return; }
            r.setAttribute("producto", producto);
            vista(r,s,"admin/productos/distribucion.jsp");
            return;
        }
        if(r.getServletPath().equals("/admin/productos")) {
            // El catálogo se gestiona en la página única "Necesidades y productos".
            String editar = r.getParameter("editarId");
            ir(r,s,"/admin/necesidades"+(editar!=null ? "?editarProducto="+id(editar) : "")+"#catalogo",null);
            return;
        }
        Producto o=new Producto();o.setEstado("ACTIVO");
        if(r.getParameter("id")!=null)o=dao.buscar(id(r.getParameter("id")));
        if(o==null || (r.getServletPath().endsWith("/detalle") && o.getId()==0)){s.sendError(404);return;}
        r.setAttribute("item",o);
        if(r.getServletPath().endsWith("/detalle"))vista(r,s,"admin/productos/detalle.jsp");else formulario(r,s);
    }
    private void formulario(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        
        vista(r,s,"admin/productos/formulario.jsp");
    }
    private static final String CATALOGO = "/admin/necesidades#catalogo";
    protected void post(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        ProductoDAO dao=new ProductoDAO();
        String accion=opcion(r.getParameter("accion"),"guardar","estado", "eliminar");
        if ("eliminar".equals(accion)) {
            try {
                dao.eliminar(id(r.getParameter("id")));
                ir(r, s, CATALOGO, "Producto eliminado definitivamente.");
            } catch (IllegalArgumentException e) {
                r.getSession().setAttribute("errorAccion", e.getMessage());
                ir(r, s, CATALOGO, null);
            }
            return;
        }
        if("estado".equals(accion)){dao.cambiarEstado(id(r.getParameter("id")),opcion(r.getParameter("estado"),"ACTIVO","INACTIVO"));ir(r,s,CATALOGO,"Estado del producto actualizado.");return;}
        Producto o=new Producto();
        try {
            if(r.getParameter("id")!=null && !"0".equals(r.getParameter("id")))o.setId(id(r.getParameter("id")));
            o.setNombre(texto(r,"nombre",100,true));
            o.setDescripcion(texto(r,"descripcion",1000,true));
            o.setUnidad(opcion(r.getParameter("unidad"),"kg","litros","unidades","cajas"));
            o.setEstado(opcion(r.getParameter("estado"),"ACTIVO","INACTIVO"));
            
            dao.guardar(o);ir(r,s,CATALOGO,"Producto guardado correctamente en el catálogo.");
        }catch(IllegalArgumentException e){
            s.setStatus(400);
            r.setAttribute("error",e.getMessage());
            if ("listar".equals(r.getParameter("origen"))) {
                r.setAttribute("productoForm",o);
                NecesidadServlet.prepararListado(r);
                vista(r,s,"admin/necesidades/listar.jsp");
            } else {
                r.setAttribute("item",o);
                formulario(r,s);
            }
        }
    }
}
