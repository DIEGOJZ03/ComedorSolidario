package com.comedorsolidario.controller;

import com.comedorsolidario.dao.*;
import com.comedorsolidario.model.Necesidad;
import com.comedorsolidario.service.ResumenEntregasService;
import com.comedorsolidario.service.CatalogoNecesidadesService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import static com.comedorsolidario.util.ValidacionUtil.*;

@WebServlet({"/comedor/dashboard","/comedor/necesidades"})
public class PortalComedorServlet extends BaseServlet {
    protected void get(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        int cid=(Integer)r.getSession().getAttribute("usuarioComedorId");
        if(r.getServletPath().endsWith("dashboard")) {
            r.setAttribute("comedor",new ComedorDAO().buscar(cid));
            var necesidades=new NecesidadDAO().listar(cid,false);
            r.setAttribute("necesidadesActivas",necesidades.stream().filter(n->"ACTIVA".equals(n.getEstado())).count());
            EntregaDAO dao=new EntregaDAO();var incidencias=dao.incidencias(usuarioId(r),true);
            r.setAttribute("incidencias",incidencias);
            new ResumenEntregasService().preparar(dao.donaciones(usuarioId(r),true),incidencias).forEach(r::setAttribute);
            vista(r,s,"comedor/dashboard.jsp");return;
        }
        if(r.getParameter("id")!=null && !r.getParameter("id").isBlank()) {
            Necesidad n=new NecesidadDAO().buscar(id(r.getParameter("id")));
            if(n==null || n.getComedorId()!=cid){s.sendError(404);return;}
            r.setAttribute("necesidad",n);
        }
        formulario(r,s,cid);
    }
    private void formulario(HttpServletRequest r,HttpServletResponse s,int cid) throws ServletException,IOException,SQLException {
        r.setAttribute("comedor",new ComedorDAO().buscar(cid));
        r.setAttribute("necesidades",new NecesidadDAO().listar(cid,false));
        var productos=new CatalogoNecesidadesService().listar(new ProductoDAO().listarReferencias());
        Necesidad n=(Necesidad)r.getAttribute("necesidad");
        String seleccion="";
        if(n!=null) {
            seleccion=productos.stream().filter(p->n.getProductoId()!=null
                ? n.getProductoId().equals(p.get("productoId"))
                : n.getNombre()!=null && n.getNombre().equals(p.get("nombre")) && java.util.Objects.equals(n.getUnidad(),p.get("unidad")))
                .map(p->(String)p.get("valor")).findFirst().orElse("OTRO");
            if(n.getProductoId()!=null && "OTRO".equals(seleccion)) {
                var anterior=new ProductoDAO().buscar(n.getProductoId());
                if(anterior!=null) {
                    var opcion=new java.util.LinkedHashMap<String,Object>();
                    opcion.put("valor",String.valueOf(anterior.getId()));opcion.put("productoId",anterior.getId());
                    opcion.put("nombre",anterior.getNombre());opcion.put("unidad",anterior.getUnidad());
                    opcion.put("estado",anterior.getEstado());opcion.put("grupo","registrados");productos.add(opcion);
                    seleccion=String.valueOf(anterior.getId());
                }
            }
        }
        r.setAttribute("seleccionProducto",seleccion);
        r.setAttribute("productos",productos);
        vista(r,s,"comedor/necesidades.jsp");
    }
    protected void post(HttpServletRequest r,HttpServletResponse s) throws ServletException,IOException,SQLException {
        if(!r.getServletPath().endsWith("necesidades")){s.sendError(405);return;}
        int uid=usuarioId(r),cid=(Integer)r.getSession().getAttribute("usuarioComedorId");
        Necesidad n=new Necesidad();n.setComedorId(cid);
        try {
            String accion=opcion(r.getParameter("accion"),"guardar","estado","eliminar");
            String ident=r.getParameter("id");
            if(ident!=null && !ident.isBlank() && !"0".equals(ident))n.setId(id(ident));
            if(n.getId()==0 && !"guardar".equals(accion))throw new IllegalArgumentException("Selecciona una necesidad existente.");
            if(!"eliminar".equals(accion))n.setEstado(opcion(r.getParameter("estado"),"ACTIVA","INACTIVA"));
            if("guardar".equals(accion)) {
                String producto=r.getParameter("productoId");
                if(producto!=null && !producto.isBlank() && !"OTRO".equals(producto)) {
                    var p=new CatalogoNecesidadesService().seleccionar(producto,new ProductoDAO().listarReferencias());
                    n.setProductoId((Integer)p.get("productoId"));n.setNombre((String)p.get("nombre"));n.setUnidad((String)p.get("unidad"));
                } else {
                    n.setNombre(texto(r,"nombre",100,true));
                    n.setUnidad(opcion(r.getParameter("unidad"),"kg","litros","unidades","cajas","soles"));
                }
                n.setDescripcion(texto(r,"descripcion",1000,true));
                n.setCantidadNecesaria(cantidad(r.getParameter("cantidadNecesaria"),n.getUnidad()));
                n.setPrioridad(opcion(r.getParameter("prioridad"),"ALTA","MEDIA","BAJA"));
            }
            new NecesidadDAO().gestionarPropia(n,uid,accion);
            ir(r,s,"/comedor/necesidades","guardar".equals(accion) ? "Necesidad guardada. Si está activa, el administrador y los donadores pueden verla." : "Necesidad actualizada.");
        } catch(IllegalArgumentException e) {
            s.setStatus(400);r.setAttribute("error",e.getMessage());r.setAttribute("necesidad",n);formulario(r,s,cid);
        } catch(java.sql.SQLIntegrityConstraintViolationException e) {
            s.setStatus(400);r.setAttribute("error","La necesidad tiene registros relacionados. Puedes desactivarla para conservar su historial.");
            r.setAttribute("necesidad",n);formulario(r,s,cid);
        }
    }
}
